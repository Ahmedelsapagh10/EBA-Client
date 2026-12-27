import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/notes_cubit.dart';
import '../../cubit/project_cubit.dart';
import '../../data/model/inspection.dart';
import 'location_pin.dart';
import 'note_card.dart';
import 'project_room_picker.dart';
import 'tour_fullscreen_screen.dart';
import 'tour_panorama_view.dart';

class TourView extends StatefulWidget {
  const TourView({required this.state, super.key});

  final ProjectState state;

  @override
  State<TourView> createState() => _TourViewState();
}

class _TourViewState extends State<TourView> {
  final ScrollController _scroll = ScrollController();
  bool _interactingWithPanorama = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<_NeighborEntry> _neighbors(
    Inspection data,
    Room room,
    TourSceneImage scene,
  ) {
    final seen = <String>{};
    final result = <_NeighborEntry>[];

    for (final conn in scene.entrances) {
      if (!conn.isSpaceEntrance || conn.targetSpaceUid == room.spaceUid) {
        continue;
      }
      final target = data.bySpaceUid[conn.targetSpaceUid];
      if (target == null || !seen.add(target.id)) continue;
      result.add(
        _NeighborEntry(
          room: target,
          connection: conn,
          reverse: false,
          differentFloor: target.floorId != room.floorId,
        ),
      );
    }

    for (final conn in scene.reachedFrom) {
      if (!conn.isSpaceEntrance || conn.sourceSpaceUid == room.spaceUid) {
        continue;
      }
      final source = data.bySpaceUid[conn.sourceSpaceUid];
      if (source == null || !seen.add(source.id)) continue;
      result.add(
        _NeighborEntry(
          room: source,
          connection: conn,
          reverse: true,
          differentFloor: source.floorId != room.floorId,
        ),
      );
    }
    return result;
  }

  List<_SpecialtyOption> _specialtyOptions(Inspection data) {
    final map = <String, _SpecialtyOption>{};
    for (final note in data.notes) {
      map.putIfAbsent(
        note.specialtyKey,
        () => _SpecialtyOption(
          key: note.specialtyKey,
          label: note.specialtyLabel ?? note.specialty.name.tr(),
          color: note.specialty.color,
        ),
      );
    }
    return map.values.toList();
  }

  Future<void> _pickRoom(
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
      builder: (_) => ProjectRoomPicker(
        data: data,
        initialRoom: widget.state.room,
        tourOnly: true,
      ),
    );
    if (context.mounted &&
        chosen != null &&
        identical(cubit.state.inspection, data) &&
        cubit.state.tab == ProjectTab.tour) {
      cubit.chooseRoom(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final data = state.inspection!;
    final room = state.room!;
    final scene = state.activeScene;
    final cubit = context.read<ProjectCubit>();
    final colors = ThemeHelper.colorsOf(context);
    final images = room.tourSpace?.images ?? const [];
    final sequence = state.tourSequence;
    final visible = [...state.spatialNotes];
    final focus = state.focus;
    if (focus != null && visible.remove(focus)) visible.insert(0, focus);
    final neighbors = scene != null
        ? _neighbors(data, room, scene)
        : const <_NeighborEntry>[];
    final specialties = _specialtyOptions(data);

    return ListView(
      controller: _scroll,
      physics: _interactingWithPanorama
          ? const NeverScrollableScrollPhysics()
          : null,
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // Top room selector bar (.tbar) matching HTML prototype
        Container(
          color: colors.surface,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
          child: _RoomSelectorCard(
            room: room,
            notesCount: visible.length,
            scenesCount: images.length,
            onTap: () => _pickRoom(context, cubit, data),
          ),
        ),
        Divider(height: 1, color: colors.borderColor),
        // Edge-to-edge 360° panorama (.pano)
        if (scene != null)
          SizedBox(
            height: 330,
            child: TourPanoramaView(
              scene: scene,
              room: room,
              data: data,
              pinnedNotes: state.activeScenePinnedNotes,
              focus: focus,
              targetYaw: state.cameraYaw,
              targetPitch: state.cameraPitch,
              cameraRevision: state.cameraRevision,
              edgeToEdge: true,
              onConnection: cubit.openConnection,
              onPin: (note) => showNote(context, note),
              onToggleFullscreen: () => TourFullscreenScreen.open(context),
              onInteractionChanged: (active) {
                if (_interactingWithPanorama != active) {
                  setState(() => _interactingWithPanorama = active);
                }
              },
            ),
          )
        else
          _NoPanoramaSpaceCard(room: room),
        // Sequential notes navigation bar (.tnav)
        _TourNavBar(
          focus: focus,
          sequence: sequence,
          onPrevious: sequence.isEmpty ? null : () => cubit.step(-1),
          onNext: sequence.isEmpty ? null : () => cubit.step(1),
        ),
        if (scene != null && images.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: _HorizontalStrip(
              label: 'tour_scenes_label'.tr(),
              children: [
                for (final (index, img) in images.indexed)
                  _TourPillChip(
                    label: 'tour_viewpoint'.tr(args: ['${index + 1}']),
                    selected: img.imageId == scene.imageId,
                    onTap: () => cubit.selectSceneImage(img.imageId),
                  ),
              ],
            ),
          ),
        if (neighbors.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: _HorizontalStrip(
              label: 'tour_go_to'.tr(),
              children: [
                for (final entry in neighbors)
                  _TourPillChip(
                    icon: entry.reverse
                        ? Icons.undo_rounded
                        : entry.differentFloor
                        ? Icons.stairs_outlined
                        : Icons.door_front_door_outlined,
                    label: entry.differentFloor
                        ? '${entry.room.name} (${entry.room.floor})'
                        : entry.room.name,
                    onTap: () => cubit.openConnection(
                      entry.connection,
                      reverse: entry.reverse,
                    ),
                  ),
              ],
            ),
          ),
        if (specialties.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: _HorizontalStrip(
              label: 'tour_show_filter'.tr(),
              children: [
                _TourPillChip(
                  label: 'all'.tr(),
                  selected:
                      state.specialtyKey == null && state.specialty == null,
                  onTap: () => cubit.filterSpecialtyKey(null),
                ),
                for (final opt in specialties)
                  _TourPillChip(
                    label: opt.label,
                    dotColor: opt.color,
                    selected: state.specialtyKey == opt.key,
                    onTap: () => cubit.filterSpecialtyKey(opt.key),
                  ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'tour_room_notes'.tr(args: [room.name]),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? colors.textPrimary
                        : AppColors.primary49,
                  ),
                ),
              ),
              Text(
                '${visible.length}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
              if (state.canOpenPlan)
                TextButton(
                  onPressed: () => cubit.tab(ProjectTab.plan),
                  child: Text('show_plan'.tr()),
                ),
            ],
          ),
        ),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 14),
            child: Center(
              child: Text(
                (state.specialtyKey != null || state.specialty != null
                        ? 'empty_notes'
                        : 'empty_room')
                    .tr(),
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
          ),
        for (final note in visible)
          NoteCard(
            note: note,
            focused: note == focus,
            display: const {Display.compact},
            showCheckbox: false,
            onFocus: note.point360 != null
                ? () {
                    cubit.focusNote(note);
                    if (_scroll.hasClients) {
                      _scroll.animateTo(
                        0,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                      );
                    }
                  }
                : null,
          ),
      ],
    );
  }
}

class _NeighborEntry {
  const _NeighborEntry({
    required this.room,
    required this.connection,
    required this.reverse,
    required this.differentFloor,
  });

  final Room room;
  final TourConnection connection;
  final bool reverse;
  final bool differentFloor;
}

class _SpecialtyOption {
  const _SpecialtyOption({
    required this.key,
    required this.label,
    required this.color,
  });

  final String key;
  final String label;
  final Color color;
}

class _TourNavBar extends StatelessWidget {
  const _TourNavBar({
    required this.focus,
    required this.sequence,
    required this.onPrevious,
    required this.onNext,
  });

  final Observation? focus;
  final List<Observation> sequence;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = dark ? colors.textPrimary : AppColors.primary49;
    final btnStyle = IconButton.styleFrom(
      backgroundColor: colors.surface,
      foregroundColor: titleColor,
      disabledForegroundColor: colors.textSecondary.withValues(alpha: .35),
      fixedSize: const Size.square(38),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: colors.borderColor),
    );
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderColor)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        spacing: 10,
        children: [
          IconButton.outlined(
            style: btnStyle,
            tooltip: 'previous'.tr(),
            onPressed: onPrevious,
            icon: const Icon(Icons.arrow_back_ios_new, size: 16),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  focus == null
                      ? 'tour_navigate_notes'.tr()
                      : '${focus!.code} — ${focus!.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: titleColor,
                  ),
                ),
                Text(
                  focus == null
                      ? 'tour_notes_in_project'.tr(args: ['${sequence.length}'])
                      : 'tour_note_counter'.tr(
                          args: [
                            '${sequence.indexOf(focus!) + 1}',
                            '${sequence.length}',
                          ],
                        ),
                  style: TextStyle(fontSize: 11.5, color: colors.textSecondary),
                ),
              ],
            ),
          ),
          IconButton.outlined(
            style: btnStyle,
            tooltip: 'next'.tr(),
            onPressed: onNext,
            icon: const Icon(Icons.arrow_forward_ios, size: 16),
          ),
        ],
      ),
    );
  }
}

class _RoomSelectorCard extends StatelessWidget {
  const _RoomSelectorCard({
    required this.room,
    required this.notesCount,
    required this.scenesCount,
    required this.onTap,
  });

  final Room room;
  final int notesCount;
  final int scenesCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: dark ? colors.background : const Color(0xFFF3F6FB),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            spacing: 10,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary49,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.door_front_door_outlined,
                  color: Colors.white,
                  size: 19,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${room.building} › ${room.floor}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: colors.textSecondary,
                      ),
                    ),
                    Text(
                      room.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: dark ? colors.textPrimary : AppColors.primary49,
                      ),
                    ),
                  ],
                ),
              ),
              if (scenesCount > 1)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondPrimary.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'tour_scenes_count'.tr(args: ['$scenesCount']),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondPrimary,
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$notesCount ${'portfolio_notes'.tr()}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: dark ? colors.textPrimary : AppColors.primary49,
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_down, color: colors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _TourPillChip extends StatelessWidget {
  const _TourPillChip({
    required this.label,
    required this.onTap,
    this.selected = false,
    this.icon,
    this.dotColor,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final IconData? icon;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return Material(
      color: selected ? AppColors.primary49 : colors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.primary49 : colors.borderColor,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              if (icon != null)
                Icon(
                  icon,
                  size: 14,
                  color: selected ? Colors.white : AppColors.primary49,
                ),
              if (dotColor != null)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: selected ? Colors.white : colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoPanoramaSpaceCard extends StatelessWidget {
  const _NoPanoramaSpaceCard({required this.room});

  final Room room;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final details = [
      if (room.area != null) '${'tour_space_area'.tr()}: ${room.area} m²',
      if (room.ceilingHeight != null)
        '${'tour_ceiling_height'.tr()}: ${room.ceilingHeight} m',
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 30),
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(bottom: BorderSide(color: colors.borderColor)),
      ),
      child: Column(
        spacing: 10,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.primary49.withValues(alpha: .08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.vrpano_outlined,
              size: 28,
              color: AppColors.primary49,
            ),
          ),
          Text(
            'tour_space_no_360'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          if (details.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final item in details)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondPrimary.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary49,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _HorizontalStrip extends StatelessWidget {
  const _HorizontalStrip({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 6,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}
