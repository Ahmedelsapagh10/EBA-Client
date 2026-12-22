import 'package:flutter/material.dart';

import '../../../core/widgets/loading_shimmer.dart';

class PortfolioLoading extends StatelessWidget {
  const PortfolioLoading({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
    child: LoadingShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          ShimmerBlock(height: 48, radius: 12),
          Row(
            spacing: 8,
            children: [
              ShimmerBlock(width: 48, height: 28, radius: 14),
              ShimmerBlock(width: 78, height: 28, radius: 14),
              ShimmerBlock(width: 64, height: 28, radius: 14),
            ],
          ),
          ShimmerBlock(height: 72, radius: 16),
          ShimmerBlock(height: 132, radius: 16),
          ShimmerBlock(width: 158, height: 16),
          ShimmerBlock(width: 104, height: 12),
          ShimmerBlock(height: 132, radius: 16),
        ],
      ),
    ),
  );
}
