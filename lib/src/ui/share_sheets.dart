/// Share/export sheet, paste/bundle import dialogs, and recovery banners.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../domain/snapshot_codec.dart';
import '../state/app_controller.dart';
import '../storage/browser_actions.dart';

/// Default download filename for local History Job Explorer JSON backups.
const String kHistoryBackupFilename = 'history-job-explorer-backup.json';

/// Callback signature for copying text to the clipboard.
typedef ClipboardWriter = Future<void> Function(String text);

Future<void> _defaultCopyToClipboard(String text) =>
    Clipboard.setData(ClipboardData(text: text));

/// Opens the modal bottom sheet for sharing links, JSON, summaries, and backups.
Future<void> showShareSheet(
  BuildContext context, {
  required AppController controller,
  required BrowserActions browserActions,
  ClipboardWriter? copyToClipboard,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => ShareSheet(
      controller: controller,
      browserActions: browserActions,
      copyToClipboard: copyToClipboard,
    ),
  );
}

/// Opens a dialog where the user can paste a shared JSON snapshot.
Future<void> showPasteJsonDialog(
  BuildContext context, {
  required AppController controller,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => PasteJsonDialog(controller: controller),
  );
}

/// Opens a confirmation dialog for merging a pending `#b=` custom role bundle.
Future<void> showBundleImportDialog(
  BuildContext context, {
  required AppController controller,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => BundleImportDialog(controller: controller),
  );
}

/// Banner shown at the top of the shell while viewing a shared snapshot read-only.
class SnapshotViewerBanner extends StatelessWidget {
  const SnapshotViewerBanner({
    super.key,
    required this.controller,
    this.copyToClipboard,
  });

  final AppController controller;
  final ClipboardWriter? copyToClipboard;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.isViewingSnapshot) {
          return const SizedBox.shrink();
        }
        final colors = Theme.of(context).colorScheme;
        final canImport = controller.canMutateLocal;
        return Material(
          color: colors.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.visibility_outlined,
                      size: 18,
                      color: colors.onSecondaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Viewing shared snapshot: your local state is untouched',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!canImport) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    'Import is disabled while local storage is write-locked. Recover or reset storage above first.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSecondaryContainer),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    OutlinedButton(
                      onPressed: () => _copyWithFallback(
                        context,
                        controller.buildMarkdownSummary(),
                        copyToClipboard ?? _defaultCopyToClipboard,
                        label: 'Markdown Summary',
                      ),
                      child: const Text('Copy Markdown Summary'),
                    ),
                    Tooltip(
                      message: canImport
                          ? 'Save this shared snapshot into local browser storage'
                          : 'Disabled while local storage is write-locked',
                      child: FilledButton(
                        onPressed: canImport
                            ? controller.importViewedSnapshotIntoLocal
                            : null,
                        child: const Text('Import into This Browser'),
                      ),
                    ),
                    TextButton(
                      onPressed: controller.dismissSnapshotViewer,
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Banner reporting storage health issues (corrupt data, future schema, memory mode).
class StorageHealthBanner extends StatelessWidget {
  const StorageHealthBanner({
    super.key,
    required this.controller,
    required this.browserActions,
  });

  final AppController controller;
  final BrowserActions browserActions;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return switch (controller.storageHealth) {
          StorageHealth.normal => const SizedBox.shrink(),
          StorageHealth.corruptBackupReady => _CorruptBackupBanner(
            controller: controller,
            browserActions: browserActions,
          ),
          StorageHealth.unsupportedFutureVersion => _FutureVersionBanner(
            controller: controller,
            browserActions: browserActions,
          ),
          StorageHealth.memoryFallback => _MemoryFallbackBanner(
            controller: controller,
            browserActions: browserActions,
          ),
        };
      },
    );
  }
}

/// Bottom-sheet content for sharing `#s=` links, `#b=` bundles, JSON, summaries,
/// and downloading full local `.json` backups.
class ShareSheet extends StatefulWidget {
  const ShareSheet({
    super.key,
    required this.controller,
    required this.browserActions,
    this.copyToClipboard,
  });

  final AppController controller;
  final BrowserActions browserActions;
  final ClipboardWriter? copyToClipboard;

  @override
  State<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<ShareSheet> {
  bool _includePersonalEdits = false;
  String? _inlineWarning;
  String? _inlineStatus;

  ClipboardWriter get _clipboardWriter =>
      widget.copyToClipboard ?? _defaultCopyToClipboard;

  @override
  Widget build(BuildContext context) {
    final hasCustomRoles = widget.controller.activeState.customRoles.isNotEmpty;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Share & Export Snapshot',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _includePersonalEdits,
              title: const Text('Include local resume & writing sample edits'),
              subtitle: const Text(
                'Off by default so personal resume wording and writing-sample notes stay local unless opted in.',
              ),
              onChanged: (value) =>
                  setState(() => _includePersonalEdits = value ?? false),
            ),
            if (_inlineWarning != null)
              _SheetNoticeBox(message: _inlineWarning!, isError: true),
            if (_inlineStatus != null)
              _SheetNoticeBox(message: _inlineStatus!, isError: false),
            const SizedBox(height: 8),
            _SheetActionTile(
              icon: Icons.link,
              title: 'Copy Share Link',
              subtitle: 'Encodes your ratings into a compact #s= URL.',
              onTap: _copyShareLink,
            ),
            _SheetActionTile(
              icon: Icons.data_object,
              title: 'Copy JSON',
              subtitle: 'Copies canonical JSON for email or manual backup.',
              onTap: _copyJson,
            ),
            _SheetActionTile(
              icon: Icons.summarize_outlined,
              title: 'Copy Markdown Summary',
              subtitle: 'Copies top tracks, guardrails, and Would Try roles.',
              onTap: _copySummary,
            ),
            _SheetActionTile(
              icon: Icons.download_outlined,
              title: 'Download .json',
              subtitle: 'Saves a full local backup including resume & writing-sample edits.',
              onTap: _downloadBackupJson,
            ),
            if (hasCustomRoles)
              _SheetActionTile(
                icon: Icons.work_outline,
                title: 'Export Custom Role Bundle (#b=)',
                subtitle:
                    'Shares your custom postings without personal ratings.',
                onTap: _exportCustomBundle,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyShareLink() async {
    final result = widget.controller.encodeCurrentSnapshot(
      includePersonalEdits: _includePersonalEdits,
    );
    await _handleEncodeResult(
      result,
      successLabel: 'Share link',
      overflowText: (chars) =>
          'Snapshot is $chars chars (over 2,000-char URL limit). Use Copy JSON or Download .json instead.',
    );
  }

  Future<void> _exportCustomBundle() async {
    final result = widget.controller.encodeCustomRoleBundle();
    await _handleEncodeResult(
      result,
      successLabel: 'Custom role bundle link',
      overflowText: (chars) =>
          'Custom role bundle is $chars chars (over 2,000-char URL limit). Use Copy JSON or Download .json instead.',
    );
  }

  Future<void> _handleEncodeResult(
    EncodeResult result, {
    required String successLabel,
    required String Function(int chars) overflowText,
  }) async {
    switch (result) {
      case EncodeUrlOk(:final hashFragment):
        final fullUrl = '${widget.browserActions.shareBaseUri()}$hashFragment';
        await _copyInsideSheet(fullUrl, successLabel);
      case EncodeOverflowToJson(:final encodedChars):
        setState(() {
          _inlineStatus = null;
          _inlineWarning = overflowText(encodedChars);
        });
    }
  }

  Future<void> _copyJson() async {
    final json = widget.controller.encodeCurrentJson(
      includePersonalEdits: _includePersonalEdits,
    );
    await _copyInsideSheet(json, 'JSON snapshot');
  }

  Future<void> _copySummary() async {
    final summary = widget.controller.buildMarkdownSummary();
    await _copyInsideSheet(summary, 'Markdown summary');
  }

  void _downloadBackupJson() {
    final fullJson = widget.controller.encodeCurrentJson(
      includePersonalEdits: true,
    );
    widget.browserActions.downloadTextFile(kHistoryBackupFilename, fullJson);
    setState(() {
      _inlineWarning = null;
      _inlineStatus = 'Downloaded $kHistoryBackupFilename.';
    });
  }

  Future<void> _copyInsideSheet(String text, String label) async {
    final copied = await _copyWithFallback(
      context,
      text,
      _clipboardWriter,
      label: label,
    );
    if (!mounted) return;
    setState(() {
      _inlineWarning = null;
      _inlineStatus = copied ? '$label copied to clipboard.' : null;
    });
  }
}

class _SheetNoticeBox extends StatelessWidget {
  const _SheetNoticeBox({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = isError ? colors.errorContainer : colors.primaryContainer;
    final fg = isError ? colors.onErrorContainer : colors.onPrimaryContainer;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(message, style: TextStyle(color: fg)),
    );
  }
}

class _SheetActionTile extends StatelessWidget {
  const _SheetActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
    );
  }
}

/// Dialog for pasting a shared JSON snapshot (including fenced Markdown blocks).
class PasteJsonDialog extends StatefulWidget {
  const PasteJsonDialog({super.key, required this.controller});

  final AppController controller;

  @override
  State<PasteJsonDialog> createState() => _PasteJsonDialogState();
}

class _PasteJsonDialogState extends State<PasteJsonDialog> {
  final TextEditingController _jsonController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Paste Shared JSON Snapshot'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                controller: _jsonController,
                minLines: 5,
                maxLines: 10,
                decoration: InputDecoration(
                  labelText: 'Snapshot JSON',
                  hintText: 'Paste JSON received by email or backup file...',
                  errorText: _errorMessage,
                  errorMaxLines: 5,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _inspect,
          child: const Text('Inspect Snapshot'),
        ),
      ],
    );
  }

  void _inspect() {
    final result = widget.controller.pasteJsonSnapshot(_jsonController.text);
    switch (result) {
      case DecodeOk<UserState>():
        Navigator.of(context).pop();
      case DecodeErr<UserState>():
        setState(() => _errorMessage = _formatDecodeError(result));
    }
  }
}

/// Dialog confirming merge of custom roles from a `#b=` bundle.
class BundleImportDialog extends StatelessWidget {
  const BundleImportDialog({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final bundle = controller.pendingBundle;
    final title = bundle?.bundleTitle ?? 'Shared History Roles';
    final count = bundle?.roles.length ?? 0;
    final canMutate = controller.canMutateLocal;
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (!canMutate) ...<Widget>[
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.errorContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Local storage is read-only until recovered. Download a backup or reset storage before importing shared roles.',
                    style: TextStyle(color: colors.onErrorContainer),
                  ),
                ),
              ],
              Text(
                '$count role posting${count == 1 ? '' : 's'} ready to merge into your custom roles.',
              ),
              if (bundle != null && bundle.roles.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                for (final role in bundle.roles)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('- ${role.title} (${role.company})'),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            controller.cancelBundleImport();
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: canMutate
              ? () async {
                  await controller.confirmBundleImport();
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                }
              : null,
          child: const Text('Import Postings'),
        ),
      ],
    );
  }
}

class _CorruptBackupBanner extends StatelessWidget {
  const _CorruptBackupBanner({
    required this.controller,
    required this.browserActions,
  });

  final AppController controller;
  final BrowserActions browserActions;

  @override
  Widget build(BuildContext context) {
    final message = controller.corruptBackupSaved
        ? 'Saved browser data was unreadable. A backup copy was preserved and local writes are locked until reset.'
        : 'Saved browser data was unreadable and could not be backed up in browser storage. Download a backup before resetting.';
    return _HealthBannerFrame(
      isError: true,
      icon: Icons.warning_amber_rounded,
      message: message,
      actions: <Widget>[
        OutlinedButton(
          onPressed: () => browserActions.downloadTextFile(
            kHistoryBackupFilename,
            controller.recoveryRawJson ?? '',
          ),
          child: const Text('Download Backup'),
        ),
        FilledButton(
          onPressed: controller.resetCorruptStorageFresh,
          child: const Text('Reset Fresh'),
        ),
      ],
    );
  }
}

class _FutureVersionBanner extends StatelessWidget {
  const _FutureVersionBanner({
    required this.controller,
    required this.browserActions,
  });

  final AppController controller;
  final BrowserActions browserActions;

  @override
  Widget build(BuildContext context) {
    final foundVersion = controller.unsupportedFoundVersion;
    final versionText = foundVersion == null ? 'newer' : 'v$foundVersion';
    return _HealthBannerFrame(
      isError: true,
      icon: Icons.system_update_alt_outlined,
      message:
          'Local storage uses schema $versionText, which is newer than this app build. Local writes are paused to protect your data.',
      actions: <Widget>[
        FilledButton(
          onPressed: browserActions.reloadPage,
          child: const Text('Reload Latest App'),
        ),
        OutlinedButton(
          onPressed: () => browserActions.downloadTextFile(
            'history-job-explorer-future-backup.json',
            controller.recoveryRawJson ?? '',
          ),
          child: const Text('Download Raw Backup'),
        ),
      ],
    );
  }
}

class _MemoryFallbackBanner extends StatelessWidget {
  const _MemoryFallbackBanner({
    required this.controller,
    required this.browserActions,
  });

  final AppController controller;
  final BrowserActions browserActions;

  @override
  Widget build(BuildContext context) {
    return _HealthBannerFrame(
      isError: false,
      icon: Icons.memory_outlined,
      message: 'Browser storage is unavailable or full. Changes are kept in memory for this session only.',
      actions: <Widget>[
        OutlinedButton(
          onPressed: () => browserActions.downloadTextFile(
            kHistoryBackupFilename,
            controller.encodeCurrentJson(includePersonalEdits: true),
          ),
          child: const Text('Export .json Backup'),
        ),
      ],
    );
  }
}

class _HealthBannerFrame extends StatelessWidget {
  const _HealthBannerFrame({
    required this.isError,
    required this.icon,
    required this.message,
    required this.actions,
  });

  final bool isError;
  final IconData icon;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = isError ? colors.errorContainer : colors.tertiaryContainer;
    final fg = isError ? colors.onErrorContainer : colors.onTertiaryContainer;
    return Material(
      color: bg,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: fg, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ),
      ),
    );
  }
}

String _formatDecodeError(DecodeErr<UserState> error) {
  return switch (error.kind) {
    CodecErrorKind.wrongDomain => 'Wrong app snapshot: ${error.message}',
    CodecErrorKind.unsupportedVersion =>
      'Unsupported schema version: ${error.message}',
    CodecErrorKind.payloadTooLarge => 'Snapshot too large: ${error.message}',
    CodecErrorKind.invalidJson => 'Invalid JSON: ${error.message}',
    CodecErrorKind.invalidEncoding => 'Invalid encoding: ${error.message}',
  };
}

Future<bool> _copyWithFallback(
  BuildContext context,
  String text,
  ClipboardWriter writer, {
  required String label,
}) async {
  try {
    await writer(text);
    return true;
  } on Object {
    if (!context.mounted) return false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Copy $label Manually'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 320),
          child: SingleChildScrollView(child: SelectableText(text)),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
    return false;
  }
}
