/// Nagraph – Account Screen
///
/// Hub for profile, settings, and future backup/export features.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../theme.dart';
import '../app_router.dart';
import '../shared/frosted_glass.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memoriesAsync = ref.watch(memoriesProvider);
    final count = memoriesAsync.valueOrNull?.length ?? 0;

    return Scaffold(
      backgroundColor: NagraphTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 20, right: 20, bottom: 8,
            ),
            sliver: SliverToBoxAdapter(
              child: Text('Account',
                  style: Theme.of(context).textTheme.displayMedium)
                  .animate()
                  .fadeIn(duration: 600.ms),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Stats card
                FrostedGlass(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      _StatCell(value: '$count', label: 'Memories'),
                      const VerticalDivider(color: NagraphTheme.divider),
                      _StatCell(
                        value: memoriesAsync.valueOrNull
                                ?.where((m) => m.photoPath != null)
                                .length
                                .toString() ??
                            '0',
                        label: 'Photos',
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 100.ms, duration: 500.ms),

                const SizedBox(height: 24),

                Text('Settings',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),

                // Settings items
                _SettingsItem(
                  icon: Icons.smart_toy_outlined,
                  title: 'AI Provider',
                  subtitle: 'Configure your LLM provider and API key',
                  onTap: () => context.push(AppRoutes.settings),
                ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

                const SizedBox(height: 8),

                _SettingsItem(
                  icon: Icons.lock_outline_rounded,
                  title: 'Privacy',
                  subtitle: 'All memories are encrypted on your device',
                  onTap: () => _showPrivacySheet(context),
                ).animate().fadeIn(delay: 260.ms, duration: 400.ms),

                const SizedBox(height: 8),

                const _SettingsItem(
                  icon: Icons.backup_outlined,
                  title: 'Backup & Export',
                  subtitle: 'Coming soon',
                  onTap: null,
                  disabled: true,
                ).animate().fadeIn(delay: 320.ms, duration: 400.ms),

                const SizedBox(height: 32),

                // Version
                Center(
                  child: Text(
                    'Nagraph v1.0.0',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: NagraphTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Privacy', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Text(
              '• All memories are stored locally on your device.\n'
              '• Data is encrypted at rest using AES-256 (SQLCipher).\n'
              '• Your text is sent to the AI provider only during processing.\n'
              '• API keys are stored in your device\'s secure keychain.\n'
              '• No raw input is ever logged.\n'
              '• Memories are never shared with Nagraph servers.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.8,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String value;
  final String label;
  const _StatCell({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: Theme.of(context).textTheme.displayMedium?.copyWith(
            color: NagraphTheme.accent,
          )),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool disabled;

  const _SettingsItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.4 : 1.0,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: NagraphTheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: NagraphTheme.border, width: 0.5),
          ),
          child: Row(
            children: [
              Icon(icon, color: NagraphTheme.accent, size: 20),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              if (!disabled)
                const Icon(Icons.chevron_right_rounded,
                    color: NagraphTheme.textMuted, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
