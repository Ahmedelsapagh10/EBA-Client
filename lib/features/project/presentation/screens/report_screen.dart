import '../../../../config/routes/app_routes.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/project_cubit.dart';
import '../../cubit/notes_cubit.dart';
import '../../data/model/inspection.dart';
import '../../cubit/report.dart';
import '../widgets/floor_plan.dart';
import '../widgets/note_card.dart';
import '../widgets/report_export.dart';
import '../widgets/project_cover.dart';
import '../../../../config/themes/theme_helper.dart';

export '../../cubit/report.dart' show ReportType;

void openReport(BuildContext context, Inspection data, ReportType type) {
  final report = Report(
    context.read<ProjectCubit>().project,
    data,
    type,
    context.read<NotesCubit>().state,
  );
  Navigator.of(context).pushNamed(Routes.report, arguments: report);
}

class ReportScreen extends StatefulWidget {
  const ReportScreen({required this.report, super.key});
  final Report report;
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool _sharing = false;
  Report get report => widget.report;
  Future<void> _export(BuildContext origin, String title, String date) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final box = origin.findRenderObject() as RenderBox;
      final html = reportHtml(
        report,
        title,
        date,
        context.locale.languageCode,
        (s) => s.tr(),
      );
      final id = report.project.id.replaceAll(RegExp('[^a-zA-Z0-9_-]'), '_');
      await SharePlus.instance.share(
        ShareParams(
          subject: title,
          files: [
            XFile.fromData(
              Uint8List.fromList(utf8.encode(html)),
              mimeType: 'text/html',
            ),
          ],
          fileNameOverrides: ['EBA-$id-${report.type.name}.html'],
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('action_error'.tr())));
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final title = report.type.label.tr(
      args: report.version == null ? null : [report.version!.version],
    );
    final colors = ThemeHelper.colorsOf(context);
    final date = DateFormat.yMMMd(
      context.locale.languageCode,
    ).format(report.date);
    final project = report.project;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        scrolledUnderElevation: 0,
        title: Text('report_preview'.tr()),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Builder(
            builder: (button) => FilledButton.icon(
              onPressed: _sharing ? null : () => _export(button, title, date),
              icon: const Icon(Icons.ios_share),
              label: Text('print_report'.tr()),
            ),
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(14),
            sliver: SliverList.list(
              children: [
                ProjectOverviewCover(project: project),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primary49,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        Text(
                          'CPV ARABIA · EBA',
                          style: t.labelMedium?.copyWith(color: Colors.white70),
                        ),
                        Text(
                          title,
                          style: t.headlineSmall?.copyWith(color: Colors.white),
                        ),
                        Text(
                          '${project.id} · $date',
                          style: t.bodyMedium?.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${'summary'.tr()} · ${report.notes.length}',
                  style: t.titleMedium,
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in report.totals.entries)
                      Chip(label: Text('${entry.key.tr()} · ${entry.value}')),
                  ],
                ),
                for (final entry in report.specialties.entries)
                  ListTile(
                    dense: true,
                    title: Text(entry.key.tr()),
                    trailing: Text('${entry.value.length}'),
                  ),
                for (final entry in report.floors.entries) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      '${entry.value.first.room.building} · ${entry.value.first.room.floor}',
                      style: t.titleMedium,
                    ),
                  ),
                  FloorPlan(
                    rooms: report.floorRooms(entry.key),
                    notes: entry.value,
                  ),
                ],
              ],
            ),
          ),
          SliverList.builder(
            itemCount: report.sections.length,
            itemBuilder: (_, i) {
              final part = report.sections[i];
              if (part.level case final level?) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  color: AppColors.primary.withValues(
                    alpha: .23 / (1 + part.depth),
                  ),
                  child: Text(
                    sectionTitle(level, part.notes, (s) => s.tr()),
                    style: t.titleMedium,
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.all(14),
                child: NoteBody(
                  note: part.notes.first,
                  display: report.display,
                  showOutcome: report.showOutcome,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
