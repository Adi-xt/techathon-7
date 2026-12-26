import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../domain/models.dart';
import '../domain/protocol.dart';
import '../platform/alert_port.dart';
import '../platform/camera_port.dart';
import '../platform/gate_port.dart';
import '../platform/mlkit_reader_stub.dart'
    if (dart.library.io) '../platform/mlkit_reader_io.dart';
import '../platform/reader_port.dart';
import '../platform/share_port.dart';
import '../platform/speech_port.dart';
import '../platform/trained_gate.dart';
import '../platform/trained_tag_reader.dart';
import '../platform/web_speech_stub.dart'
    if (dart.library.js_interop) '../platform/web_speech_web.dart';
import '../platform/web_tesseract_stub.dart'
    if (dart.library.js_interop) '../platform/web_tesseract_web.dart';
import '../services/capture_pipeline.dart';
import '../services/handover_service.dart';
import '../services/report_service.dart';
import '../services/seed_service.dart';
import '../storage/database.dart';
import '../storage/photo_store.dart';
import '../storage/repository.dart';

class AppController extends ChangeNotifier {
  AppController({
    required this.db,
    required this.repository,
    required this.photoStore,
    required this.gate,
    required this.reader,
    required this.camera,
    required this.alerts,
    required this.share,
    required this.tts,
    required this.speech,
    this.trainedGate,
    this.trainedTagReader,
  }) {
    pipeline = CapturePipeline(
      repository: repository,
      photoStore: photoStore,
      gate: gate,
      reader: reader,
      minConfidence: activePack.minReaderConfidence,
    );
    handover = HandoverService(
      db: db,
      repository: repository,
      photoStore: photoStore,
    );
    report = ReportService(photoStore: photoStore);
    seeder = SeedService(repository: repository, photoStore: photoStore);
  }

  factory AppController.createDefault({
    AppDatabase? db,
    PhotoStore? photoStore,
    AlertPort? alerts,
    CameraPort? camera,
  }) {
    final database = db ?? AppDatabase();
    final repo = JalRepository(database);
    final store = photoStore ?? MemoryPhotoStore();
    final trainedGate = TrainedPhotoGate();
    final trainedTagReader = TrainedTagReader();
    return AppController(
      db: database,
      repository: repo,
      photoStore: store,
      gate: trainedGate,
      reader: CompositeCodeReader(
        realPhotoReader: createPlatformCodeReader(),
        trainedTagReader: trainedTagReader,
        webTesseractReader: createWebTesseractReader(),
      ),
      camera: camera ?? ImagePickerCameraPort(),
      alerts: alerts ?? LocalAlertPort(),
      share: PlatformSharePort(),
      tts: FlutterTtsPort(),
      speech: createPlatformSpeechPort(),
      trainedGate: trainedGate,
      trainedTagReader: trainedTagReader,
    );
  }

  final AppDatabase db;
  final JalRepository repository;
  final PhotoStore photoStore;
  final PhotoGatePort gate;
  final CodeReaderPort reader;
  final CameraPort camera;
  final AlertPort alerts;
  final SharePort share;
  final TtsPort tts;
  final SpeechRecognizerPort speech;
  final TrainedPhotoGate? trainedGate;
  final TrainedTagReader? trainedTagReader;

  late CapturePipeline pipeline;
  late final HandoverService handover;
  late final ReportService report;
  late final SeedService seeder;

  TaskPack activePack = TaskPack.defaultTwoCode;
  bool isHindi = false;
  String actorAlias = 'Meena Sharma';
  int _seq = 3;

  String t(String en, String hi) => isHindi ? hi : en;

  String nextBatchCode() {
    _seq++;
    return 'JS-${_seq.toString().padLeft(3, '0')}';
  }

  void toggleLanguage() {
    isHindi = !isHindi;
    notifyListeners();
  }

  void setActorAlias(String alias) {
    final trimmed = alias.trim();
    if (trimmed.isNotEmpty) {
      actorAlias = trimmed;
      notifyListeners();
    }
  }

  void setTaskPack(TaskPack pack) {
    activePack = pack;
    pipeline = CapturePipeline(
      repository: repository,
      photoStore: photoStore,
      gate: gate,
      reader: reader,
      minConfidence: pack.minReaderConfidence,
    );
    notifyListeners();
  }

  Future<void> init() async {
    await _loadMlModels();
    await alerts.initialize();
    await seeder.seedIfEmpty();
    await syncAlerts();
  }

  Future<void> _loadMlModels() async {
    if (trainedGate != null && !trainedGate!.isLoaded) {
      try {
        final gateJson =
            await rootBundle.loadString('assets/models/photo_gate_model.json');
        trainedGate!.loadFromJsonString(gateJson);
      } catch (_) {
        // Fallback to LocalPhotoGate heuristic if asset unavailable in unit test
      }
    }
    if (trainedTagReader != null && !trainedTagReader!.isLoaded) {
      try {
        final ocrJson =
            await rootBundle.loadString('assets/models/tag_ocr_model.json');
        trainedTagReader!.loadFromJsonString(ocrJson);
      } catch (_) {
        // Fallback if asset unavailable
      }
    }
  }

  /// Syncs OS-level notifications with current derived batch states (§10).
  Future<void> syncAlerts() async {
    final batches = await repository.listBatchViews();
    for (final b in batches) {
      if (b.state == BatchState.needsAttention) {
        final attentionCount = b.samples
            .where((s) =>
                s.state == SampleState.conflict ||
                s.state == SampleState.referred ||
                s.state == SampleState.unreadable ||
                s.state == SampleState.retakeNeeded)
            .length;
        await alerts.notifyAttentionNeeded(
          batchId: b.batch.id,
          batchName: b.batch.name,
          conflictCount: b.openConflicts,
          attentionCount: attentionCount,
        );
      } else {
        await alerts.clearBatchNotification(b.batch.id);
      }
    }
  }
}
