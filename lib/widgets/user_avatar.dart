import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../features/auth/domain/entities/user.dart';

class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final UserRole role;
  final double size;
  final bool showBadge;

  const UserAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    required this.role,
    this.size = 40,
    this.showBadge = true,
  });

  Color _getRoleBadgeColor() {
    switch (role) {
      case UserRole.player:
        return AppColors.accentBlue;
      case UserRole.coach:
        return const Color(0xFFFF9800); // Orange
      case UserRole.scout:
        return const Color(0xFF9C27B0); // Purple
      case UserRole.admin:
        return const Color(0xFFF44336); // Red
      case UserRole.academy:
        return const Color(0xFF4CAF50); // Green
    }
  }

  IconData _getRoleBadgeIcon() {
    switch (role) {
      case UserRole.player:
        return Icons.sports_soccer;
      case UserRole.coach:
        return Icons.sports;
      case UserRole.scout:
        return Icons.search;
      case UserRole.admin:
        return Icons.admin_panel_settings;
      case UserRole.academy:
        return Icons.school;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Avatar
        CircleAvatar(
          radius: size / 2,
          backgroundColor: AppColors.surfaceDark,
          backgroundImage: imageUrl != null ? NetworkImage(imageUrl!) : null,
          child: imageUrl == null
              ? Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: TextStyle(
                    fontSize: size / 2,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textWhite,
                  ),
                )
              : null,
        ),

        // Role Badge
        if (showBadge)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _getRoleBadgeColor(),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.deepBlack,
                  width: 2,
                ),
              ),
              child: Icon(
                _getRoleBadgeIcon(),
                size: size / 3,
                color: AppColors.textWhite,
              ),
            ),
          ),
      ],
    );
  }
}
