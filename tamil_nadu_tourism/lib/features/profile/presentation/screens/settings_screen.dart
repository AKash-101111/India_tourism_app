import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Settings", style: AppTextStyles.displayMedium.copyWith(fontSize: 20)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSettingTile(
            context,
            Icons.dark_mode_outlined, 
            "Appearance", 
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Theme switching will be available in next update.")),
              );
            }
          ),
          _buildSettingTile(
            context, 
            Icons.history, 
            "Booking History", 
            onTap: () => context.push('/bookings')
          ),
          _buildSettingTile(
            context, 
            Icons.help_outline, 
            "Help & Support", 
            onTap: () => context.push('/help')
          ),
          _buildSettingTile(
            context, 
            Icons.info_outline, 
            "App Version", 
            trailing: "1.0.1",
            onTap: () {}
          ),
          const SizedBox(height: 32),
          _buildSettingTile(
            context, 
            Icons.logout, 
            "Logout", 
            isDestructive: true,
            onTap: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) context.go('/login');
            }
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context, 
    IconData icon, 
    String title, {
    String? trailing, 
    VoidCallback? onTap,
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: isDestructive ? AppColors.error : AppColors.primary),
        title: Text(
          title, 
          style: AppTextStyles.bodyLarge.copyWith(
            color: isDestructive ? AppColors.error : AppColors.textPrimary,
          )
        ),
        trailing: trailing != null 
          ? Text(trailing, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary))
          : const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white24),
        onTap: onTap,
      ),
    );
  }
}
