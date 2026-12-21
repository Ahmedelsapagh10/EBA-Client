import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/notes_cubit.dart';
import '../../data/model/inspection.dart';
import '../../../../config/themes/theme_helper.dart';
import 'location_pin.dart';

class NoteMatrix extends StatelessWidget {
  const NoteMatrix({required this.notes, super.key});
  final List<Observation> notes;
  @override
  Widget build(BuildContext context) {
    final floors = groupNotes(notes, Grouping.floor);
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
              for (final specialty in Specialty.values)
                DataColumn(
                  label: Row(
                    spacing: 4,
                    children: [
                      Icon(Icons.circle, size: 9, color: specialty.color),
                      Text(specialty.name.tr()),
                    ],
                  ),
                ),
              DataColumn(label: Text('total'.tr())),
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
                    for (var i = 0; i <= Specialty.values.length; i++)
                      DataCell.empty,
                  ],
                ),
                for (final group in groupNotes(floor, Grouping.room).values)
                  _row(context, group, peak),
              ],
              DataRow(
                cells: [
                  DataCell(Text('total'.tr())),
                  for (final s in Specialty.values)
                    DataCell(
                      Text('${notes.where((n) => n.specialty == s).length}'),
                    ),
                  DataCell(Text('${notes.length}')),
                ],
              ),
            ],
          ),
        ),
        Text('red_cell'.tr(), textAlign: TextAlign.center),
      ],
    );
  }

  DataRow _row(BuildContext context, List<Observation> group, int peak) {
    final room = group.first.room;
    final columns = groupNotes(group, Grouping.specialty);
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
        for (final s in Specialty.values)
          if (columns[s.name] case final cell?)
            DataCell(
              Container(
                alignment: Alignment.center,
                width: 42,
                height: 40,
                decoration: BoxDecoration(
                  color: s.color.withValues(
                    alpha: .12 + .65 * cell.length / peak,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: cell.any((n) => n.severity == Severity.high)
                      ? Border.all(color: AppColors.red, width: 2)
                      : null,
                ),
                child: Text('${cell.length}'),
              ),
              onTap: () => context.read<NotesCubit>().drillDown(room, s),
            )
          else
            const DataCell(Text('—')),
        DataCell(Text('${group.length}')),
      ],
    );
  }
}
