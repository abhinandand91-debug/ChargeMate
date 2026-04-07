// lib/presentation/widgets/rating_stars.dart
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  final int? reviewCount;
  final double size;

  const RatingStars({
    super.key,
    required this.rating,
    this.reviewCount,
    this.size = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(5, (i) {
          if (i < rating.floor()) {
            return Icon(Icons.star, color: AppColors.warning, size: size);
          } else if (i < rating) {
            return Icon(Icons.star_half, color: AppColors.warning, size: size);
          }
          return Icon(Icons.star_border, color: AppColors.textMuted, size: size);
        }),
        const SizedBox(width: 6),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: size,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (reviewCount != null) ...[
          const SizedBox(width: 4),
          Text(
            '($reviewCount)',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: size - 1,
            ),
          ),
        ],
      ],
    );
  }
}


// lib/presentation/widgets/charger_type_badge.dart
