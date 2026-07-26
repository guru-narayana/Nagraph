/// Nagraph – Memory Capture Modal
///
/// Chat-style full-screen sheet for capturing a new memory.
///
/// Design intent:
///   The experience should feel identical to sending a chat message.
///   No forms, no required fields, no manual tagging.
///   The user simply types a moment and taps Send.
///   AI processing happens invisibly in the background after submission.
library;

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../ai/models/memory.dart';
import '../../core/providers.dart';
import '../theme.dart';
import '../shared/frosted_glass.dart';

class CaptureModal extends ConsumerStatefulWidget {
  const CaptureModal({super.key});

  @override
  ConsumerState<CaptureModal> createState() => _CaptureModalState();
}

class _CaptureModalState extends ConsumerState<CaptureModal> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  String? _selectedImagePath;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Auto-focus the text field when the modal opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final result = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (result != null) {
      setState(() => _selectedImagePath = result.path);
    }
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _saving = true);

    final memory = Memory(
      id: const Uuid().v4(),
      rawText: text,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      photoPath: _selectedImagePath,
    );

    try {
      // 1. Save the memory immediately so it appears in the timeline.
      //    The Python backend will trigger AI processing automatically
      //    as a background task after receiving the POST /memories request.
      await ref.read(memoryRepositoryProvider).saveMemory(memory);

      // 2. Save photo reference if provided.
      if (_selectedImagePath != null) {
        await ref
            .read(memoryRepositoryProvider)
            .savePhoto(memory.id, _selectedImagePath!);
      }

      // 3. Invalidate cache so the home ribbon refreshes.
      ref.invalidate(memoriesProvider);

      if (mounted) context.pop();
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save memory: $e'),
            backgroundColor: Colors.red.shade900,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        color: NagraphTheme.background,
        child: Column(
          children: [
            // Top bar
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: const Icon(Icons.close_rounded,
                          color: NagraphTheme.textSecondary),
                    ),
                    const Spacer(),
                    Text('New Memory',
                        style: Theme.of(context).textTheme.titleLarge),
                    const Spacer(),
                    // Save button
                    AnimatedOpacity(
                      opacity: _controller.text.trim().isEmpty ? 0.3 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: GestureDetector(
                        onTap: _saving ? null : _save,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: NagraphTheme.accent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.black,
                                  ),
                                )
                              : const Text(
                                  'Save',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Divider(height: 0.5, color: NagraphTheme.divider),

            // Text input area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 17,
                    height: 1.7,
                  ),
                  decoration: InputDecoration(
                    hintText:
                        'What happened today?\n\nJust describe your moment naturally…',
                    hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: NagraphTheme.textMuted,
                      fontSize: 17,
                      height: 1.7,
                    ),
                    border: InputBorder.none,
                    filled: false,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),

            // Photo preview if selected
            if (_selectedImagePath != null)
              Container(
                height: 80,
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(_selectedImagePath!),
                        height: 80,
                        width: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4, right: 4,
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedImagePath = null),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black87,
                          ),
                          child: const Icon(Icons.close, size: 14,
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms),

            // Bottom toolbar
            FrostedGlass(
              borderRadius: 0,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16, right: 16,
                  top: 8,
                  bottom: 8 + (bottom > 0 ? 0 : MediaQuery.of(context).padding.bottom),
                ),
                child: Row(
                  children: [
                    // Photo picker button
                    GestureDetector(
                      onTap: _pickPhoto,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: NagraphTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.photo_library_outlined,
                          color: NagraphTheme.textSecondary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Add a photo',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Ignores the returned Future intentionally for fire-and-forget.
void unawaited(Future<void> future) {}
