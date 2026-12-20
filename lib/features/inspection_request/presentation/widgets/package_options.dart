import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/request_cubit.dart';
import 'order_summary.dart' show amount;

class PackageOptions extends StatelessWidget {
  const PackageOptions({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestCubit>();
    final state = context.watch<RequestCubit>().state;
    final catalog = state.catalog!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'choose_package'.tr(),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        for (final package in catalog.packages)
          Card(
            clipBehavior: Clip.antiAlias,
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => cubit.edit('package', package.key),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          package.key == state.package
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            package.key.tr(),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        Text(amount(package.riyals * 100)),
                      ],
                    ),
                    if (package.key == state.package)
                      for (final service in catalog.services.where(
                        (s) => !s.extra,
                      ))
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Row(
                            children: [
                              Icon(
                                package.included.contains(service.key)
                                    ? Icons.check
                                    : Icons.close,
                                color: package.included.contains(service.key)
                                    ? Colors.teal
                                    : Colors.grey,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(service.key.tr())),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => cubit.edit('package', 'custom'),
          icon: const Icon(Icons.tune),
          label: Text('custom'.tr()),
        ),
        if (state.package == 'custom')
          for (final extra in [false, true]) ...[
            if (extra)
              Text(
                'extras'.tr(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            for (final service in catalog.services.where(
              (s) => s.extra == extra,
            ))
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: state.custom.contains(service.key),
                title: Text(service.key.tr()),
                subtitle: Text(amount(service.riyals * 100)),
                onChanged: (_) => cubit.toggle(service.key),
              ),
          ],
      ],
    );
  }
}
