/// Search Companion tab: custom role intake, curated boards, progressive hubs,
/// and the December 2026 to June 2027 four-wave hiring calendar.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/models.dart';
import '../domain/snapshot_codec.dart';
import '../state/app_controller.dart';
import '../storage/browser_actions.dart';

/// Filter options for the Progressive Geographic Hubs directory.
enum _HubFilter {
  all('All'),
  eastCoast('East Coast'),
  westCoast('West Coast'),
  midwestMountain('Midwest / Mountain');

  const _HubFilter(this.label);

  final String label;
}

/// Ordered resource categories matching `HistorySeedCatalog.searchResources`.
const List<String> _resourceCategoryOrder = <String>[
  'Museums & Maritime',
  'Archives & Preservation',
  'Federal & Fellowships',
  'Media, Policy & Nonprofits',
  'Boolean Queries',
];

/// Callback signature for launching an external validated URL.
typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);

/// Returns a validated `http://` or `https://` [Uri] with a non-empty host and
/// no parentheses, or `null` if [rawUrl] is unsafe or invalid.
Uri? parseSafeExternalUri(String rawUrl) {
  if (!AppController.isValidPortalUrl(rawUrl)) return null;
  return Uri.tryParse(rawUrl.trim());
}

/// Launches [rawUrl] only after confirming it is a valid `http://` or
/// `https://` URL via [parseSafeExternalUri].
Future<bool> launchSafeExternalUrl(
  String rawUrl, {
  ExternalUrlLauncher? launcher,
}) async {
  final uri = parseSafeExternalUri(rawUrl);
  if (uri == null) return false;
  try {
    if (launcher != null) {
      return await launcher(uri);
    }
    return await launchUrl(uri, mode: LaunchMode.platformDefault);
  } on Object {
    return false;
  }
}

/// Search Companion tab combining custom role intake, 21 curated boards and 5
/// boolean queries, 10 progressive U.S. hubs, and the 4-wave hiring calendar.
class SearchTab extends StatefulWidget {
  const SearchTab({
    super.key,
    required this.controller,
    this.onOpenRole,
    this.onShareBundle,
    this.browserActions,
    this.copyToClipboard,
    this.launchExternalUrl,
  });

  /// Application state controller supplying catalog data and custom roles.
  final AppController controller;

  /// Optional callback invoked when the user opens a custom role in the deck.
  final ValueChanged<String>? onOpenRole;

  /// Optional callback invoked when the user taps "Share Bundle".
  ///
  /// When omitted, [SearchTab] encodes the `#b=` bundle directly and copies or
  /// displays a manual copy dialog.
  final VoidCallback? onShareBundle;

  /// Optional browser actions used to build absolute `#b=` share URLs.
  final BrowserActions? browserActions;

  /// Optional clipboard writer override for tests.
  final Future<void> Function(String text)? copyToClipboard;

  /// Optional URL launcher override for tests.
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  _HubFilter _hubFilter = _HubFilter.all;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _CustomIntakeSection(
                    customRoles: controller.activeState.customRoles,
                    canEdit: controller.canEditActive,
                    isViewingSnapshot: controller.isViewingSnapshot,
                    onAddRolePressed: () => _openAddCustomRoleDialog(context),
                    onShareBundlePressed: () => _handleShareBundle(context),
                    onOpenRole: _handleOpenRole,
                    onOpenExternalUrl: _openExternalUrl,
                  ),
                  const SizedBox(height: 24),
                  _TargetEmployersSection(
                    employers: controller.catalog.targetEmployers,
                    onOpenExternalUrl: _openExternalUrl,
                  ),
                  const SizedBox(height: 24),
                  _SearchResourcesSection(
                    resources: controller.catalog.searchResources,
                    onOpenExternalUrl: _openExternalUrl,
                  ),
                  const SizedBox(height: 24),
                  _GeographicHubsSection(
                    hubs: controller.catalog.geographicHubs,
                    filter: _hubFilter,
                    onFilterChanged: (next) =>
                        setState(() => _hubFilter = next),
                  ),
                  const SizedBox(height: 24),
                  _HiringCalendarSection(
                    waves: controller.catalog.hiringWaves,
                    milestones: controller.catalog.hiringMilestones,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openAddCustomRoleDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) =>
          _AddCustomRoleDialog(controller: widget.controller),
    );
  }

  void _handleOpenRole(String roleId) {
    widget.controller.openRoleInDeck(roleId);
    widget.onOpenRole?.call(roleId);
  }

  Future<void> _openExternalUrl(String rawUrl) async {
    await launchSafeExternalUrl(rawUrl, launcher: widget.launchExternalUrl);
  }

  Future<void> _handleShareBundle(BuildContext context) async {
    if (widget.onShareBundle != null) {
      widget.onShareBundle!();
      return;
    }
    final result = widget.controller.encodeCustomRoleBundle();
    switch (result) {
      case EncodeUrlOk(:final hashFragment):
        final base = widget.browserActions?.shareBaseUri().toString() ?? '';
        final payload = '$base$hashFragment';
        await _copyBundleOrShowDialog(
          context,
          title: 'Copy Custom Role Bundle Link',
          text: payload,
          successMessage: 'Custom role bundle link copied to clipboard.',
        );
      case EncodeOverflowToJson(:final jsonFallback, :final encodedChars):
        await _showManualCopyDialog(
          context,
          title: 'Bundle Exceeds 2,000-Char URL Limit',
          description:
              'This bundle is $encodedChars chars. Copy the JSON below to share it instead.',
          text: jsonFallback,
        );
    }
  }

  Future<void> _copyBundleOrShowDialog(
    BuildContext context, {
    required String title,
    required String text,
    required String successMessage,
  }) async {
    final writer =
        widget.copyToClipboard ??
        (value) => Clipboard.setData(ClipboardData(text: value));
    try {
      await writer(text);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(successMessage)));
    } on Object {
      if (!context.mounted) return;
      await _showManualCopyDialog(context, title: title, text: text);
    }
  }

  Future<void> _showManualCopyDialog(
    BuildContext context, {
    required String title,
    required String text,
    String? description,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 320),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (description != null) ...<Widget>[
                  Text(description),
                  const SizedBox(height: 10),
                ],
                SelectableText(text),
              ],
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CustomIntakeSection extends StatelessWidget {
  const _CustomIntakeSection({
    required this.customRoles,
    required this.canEdit,
    required this.isViewingSnapshot,
    required this.onAddRolePressed,
    required this.onShareBundlePressed,
    required this.onOpenRole,
    required this.onOpenExternalUrl,
  });

  final List<RoleEntry> customRoles;
  final bool canEdit;
  final bool isViewingSnapshot;
  final VoidCallback onAddRolePressed;
  final VoidCallback onShareBundlePressed;
  final ValueChanged<String> onOpenRole;
  final Future<void> Function(String url) onOpenExternalUrl;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final readOnlyMessage = isViewingSnapshot
        ? 'Snapshot viewer is read-only. Dismiss or import the snapshot to add custom roles.'
        : 'Local storage is write-locked until recovered. Download a backup or reset storage to add custom roles.';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _SectionHeader(
              icon: Icons.add_business_outlined,
              title: 'Custom Posting Intake',
              subtitle: 'Add live history postings to rate in the deck and share via #b= bundles.',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.icon(
                  onPressed: canEdit ? onAddRolePressed : null,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Custom Role'),
                ),
                OutlinedButton.icon(
                  onPressed: customRoles.isEmpty ? null : onShareBundlePressed,
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Share Bundle'),
                ),
              ],
            ),
            if (!canEdit) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                readOnlyMessage,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 12),
            if (customRoles.isEmpty)
              Text(
                'No custom postings added yet.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              )
            else
              Column(
                children: <Widget>[
                  for (final role in customRoles)
                    _CustomRoleTile(
                      role: role,
                      onOpenRole: () => onOpenRole(role.id),
                      onOpenExternalUrl: onOpenExternalUrl,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _CustomRoleTile extends StatelessWidget {
  const _CustomRoleTile({
    required this.role,
    required this.onOpenRole,
    required this.onOpenExternalUrl,
  });

  final RoleEntry role;
  final VoidCallback onOpenRole;
  final Future<void> Function(String url) onOpenExternalUrl;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final locationLabel = role.location.isEmpty ? 'Unspecified' : role.location;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${role.title} - ${role.company}',
                  style: textTheme.titleSmall,
                ),
              ),
              IconButton(
                tooltip: 'Open in deck',
                icon: const Icon(Icons.style_outlined, size: 18),
                onPressed: onOpenRole,
              ),
              if (role.portals.isNotEmpty)
                IconButton(
                  tooltip: 'Open posting',
                  icon: const Icon(Icons.open_in_new, size: 18),
                  onPressed: () => onOpenExternalUrl(role.portals.first.url),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: <Widget>[
              Chip(
                label: Text(role.track.displayName),
                visualDensity: VisualDensity.compact,
              ),
              Chip(
                label: Text(locationLabel),
                visualDensity: VisualDensity.compact,
              ),
              if (role.salaryRange.isNotEmpty)
                Chip(
                  label: Text(role.salaryRange),
                  visualDensity: VisualDensity.compact,
                ),
              if (role.isDirectSubjectMatch)
                const Chip(
                  label: Text('WWII / Medical / Maritime'),
                  visualDensity: VisualDensity.compact,
                ),
              Chip(
                label: Text(
                  role.isPermanentFullTime ? 'Permanent' : 'Seasonal',
                ),
                visualDensity: VisualDensity.compact,
              ),
              Chip(
                label: Text(role.hasBaGrowthPath ? 'BA Growth' : 'MA Gate'),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddCustomRoleDialog extends StatefulWidget {
  const _AddCustomRoleDialog({required this.controller});

  final AppController controller;

  @override
  State<_AddCustomRoleDialog> createState() => _AddCustomRoleDialogState();
}

class _AddCustomRoleDialogState extends State<_AddCustomRoleDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _portalUrlController = TextEditingController();
  final TextEditingController _tradeoffController = TextEditingController();
  final List<TextEditingController> _dutyControllers = <TextEditingController>[
    TextEditingController(),
  ];

  CareerTrackId _selectedTrack = CareerTrackId.maritimeHeritage;
  bool _isDirectSubjectMatch = false;
  bool _isPermanentFullTime = true;
  bool _hasBaGrowthPath = true;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    _portalUrlController.dispose();
    _tradeoffController.dispose();
    for (final c in _dutyControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Add Custom Role',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _buildCoreFields(),
                        const SizedBox(height: 8),
                        _buildHistorySwitches(),
                        const SizedBox(height: 8),
                        _DutyBulletsEditor(
                          controllers: _dutyControllers,
                          onAdd: _addDutyField,
                          onRemove: _removeDutyField,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _tradeoffController,
                          maxLength: AppController.maxBulletChars,
                          maxLengthEnforcement: MaxLengthEnforcement.none,
                          decoration: const InputDecoration(
                            labelText: 'Honest Tradeoff (optional)',
                            hintText: 'e.g. Weekend gallery coverage',
                          ),
                          validator: (value) => _validateOptionalMaxLength(
                            value,
                            'Tradeoff bullet',
                            AppController.maxBulletChars,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: <Widget>[
                  TextButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: const Text('Save Role'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCoreFields() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextFormField(
          controller: _titleController,
          maxLength: AppController.maxTitleChars,
          maxLengthEnforcement: MaxLengthEnforcement.none,
          decoration: const InputDecoration(
            labelText: 'Role Title *',
            hintText: 'e.g. Museum Educator',
          ),
          validator: (value) => _validateRequiredText(
            value,
            label: 'Role title',
            maxChars: AppController.maxTitleChars,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _companyController,
          maxLength: AppController.maxCompanyChars,
          maxLengthEnforcement: MaxLengthEnforcement.none,
          decoration: const InputDecoration(
            labelText: 'Employer / Organization *',
            hintText: 'e.g. Maritime Museum',
          ),
          validator: (value) => _validateRequiredText(
            value,
            label: 'Employer',
            maxChars: AppController.maxCompanyChars,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<CareerTrackId>(
          initialValue: _selectedTrack,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Career Track *'),
          items: <DropdownMenuItem<CareerTrackId>>[
            for (final track in CareerTrackId.values)
              DropdownMenuItem<CareerTrackId>(
                value: track,
                child: Text(track.displayName, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedTrack = value);
            }
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _locationController,
          maxLength: AppController.maxLocationChars,
          maxLengthEnforcement: MaxLengthEnforcement.none,
          decoration: const InputDecoration(
            labelText: 'Location',
            hintText: 'e.g. Boston, MA',
          ),
          validator: (value) => _validateOptionalMaxLength(
            value,
            'Location',
            AppController.maxLocationChars,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _salaryController,
          maxLength: AppController.maxSalaryRangeChars,
          maxLengthEnforcement: MaxLengthEnforcement.none,
          decoration: const InputDecoration(
            labelText: 'Estimated Salary (optional)',
            hintText: r'e.g. $45k-$55k/yr',
          ),
          validator: (value) => _validateOptionalMaxLength(
            value,
            'Estimated salary',
            AppController.maxSalaryRangeChars,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _portalUrlController,
          decoration: const InputDecoration(
            labelText: 'Posting URL (optional)',
            hintText: 'https://example.org/careers/museum-educator',
          ),
          validator: _validatePortalUrl,
        ),
      ],
    );
  }

  Widget _buildHistorySwitches() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('WWII / Medical / Maritime subject match'),
          value: _isDirectSubjectMatch,
          onChanged: (value) => setState(() => _isDirectSubjectMatch = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Permanent full-time role'),
          value: _isPermanentFullTime,
          onChanged: (value) => setState(() => _isPermanentFullTime = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('BA growth path (no MA/MLIS gate)'),
          value: _hasBaGrowthPath,
          onChanged: (value) => setState(() => _hasBaGrowthPath = value),
        ),
      ],
    );
  }

  void _addDutyField() {
    if (_dutyControllers.length >= AppController.maxDutyBullets) return;
    setState(() => _dutyControllers.add(TextEditingController()));
  }

  void _removeDutyField(int index) {
    if (_dutyControllers.length <= 1) return;
    setState(() {
      final removed = _dutyControllers.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _submit() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;
    setState(() => _submitting = true);
    final duties = _dutyControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();
    await widget.controller.addCustomRole(
      title: _titleController.text,
      company: _companyController.text,
      location: _locationController.text,
      track: _selectedTrack,
      isDirectSubjectMatch: _isDirectSubjectMatch,
      isPermanentFullTime: _isPermanentFullTime,
      hasBaGrowthPath: _hasBaGrowthPath,
      portalUrl: _portalUrlController.text,
      salaryRange: _salaryController.text,
      dutyBullets: duties,
      tradeoffBullet: _tradeoffController.text,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

class _DutyBulletsEditor extends StatelessWidget {
  const _DutyBulletsEditor({
    required this.controllers,
    required this.onAdd,
    required this.onRemove,
  });

  final List<TextEditingController> controllers;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            Text(
              'Typical Duties (up to ${AppController.maxDutyBullets})',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            TextButton.icon(
              onPressed: controllers.length < AppController.maxDutyBullets
                  ? onAdd
                  : null,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Duty'),
            ),
          ],
        ),
        for (var i = 0; i < controllers.length; i++) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: TextFormField(
                  controller: controllers[i],
                  maxLength: AppController.maxBulletChars,
                  maxLengthEnforcement: MaxLengthEnforcement.none,
                  decoration: InputDecoration(
                    labelText: 'Duty Bullet ${i + 1}',
                    hintText: 'Concrete task from the posting',
                  ),
                  validator: (value) => _validateOptionalMaxLength(
                    value,
                    'Duty bullet',
                    AppController.maxBulletChars,
                  ),
                ),
              ),
              if (controllers.length > 1)
                IconButton(
                  tooltip: 'Remove duty',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => onRemove(i),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TargetEmployersSection extends StatelessWidget {
  const _TargetEmployersSection({
    required this.employers,
    required this.onOpenExternalUrl,
  });

  final List<TargetEmployer> employers;
  final Future<void> Function(String url) onOpenExternalUrl;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _SectionHeader(
              icon: Icons.bookmark_added_outlined,
              title: 'Target Employers to Watch',
              subtitle: 'Watchlist career boards only (not currently open BA job listings). Check these periodically for spring and rolling openings.',
            ),
            const SizedBox(height: 12),
            for (final employer in employers)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                leading: const Icon(Icons.business_outlined, size: 20),
                title: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(employer.name),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Watchlist · Not Open Now',
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  '${employer.location} · ${employer.focus} ${employer.statusNote}',
                ),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => onOpenExternalUrl(employer.careersUrl),
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchResourcesSection extends StatelessWidget {
  const _SearchResourcesSection({
    required this.resources,
    required this.onOpenExternalUrl,
  });

  final List<SearchResource> resources;
  final Future<void> Function(String url) onOpenExternalUrl;

  @override
  Widget build(BuildContext context) {
    final grouped = _groupResourcesByCategory(resources);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _SectionHeader(
              icon: Icons.travel_explore_outlined,
              title: 'Boards & Boolean Query Launcher',
              subtitle: '21 verified history boards across four sectors plus 5 pre-filled Boolean searches.',
            ),
            const SizedBox(height: 12),
            for (final entry in grouped.entries) ...<Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 6),
                child: Text(
                  entry.key,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final item in entry.value)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  leading: Icon(
                    item.isBooleanQuery
                        ? Icons.manage_search_outlined
                        : Icons.public_outlined,
                    size: 20,
                  ),
                  title: Text(item.title),
                  subtitle: Text(item.subtitle),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => onOpenExternalUrl(item.url),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GeographicHubsSection extends StatelessWidget {
  const _GeographicHubsSection({
    required this.hubs,
    required this.filter,
    required this.onFilterChanged,
  });

  final List<GeographicHub> hubs;
  final _HubFilter filter;
  final ValueChanged<_HubFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final visibleHubs = hubs.where((hub) => _matchesHubFilter(hub, filter));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _SectionHeader(
              icon: Icons.place_outlined,
              title: 'Progressive Geographic Hubs',
              subtitle: 'Ten coastal, Midwest, and Mountain metros strong in museums, archives, CRM, and civic policy.',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final option in _HubFilter.values)
                  ChoiceChip(
                    label: Text(option.label),
                    selected: filter == option,
                    onSelected: (_) => onFilterChanged(option),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 640 ? 2 : 1;
                const spacing = 12.0;
                final cardWidth =
                    (constraints.maxWidth - (spacing * (columns - 1))) /
                    columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: <Widget>[
                    for (final hub in visibleHubs)
                      SizedBox(
                        width: cardWidth,
                        child: _GeographicHubTile(hub: hub),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _GeographicHubTile extends StatelessWidget {
  const _GeographicHubTile({required this.hub});

  final GeographicHub hub;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(hub.name, style: textTheme.titleSmall),
              Chip(
                label: Text(hub.region.label),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            hub.states,
            style: textTheme.labelMedium?.copyWith(color: colors.primary),
          ),
          const SizedBox(height: 6),
          Text(hub.strengths, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _HiringCalendarSection extends StatelessWidget {
  const _HiringCalendarSection({required this.waves, required this.milestones});

  final List<HiringWave> waves;
  final List<HiringWaveMilestone> milestones;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _SectionHeader(
              icon: Icons.calendar_month_outlined,
              title: 'Four-Wave Hiring Calendar',
              subtitle: 'Sector posting waves and monthly checklist from December 2026 through June 2027.',
            ),
            const SizedBox(height: 14),
            Text('Four Hiring Waves', style: textTheme.titleMedium),
            for (final wave in waves) _HiringWaveTile(wave: wave),
            const SizedBox(height: 18),
            Text(
              'Monthly Checklist (Dec 2026 to Jun 2027)',
              style: textTheme.titleMedium,
            ),
            for (final milestone in milestones)
              _MilestoneTile(milestone: milestone),
          ],
        ),
      ),
    );
  }
}

class _HiringWaveTile extends StatelessWidget {
  const _HiringWaveTile({required this.wave});

  final HiringWave wave;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                wave.title,
                style: textTheme.titleSmall?.copyWith(color: colors.primary),
              ),
              Chip(
                label: Text(wave.peakWindow),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(wave.employers, style: textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(wave.notes, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({required this.milestone});

  final HiringWaveMilestone milestone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            milestone.timeframe,
            style: textTheme.titleSmall?.copyWith(color: colors.primary),
          ),
          const SizedBox(height: 4),
          Text(milestone.goal, style: textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(milestone.actions, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

String? _validateRequiredText(
  String? value, {
  required String label,
  required int maxChars,
}) {
  final trimmed = (value ?? '').trim();
  if (trimmed.isEmpty) return '$label is required.';
  if (trimmed.length > maxChars) {
    return '$label must be $maxChars characters or fewer.';
  }
  return null;
}

String? _validateOptionalMaxLength(String? value, String label, int maxChars) {
  final trimmed = (value ?? '').trim();
  if (trimmed.length > maxChars) {
    return '$label must be $maxChars characters or fewer.';
  }
  return null;
}

String? _validatePortalUrl(String? value) {
  final trimmed = (value ?? '').trim();
  if (trimmed.isEmpty) return null;
  if (trimmed.contains('(') || trimmed.contains(')')) {
    return 'Posting URLs cannot contain parentheses.';
  }
  if (!AppController.isValidPortalUrl(trimmed)) {
    return 'Enter a valid http:// or https:// URL.';
  }
  return null;
}

Map<String, List<SearchResource>> _groupResourcesByCategory(
  List<SearchResource> resources,
) {
  final grouped = <String, List<SearchResource>>{
    for (final category in _resourceCategoryOrder) category: <SearchResource>[],
  };
  for (final resource in resources) {
    grouped
        .putIfAbsent(resource.category, () => <SearchResource>[])
        .add(resource);
  }
  grouped.removeWhere((_, items) => items.isEmpty);
  return grouped;
}

bool _matchesHubFilter(GeographicHub hub, _HubFilter filter) =>
    switch (filter) {
      _HubFilter.all => true,
      _HubFilter.eastCoast => hub.region == HubRegion.eastCoast,
      _HubFilter.westCoast => hub.region == HubRegion.westCoast,
      _HubFilter.midwestMountain => hub.region == HubRegion.midwestMountain,
    };
