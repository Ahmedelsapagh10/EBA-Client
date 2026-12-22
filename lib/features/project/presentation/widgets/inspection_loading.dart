import 'package:flutter/material.dart';

import '../../../../core/widgets/loading_shimmer.dart';

class InspectionLoading extends StatelessWidget {
  const InspectionLoading({super.key});

  @override
  Widget build(BuildContext context) => const SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(14, 14, 14, 24),
    child: LoadingShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          ShimmerBlock(height: 182, radius: 16),
          ShimmerBlock(width: 110, height: 16),
          Row(
            spacing: 10,
            children: [
              Expanded(child: ShimmerBlock(height: 58, radius: 12)),
              Expanded(child: ShimmerBlock(height: 58, radius: 12)),
              Expanded(child: ShimmerBlock(height: 58, radius: 12)),
            ],
          ),
          ShimmerBlock(width: 140, height: 16),
          ShimmerBlock(height: 74, radius: 12),
          ShimmerBlock(height: 74, radius: 12),
        ],
      ),
    ),
  );
}
