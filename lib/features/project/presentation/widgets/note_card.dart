import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/project_cubit.dart';
import '../../cubit/notes_cubit.dart';
import '../../data/model/inspection.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import 'room_scene.dart';

import 'location_pin.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({
    required this.note,
    required this.display,
    this.focused = false,
    this.showCheckbox = true,
    this.onFocus,
    super.key,
  });
  final Observation note;
  final Set<Display> display;
  final bool focused;
  final bool showCheckbox;
  final VoidCallback? onFocus;
  @override
  Widget build(BuildContext context) {
    final selected = context.select(
      (NotesCubit cubit) => cubit.state.selected.contains(note.code),
    );
    final colors = ThemeHelper.colorsOf(context);
    final severityColor = note.serverSeverityColor ?? note.severity.color;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      elevation: 0,
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: focused
              ? severityColor
              : selected
              ? AppColors.secondPrimary
              : colors.borderColor,
          width: focused || selected ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        onTap: focused
            ? () => showNote(context, note)
            : onFocus ?? () => showNote(context, note),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: NoteBody(
            note: note,
            display: display,
            leading: showCheckbox
                ? Checkbox(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    side: const BorderSide(
                      color: Color(0xffc2cde0),
                      width: 1.5,
                    ),
                    value: selected,
                    onChanged: (_) => context.read<NotesCubit>().select([note]),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class NoteBody extends StatelessWidget {
  const NoteBody({
    required this.note,
    required this.display,
    this.leading,
    this.showOutcome = true,
    this.detail = false,
    super.key,
  });
  final Observation note;
  final Set<Display> display;
  final Widget? leading;
  final bool showOutcome, detail;

  Color _outcomeColor(Outcome outcome) => switch (outcome) {
    Outcome.fixed => const Color(0xFF16A34A),
    Outcome.notfixed => AppColors.red,
    Outcome.fresh => const Color(0xFF7A4FD0),
    Outcome.none => const Color(0xFF64748B),
    Outcome.open => const Color(0xFF64748B),
  };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final colors = ThemeHelper.colorsOf(context);
    final compact = display.contains(Display.compact);
    final severityColor = note.serverSeverityColor ?? note.severity.color;
    final severityText = note.severityLabel ?? note.severity.name.tr();
    final specialtyText = note.specialtyLabel ?? note.specialty.name.tr();
    final outcomeText = note.outcomeLabel ?? note.outcome.name.tr();
    final hasDistinctDescription =
        note.description.trim().isNotEmpty &&
        note.description.trim() != note.title.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (detail) _ObservationPhoto(note: note, height: 190),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 4)],
            Expanded(
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    note.code,
                    style: t.titleSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  _NoteBadge(
                    label: severityText,
                    color: severityColor,
                    showDot: true,
                  ),
                  _NoteBadge(label: specialtyText, color: note.specialty.color),
                  if (showOutcome && (detail || note.outcome != Outcome.open))
                    _NoteBadge(
                      label: outcomeText,
                      color: _outcomeColor(note.outcome),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          note.title,
          style: t.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 13,
              color: colors.textSecondary,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                note.room.path,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.bodySmall?.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ),
        if (!compact) ...[
          if (!detail && display.contains(Display.photo))
            _ObservationPhoto(note: note, height: leading == null ? 190 : 120),
          if (display.contains(Display.description) &&
              hasDistinctDescription) ...[
            if (detail)
              Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 4),
                child: Text('description'.tr(), style: t.titleSmall),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                note.description,
                style: t.bodyMedium?.copyWith(
                  color: colors.textPrimary,
                  height: 1.45,
                ),
              ),
            ),
          ],
          if (display.contains(Display.recommendation) &&
              note.recommendation.trim().isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.secondPrimary.withValues(alpha: .07),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.secondPrimary.withValues(alpha: .2),
                ),
              ),
              child: Text(
                '${'recommendation'.tr()}${detail ? '\n' : ' · '}${note.recommendation}',
                style: t.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                  height: 1.4,
                ),
              ),
            ),
        ],
        if (showOutcome && !detail && note.outcome == Outcome.open)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              outcomeText,
              style: t.labelSmall?.copyWith(color: colors.textSecondary),
            ),
          ),
      ],
    );
  }
}

class _NoteBadge extends StatelessWidget {
  const _NoteBadge({
    required this.label,
    required this.color,
    this.showDot = false,
  });

  final String label;
  final Color color;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: .28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _ObservationPhoto extends StatelessWidget {
  const _ObservationPhoto({required this.note, required this.height});
  final Observation note;
  final double height;

  @override
  Widget build(BuildContext context) {
    final photo = note.photo;
    if ((photo == null || photo.isEmpty) && note.room.tourSpace != null) {
      return const SizedBox.shrink();
    }
    final fallback = RoomScene(room: note.room, focus: note, notes: [note]);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: height,
          child: photo == null || photo.isEmpty
              ? fallback
              : Image.network(
                  photo,
                  fit: BoxFit.cover,
                  frameBuilder: LoadingShimmer.imageFrame,
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

void showNote(BuildContext context, Observation note) {
  final project = context.read<ProjectCubit>();
  final notes = context.read<NotesCubit>();
  final p = project.project;
  final fmt = DateFormat.yMMMd('en');
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'note_details'.tr(),
                    style: Theme.of(sheet).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'close'.tr(),
                  onPressed: () => Navigator.pop(sheet),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            NoteBody(
              note: note,
              detail: true,
              showOutcome:
                  p.confirmationReport != null || note.outcome != Outcome.open,
              display: const {
                Display.photo,
                Display.description,
                Display.recommendation,
              },
            ),
            const SizedBox(height: 12),
            if (p.reportCount > 0)
              Text(
                'history'.tr(),
                style: Theme.of(sheet).textTheme.titleMedium,
              ),
            if (note.outcome != Outcome.fresh && p.inspectionReport != null)
              ListTile(
                leading: const Icon(Icons.fact_check_outlined),
                title: Text(
                  'inspection_report'.tr(args: [p.inspectionReport!.version]),
                ),
                subtitle: Text(p.inspectionReport!.formattedDate(fmt)),
              ),
            if (p.confirmationReport case final version?)
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(
                  'inspection_confirmation_report'.tr(args: [version.version]),
                ),
                subtitle: Text(
                  [
                    version.formattedDate(fmt),
                    note.outcomeLabel ?? note.outcome.name.tr(),
                  ].where((part) => part.isNotEmpty).join(' · '),
                ),
              ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                for (final tab in [
                  if (project.state.canOpenTour) ProjectTab.tour,
                  if (project.state.canOpenPlan) ProjectTab.plan,
                ])
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheet);
                      project.locate(note, tab);
                    },
                    icon: Icon(
                      tab == ProjectTab.tour
                          ? Icons.vrpano_outlined
                          : Icons.map_outlined,
                    ),
                    label: Text('show_${tab.name}'.tr()),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            BlocConsumer<NotesCubit, NotesState>(
              bloc: notes,
              listener: (_, _) {},
              builder: (_, state) => FilledButton(
                onPressed: () => notes.select([note]),
                child: Text(
                  (state.selected.contains(note.code)
                          ? 'remove_report'
                          : 'add_report')
                      .tr(),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
