import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/notes_cubit.dart';
import '../../cubit/project_cubit.dart';

class PartialReportButton extends StatefulWidget {
  const PartialReportButton({required this.selected, super.key});

  final Set<String> selected;

  @override
  State<PartialReportButton> createState() => _PartialReportButtonState();
}

class _PartialReportButtonState extends State<PartialReportButton> {
  bool _opening = false;

  bool _isCurrent(NotesCubit notes, Set<String> selection, String language) =>
      mounted &&
      ModalRoute.isCurrentOf(context) == true &&
      identical(notes.state.selected, selection) &&
      context.locale.languageCode == language;

  Future<void> _open() async {
    if (_opening) return;
    final project = context.read<ProjectCubit>();
    final notes = context.read<NotesCubit>();
    final selection = widget.selected;
    final language = context.locale.languageCode;
    setState(() => _opening = true);
    try {
      final result = await project.preparePartialReport(selection, language);
      for (final uri in result.urls) {
        if (!_isCurrent(notes, selection, language)) return;
        if (await _launch(uri)) return;
      }
      if (_isCurrent(notes, selection, language)) {
        if (result.urls.isEmpty &&
            result.message != null &&
            result.message!.isNotEmpty) {
          _showSnackBar(result.message!, isInfo: true);
        } else {
          _showSnackBar(
            (result.urls.isEmpty
                    ? 'partial_report_unavailable'
                    : 'service_unavailable')
                .tr(),
          );
        }
      }
    } on ServerException catch (error) {
      if (_isCurrent(notes, selection, language)) {
        final serverMessage = error.message?.trim();
        _showSnackBar(
          serverMessage != null && serverMessage.isNotEmpty
              ? serverMessage
              : 'service_unavailable'.tr(),
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }

  void _showSnackBar(String text, {bool isInfo = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: isInfo ? 5 : 4),
        backgroundColor: isInfo ? AppColors.primary49 : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          spacing: 10,
          children: [
            if (isInfo)
              const Icon(
                Icons.hourglass_top_rounded,
                color: AppColors.secondPrimary,
                size: 20,
              ),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: _opening ? null : _open,
    icon: _opening
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        : const Icon(Icons.description_outlined, size: 16),
    label: Text('selected_report'.tr()),
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.secondPrimary,
      disabledBackgroundColor: AppColors.secondPrimary.withValues(alpha: .55),
      foregroundColor: Colors.white,
      disabledForegroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}
