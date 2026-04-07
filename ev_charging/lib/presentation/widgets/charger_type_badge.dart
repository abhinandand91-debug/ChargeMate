// lib/presentation/widgets/charger_type_badge.dart
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/charger_model.dart';

class ChargerTypeBadge extends StatelessWidget {
  final ChargerType type;
  const ChargerTypeBadge({super.key, required this.type});

  Color get _color {
    switch (type) {
      case ChargerType.ac:
        return AppColors.accent;
      case ChargerType.dc:
        return AppColors.warning;
      case ChargerType.fastDc:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _color.withOpacity(0.3)),
      ),
      child: Text(
        type.label,
        style: TextStyle(
          color: _color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
