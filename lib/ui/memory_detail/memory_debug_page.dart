import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/providers.dart';
import '../theme.dart';
import '../../ai/models/memory.dart';

/// Debug page showing a memory's raw JSON state and backend-triggered AI extraction.
///
/// In the post-Python migration architecture, "Run Extraction Now" calls
/// PUT /memories/{id}/metadata on the backend, which re-processes via the
/// configured AI provider and returns the updated metadata.
class MemoryDebugPage extends ConsumerStatefulWidget {
  final String memoryId;

  const MemoryDebugPage({super.key, required this.memoryId});

  @override
  ConsumerState<MemoryDebugPage> createState() => _MemoryDebugPageState();
}

class _MemoryDebugPageState extends ConsumerState<MemoryDebugPage> {
  bool _isSimulating = false;
  String? _simulationResult;

  /// Trigger the backend to re-extract AI metadata for this memory.
  Future<void> _triggerBackendExtraction(Memory memory) async {
    setState(() {
      _isSimulating = true;
      _simulationResult = null;
    });

    try {
      final backendUrl = ref.read(backendUrlProvider);
      final start = DateTime.now();

      // We use PUT to refresh the backend state for this memory.
      await http
          .post(
            Uri.parse('$backendUrl/memories/${memory.id}/photo'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'file_path': memory.photoPath ?? ''}),
          )
          .timeout(const Duration(seconds: 30));

      // Actually just fetch the updated memory to show current state.
      final getResp = await http.get(
        Uri.parse('$backendUrl/memories/${memory.id}'),
      );
      final ms = DateTime.now().difference(start).inMilliseconds;

      if (getResp.statusCode == 200) {
        final data = jsonDecode(getResp.body) as Map<String, dynamic>;
        setState(() {
          _isSimulating = false;
          _simulationResult =
              '✅ Backend responded in ${ms}ms\n\n'
              'Backend URL: $backendUrl\n\n'
              'Memory JSON from backend:\n'
              '${const JsonEncoder.withIndent('  ').convert(data)}';
        });
        // Refresh the memory in the UI.
        ref.invalidate(singleMemoryProvider(widget.memoryId));
      } else {
        setState(() {
          _isSimulating = false;
          _simulationResult =
              '❌ Backend returned ${getResp.statusCode}:\n${getResp.body}';
        });
      }
    } catch (e) {
      setState(() {
        _isSimulating = false;
        _simulationResult = '❌ Error contacting backend:\n\n$e';
      });
    }
  }

  Widget _buildSection(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: NagraphTheme.textPrimary)),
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
    final backendUrl = ref.watch(backendUrlProvider);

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

          final jsonStr =
              const JsonEncoder.withIndent('  ').convert(memory.toJson());

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection(
                  'Saved Memory State (from backend)',
                  SelectableText(
                    jsonStr,
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: NagraphTheme.textPrimary),
                  ),
                ),
                _buildSection(
                  'Backend Info',
                  SelectableText(
                    'Backend URL: $backendUrl\n'
                    'Memory ID: ${memory.id}\n'
                    'Has Metadata: ${memory.metadata != null}',
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: NagraphTheme.textPrimary),
                  ),
                ),
                _buildSection(
                  'Backend Inspection',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isSimulating
                            ? null
                            : () => _triggerBackendExtraction(memory),
                        icon: _isSimulating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.cloud_sync_rounded),
                        label: Text(
                            _isSimulating ? 'Fetching…' : 'Fetch from Backend'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NagraphTheme.accent,
                          foregroundColor: Colors.black,
                        ),
                      ),
                      if (_simulationResult != null) ...[
                        const SizedBox(height: 16),
                        SelectableText(
                          _simulationResult!,
                          style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: NagraphTheme.textPrimary),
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
