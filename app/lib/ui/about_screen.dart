import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_controller.dart';
import 'theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final gateStatus = controller.trainedGate?.isLoaded == true
        ? '${controller.trainedGate!.modelName} (loaded)'
        : 'LocalPhotoGate fallback';
    final ocrStatus = controller.trainedTagReader?.isLoaded == true
        ? '${controller.trainedTagReader!.modelName} (loaded)'
        : 'TagCharMLP unloaded';

    return Scaffold(
      appBar: AppBar(title: const Text('About & Model Reports')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('On-Device AI Models', style: JalTheme.serif(24)),
                      const SizedBox(height: 8),
                      Text('Photo Gate: $gateStatus'),
                      Text('Tag Neural OCR: $ocrStatus'),
                      const Text('Android Text Reader: Google ML Kit (Latin)'),
                      const Text('Web Fallback OCR: Tesseract.js (eng whitelist BS-0-9)'),
                      const Divider(height: 24, color: JalTheme.line),
                      Text(
                        'Active Protocol (TaskPack)',
                        style: JalTheme.serif(20),
                      ),
                      const SizedBox(height: 6),
                      Text('Name: ${controller.activePack.name}'),
                      Text('ID: ${controller.activePack.id} (v${controller.activePack.version})'),
                      Text('Phases: ${controller.activePack.phases.join(" -> ")}'),
                      Text('Max samples per batch: ${controller.activePack.maxSamples}'),
                      Text('Min reader confidence: ${controller.activePack.minReaderConfidence}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _ReportCard(
                title: 'Committed Photo Gate Report',
                assetPath: 'assets/gate-report.txt',
              ),
              const SizedBox(height: 14),
              _ReportCard(
                title: 'Committed Code Reader Report',
                assetPath: 'assets/reader-report.txt',
              ),
              const SizedBox(height: 14),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Boundaries & Disclosures',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      SizedBox(height: 6),
                      Text(
                        '• Evidence integrity: Every photo is SHA-256 hashed at capture and verified on case-file import.\n'
                        '• Offline storage: All batches, captures, readings, checks, and decisions live in local SQLite. Anyone with unlocked access to this device can open both Field and Lab views.\n'
                        '• Water safety: JalSaakshi compares printed bottle and label codes. It cannot test water quality or certify water safety.',
                        style: TextStyle(color: JalTheme.muted, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.title, required this.assetPath});

  final String title;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: JalTheme.serif(22)),
            const SizedBox(height: 10),
            FutureBuilder<String>(
              future: rootBundle.loadString(assetPath),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Text('Loading $assetPath...');
                }
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F4ED),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    snapshot.data!,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
