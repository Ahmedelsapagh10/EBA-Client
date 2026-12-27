import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../cubit/project_cubit.dart';
import '../screens/pdf_report_viewer_screen.dart';
import '../screens/report_screen.dart';
import 'report_pdf_downloader.dart';

class ProjectReportCard extends StatefulWidget {
  const ProjectReportCard({
    required this.type,
    required this.title,
    required this.pendingDescription,
    required this.projectId,
    this.version,
    super.key,
  });

  final ReportType type;
  final String title;
  final String pendingDescription;
  final String projectId;
  final ReportVersion? version;

  @override
  State<ProjectReportCard> createState() => _ProjectReportCardState();
}

class _ProjectReportCardState extends State<ProjectReportCard> {
  final CancelToken _downloadCancel = CancelToken();
  bool _opening = false;
  bool _downloading = false;

  @override
  void dispose() {
    if (!_downloadCancel.isCancelled) {
      _downloadCancel.cancel('report card disposed');
    }
    super.dispose();
  }

  bool get _isAvailable => widget.version != null;

  bool get _hasValidUrl {
    final url = widget.version?.reportUrl?.trim();
    if (url == null || url.isEmpty) return false;
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  String _fileName() {
    final cleanId = widget.projectId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    final ver = widget.version?.version ?? 'report';
    return 'EBA-$cleanId-${widget.type.name}-$ver.pdf';
  }

  Future<void> _preview() async {
    if (!mounted ||
        _opening ||
        !_isAvailable ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    if (_hasValidUrl) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PdfReportViewerScreen(
            url: widget.version!.reportUrl!.trim(),
            title: widget.title,
            version: widget.version?.version,
            fileName: _fileName(),
          ),
        ),
      );
      return;
    }

    await _openLocalArchive();
  }

  Future<void> _download() async {
    if (!mounted ||
        _downloading ||
        !_isAvailable ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    if (_hasValidUrl) {
      setState(() => _downloading = true);
      try {
        final ok = await downloadReportPdf(
          context: context,
          url: widget.version!.reportUrl!.trim(),
          fileName: _fileName(),
          title: widget.title,
          cancelToken: _downloadCancel,
        );
        if (!ok && mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('action_error'.tr())));
        }
      } finally {
        if (mounted) setState(() => _downloading = false);
      }
      return;
    }

    await _openLocalArchive();
  }

  Future<void> _openLocalArchive() async {
    final cubit = context.read<ProjectCubit>();
    if (cubit.loadingArchive || cubit.state.tab != ProjectTab.overview) return;

    setState(() => _opening = true);
    try {
      final archive = await cubit.loadArchive(
        widget.type,
        context.locale.languageCode,
      );
      if (!mounted ||
          ModalRoute.of(context)?.isCurrent != true ||
          cubit.state.tab != ProjectTab.overview) {
        return;
      }
      if (archive == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('service_unavailable'.tr()),
            action: SnackBarAction(label: 'retry'.tr(), onPressed: _preview),
          ),
        );
        return;
      }
      openReport(context, archive, widget.type);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final version = widget.version;
    final fmt = DateFormat.yMMMd('en');
    final accent = widget.type == ReportType.confirmation
        ? AppColors.secondPrimary
        : AppColors.primary;
    final titleColor = isDark ? colors.textPrimary : AppColors.primary49;

    final subtitle = version == null
        ? widget.pendingDescription
        : [
            'latest_approved_version'.tr(),
            version.formattedDate(fmt),
            if (version.pages != null)
              'pages_count'.tr(args: ['${version.pages}']),
          ].where((part) => part.isNotEmpty).join(' · ');

    final card = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _isAvailable
            ? colors.surface
            : (isDark
                  ? colors.surface.withValues(alpha: .55)
                  : const Color(0xFFF9FBFD)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isAvailable
              ? (isDark ? colors.borderColor : const Color(0xFFE6EBF2))
              : (isDark
                    ? colors.borderColor.withValues(alpha: .5)
                    : const Color(0xFFEBF0F6)),
        ),
        boxShadow: _isAvailable && !isDark
            ? const [
                BoxShadow(
                  color: Color(0x0A152949),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _isAvailable
                  ? accent.withValues(alpha: .10)
                  : (isDark ? colors.background : const Color(0xFFEEF1F5)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.description_outlined,
              size: 21,
              color: _isAvailable
                  ? accent
                  : (isDark ? colors.textSecondary : const Color(0xFF8A94A6)),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _isAvailable ? titleColor : colors.textSecondary,
                      ),
                    ),
                    if (version != null && version.version.trim().isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? colors.background
                              : AppColors.brandLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Directionality(
                          textDirection: ui.TextDirection.ltr,
                          child: Text(
                            version.version,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (_isAvailable) ...[
            Tooltip(
              message: 'report_preview'.tr(),
              child: Material(
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isDark
                        ? colors.borderColor
                        : const Color(0xFFE0E6F0),
                    width: 1.2,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _opening ? null : _preview,
                  child: SizedBox(
                    width: 44,
                    height: 42,
                    child: Center(
                      child: _opening
                          ? SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: titleColor,
                              ),
                            )
                          : Icon(
                              Icons.visibility_outlined,
                              size: 20,
                              color: titleColor,
                            ),
                    ),
                  ),
                ),
              ),
            ),
            CustomButton(
              icon: Icons.download_rounded,
              iconSize: 20,
              width: 46,
              minimumHeight: 42,
              borderRadius: 12,
              isLoading: _downloading,
              tooltip: 'download_report'.tr(),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primary49],
              ),
              boxShadow: isDark
                  ? null
                  : const [
                      BoxShadow(
                        color: Color(0x38152949),
                        blurRadius: 12,
                        offset: Offset(0, 5),
                      ),
                    ],
              onTap: _download,
            ),
          ],
        ],
      ),
    );

    return _isAvailable ? card : Opacity(opacity: 0.72, child: card);
  }
}
