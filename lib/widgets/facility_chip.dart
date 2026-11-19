import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';

class FacilityChip extends StatelessWidget {
  final String label;

  const FacilityChip({
    super.key,
    required this.label,
  });

  static IconData iconFor(String label) {
    final key = label.trim().toLowerCase();
    switch (key) {
      case 'wifi':
      case 'wi-fi':
        return LucideIcons.wifi;
      case 'generator backup':
      case 'backup':
        return LucideIcons.zap;
      case 'water supply 24/7':
      case 'hot water':
        return LucideIcons.droplet;
      case 'cctv security':
      case 'cctv':
        return LucideIcons.cctv;
      case 'security guard':
      case 'security':
        return LucideIcons.shield;
      case 'cleaning service':
        return LucideIcons.sparkles;
      case 'cooking allowed':
        return LucideIcons.cookingPot;
      case 'warden on duty':
        return LucideIcons.userCheck;
      case 'first aid kit':
        return LucideIcons.cross;
      case 'fire safety':
        return LucideIcons.flame;
      case 'laundry service':
      case 'laundry':
        return LucideIcons.washingMachine;
      case 'bike parking':
        return LucideIcons.bike;
      case 'tv in common area':
        return LucideIcons.tv;
      case 'recreation room':
        return LucideIcons.gamepad2;
      case 'prayer area':
        return LucideIcons.landmark;
      case 'lift':
        return LucideIcons.arrowUpDown;
      default:
        return LucideIcons.check;
    }
  }

  @override
  Widget build(BuildContext context) {
    final icon = iconFor(label);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: AppColors.teal,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
