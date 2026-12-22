import 'package:flutter/material.dart';

import '../../../../core/widgets/loading_shimmer.dart';

class PackageOptionsLoading extends StatelessWidget {
  const PackageOptionsLoading({super.key});

  @override
  Widget build(BuildContext context) => const SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(16, 6, 16, 18),
    child: LoadingShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          ShimmerBlock(width: 150, height: 18),
          ShimmerBlock(width: 218, height: 12),
          ShimmerBlock(height: 126, radius: 16),
          ShimmerBlock(height: 126, radius: 16),
          ShimmerBlock(height: 112, radius: 16),
        ],
      ),
    ),
  );
}
