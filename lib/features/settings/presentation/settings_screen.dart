import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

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
