import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../cubit/request_state.dart';
import 'order_form_style.dart';

final _priceFormat = NumberFormat('#,##0.##', 'en');

String formatOrderAmount(int halalas) =>
    '${_priceFormat.format(halalas / 100)} ${'riyal'.tr()}';

String orderPackageName(RequestState state, [String language = 'ar']) {
  if (state.package == 'custom') return 'custom_package'.tr();
  final bundleName = state.bundle?.localizedName(language);
  if (bundleName != null && bundleName.isNotEmpty) return bundleName;
  return state.package.isEmpty ? '' : state.package.tr();
}

class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({
    required this.rows,
    this.header,
    this.total,
    super.key,
  });
  final List<(String, String)> rows;
  final Widget? header;
  final (String, String)? total;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? colors.background
            : const Color(0xfff5f7fa),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          ?header,
          for (final row in rows) _SummaryRow(row),
          if (total case final row?) ...[
            Divider(height: 5, color: colors.borderColor),
            _SummaryRow(row, total: true),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.row, {this.total = false});
  final (String, String) row;
  final bool total;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return Row(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            row.$1,
            style: TextStyle(color: colors.textSecondary, fontSize: 13),
          ),
        ),
        Expanded(
          child: Text(
            row.$2,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: total ? requestTitleColor(context) : colors.textPrimary,
              fontSize: total ? 18 : 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
