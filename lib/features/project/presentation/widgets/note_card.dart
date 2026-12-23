import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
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
    this.onFocus,
    super.key,
  });
  final Observation note;
  final Set<Display> display;
  final bool focused;
  final VoidCallback? onFocus;
  @override
  Widget build(BuildContext context) {
    final selected = context.select(
      (NotesCubit cubit) => cubit.state.selected.contains(note.code),
    );
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: focused
              ? note.severity.color
              : selected
              ? AppColors.secondPrimary
              : Theme.of(context).colorScheme.outlineVariant,
          width: focused || selected ? 2 : 1,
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
            leading: Checkbox(
              value: selected,
              onChanged: (_) => context.read<NotesCubit>().select([note]),
            ),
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
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final compact = display.contains(Display.compact);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (detail) _ObservationPhoto(note: note, height: 190),
        Row(
          children: [
            ?leading,
            Expanded(
              child: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(note.code, style: t.titleSmall),
                  Icon(Icons.circle, color: note.severity.color, size: 11),
                  Text(note.severity.name.tr()),
                  Text(note.specialty.name.tr()),
                  if (detail && showOutcome) Text(note.outcome.name.tr()),
                ],
              ),
            ),
          ],
        ),
        Text(note.title, style: t.titleMedium),
        Text(note.room.path, style: t.bodySmall),
        if (!compact) ...[
          if (!detail && display.contains(Display.photo))
            _ObservationPhoto(note: note, height: leading == null ? 190 : 120),
          if (display.contains(Display.description)) ...[
            if (detail)
              Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 4),
                child: Text('description'.tr(), style: t.titleSmall),
              ),
            Text(note.description),
          ],
          if (display.contains(Display.recommendation))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                '${'recommendation'.tr()}${detail ? '\n' : ' · '}${note.recommendation}',
                style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
        ],
        if (showOutcome && !detail)
          Text(note.outcome.name.tr(), style: t.labelMedium),
      ],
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
  final fmt = DateFormat.yMMMd(context.locale.languageCode);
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
              showOutcome: p.confirmationReport != null,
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
                    note.outcome.name.tr(),
                  ].where((part) => part.isNotEmpty).join(' · '),
                ),
              ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                for (final tab in [ProjectTab.tour, ProjectTab.plan])
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheet);
                      project.locate(note, tab);
                    },
                    icon: Icon(
                      tab == ProjectTab.tour
                          ? Icons.panorama
                          : Icons.map_outlined,
                    ),
                    label: Text('show_${tab.name}'.tr()),
                  ),
              ],
            ),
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
