import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../config/themes/theme_helper.dart';
import '../utils/app_colors.dart';

class RequestContentState extends StatelessWidget {
  const RequestContentState.error({
    required this.onRetry,
    this.messageKey = 'service_unavailable',
    super.key,
  }) : isEmpty = false;

  const RequestContentState.empty({
    required this.onRetry,
    this.messageKey,
    super.key,
  }) : isEmpty = true;

  final Future<void> Function() onRetry;
  final String? messageKey;
  final bool isEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final accent = isEmpty ? AppColors.secondPrimary : colors.textPrimary;
    final message = messageKey;
    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: (isEmpty ? AppColors.secondPrimary : AppColors.primary)
                      .withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  isEmpty ? Icons.inbox_outlined : Icons.cloud_off_outlined,
                  color: accent,
                  size: 28,
                ),
              ),
              Text(
                (isEmpty ? 'request_content_empty' : 'request_content_error')
                    .tr(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (message != null)
                Text(
                  message.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.textSecondary),
                ),
              FilledButton.icon(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 44),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text('retry'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
