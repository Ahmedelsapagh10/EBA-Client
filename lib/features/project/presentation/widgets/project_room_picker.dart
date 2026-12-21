import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../data/model/inspection.dart';
import 'floor_plan.dart';

class ProjectRoomPicker extends StatefulWidget {
  const ProjectRoomPicker({
    required this.data,
    required this.initialRoom,
    super.key,
  });
  final Inspection data;
  final Room? initialRoom;

  @override
  State<ProjectRoomPicker> createState() => _ProjectRoomPickerState();
}

class _ProjectRoomPickerState extends State<ProjectRoomPicker> {
  late String? _floor =
      widget.initialRoom?.floorId ?? widget.data.floors.keys.firstOrNull;

  @override
  Widget build(BuildContext context) {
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
          if (rooms.isNotEmpty)
            FloorPlan(
              key: ValueKey(_floor),
              rooms: rooms,
              notes: notes,
              selected: widget.initialRoom,
              onRoom: (room) => Navigator.pop(context, room),
              onPin: (note) => Navigator.pop(context, note.room),
            ),
          for (final room in rooms)
            ListTile(
              selected: room.id == widget.initialRoom?.id,
              title: Text(room.name),
              trailing: Text(
                '${notes.where((note) => note.room.id == room.id).length}',
              ),
              onTap: () => Navigator.pop(context, room),
            ),
        ],
      ),
    );
  }
}
