import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class FeaturedArtifactsCarousel extends StatelessWidget {
  const FeaturedArtifactsCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final artifacts = [
      {'name': 'Mask of Tutankhamun', 'image': 'assets/images/tut.png', 'museum': 'Egyptian Museum'},
      {'name': 'Rosetta Stone', 'image': 'assets/images/rosetta.png', 'museum': 'Grand Egyptian Museum'},
      {'name': 'Narmer Palette', 'image': 'assets/images/narmer.png', 'museum': 'Egyptian Museum'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Featured Artifacts", style: AppTextStyles.h2),
              TextButton(
                onPressed: () {},
                child: Text("See All", style: AppTextStyles.bodyMedium.copyWith(color: AppColors.goldPrimary)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: artifacts.length,
            itemBuilder: (context, index) {
              final artifact = artifacts[index];
              return Container(
                width: 160,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLighter,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Since we might not have actual image assets, we'll use a placeholder colored container
                    Container(color: AppColors.surfaceHighlight),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: AppColors.cinematicDarkGradient,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            artifact['name']!,
                            style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            artifact['museum']!,
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textTertiary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: Duration(milliseconds: 100 * index)).slideX();
            },
          ),
        ),
      ],
    );
  }
}
