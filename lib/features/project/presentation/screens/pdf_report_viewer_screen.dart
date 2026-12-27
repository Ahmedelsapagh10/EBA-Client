import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../widgets/report_pdf_downloader.dart';

class PdfReportViewerScreen extends StatefulWidget {
  const PdfReportViewerScreen({
    required this.url,
    required this.title,
    required this.fileName,
    this.version,
    super.key,
  });

  final String url;
  final String title;
  final String fileName;
  final String? version;

  @override
  State<PdfReportViewerScreen> createState() => _PdfReportViewerScreenState();
}

class _PdfReportViewerScreenState extends State<PdfReportViewerScreen> {
  final CancelToken _downloadCancel = CancelToken();
  bool _downloading = false;
  int _reloadKey = 0;
  int? _currentPage;
  int? _totalPages;

  @override
  void dispose() {
    if (!_downloadCancel.isCancelled) {
      _downloadCancel.cancel('viewer disposed');
    }
    super.dispose();
  }

  Future<void> _download() async {
    if (_downloading) return;
    setState(() => _downloading = true);
    try {
      final ok = await downloadReportPdf(
        context: context,
        url: widget.url,
        fileName: widget.fileName,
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
  }

  Future<void> _openExternal() async {
    final uri = Uri.tryParse(widget.url.trim());
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? colors.textPrimary : AppColors.primary49;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: titleColor,
        scrolledUnderElevation: 0,
        titleSpacing: 4,
        title: Row(
          spacing: 8,
          children: [
            Flexible(
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (widget.version != null && widget.version!.trim().isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: isDark ? colors.background : AppColors.brandLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Text(
                    widget.version!,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Center(
              child: CustomButton(
                icon: Icons.download_rounded,
                iconSize: 19,
                width: 42,
                minimumHeight: 38,
                borderRadius: 11,
                isLoading: _downloading,
                tooltip: 'download_report'.tr(),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, AppColors.primary49],
                ),
                onTap: _download,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          KeyedSubtree(
            key: ValueKey(_reloadKey),
            child:
                PDF(
                  enableSwipe: true,
                  swipeHorizontal: false,
                  autoSpacing: true,
                  pageFling: false,
                  onPageChanged: (page, total) {
                    if (!mounted) return;
                    setState(() {
                      _currentPage = page == null ? null : page + 1;
                      _totalPages = total;
                    });
                  },
                ).cachedFromUrl(
                  widget.url,
                  placeholder: (progress) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12,
                      children: [
                        SizedBox.square(
                          dimension: 42,
                          child: CircularProgressIndicator(
                            value: progress > 0 && progress <= 100
                                ? progress / 100
                                : null,
                            strokeWidth: 3,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          '${progress.round()}%',
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  errorWidget: (_) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 12,
                        children: [
                          Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 48,
                            color: colors.textSecondary,
                          ),
                          Text(
                            'pdf_load_failed'.tr(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: titleColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => setState(() => _reloadKey++),
                                icon: const Icon(Icons.refresh, size: 18),
                                label: Text('retry'.tr()),
                              ),
                              FilledButton.icon(
                                onPressed: _openExternal,
                                icon: const Icon(Icons.open_in_new, size: 18),
                                label: Text('open_in_browser'.tr()),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ),
          if (_currentPage != null && _totalPages != null && _totalPages! > 0)
            Positioned(
              bottom: 18,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary49.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'pdf_page_counter'.tr(
                        args: ['$_currentPage', '$_totalPages'],
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
