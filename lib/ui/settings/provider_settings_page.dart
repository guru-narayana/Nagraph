/// Nagraph – Provider Settings Page
///
/// Allows the user to select their LLM provider and enter their API key.
/// API keys are stored locally via [KeyVault] AND transmitted to the Python
/// backend so it can call the AI APIs on the client's behalf.
///
/// Privacy: keys are never logged. They are stored on-device and sent
/// to the backend over localhost only (never to external servers from here).
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;

import '../../core/providers.dart';
import '../theme.dart';

/// Simple enum for provider selection — kept local now that AI is backend-side.
enum _ProviderType { gemini, openai }

extension _ProviderTypeX on _ProviderType {
  String get displayName {
    switch (this) {
      case _ProviderType.gemini: return 'Google Gemini';
      case _ProviderType.openai: return 'OpenAI (ChatGPT)';
    }
  }

  String get modelLabel {
    switch (this) {
      case _ProviderType.gemini: return 'Gemini 2.0 Flash';
      case _ProviderType.openai: return 'GPT-4o mini';
    }
  }

  String get storageKey {
    switch (this) {
      case _ProviderType.gemini: return 'gemini';
      case _ProviderType.openai: return 'openai';
    }
  }
}

class ProviderSettingsPage extends ConsumerStatefulWidget {
  const ProviderSettingsPage({super.key});

  @override
  ConsumerState<ProviderSettingsPage> createState() =>
      _ProviderSettingsPageState();
}

class _ProviderSettingsPageState extends ConsumerState<ProviderSettingsPage> {
  final _geminiKeyCtrl = TextEditingController();
  final _openaiKeyCtrl = TextEditingController();
  bool _obscureGemini = true;
  bool _obscureOpenAI = true;
  bool _saving = false;
  _ProviderType _selectedType = _ProviderType.gemini;

  @override
  void initState() {
    super.initState();
    _loadCurrentKeys();
  }

  Future<void> _loadCurrentKeys() async {
    final vault = ref.read(keyVaultProvider);
    final gemini = await vault.getApiKey('gemini');
    final openai = await vault.getApiKey('openai');
    final providerKey = await vault.getProviderType();
    if (mounted) {
      _geminiKeyCtrl.text = gemini ?? '';
      _openaiKeyCtrl.text = openai ?? '';
      setState(() {
        _selectedType = providerKey == 'openai'
            ? _ProviderType.openai
            : _ProviderType.gemini;
      });
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);

    try {
      final vault = ref.read(keyVaultProvider);
      final backendUrl = ref.read(backendUrlProvider);

      // 1. Persist to local KeyVault (for UI display / caching).
      await vault.saveProviderType(_selectedType.storageKey);
      if (_geminiKeyCtrl.text.trim().isNotEmpty) {
        await vault.saveApiKey('gemini', _geminiKeyCtrl.text.trim());
      }
      if (_openaiKeyCtrl.text.trim().isNotEmpty) {
        await vault.saveApiKey('openai', _openaiKeyCtrl.text.trim());
      }

      // 2. Transmit settings to the Python backend so it can use them.
      final payload = <String, dynamic>{
        'provider_type': _selectedType.storageKey,
        if (_geminiKeyCtrl.text.trim().isNotEmpty)
          'gemini_api_key': _geminiKeyCtrl.text.trim(),
        if (_openaiKeyCtrl.text.trim().isNotEmpty)
          'openai_api_key': _openaiKeyCtrl.text.trim(),
      };

      await http
          .put(
            Uri.parse('$backendUrl/settings'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 10));

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not sync settings to backend: $e'),
            backgroundColor: Colors.orange.shade900,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Settings saved'),
            backgroundColor: NagraphTheme.surface,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _geminiKeyCtrl.dispose();
    _openaiKeyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NagraphTheme.background,
      appBar: AppBar(
        title: const Text('AI Provider'),
        backgroundColor: NagraphTheme.background,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Provider selector
          Text('Select Provider',
              style: Theme.of(context).textTheme.titleMedium)
              .animate()
              .fadeIn(duration: 400.ms),
          const SizedBox(height: 12),

          ..._ProviderType.values.map((type) {
            final selected = type == _selectedType;
            return GestureDetector(
              onTap: () => setState(() => _selectedType = type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: selected
                      ? NagraphTheme.accentMuted
                      : NagraphTheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? NagraphTheme.accent
                        : NagraphTheme.border,
                    width: selected ? 1 : 0.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: selected
                          ? NagraphTheme.accent
                          : NagraphTheme.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(type.displayName,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(
                          type.modelLabel,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 28),

          // API Keys section
          Text('API Keys',
              style: Theme.of(context).textTheme.titleMedium)
              .animate()
              .fadeIn(delay: 200.ms, duration: 400.ms),
          const SizedBox(height: 4),
          Text(
            'Keys are stored securely on your device and synced to the local backend.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),

          _ApiKeyField(
            label: 'Google Gemini API Key',
            controller: _geminiKeyCtrl,
            obscure: _obscureGemini,
            onToggleObscure: () =>
                setState(() => _obscureGemini = !_obscureGemini),
            hint: 'AIza…',
          ).animate().fadeIn(delay: 300.ms, duration: 400.ms),

          const SizedBox(height: 12),

          _ApiKeyField(
            label: 'OpenAI API Key',
            controller: _openaiKeyCtrl,
            obscure: _obscureOpenAI,
            onToggleObscure: () =>
                setState(() => _obscureOpenAI = !_obscureOpenAI),
            hint: 'sk-…',
          ).animate().fadeIn(delay: 400.ms, duration: 400.ms),

          const SizedBox(height: 32),

          // Save button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: NagraphTheme.accent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: _saving
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.black),
                    )
                  : const Text(
                      'Save Settings',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
            ),
          ).animate().fadeIn(delay: 500.ms, duration: 400.ms),
        ],
      ),
    );
  }
}

class _ApiKeyField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggleObscure;
  final String hint;

  const _ApiKeyField({
    required this.label,
    required this.controller,
    required this.obscure,
    required this.onToggleObscure,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: NagraphTheme.textSecondary,
        )),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          style: const TextStyle(
            color: NagraphTheme.textPrimary,
            fontSize: 13,
            fontFamily: 'monospace',
          ),
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: GestureDetector(
              onTap: onToggleObscure,
              child: Icon(
                obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: NagraphTheme.textMuted,
                size: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
