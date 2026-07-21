import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../config/routes/route_names.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/profile/profile_header.dart';
import '../../widgets/profile/profile_stats.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userName = ref.watch(
      authControllerProvider.select((s) => s.user?.displayName),
    );
    final userEmail = ref.watch(
      authControllerProvider.select((s) => s.user?.email),
    );
    final userPhoto = ref.watch(
      authControllerProvider.select((s) => s.user?.photoURL),
    );
    final userAuctions = ref.watch(
      authControllerProvider.select((s) => s.user?.totalAuctions),
    );
    final userBids = ref.watch(
      authControllerProvider.select((s) => s.user?.totalBids),
    );
    final userWins = ref.watch(
      authControllerProvider.select((s) => s.user?.totalWins),
    );
    final userRating = ref.watch(
      authControllerProvider.select((s) => s.user?.rating),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push(RouteNames.editProfile),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            ProfileHeader(
              name: userName ?? 'User',
              email: userEmail ?? '',
              photoURL: userPhoto,
            ),
            const SizedBox(height: 24),
            ProfileStats(
              totalAuctions: userAuctions ?? 0,
              totalBids: userBids ?? 0,
              totalWins: userWins ?? 0,
              rating: userRating ?? 0.0,
            ),
            const SizedBox(height: 32),
            _buildMenuSection(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Column(
      children: [
        _buildMenuItem(
          context,
          icon: Icons.gavel,
          title: 'My Auctions',
          onTap: () => context.push(RouteNames.myAuctions),
        ),
        _buildMenuItem(
          context,
          icon: Icons.notifications_outlined,
          title: 'Notifications',
          onTap: () => context.push(RouteNames.notifications),
        ),
        _buildMenuItem(
          context,
          icon: themeMode == ThemeMode.dark
              ? Icons.light_mode_outlined
              : Icons.dark_mode_outlined,
          title: 'Theme',
          trailing: Switch(
            value: themeMode == ThemeMode.dark,
            onChanged: (_) {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
          onTap: () {
            ref.read(themeModeProvider.notifier).toggleTheme();
          },
        ),
        const SizedBox(height: 16),
        _buildMenuItem(
          context,
          icon: Icons.logout,
          title: 'Logout',
          isDestructive: true,
          onTap: () => _showLogoutDialog(context, ref),
        ),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authControllerProvider.notifier).signOut();
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : null),
      title: Text(
        title,
        style: TextStyle(color: isDestructive ? Colors.red : null),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
