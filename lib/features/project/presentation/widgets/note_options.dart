import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../cubit/project_cubit.dart';
import '../../cubit/notes_cubit.dart';
import '../../data/model/inspection.dart';

Map<String, String> _specialtyOptions(Inspection data) {
  final hasDynamic = data.notes.any((n) => n.specialtyId != null);
  if (!hasDynamic) {
    return {for (final e in Specialty.values) e.name: e.name.tr()};
  }
  final map = <String, String>{};
  for (final n in data.notes) {
    map.putIfAbsent(
      n.specialtyKey,
      () => n.specialtyLabel ?? n.specialty.name.tr(),
    );
  }
  return map;
}

int _optionCount(Inspection data, String category, String value) {
  return switch (category) {
    'building' => data.notes.where((n) => n.room.building == value).length,
    'floor' => data.notes.where((n) => n.room.floorId == value).length,
    'room' => data.notes.where((n) => n.room.id == value).length,
    'specialty' =>
      data.notes
          .where((n) => n.specialtyKey == value || n.specialty.name == value)
          .length,
    'severity' => data.notes.where((n) => n.severity.name == value).length,
    'outcome' => data.notes.where((n) => n.outcome.name == value).length,
    _ => 0,
  };
}

String _resolveSpecialtyLabel(Inspection data, String value) {
  for (final n in data.notes) {
    if (n.specialtyKey == value || n.specialty.name == value) {
      if (n.specialtyLabel != null && n.specialtyLabel!.isNotEmpty) {
        return n.specialtyLabel!;
      }
    }
  }
  return value.tr();
}

void showOptions(BuildContext context, Inspection data, bool customize) {
  final cubit = context.read<NotesCubit>();
  final confirmed =
      context.read<ProjectCubit>().project.confirmationReport != null ||
      data.notes.any((n) => n.outcome != Outcome.open);
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => FractionallySizedBox(
      heightFactor: .85,
      child: SafeArea(
        child: BlocConsumer<NotesCubit, NotesState>(
          bloc: cubit,
          listener: (_, _) {},
          builder: (context, state) {
            final buildings = data.rooms.map((r) => r.building).toSet();
            final floors = data.floors.values.where(
              (r) => state.filters['building']?.contains(r.building) ?? true,
            );
            final rooms = data.rooms.where(
              (r) =>
                  (state.filters['floor']?.contains(r.floorId) ?? true) &&
                  (state.filters['building']?.contains(r.building) ?? true),
            );
            final options = {
              if (buildings.length > 1)
                'building': {for (final b in buildings) b: b},
              'floor': {
                for (final r in floors) r.floorId: '${r.building} · ${r.floor}',
              },
              if (state.filters.containsKey('floor'))
                'room': {
                  for (final r in rooms)
                    r.id: state.filters.containsKey('floor') ? r.name : r.path,
                },
              'specialty': _specialtyOptions(data),
              'severity': {
                for (final e in Severity.values) e.name: e.name.tr(),
              },
              if (confirmed)
                'outcome': {
                  for (final e in Outcome.values.where(
                    (e) => e != Outcome.open,
                  ))
                    e.name: e.name.tr(),
                },
            };
            Widget title(String key) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                key.tr(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
            return Column(
              children: [
                ListTile(
                  title: title(customize ? 'customize' : 'filters'),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    children: [
                      if (customize) ...[
                        for (final option in Display.values)
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(option.name.tr()),
                            value: state.display.contains(option),
                            onChanged: (_) => cubit.toggleDisplay(option),
                          ),
                        title('sort'),
                        Wrap(
                          spacing: 6,
                          children: [
                            for (final sort in NoteSort.values)
                              ChoiceChip(
                                label: Text(sort.name.tr()),
                                selected: state.sort == sort,
                                onSelected: (_) => cubit.sort(sort),
                              ),
                          ],
                        ),
                        title('group'),
                        Wrap(
                          spacing: 6,
                          children: [
                            for (final level in [
                              ...state.levels,
                              ...Grouping.values.where(
                                (l) => !state.levels.contains(l),
                              ),
                            ])
                              FilterChip(
                                label: Text(
                                  '${state.levels.contains(level) ? '${state.levels.indexOf(level) + 1} · ' : ''}${level.name.tr()}',
                                ),
                                selected: state.levels.contains(level),
                                onSelected: (_) => cubit.toggleGroup(level),
                              ),
                          ],
                        ),
                      ] else
                        for (final category in options.entries) ...[
                          title(category.key),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              for (final item in category.value.entries)
                                FilterChip(
                                  selected:
                                      state.filters[category.key]?.contains(
                                        item.key,
                                      ) ??
                                      false,
                                  label: Text(
                                    '${item.value} (${_optionCount(data, category.key, item.key)})',
                                  ),
                                  onSelected: (_) =>
                                      cubit.filter(category.key, item.key),
                                ),
                            ],
                          ),
                        ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      if (!customize)
                        TextButton(
                          onPressed: cubit.resetFilters,
                          child: Text('clear'.tr()),
                        ),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            customize
                                ? 'done'.tr()
                                : 'view_results'.tr(
                                    args: [
                                      '${state.apply(data.notes, (s) => s.tr()).length}',
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

class ActiveNoteFilters extends StatelessWidget {
  const ActiveNoteFilters({required this.data, required this.state, super.key});
  final Inspection data;
  final NotesState state;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final category in state.filters.entries)
            for (final value in category.value)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: InputChip(
                  label: Text(switch (category.key) {
                    'room' => data.byRoom[value]?.name ?? value,
                    'floor' => data.floors[value]?.floor ?? value,
                    'building' => value,
                    'specialty' => _resolveSpecialtyLabel(data, value),
                    _ => value.tr(),
                  }),
                  onDeleted: () =>
                      context.read<NotesCubit>().filter(category.key, value),
                ),
              ),
        ],
      ),
    );
  }
}
