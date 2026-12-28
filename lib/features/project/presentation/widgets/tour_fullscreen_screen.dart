import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_colors.dart';
import '../../cubit/notes_cubit.dart';
import '../../cubit/project_cubit.dart';
import 'note_card.dart';
import 'tour_panorama_view.dart';

class TourFullscreenScreen extends StatelessWidget {
  const TourFullscreenScreen({super.key});

  static Future<void> open(BuildContext context) {
    final projectCubit = context.read<ProjectCubit>();
    final notesCubit = context.read<NotesCubit>();
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: projectCubit),
            BlocProvider.value(value: notesCubit),
          ],
          child: const AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: TourFullscreenScreen(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProjectCubit>();
    return Scaffold(
      backgroundColor: const Color(0xFF0C182C),
      body: SafeArea(
        child: BlocConsumer<ProjectCubit, ProjectState>(
          listener: (_, _) {},
          builder: (context, state) {
            final data = state.inspection;
            final room = state.room;
            final scene = state.activeScene;
            if (data == null || room == null) {
              return Align(
                alignment: AlignmentDirectional.topStart,
                child: IconButton(
                  tooltip: 'close'.tr(),
                  color: Colors.white,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              );
            }
            final images = room.tourSpace?.images ?? const [];
            final sequence = state.tourSequence;
            final focus = state.focus;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'close'.tr(),
                        color: Colors.white,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              room.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${room.building} › ${room.floor}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (scene != null && images.length > 1)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white12,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${images.indexWhere((i) => i.imageId == scene.imageId) + 1} / ${images.length}',
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: scene == null
                      ? Center(
                          child: Text(
                            'tour_space_no_360'.tr(),
                            style: const TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : TourPanoramaView(
                          scene: scene,
                          room: room,
                          data: data,
                          pinnedNotes: state.activeScenePinnedNotes,
                          focus: focus,
                          targetYaw: state.cameraYaw,
                          targetPitch: state.cameraPitch,
                          cameraRevision: state.cameraRevision,
                          isFullscreen: true,
                          onToggleFullscreen: () => Navigator.of(context).pop(),
                          onConnection: cubit.openConnection,
                          onPin: (note) => showNote(context, note),
                        ),
                ),
                if (scene != null && images.length > 1)
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      scrollDirection: Axis.horizontal,
                      itemCount: images.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, index) {
                        final img = images[index];
                        final selected = img.imageId == scene.imageId;
                        return ChoiceChip(
                          label: Text(
                            'tour_viewpoint'.tr(args: ['${index + 1}']),
                          ),
                          selected: selected,
                          color: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                                ? AppColors.secondPrimary
                                : const Color(0xFF243449),
                          ),
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : Colors.white70,
                            fontSize: 12,
                          ),
                          onSelected: (_) =>
                              cubit.selectSceneImage(img.imageId),
                        );
                      },
                    ),
                  ),
                if (sequence.isNotEmpty)
                  Container(
                    color: AppColors.primary49.withValues(alpha: .9),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'previous'.tr(),
                          color: Colors.white,
                          onPressed: () => cubit.step(-1),
                          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                        ),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                focus == null
                                    ? 'tour_navigate_notes'.tr()
                                    : '${focus.code} — ${focus.title}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                              ),
                              Text(
                                focus == null
                                    ? '${sequence.length}'
                                    : '${sequence.indexOf(focus) + 1} / ${sequence.length}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'next'.tr(),
                          color: Colors.white,
                          onPressed: () => cubit.step(1),
                          icon: const Icon(Icons.arrow_forward_ios, size: 18),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
