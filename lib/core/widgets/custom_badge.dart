import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class CustomBadge extends StatelessWidget {
  final String text;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  const CustomBadge({
    super.key,
    required this.text,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.fontSize = 11,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  factory CustomBadge.status(String status) {
    Color bg;
    Color fg;
    IconData? ic;

    switch (status.toLowerCase()) {
      case 'selesai':
      case 'disetujui':
      case 'aktif':
        bg = AppColors.successLight;
        fg = AppColors.success;
        ic = Icons.check_circle_outline;
        break;
      case 'dalam proses':
      case 'menunggu':
        bg = AppColors.warningLight;
        fg = AppColors.warning;
        ic = Icons.schedule;
        break;
      case 'ditolak':
      case 'nonaktif':
        bg = AppColors.dangerLight;
        fg = AppColors.danger;
        ic = Icons.cancel_outlined;
        break;
      case 'belum dimulai':
      case 'draft':
      case 'cuti':
      default:
        bg = const Color(0xFFF1F5F9);
        fg = AppColors.textSecondary;
        ic = Icons.info_outline;
        break;
    }

    return CustomBadge(
      text: status,
      backgroundColor: bg,
      textColor: fg,
      icon: ic,
    );
  }

  factory CustomBadge.role(String role) {
    Color bg;
    Color fg;
    IconData? ic;

    switch (role.toLowerCase()) {
      case 'hrd':
        bg = const Color(0xFFE0E7FF);
        fg = const Color(0xFF4338CA);
        ic = Icons.admin_panel_settings_outlined;
        break;
      case 'manager':
        bg = AppColors.secondarySoft;
        fg = AppColors.secondary;
        ic = Icons.manage_accounts_outlined;
        break;
      case 'karyawan':
      default:
        bg = const Color(0xFFECFDF5);
        fg = const Color(0xFF047857);
        ic = Icons.person_outline;
        break;
    }

    return CustomBadge(
      text: role,
      backgroundColor: bg,
      textColor: fg,
      icon: ic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.secondarySoft;
    final fg = textColor ?? AppColors.secondary;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: fg,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

