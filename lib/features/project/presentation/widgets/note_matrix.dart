import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/notes_cubit.dart';
import '../../data/model/inspection.dart';
import '../../../../config/themes/theme_helper.dart';
import 'location_pin.dart';

class _MatrixSpecialtyColumn {
  const _MatrixSpecialtyColumn({
    required this.key,
    required this.label,
    required this.color,
  });

  final String key;
  final String label;
  final Color color;
}

class NoteMatrix extends StatelessWidget {
  const NoteMatrix({required this.notes, super.key});
  final List<Observation> notes;

  static const _dynamicPalette = <Color>[
    AppColors.primary,
    Color(0xff7a4fd0),
    Color(0xffd9a200),
    Color(0xff1e88e5),
    AppColors.secondPrimary,
    Color(0xff5b7fa6),
    AppColors.red,
  ];

  List<_MatrixSpecialtyColumn> _buildColumns() {
    final hasDynamic = notes.any((n) => n.specialtyId != null);
    if (!hasDynamic) {
      return [
        for (final s in Specialty.values)
          _MatrixSpecialtyColumn(
            key: s.name,
            label: s.name.tr(),
            color: s.color,
          ),
      ];
    }
    final seen = <String, _MatrixSpecialtyColumn>{};
    for (final note in notes) {
      seen.putIfAbsent(note.specialtyKey, () {
        final color =
            note.specialtyId != null && note.specialty == Specialty.arch
            ? _dynamicPalette[note.specialtyId! % _dynamicPalette.length]
            : note.specialty.color;
        return _MatrixSpecialtyColumn(
          key: note.specialtyKey,
          label: note.specialtyLabel ?? note.specialty.name.tr(),
          color: color,
        );
      });
    }
    return seen.values.toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final floors = groupNotes(notes, Grouping.floor);
    final columns = _buildColumns();
    var peak = 1;
    for (final room in groupNotes(notes, Grouping.room).values) {
      for (final cell in groupNotes(room, Grouping.specialty).values) {
        if (cell.length > peak) peak = cell.length;
      }
    }
    final colors = ThemeHelper.colorsOf(context);
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStatePropertyAll(colors.surface),
            dataRowMinHeight: 40,
            columnSpacing: 16,
            horizontalMargin: 12,
            dataRowMaxHeight: 85,
            columns: [
              DataColumn(label: Text('location'.tr())),
              for (final specialty in columns)
                DataColumn(
                  label: Row(
                    spacing: 4,
                    children: [
                      Icon(Icons.circle, size: 9, color: specialty.color),
                      Text(specialty.label),
                    ],
                  ),
                ),
              DataColumn(label: Text('notes_total'.tr())),
            ],
            rows: [
              for (final floor in floors.values) ...[
                DataRow(
                  color: WidgetStatePropertyAll(colors.surface),
                  cells: [
                    DataCell(
                      Text(
                        '${floor.first.room.building} · ${floor.first.room.floor} (${floor.length})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    for (var i = 0; i <= columns.length; i++) DataCell.empty,
                  ],
                ),
                for (final group in groupNotes(floor, Grouping.room).values)
                  _row(context, group, columns, peak),
              ],
              DataRow(
                cells: [
                  DataCell(
                    Text(
                      'notes_total'.tr(),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  for (final col in columns)
                    DataCell(
                      Text(
                        '${notes.where((n) => n.specialtyKey == col.key).length}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  DataCell(
                    Text(
                      '${notes.length}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            'red_cell'.tr(),
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
        ),
      ],
    );
  }

  DataRow _row(
    BuildContext context,
    List<Observation> group,
    List<_MatrixSpecialtyColumn> columns,
    int peak,
  ) {
    final room = group.first.room;
    final grouped = groupNotes(group, Grouping.specialty);
    return DataRow(
      cells: [
        DataCell(
          SizedBox(
            width: 155,
            child: Text(
              room.name,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        for (final col in columns)
          if (grouped[col.key] case final cell?)
            DataCell(
              Container(
                alignment: Alignment.center,
                width: 42,
                height: 40,
                decoration: BoxDecoration(
                  color: col.color.withValues(
                    alpha: .12 + .65 * cell.length / peak,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: cell.any((n) => n.severity == Severity.high)
                      ? Border.all(color: AppColors.red, width: 2)
                      : null,
                ),
                child: Text(
                  '${cell.length}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              onTap: () =>
                  context.read<NotesCubit>().drillDownSpecialty(room, col.key),
            )
          else
            const DataCell(Text('—')),
        DataCell(Text('${group.length}')),
      ],
    );
  }
}
