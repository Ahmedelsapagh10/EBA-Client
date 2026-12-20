import 'location_pin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../cubit/project_cubit.dart';
import '../../cubit/notes_cubit.dart';
import '../../data/model/inspection.dart';
import 'floor_plan.dart';
import 'note_card.dart';
import 'room_scene.dart';

class SpatialView extends StatelessWidget {
  const SpatialView({super.key, required this.state});
  final ProjectState state;
  @override
  Widget build(BuildContext context) {
    final data = state.inspection!;
    final cubit = context.read<ProjectCubit>();
    final tour = state.tab == ProjectTab.tour;
    final room = state.room;
    final rooms = data.rooms.where((r) => r.floorId == state.floorId).toList();
    final doors = <Room>[
      if (room != null)
        for (final id in room.doors) ?data.byRoom[id],
    ];
    final sequence = state.sequence;
    final visible = state.spatialNotes;
    final focus = state.focus;
    if (focus != null && visible.remove(focus)) visible.insert(0, focus);
    final display = context.select((NotesCubit c) => c.state.display);
    return ListView(
      key: ValueKey((state.tab, state.floorId, room?.id, focus?.code)),
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        if (tour)
          ListTile(
            title: Text(room!.path),
            trailing: const Icon(Icons.expand_more),
            leading: const Icon(Icons.meeting_room_outlined),
            onTap: () => _choose(context, cubit, data),
          )
        else
          _Chips(
            children: [
              for (final r in data.floors.values)
                ChoiceChip(
                  label: Text('${r.building} · ${r.floor}'),
                  selected: state.floorId == r.floorId,
                  onSelected: (_) => cubit.chooseFloor(r.floorId),
                ),
            ],
          ),
        _Chips(
          children: [
            for (final s in [null, ...Specialty.values])
              ChoiceChip(
                label: Text((s?.name ?? 'all').tr()),
                selected: state.specialty == s,
                onSelected: (_) => cubit.filter(s),
              ),
          ],
        ),
        if (tour) ...[
          SizedBox(
            height: 260,
            child: RoomScene(
              room: room!,
              notes: visible,
              focus: focus,
              doors: doors,
              onDoor: cubit.chooseRoom,
              onPin: (n) => showNote(context, n),
            ),
          ),
          Text('rotate_hint'.tr(), textAlign: TextAlign.center),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                tooltip: 'previous'.tr(),
                onPressed: sequence.isEmpty ? null : () => cubit.step(-1),
                icon: const Icon(Icons.arrow_back),
              ),
              Text(
                '${focus?.code ?? '—'} · ${focus == null ? 0 : sequence.indexOf(focus) + 1} / ${sequence.length}',
              ),
              IconButton(
                tooltip: 'next'.tr(),
                onPressed: sequence.isEmpty ? null : () => cubit.step(1),
                icon: const Icon(Icons.arrow_forward),
              ),
            ],
          ),
          if (doors.isNotEmpty)
            _Chips(
              children: [
                for (final r in doors)
                  ActionChip(
                    avatar: const Icon(Icons.door_front_door_outlined),
                    label: Text(r.name),
                    onPressed: () => cubit.chooseRoom(r),
                  ),
              ],
            ),
        ] else ...[
          Padding(
            padding: const EdgeInsets.all(8),
            child: FloorPlan(
              rooms: rooms,
              notes: sequence
                  .where((n) => n.room.floorId == state.floorId)
                  .toList(),
              selected: room,
              focus: focus,
              onRoom: cubit.chooseRoom,
              onPin: (n) => showNote(context, n),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            children: [
              for (final severity in Severity.values)
                Text(
                  '● ${severity.name.tr()}',
                  style: TextStyle(color: severity.color),
                ),
            ],
          ),
          _Chips(
            children: [
              for (final r in rooms)
                ChoiceChip(
                  label: Text(r.name),
                  selected: r == room,
                  onSelected: (_) => cubit.chooseRoom(r),
                ),
            ],
          ),
        ],
        ListTile(
          title: Text('${room?.name ?? 'notes'.tr()} · ${visible.length}'),
          trailing: TextButton(
            onPressed: () =>
                cubit.tab(tour ? ProjectTab.plan : ProjectTab.tour),
            child: Text((tour ? 'show_plan' : 'show_tour').tr()),
          ),
        ),
        if (visible.isEmpty)
          Center(
            child: Text(
              (room == null || state.specialty != null
                      ? 'empty_notes'
                      : 'empty_room')
                  .tr(),
            ),
          ),
        for (final note in visible)
          NoteCard(
            note: note,
            focused: note == focus,
            display: display,
            onFocus: tour ? () => cubit.focusNote(note) : null,
          ),
      ],
    );
  }

  Future<void> _choose(
    BuildContext context,
    ProjectCubit cubit,
    Inspection data,
  ) async {
    final chosen = await showModalBottomSheet<Room>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .82,
      ),
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          children: [
            ListTile(title: Text('choose_room'.tr())),
            for (final floor in data.floors.values)
              ExpansionTile(
                initiallyExpanded: floor.floorId == state.floorId,
                title: Text('${floor.building} · ${floor.floor}'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: FloorPlan(
                      rooms: data.rooms
                          .where((r) => r.floorId == floor.floorId)
                          .toList(),
                      notes: data.notes
                          .where((n) => n.room.floorId == floor.floorId)
                          .toList(),
                      selected: state.room,
                      onRoom: (r) => Navigator.pop(sheet, r),
                      onPin: (n) => Navigator.pop(sheet, n.room),
                    ),
                  ),
                  for (final room in data.rooms.where(
                    (r) => r.floorId == floor.floorId,
                  ))
                    ListTile(
                      selected: room == state.room,
                      title: Text(room.name),
                      trailing: Text(
                        '${data.notes.where((n) => n.room == room).length}',
                      ),
                      onTap: () => Navigator.pop(sheet, room),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
    if (context.mounted && chosen != null) cubit.chooseRoom(chosen);
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final child in children)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: child,
          ),
      ],
    ),
  );
}
