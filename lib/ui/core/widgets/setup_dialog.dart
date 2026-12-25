import 'package:flutter/material.dart';

import '../../../config/apiclay_config.dart';

/// Settings dialog for connecting public ApiClay Client App IDs (`app_...`)
/// and optionally toggling Developer Mode (to inspect raw API routes & JSON).
class ApiClaySetupDialog extends StatefulWidget {
  const ApiClaySetupDialog({
    super.key,
    required this.initialConfig,
    required this.developerMode,
    required this.onSave,
    required this.onToggleDeveloperMode,
  });

  final ApiClayConfig initialConfig;
  final bool developerMode;
  final ValueChanged<ApiClayConfig> onSave;
  final ValueChanged<bool> onToggleDeveloperMode;

  @override
  State<ApiClaySetupDialog> createState() => _ApiClaySetupDialogState();
}

class _ApiClaySetupDialogState extends State<ApiClaySetupDialog> {
  late final TextEditingController _webCtrl;
  late final TextEditingController _iosCtrl;
  late final TextEditingController _androidCtrl;
  late bool _devMode;

  @override
  void initState() {
    super.initState();
    _webCtrl = TextEditingController(text: widget.initialConfig.webAppId);
    _iosCtrl = TextEditingController(text: widget.initialConfig.iosAppId);
    _androidCtrl =
        TextEditingController(text: widget.initialConfig.androidAppId);
    _devMode = widget.developerMode;
  }

  @override
  void dispose() {
    _webCtrl.dispose();
    _iosCtrl.dispose();
    _androidCtrl.dispose();
    super.dispose();
  }

  void _save() {
    widget.onToggleDeveloperMode(_devMode);
    widget.onSave(
      ApiClayConfig(
        webAppId: _webCtrl.text.trim(),
        iosAppId: _iosCtrl.text.trim(),
        androidAppId: _androidCtrl.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.bolt_rounded),
          SizedBox(width: 8),
          Text('App Connection & Settings'),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Paste your public ApiClay Client App ID (app_...) from ApiClay MCP or apiclay.com/dashboard/client-apps. Never enter a secret API key here.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _webCtrl,
                decoration: const InputDecoration(
                  labelText: 'Web App ID',
                  hintText: 'app_YOUR_WEB_APP_ID',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _iosCtrl,
                decoration: const InputDecoration(
                  labelText: 'iOS App ID (optional)',
                  hintText: 'app_YOUR_IOS_APP_ID',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _androidCtrl,
                decoration: const InputDecoration(
                  labelText: 'Android App ID (optional)',
                  hintText: 'app_YOUR_ANDROID_APP_ID',
                ),
              ),
              const SizedBox(height: 14),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Developer Mode (API Routes & JSON)',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Show endpoint paths & raw JSON inspector inside readings',
                  style: TextStyle(fontSize: 12),
                ),
                value: _devMode,
                onChanged: (v) => setState(() => _devMode = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            _webCtrl.clear();
            _iosCtrl.clear();
            _androidCtrl.clear();
            _save();
          },
          child: const Text('Demo Preview'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
