import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';

import '../domain/intake.dart';
import '../domain/models.dart';
import '../domain/protocol.dart';
import '../storage/repository.dart';
import 'about_screen.dart';
import 'app_controller.dart';
import 'batch_detail_screen.dart';
import 'theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0; // 0: Field desk, 1: Lab review, 2: Insights
  String _query = '';
  BatchState? _filter;
  late final Stream<List<BatchView>> _batchesStream;

  AppController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _batchesStream = c.repository.watchBatchViews();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 820;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        return StreamBuilder<List<BatchView>>(
          stream: _batchesStream,
          builder: (context, snapshot) {
            final allBatches = snapshot.data ?? const <BatchView>[];
            final attentionBatches = allBatches
                .where((b) => b.state == BatchState.needsAttention)
                .toList();

            return Scaffold(
              body: Column(
                children: [
                  _TopHeader(
                    controller: c,
                    tab: _tab,
                    wide: wide,
                    onSelectTab: (i) => setState(() => _tab = i),
                    onAbout: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AboutScreen(controller: c),
                      ),
                    ),
                    onSettings: () => _showSettingsDialog(context),
                  ),
                  if (attentionBatches.isNotEmpty)
                    _PersistentAttentionBanner(
                      batches: attentionBatches,
                      isHindi: c.isHindi,
                      onOpenBatch: (b) => _openBatch(b.batch.id),
                    ),
                  Expanded(
                    child: _tab == 2
                        ? _buildInsights(allBatches)
                        : _buildMainContent(allBatches, wide),
                  ),
                ],
              ),
              bottomNavigationBar: wide
                  ? null
                  : NavigationBar(
                      backgroundColor: JalTheme.paper,
                      selectedIndex: _tab,
                      onDestinationSelected: (i) => setState(() => _tab = i),
                      destinations: [
                        NavigationDestination(
                          icon: const Icon(Icons.assignment_outlined),
                          selectedIcon: const Icon(Icons.assignment),
                          label: c.t('Field desk', 'फ़ील्ड डेस्क'),
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.science_outlined),
                          selectedIcon: const Icon(Icons.science),
                          label: c.t('Lab review', 'लैब समीक्षा'),
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.insights_outlined),
                          selectedIcon: const Icon(Icons.insights),
                          label: c.t('Insights', 'आँकड़े'),
                        ),
                      ],
                    ),
            );
          },
        );
      },
    );
  }

  Widget _buildMainContent(List<BatchView> allBatches, bool wide) {
    final isLab = _tab == 1;
    final filtered = allBatches.where((b) {
      if (isLab &&
          b.batch.lockedAt == null &&
          b.state != BatchState.needsAttention) {
        return false;
      }
      if (_filter != null && b.state != _filter) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final hay = [
          b.batch.name,
          b.batch.code,
          ...b.samples.expand((s) => [
                s.sample.sourceLabel,
                s.sample.bottleCode,
                s.sample.labelCode,
              ]),
        ].join(' ').toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    return ListView(
      children: [
        if (!isLab)
          _HeroBanner(
            controller: c,
            wide: wide,
            onNewBatch: () => _showNewBatchDialog(context),
            onDemo: () => _showNewBatchDialog(context, isDemo: true),
          )
        else
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1216),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 36, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.t('Lab review', 'लैब समीक्षा'),
                      style: JalTheme.serif(wide ? 52 : 38),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      c.t(
                        'Compare original evidence with handover scans and record a human decision.',
                        'मूल साक्ष्य और हस्तांतरण स्कैन की तुलना करें और निर्णय दर्ज करें।',
                      ),
                      style: const TextStyle(color: JalTheme.muted, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1216),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 34, 24, 56),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 14,
                    runSpacing: 12,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isLab
                                ? c.t('Review queue', 'समीक्षा सूची')
                                : c.t('Sample batches', 'नमूना बैच'),
                            style: JalTheme.serif(wide ? 34 : 26),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE9EEE6),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text(
                              '${filtered.length}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF49665D),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: wide ? 210 : 165,
                            height: 42,
                            child: TextField(
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.search, size: 18),
                                hintText: c.t('Search batches', 'खोजें'),
                                filled: true,
                                fillColor: const Color(0xFFFFFEFB),
                                contentPadding: EdgeInsets.zero,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(9),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFD8DED5),
                                  ),
                                ),
                              ),
                              onChanged: (v) => setState(() => _query = v),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFEFB),
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: const Color(0xFFD8DED5)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<BatchState?>(
                                value: _filter,
                                hint: Text(c.t('All statuses', 'सभी')),
                                items: [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text(c.t('All statuses', 'सभी')),
                                  ),
                                  for (final st in BatchState.values)
                                    DropdownMenuItem(
                                      value: st,
                                      child: Text(
                                        batchStateBadge(st, hindi: c.isHindi)
                                            .label,
                                      ),
                                    ),
                                ],
                                onChanged: (v) => setState(() => _filter = v),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (wide)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      decoration: const BoxDecoration(
                        color: JalTheme.legendBg,
                        border: Border.symmetric(
                          horizontal: BorderSide(color: Color(0xFFE2E6DF)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Text(
                              c.t('BATCH', 'बैच'),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                                color: Color(0xFF5C7069),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              c.t('SAMPLES', 'नमूने'),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                                color: Color(0xFF5C7069),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              c.t('STATUS', 'स्थिति'),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                                color: Color(0xFF5C7069),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              c.t('LAST ACTIVITY', 'अपडेट'),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                                color: Color(0xFF5C7069),
                              ),
                            ),
                          ),
                          const SizedBox(width: 24),
                        ],
                      ),
                    ),
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 64),
                      child: Center(
                        child: Text(
                          isLab
                              ? 'Send a batch from the field desk or import a handover case.'
                              : 'Create a new batch to start collecting.',
                          style: const TextStyle(color: JalTheme.muted),
                        ),
                      ),
                    )
                  else
                    for (var idx = 0; idx < filtered.length; idx++)
                      _BatchTableRow(
                        view: filtered[idx],
                        artSeed: idx,
                        wide: wide,
                        isHindi: c.isHindi,
                        onTap: () => _openBatch(filtered[idx].batch.id),
                      ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AboutScreen(controller: c),
                          ),
                        ),
                        icon: const Icon(Icons.menu_book_outlined, size: 18),
                        label: Text(c.t('Field guide & metrics', 'गाइड')),
                      ),
                      TextButton.icon(
                        onPressed: () => _showImportDialog(
                          context,
                          isHandover: isLab,
                        ),
                        icon: const Icon(Icons.upload_outlined, size: 18),
                        label: Text(
                          isLab
                              ? c.t('Import handover', 'हस्तांतरण केस आयात करें')
                              : c.t('Load TaskPack JSON', 'प्रोटोकॉल लोड'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInsights(List<BatchView> allBatches) {
    final realBatches = allBatches.where((b) => !b.batch.demo).toList();
    final samples = realBatches.expand((b) => b.samples).toList();
    final conflicts =
        samples.where((s) => s.state == SampleState.conflict).length;
    final matched =
        samples.where((s) => s.state == SampleState.handoverMatched).length;
    final rejectedCaptures = samples
        .expand((s) => s.captures)
        .where((cap) => cap.gateClass != GateClass.good.wire)
        .length;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(c.t('Insights', 'आँकड़े'), style: JalTheme.serif(42)),
            const SizedBox(height: 4),
            const Text(
              'On this device · Demo batches excluded',
              style: TextStyle(color: JalTheme.muted),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: JalTheme.paper,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: JalTheme.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Field performance', style: JalTheme.serif(26)),
                  const SizedBox(height: 12),
                  _statRow('Real batches', '${realBatches.length}'),
                  const Divider(color: JalTheme.line),
                  _statRow('Total samples', '${samples.length}'),
                  const Divider(color: JalTheme.line),
                  _statRow('Handover matched', '$matched'),
                  const Divider(color: JalTheme.line),
                  _statRow('Open conflicts', '$conflicts'),
                  const Divider(color: JalTheme.line),
                  _statRow('Gate-rejected captures', '$rejectedCaptures'),
                  const Divider(color: JalTheme.line),
                  _statRow(
                    'Active protocol',
                    '${c.activePack.name} (v${c.activePack.version})',
                  ),
                  const Divider(color: JalTheme.line),
                  _statRow('Metered AI charges', '₹0 · local models'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ],
      ),
    );
  }

  void _openBatch(String batchId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BatchDetailScreen(
          controller: c,
          batchId: batchId,
        ),
      ),
    );
  }

  Future<void> _showNewBatchDialog(BuildContext context,
      {bool isDemo = false}) async {
    final nameCtrl = TextEditingController(
      text: isDemo ? 'Rampur field trial' : '',
    );
    final rows = isDemo
        ? [
            (
              source: TextEditingController(text: 'School tap'),
              bottle: TextEditingController(text: 'B-17'),
              label: TextEditingController(text: 'S-101'),
            ),
            (
              source: TextEditingController(text: 'Village handpump'),
              bottle: TextEditingController(text: 'B-18'),
              label: TextEditingController(text: 'S-102'),
            ),
          ]
        : [
            (
              source: TextEditingController(),
              bottle: TextEditingController(text: 'B-17'),
              label: TextEditingController(text: 'S-101'),
            ),
          ];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: JalTheme.paper,
          title: Text(
            isDemo ? 'Try a bottle swap' : c.t('New batch', 'नया बैच'),
            style: JalTheme.serif(28),
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Batch name',
                      hintText: 'e.g. Rampur morning route',
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < rows.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: rows[i].source,
                              decoration: const InputDecoration(
                                labelText: 'Source',
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextField(
                              controller: rows[i].bottle,
                              decoration: const InputDecoration(
                                labelText: 'Bottle',
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextField(
                              controller: rows[i].label,
                              decoration: const InputDecoration(
                                labelText: 'Label',
                                isDense: true,
                              ),
                            ),
                          ),
                          if (rows.length > 1)
                            IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () =>
                                  setDialogState(() => rows.removeAt(i)),
                            ),
                        ],
                      ),
                    ),
                  if (rows.length < c.activePack.maxSamples)
                    TextButton.icon(
                      onPressed: () => setDialogState(() {
                        rows.add((
                          source: TextEditingController(),
                          bottle: TextEditingController(),
                          label: TextEditingController(),
                        ));
                      }),
                      icon: const Icon(Icons.add),
                      label: const Text('Add source'),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  final sheet = rows
                      .map((r) => JobSheetRow(
                            source: r.source.text.trim(),
                            bottleCode: normCode(r.bottle.text),
                            labelCode: normCode(r.label.text),
                          ))
                      .toList();
                  final batchId = await c.repository.createBatch(
                    name: nameCtrl.text,
                    code: c.nextBatchCode(),
                    rows: sheet,
                    pack: c.activePack,
                    demo: isDemo,
                    actor: c.actorAlias,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  _openBatch(batchId);
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
                  }
                }
              },
              child: Text(isDemo ? 'Start demo' : 'Create batch'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showImportDialog(
    BuildContext context, {
    required bool isHandover,
  }) async {
    final jsonCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: JalTheme.paper,
        title: Text(
          isHandover
              ? 'Import Handover Case JSON'
              : 'Load TaskPack Configuration JSON',
          style: JalTheme.serif(24),
        ),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isHandover
                    ? 'Paste the exported case JSON. Photo SHA-256 hashes are verified before import.'
                    : 'Paste an EY TaskPack JSON to switch protocol rules without changing code.',
                style: const TextStyle(fontSize: 13, color: JalTheme.muted),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: jsonCtrl,
                maxLines: 6,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: '{ ... }',
                ),
              ),
              if (!isHandover)
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () async {
                        jsonCtrl.text = await rootBundle.loadString(
                          'assets/packs/two_code_v1.json',
                        );
                      },
                      child: const Text('Default v1 Pack'),
                    ),
                    TextButton(
                      onPressed: () async {
                        jsonCtrl.text = await rootBundle.loadString(
                          'assets/packs/ey_mission2_pack.json',
                        );
                      },
                      child: const Text('EY Mission 2 Pack'),
                    ),
                  ],
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                if (isHandover) {
                  final batchId =
                      await c.handover.importBatchJson(jsonCtrl.text);
                  await c.syncAlerts();
                  if (ctx.mounted) Navigator.pop(ctx);
                  _openBatch(batchId);
                } else {
                  final pack = TaskPack.parseJsonString(jsonCtrl.text);
                  c.setTaskPack(pack);
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Loaded protocol: ${pack.name}')),
                    );
                  }
                }
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(e.toString()),
                      backgroundColor: JalTheme.danger,
                    ),
                  );
                }
              }
            },
            child: Text(isHandover ? 'Verify & Import' : 'Apply TaskPack'),
          ),
        ],
      ),
    );
  }

  Future<void> _showSettingsDialog(BuildContext context) async {
    final aliasCtrl = TextEditingController(text: c.actorAlias);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: JalTheme.paper,
        title: Text('Field settings', style: JalTheme.serif(26)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: aliasCtrl,
              decoration: const InputDecoration(
                labelText: 'Display initials or alias',
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'All records are stored locally in SQLite on this device. No cloud sync or remote telemetry is used.',
              style: TextStyle(fontSize: 12, color: JalTheme.muted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await c.repository.deleteDemoBatches();
              await c.syncAlerts();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text(
              'Remove demos',
              style: TextStyle(color: JalTheme.danger),
            ),
          ),
          FilledButton(
            onPressed: () {
              c.setActorAlias(aliasCtrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('Save settings'),
          ),
        ],
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader({
    required this.controller,
    required this.tab,
    required this.wide,
    required this.onSelectTab,
    required this.onAbout,
    required this.onSettings,
  });

  final AppController controller;
  final int tab;
  final bool wide;
  final void Function(int) onSelectTab;
  final VoidCallback onAbout;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final initials = controller.actorAlias
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    return Container(
      height: wide ? 78 : 66,
      decoration: const BoxDecoration(
        color: JalTheme.paper,
        border: Border(bottom: BorderSide(color: Color(0x1A14382D))),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1330),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                InkWell(
                  onTap: () => onSelectTab(0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.water_drop_outlined,
                        color: JalTheme.teal,
                        size: 26,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'JalSaakshi',
                        style: JalTheme.serif(
                          wide ? 29 : 24,
                          weight: FontWeight.w600,
                          color: const Color(0xFF073D39),
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 14),
                        child: Text(
                          'AI',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: JalTheme.teal,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (wide) ...[
                  const SizedBox(width: 48),
                  _NavTab(
                    label: controller.t('Field desk', 'फ़ील्ड डेस्क'),
                    icon: Icons.assignment_outlined,
                    active: tab == 0,
                    onTap: () => onSelectTab(0),
                  ),
                  const SizedBox(width: 28),
                  _NavTab(
                    label: controller.t('Lab review', 'लैब समीक्षा'),
                    icon: Icons.science_outlined,
                    active: tab == 1,
                    onTap: () => onSelectTab(1),
                  ),
                  const SizedBox(width: 28),
                  _NavTab(
                    label: controller.t('Insights', 'आँकड़े'),
                    icon: Icons.bar_chart,
                    active: tab == 2,
                    onTap: () => onSelectTab(2),
                  ),
                ],
                const Spacer(),
                if (wide) ...[
                  const Icon(
                    Icons.cloud_done_outlined,
                    size: 17,
                    color: Color(0xFF007767),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    controller.t('On device', 'इस डिवाइस पर'),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF536961),
                    ),
                  ),
                  Container(
                    height: 18,
                    width: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    color: JalTheme.line,
                  ),
                ],
                TextButton.icon(
                  onPressed: controller.toggleLanguage,
                  icon: const Icon(Icons.language, size: 17),
                  label: Text(controller.isHindi ? 'English' : 'हिन्दी'),
                ),
                IconButton(
                  tooltip: 'About & Gate Report',
                  onPressed: onAbout,
                  icon: const Icon(Icons.info_outline, size: 20),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: onSettings,
                  borderRadius: BorderRadius.circular(20),
                  child: CircleAvatar(
                    radius: wide ? 19 : 16,
                    backgroundColor: JalTheme.avatarBg,
                    child: Text(
                      initials.isEmpty ? 'MS' : initials,
                      style: const TextStyle(
                        color: JalTheme.avatarFg,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 78,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? JalTheme.teal : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: active ? JalTheme.teal : const Color(0xFF52635F),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? JalTheme.teal : const Color(0xFF52635F),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.controller,
    required this.wide,
    required this.onNewBatch,
    required this.onDemo,
  });

  final AppController controller;
  final bool wide;
  final VoidCallback onNewBatch;
  final VoidCallback onDemo;

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()).toUpperCase();
    return Container(
      decoration: const BoxDecoration(
        color: JalTheme.heroBg,
        border: Border(bottom: BorderSide(color: Color(0xFFE6E4D9))),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.transparent, Colors.black],
                  stops: [0.08, 0.35],
                ).createShader(bounds),
                blendMode: BlendMode.dstIn,
                child: Image.asset(
                  'assets/mural.jpg',
                  fit: BoxFit.cover,
                  width: wide ? 1100 : 520,
                  height: double.infinity,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          if (!wide)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      JalTheme.heroBg,
                      JalTheme.heroBg.withValues(alpha: 0.88),
                      JalTheme.heroBg.withValues(alpha: 0.58),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1216),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: wide ? 56 : 36,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 15,
                          color: Color(0xFF216257),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          today,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                            color: Color(0xFF216257),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      controller.t('Field notebook', 'फ़ील्ड नोटबुक'),
                      style: JalTheme.serif(wide ? 68 : 44),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Text(
                        controller.t(
                          'Collect water samples and verify each handover.',
                          'पानी के नमूने लें और हर हस्तांतरण की जाँच करें।',
                        ),
                        style: const TextStyle(
                          fontSize: 17,
                          color: Color(0xFF3A544E),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: onNewBatch,
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(controller.t('New batch', 'नया बैच')),
                        ),
                        OutlinedButton.icon(
                          onPressed: onDemo,
                          icon: const Icon(Icons.play_arrow_outlined, size: 18),
                          label: Text(controller.t('Try a demo', 'डेमो देखें')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PersistentAttentionBanner extends StatelessWidget {
  const _PersistentAttentionBanner({
    required this.batches,
    required this.isHindi,
    required this.onOpenBatch,
  });

  final List<BatchView> batches;
  final bool isHindi;
  final void Function(BatchView) onOpenBatch;

  @override
  Widget build(BuildContext context) {
    final first = batches.first;
    final totalConflicts =
        batches.fold<int>(0, (sum, b) => sum + b.openConflicts);
    return Material(
      color: JalTheme.dangerBg,
      child: InkWell(
        onTap: () => onOpenBatch(first),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: JalTheme.danger, width: 1.2),
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1216),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: JalTheme.danger,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isHindi
                          ? '${batches.length} बैच में जाँच आवश्यक है — ${first.batch.name} खोलें'
                          : '${batches.length} batch(es) need supervisor attention ($totalConflicts open conflict). Tap to inspect ${first.batch.name}.',
                      style: const TextStyle(
                        color: JalTheme.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: JalTheme.danger),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BatchTableRow extends StatelessWidget {
  const _BatchTableRow({
    required this.view,
    required this.artSeed,
    required this.wide,
    required this.isHindi,
    required this.onTap,
  });

  final BatchView view;
  final int artSeed;
  final bool wide;
  final bool isHindi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badge = batchStateBadge(view.state, hindi: isHindi);
    final collectedCount = view.samples
        .where((s) =>
            s.state == SampleState.collected ||
            s.state == SampleState.handoverMatched ||
            s.state == SampleState.resolved)
        .length;
    final dateStr = DateFormat('d MMM, h:mm a')
        .format(DateTime.fromMillisecondsSinceEpoch(view.batch.createdAt));

    return InkWell(
      onTap: onTap,
      hoverColor: JalTheme.rowHover,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: JalTheme.line)),
        ),
        child: wide
            ? Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Row(
                      children: [
                        VillageVignette(seed: artSeed),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                view.batch.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: JalTheme.ink,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${view.batch.code}${view.batch.demo ? "  /  Demo" : ""}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: JalTheme.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.science_outlined,
                          size: 17,
                          color: Color(0xFF618077),
                        ),
                        const SizedBox(width: 6),
                        Text('$collectedCount / ${view.samples.length}'),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: StatusBadge(
                        label: badge.label,
                        fg: badge.fg,
                        bg: badge.bg,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      dateStr,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF455D56),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Color(0xFF69847D),
                  ),
                ],
              )
            : Row(
                children: [
                  VillageVignette(seed: artSeed, width: 52),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          view.batch.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${view.batch.code} · $collectedCount / ${view.samples.length}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: JalTheme.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(label: badge.label, fg: badge.fg, bg: badge.bg),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, color: Color(0xFF69847D)),
                ],
              ),
      ),
    );
  }
}
