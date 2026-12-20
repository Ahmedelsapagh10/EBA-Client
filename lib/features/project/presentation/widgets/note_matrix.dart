import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/notes_cubit.dart';
import '../../data/model/inspection.dart';

class NoteMatrix extends StatelessWidget {
  const NoteMatrix({required this.notes, super.key});
  final List<Observation> notes;
  @override
  Widget build(BuildContext context) {
    final groups = groupNotes(notes, Grouping.room);
    return Column(
      children: [
        Text('red_cell'.tr(), textAlign: TextAlign.center),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 16,
            horizontalMargin: 12,
            dataRowMaxHeight: 85,
            columns: [
              for (final key in [
                'location',
                ...Specialty.values.map((e) => e.name),
                'total',
              ])
                DataColumn(label: Text(key.tr())),
            ],
            rows: [
              for (final group in groups.values) _row(context, group),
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
      ],
    );
  }

  DataRow _row(BuildContext context, List<Observation> group) {
    final room = group.first.room;
    final columns = groupNotes(group, Grouping.specialty);
    return DataRow(
      cells: [
        DataCell(
          SizedBox(
            width: 155,
            child: Text(
              room.path,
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
                  color: AppColors.secondPrimary.withValues(
                    alpha: (cell.length * .15).clamp(.15, .7),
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
