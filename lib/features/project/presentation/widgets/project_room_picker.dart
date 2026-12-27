import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../data/model/inspection.dart';
import 'floor_plan.dart';

class ProjectRoomPicker extends StatefulWidget {
  const ProjectRoomPicker({
    required this.data,
    required this.initialRoom,
    this.tourOnly = false,
    super.key,
  });
  final Inspection data;
  final Room? initialRoom;
  final bool tourOnly;

  @override
  State<ProjectRoomPicker> createState() => _ProjectRoomPickerState();
}

class _ProjectRoomPickerState extends State<ProjectRoomPicker> {
  late String? _floor =
      widget.initialRoom?.floorId ?? widget.data.floors.keys.firstOrNull;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final rooms = widget.data.rooms
        .where((room) => room.floorId == _floor)
        .toList();
    final notes = widget.data.notes
        .where((note) => note.room.floorId == _floor)
        .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
        children: [
          Text(
            'choose_room'.tr(),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 6,
              children: [
                for (final floor in widget.data.floors.values)
                  ChoiceChip(
                    selected: floor.floorId == _floor,
                    label: Text('${floor.building} · ${floor.floor}'),
                    onSelected: (_) => setState(() => _floor = floor.floorId),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (widget.data.hasFloorPlan && rooms.isNotEmpty)
            FloorPlan(
              key: ValueKey(_floor),
              rooms: rooms,
              notes: notes,
              selected: widget.initialRoom,
              onRoom: (room) => Navigator.pop(context, room),
              onPin: (note) => Navigator.pop(context, note.room),
            ),
          for (final room in rooms)
            Builder(
              builder: (_) {
                final has360 = room.tourSpace?.has360 ?? false;
                final scenesCount = room.tourSpace?.images.length ?? 0;
                final roomNotesCount = notes
                    .where((note) => note.room.id == room.id)
                    .length;
                final metaParts = [
                  if (room.area != null) '${room.area} m²',
                  if (scenesCount > 1)
                    'tour_scenes_count'.tr(args: ['$scenesCount']),
                  if (widget.tourOnly &&
                      widget.data.hasProjectSpaces &&
                      !has360)
                    'tour_no_360'.tr(),
                ];
                return ListTile(
                  selected: room.id == widget.initialRoom?.id,
                  leading: Icon(
                    has360
                        ? Icons.vrpano_outlined
                        : Icons.meeting_room_outlined,
                    color: room.id == widget.initialRoom?.id
                        ? AppColors.secondPrimary
                        : AppColors.primary49,
                  ),
                  title: Text(room.name),
                  subtitle: metaParts.isEmpty
                      ? null
                      : Text(
                          metaParts.join(' · '),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: colors.textSecondary,
                          ),
                        ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colors.borderColor.withValues(alpha: .35),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$roomNotesCount',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  onTap: () => Navigator.pop(context, room),
                );
              },
            ),
        ],
      ),
    );
  }
}
