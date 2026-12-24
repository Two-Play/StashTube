import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/config/design_tokens.dart';
import '../../core/config/haptics.dart';
import '../../core/config/server_config.dart';
import '../../l10n/l10n.dart';
import '../security/app_lock.dart';
import '../security/app_lock_gate.dart';
import 'server_qr.dart';

/// Whether [server] can be passed on by QR code: the demo only runs on this
/// device.
bool canShowQr(ServerProfile server) => server.baseUrl != ServerConfig.demoUrl;

/// A saved server as a QR code, to scan on another device's login (19.6).
/// The API key is left out unless switched on here, after a warning and,
/// with the app lock on, the PIN.
class ServerQrPage extends ConsumerStatefulWidget {
  const ServerQrPage({super.key, required this.server});

  final ServerProfile server;

  @override
  ConsumerState<ServerQrPage> createState() => _ServerQrPageState();
}

class _ServerQrPageState extends ConsumerState<ServerQrPage> {
  late final AppLifecycleListener _lifecycle;
  bool _includeKey = false;

  @override
  void initState() {
    super.initState();
    // Coming back, the key has to be switched on again.
    _lifecycle = AppLifecycleListener(onHide: () {
      if (_includeKey) setState(() => _includeKey = false);
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _setIncludeKey(bool include) async {
    Haptics.selection();
    if (!include) {
      setState(() => _includeKey = false);
      return;
    }
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_outlined),
        title: Text(l.qrKeyTitle),
        scrollable: true,
        content: Text(l.qrKeyWarning),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l.qrKeyInclude)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    if (ref.read(appLockSettingsProvider).enabled && !await confirmPin(context, ref)) return;
    if (mounted) setState(() => _includeKey = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final server = widget.server;
    final hasKey = server.apiKey?.isNotEmpty ?? false;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Scaffold(
      appBar: AppBar(title: Text(l.qrShowTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                children: [
                  Text(server.name, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                  Text(ServerConfig.withoutUserInfo(server.baseUrl), textAlign: TextAlign.center, style: muted),
                  const SizedBox(height: AppSpacing.l),
                  // Black on white in the dark theme too: cameras expect it.
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.m),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: QrImageView(
                          data: ServerQr.of(server, includeKey: _includeKey).encode(),
                          backgroundColor: Colors.white,
                          semanticsLabel: l.qrCodeFor(server.name),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.l),
                  Text(l.qrScanHint, textAlign: TextAlign.center, style: muted),
                  const SizedBox(height: AppSpacing.l),
                  if (hasKey) ...[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.qrKeyInclude),
                      value: _includeKey,
                      onChanged: _setIncludeKey,
                    ),
                    if (_includeKey)
                      Text(l.qrKeyShown, style: TextStyle(color: theme.colorScheme.error)),
                  ] else if (server.username != null)
                    Text(l.qrNoPassword, textAlign: TextAlign.center, style: muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
