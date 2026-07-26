import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../theme.dart';
import '../../ai/system_prompts.dart';
import '../../ai/models/memory.dart';
import '../../ai/ai_provider.dart';

class MemoryDebugPage extends ConsumerStatefulWidget {
  final String memoryId;

  const MemoryDebugPage({super.key, required this.memoryId});

  @override
  ConsumerState<MemoryDebugPage> createState() => _MemoryDebugPageState();
}

class _MemoryDebugPageState extends ConsumerState<MemoryDebugPage> {
  bool _isSimulating = false;
  String? _simulationResult;

  Future<void> _simulateAi(Memory memory) async {
    setState(() {
      _isSimulating = true;
      _simulationResult = null;
    });

    try {
      final factory = ref.read(aiProviderFactoryProvider);
      final provider = await factory.build();
      
      final start = DateTime.now();
      final metadata = await provider.processMemory(memory.rawText);
      final ms = DateTime.now().difference(start).inMilliseconds;

      setState(() {
        _isSimulating = false;
        _simulationResult = '✅ Success in ${ms}ms\n\n'
            'Provider: ${provider.type.displayName}\n\n'
            'Parsed Metadata:\n'
            '${const JsonEncoder.withIndent('  ').convert(metadata.toJson())}';
      });
    } catch (e) {
      setState(() {
        _isSimulating = false;
        _simulationResult = '❌ Error:\n\n$e';
      });
    }
  }

  Widget _buildSection(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: NagraphTheme.textPrimary)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: NagraphTheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: NagraphTheme.divider),
          ),
          child: child,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final memoryAsync = ref.watch(singleMemoryProvider(widget.memoryId));

    return Scaffold(
      backgroundColor: NagraphTheme.background,
      appBar: AppBar(
        title: const Text('Memory Debug'),
        backgroundColor: NagraphTheme.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: memoryAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
              strokeWidth: 2, color: NagraphTheme.accent),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (memory) {
          if (memory == null) {
            return const Center(child: Text('Memory not found'));
          }

          final jsonStr = const JsonEncoder.withIndent('  ').convert(memory.toJson());

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection(
                  'Saved Memory State',
                  SelectableText(
                    jsonStr,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: NagraphTheme.textPrimary),
                  ),
                ),
                _buildSection(
                  'AI System Prompt',
                  const SelectableText(
                    kMemorySystemPrompt,
                    style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: NagraphTheme.textPrimary),
                  ),
                ),
                _buildSection(
                  'AI Processing Simulation',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isSimulating ? null : () => _simulateAi(memory),
                        icon: _isSimulating 
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.play_arrow_rounded),
                        label: Text(_isSimulating ? 'Simulating...' : 'Run Extraction Now'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NagraphTheme.accent,
                          foregroundColor: Colors.black,
                        ),
                      ),
                      if (_simulationResult != null) ...[
                        const SizedBox(height: 16),
                        SelectableText(
                          _simulationResult!,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: NagraphTheme.textPrimary),
                        ),
                      ]
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
