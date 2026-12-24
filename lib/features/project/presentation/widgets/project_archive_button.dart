import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/loading_shimmer.dart';
import '../../cubit/project_cubit.dart';
import '../screens/report_screen.dart';

class ProjectArchiveButton extends StatefulWidget {
  const ProjectArchiveButton({required this.type, this.reportUrl, super.key});

  final ReportType type;
  final String? reportUrl;

  @override
  State<ProjectArchiveButton> createState() => _ProjectArchiveButtonState();
}

class _ProjectArchiveButtonState extends State<ProjectArchiveButton> {
  bool _loading = false;

  Future<void> _open() async {
    if (!mounted || _loading || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final cubit = context.read<ProjectCubit>();
    if (cubit.loadingArchive || cubit.state.tab != ProjectTab.overview) return;

    final directUrl = widget.reportUrl;
    if (directUrl != null && directUrl.isNotEmpty) {
      final uri = Uri.tryParse(directUrl);
      if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
    }

    setState(() => _loading = true);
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
            action: SnackBarAction(label: 'retry'.tr(), onPressed: _open),
          ),
        );
        return;
      }
      openReport(context, archive, widget.type);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton.outlined(
    tooltip: 'report_preview'.tr(),
    onPressed: _loading ? null : _open,
    icon: _loading
        ? const LoadingShimmerBlock(width: 18, height: 18, radius: 4)
        : const Icon(Icons.visibility_outlined, size: 18),
  );
}
