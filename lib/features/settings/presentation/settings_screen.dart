import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/models/app_text_size.dart';
import '../../../data/models/app_theme_mode.dart';
import '../../../data/providers/settings_providers.dart';
import '../../../l10n/app_localizations.dart';

const _guideUrl = 'https://guidetojapanese.org';
const _licenseUrl = 'https://creativecommons.org/licenses/by-nc-sa/3.0/us/';

/// Application settings and attribution for the bundled guide.
Future<void> _openLink(BuildContext context, String url) async {
  final launched = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (!launched && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.unableOpenLink)),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _TextAndReadingSettingsCard(),
        const SizedBox(height: 8),
        const _ThemeSettingsCard(),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.aboutGuide, style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                Text(
                  l10n.guideTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(l10n.authorAdapted),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _openLink(context, _guideUrl),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text(_guideUrl),
                ),
                const Divider(height: 32),
                Text(l10n.contentLicense, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  l10n.licenseDescription,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _openLink(context, _licenseUrl),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(l10n.viewLicense),
                ),
                const SizedBox(height: 8),
                Text(l10n.verifyLicense, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TextAndReadingSettingsCard extends ConsumerWidget {
  const _TextAndReadingSettingsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textSize = ref.watch(textSizeProvider);
    final furigana = ref.watch(furiganaEnabledProvider);
    final romaji = ref.watch(romajiEnabledProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Text(
                l10n.readingDisplay,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            textSize.when(
              data: (size) => RadioGroup<AppTextSize>(
                groupValue: size,
                onChanged: (selected) {
                  if (selected != null) {
                    unawaited(_persistTextSize(ref, selected));
                  }
                },
                child: Column(
                  children: [
                    _textSizeOption(AppTextSize.small, l10n.textSizeSmall),
                    _textSizeOption(AppTextSize.medium, l10n.textSizeMedium),
                    _textSizeOption(AppTextSize.large, l10n.textSizeLarge),
                  ],
                ),
              ),
              loading: () => ListTile(title: Text(l10n.loadingPreferences)),
              error: (_, _) => ListTile(
                title: Text(l10n.preferencesError),
                onTap: () => ref.invalidate(textSizeProvider),
              ),
            ),
            const Divider(height: 8),
            furigana.when(
              data: (enabled) => SwitchListTile(
                title: Text(l10n.showFurigana),
                value: enabled,
                onChanged: (value) => unawaited(_persistFurigana(ref, value)),
              ),
              loading: () => ListTile(title: Text(l10n.loadingPreferences)),
              error: (_, _) => ListTile(
                title: Text(l10n.preferencesError),
                onTap: () => ref.invalidate(furiganaEnabledProvider),
              ),
            ),
            romaji.when(
              data: (enabled) => SwitchListTile(
                title: Text(l10n.showRomaji),
                value: enabled,
                onChanged: (value) => unawaited(_persistRomaji(ref, value)),
              ),
              loading: () => ListTile(title: Text(l10n.loadingPreferences)),
              error: (_, _) => ListTile(
                title: Text(l10n.preferencesError),
                onTap: () => ref.invalidate(romajiEnabledProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _textSizeOption(AppTextSize value, String label) =>
      RadioListTile<AppTextSize>(
        value: value,
        title: Text(label),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      );

  Future<void> _persistTextSize(WidgetRef ref, AppTextSize value) async {
    try {
      await ref.read(textSizeProvider.notifier).setTextSize(value);
    } catch (_) {}
  }

  Future<void> _persistFurigana(WidgetRef ref, bool value) async {
    try {
      await ref.read(furiganaEnabledProvider.notifier).setEnabled(value);
    } catch (_) {}
  }

  Future<void> _persistRomaji(WidgetRef ref, bool value) async {
    try {
      await ref.read(romajiEnabledProvider.notifier).setEnabled(value);
    } catch (_) {}
  }
}

class _ThemeSettingsCard extends ConsumerWidget {
  const _ThemeSettingsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final themeMode = ref.watch(themeModeProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Text(
                l10n.themeAppearance,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            themeMode.when(
              data: (mode) => RadioGroup<AppThemeMode>(
                groupValue: mode,
                onChanged: (selectedMode) {
                  if (selectedMode != null) {
                    unawaited(_persistThemeMode(ref, selectedMode));
                  }
                },
                child: Column(
                  children: [
                    _themeOption(AppThemeMode.system, l10n.themeSystem),
                    _themeOption(AppThemeMode.light, l10n.themeLight),
                    _themeOption(AppThemeMode.dark, l10n.themeDark),
                  ],
                ),
              ),
              loading: () => ListTile(
                leading: const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                title: Text(l10n.loadingThemeSettings),
              ),
              error: (_, _) => ListTile(
                leading: const Icon(Icons.error_outline),
                title: Text(l10n.themeSettingsError),
                onTap: () => ref.invalidate(themeModeProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _themeOption(AppThemeMode option, String label) =>
      RadioListTile<AppThemeMode>(
        value: option,
        title: Text(label),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      );

  Future<void> _persistThemeMode(WidgetRef ref, AppThemeMode mode) async {
    try {
      await ref.read(themeModeProvider.notifier).setThemeMode(mode);
    } catch (_) {
      // The provider exposes the failure so the card can display its retry UI.
    }
  }
}
