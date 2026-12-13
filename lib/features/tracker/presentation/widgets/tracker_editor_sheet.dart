import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/calendar_engine/cotsworth_converter.dart';
import '../../../../core/l10n/calendar_l10n_extensions.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../domain/tracker_item.dart';
import '../bloc/tracker_cubit.dart';
import '../utils/tracker_l10n.dart';

/// Responsive modal sheet / dialog for creating or editing a [TrackerItem]
/// with simultaneous Gregorian + Cotsworth date previews.
class TrackerEditorSheet extends StatefulWidget {
  const TrackerEditorSheet({super.key, this.existing, this.initialDate});

  final TrackerItem? existing;
  final DateTime? initialDate;

  static Future<TrackerItem?> show(
    BuildContext context, {
    TrackerItem? existing,
    DateTime? initialDate,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) {
      return showModalBottomSheet<TrackerItem>(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: SingleChildScrollView(
            child: TrackerEditorSheet(
              existing: existing,
              initialDate: initialDate,
            ),
          ),
        ),
      );
    }
    return showDialog<TrackerItem>(
      context: context,
      builder: (_) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            child: TrackerEditorSheet(
              existing: existing,
              initialDate: initialDate,
            ),
          ),
        ),
      ),
    );
  }

  @override
  State<TrackerEditorSheet> createState() => _TrackerEditorSheetState();
}

class _TrackerEditorSheetState extends State<TrackerEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _customTagCtrl;
  late final TextEditingController _estMinutesCtrl;

  late TrackerCategory _category;
  late TrackerStatus _status;
  late DateTime _startDateUtc;
  late DateTime _deadlineUtc;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final seedDate = (widget.initialDate ?? DateTime.now()).toUtc();
    final daySeed = DateTime.utc(seedDate.year, seedDate.month, seedDate.day);

    _titleCtrl = TextEditingController(text: existing?.title ?? '');
    _notesCtrl = TextEditingController(text: existing?.notes ?? '');
    _customTagCtrl = TextEditingController(
      text: existing?.customCategoryLabel ?? '',
    );
    _estMinutesCtrl = TextEditingController(
      text: '${existing?.estimatedMinutes ?? 30}',
    );
    _category = existing?.category ?? TrackerCategory.goal;
    _status = existing?.status ?? TrackerStatus.pending;
    _startDateUtc = existing?.startDateUtc ?? daySeed;
    _deadlineUtc = existing?.deadlineUtc ?? daySeed;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    _customTagCtrl.dispose();
    _estMinutesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isDeadline}) async {
    final initial = isDeadline ? _deadlineUtc : _startDateUtc;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    final utc = DateTime.utc(picked.year, picked.month, picked.day);
    setState(() {
      if (isDeadline) {
        _deadlineUtc = utc;
        if (_startDateUtc.isAfter(_deadlineUtc)) {
          _startDateUtc = _deadlineUtc;
        }
      } else {
        _startDateUtc = utc;
        if (_deadlineUtc.isBefore(_startDateUtc)) {
          _deadlineUtc = _startDateUtc;
        }
      }
    });
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final existing = widget.existing;
    final est = int.tryParse(_estMinutesCtrl.text.trim()) ?? 0;
    final now = DateTime.now().toUtc();
    final item = TrackerItem(
      id: existing?.id ?? 'trk_${now.microsecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      category: _category,
      status: _status,
      startDateUtc: _startDateUtc,
      deadlineUtc: _deadlineUtc,
      estimatedMinutes: est.clamp(0, 999999),
      loggedMinutes: existing?.loggedMinutes ?? 0,
      customCategoryLabel: _category == TrackerCategory.custom
          ? _customTagCtrl.text.trim()
          : null,
      updatedAtUtc: now,
    );
    context.read<TrackerCubit>().createOrUpdate(item);
    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);

    String fmtDual(DateTime utc) {
      final greg = DateTime(utc.year, utc.month, utc.day);
      final cots = CotsworthConverter.fromGregorian(greg);
      final cotsStr = cots.localizedShortWithWeekday(
        l10n,
        customSolName: settings.customSolLabel,
        localeCode: settings.localeCode,
        script: settings.numeralScript,
      );
      final gregStr = CotsworthDateL10n.formatGregorian(
        greg,
        localeCode: settings.localeCode,
        script: settings.numeralScript,
        pattern: 'EEE, MMM d, y',
      );
      return '$cotsStr ($gregStr)';
    }

    return Padding(
      padding: const EdgeInsetsDirectional.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.existing == null
                        ? l10n.trackerCreateTitle
                        : l10n.trackerEditTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('tracker_title_field'),
              controller: _titleCtrl,
              decoration: InputDecoration(
                labelText: l10n.trackerTitleFieldLabel,
                prefixIcon: const Icon(Icons.title_rounded),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.authRequired : null,
            ),
            const SizedBox(height: 12),
            Text(l10n.trackerCategoryLabel, style: theme.textTheme.labelMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: TrackerCategory.values
                  .map(
                    (cat) => ChoiceChip(
                      key: Key('tracker_cat_chip_${cat.name}'),
                      avatar: Icon(cat.icon, size: 16),
                      label: Text(cat.localizedLabel(l10n)),
                      selected: _category == cat,
                      onSelected: (_) => setState(() => _category = cat),
                    ),
                  )
                  .toList(growable: false),
            ),
            if (_category == TrackerCategory.custom) ...[
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('tracker_custom_tag_field'),
                controller: _customTagCtrl,
                decoration: InputDecoration(
                  labelText: l10n.trackerCustomTagLabel,
                  prefixIcon: const Icon(Icons.label_outline_rounded),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(l10n.trackerStatusLabel, style: theme.textTheme.labelMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children:
                  [
                        TrackerStatus.pending,
                        TrackerStatus.inProgress,
                        TrackerStatus.completed,
                      ]
                      .map(
                        (st) => ChoiceChip(
                          key: Key('tracker_status_chip_${st.name}'),
                          label: Text(st.localizedLabel(l10n)),
                          selected: _status == st,
                          onSelected: (_) => setState(() => _status = st),
                        ),
                      )
                      .toList(growable: false),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('tracker_start_date_button'),
              onPressed: () => _pickDate(isDeadline: false),
              icon: const Icon(Icons.play_arrow_outlined, size: 18),
              label: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '${l10n.trackerStartDateLabel}: ${fmtDual(_startDateUtc)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('tracker_deadline_button'),
              onPressed: () => _pickDate(isDeadline: true),
              icon: const Icon(Icons.flag_outlined, size: 18),
              label: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '${l10n.trackerDeadlineLabel}: ${fmtDual(_deadlineUtc)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('tracker_est_minutes_field'),
              controller: _estMinutesCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.trackerEstMinutesLabel,
                prefixIcon: const Icon(Icons.timer_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('tracker_notes_field'),
              controller: _notesCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.trackerNotesFieldLabel,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              key: const Key('tracker_save_button'),
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(
                widget.existing == null
                    ? l10n.trackerCreateTitle
                    : l10n.trackerEditTitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
