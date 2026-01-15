import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/core/theme/theme_provider.dart';
import 'package:measure_me/features/auth/data/auth_repository.dart';
import 'package:measure_me/features/chat/presentation/chat_screen.dart';
// CRITICAL IMPORT: This file contains 'currentUserProvider' and 'userRepositoryProvider'
import 'package:measure_me/features/user/data/user_repository.dart'; 
import 'package:measure_me/features/wallet/presentation/wallet_screen.dart';

// --- SHARED LOGOUT FUNCTION ---
void logoutWithConfirmation(BuildContext context, WidgetRef ref) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Log Out"),
      content: const Text("Are you sure you want to log out?"),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx, rootNavigator: true).pop(),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
          onPressed: () async {
            await ref.read(storageProvider).deleteAll();
            if (ctx.mounted) {
              Navigator.of(ctx, rootNavigator: true).pop(); // Close Dialog
              ctx.go('/login'); // Redirect
            }
          },
          child: const Text("Log Out"),
        )
      ],
    ),
  );
}

class CustomDrawer extends ConsumerWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This will now work because user_repository.dart is imported
    final userAsync = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Drawer(
      child: Column(
        children: [
          // Header
          userAsync.when(
            loading: () => const UserAccountsDrawerHeader(accountName: Text("..."), accountEmail: Text("...")),
            error: (_,__) => const UserAccountsDrawerHeader(accountName: Text("Guest"), accountEmail: Text("Sign In")),
            data: (user) => UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.primaryTeal),
              accountName: Text("${user.firstName} ${user.lastName}"),
              accountEmail: Text(user.email),
              currentAccountPicture: CircleAvatar(
                backgroundColor: AppTheme.secondaryGreen,
                backgroundImage: user.profileImageUrl != null ? NetworkImage(user.profileImageUrl!) : null,
                child: user.profileImageUrl == null ? Text(user.firstName.isNotEmpty ? user.firstName[0] : "U") : null,
              ),
            ),
          ),
          
          // Menu Items (Updated Order: Profile -> My Gigs -> Wallet -> Chat -> Mode -> Logout)
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _DrawerItem(icon: Icons.person_outline, title: 'Profile', onTap: () { Navigator.pop(context); context.go('/profile'); }),
                _DrawerItem(icon: Icons.assignment_outlined, title: 'My Gigs', onTap: () { Navigator.pop(context); context.go('/my-gigs'); }),
                _DrawerItem(icon: Icons.account_balance_wallet_outlined, title: 'Wallet', onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())); }),
                const Divider(),
                _DrawerItem(
                  icon: Icons.support_agent, 
                  title: 'Chat with Admin', 
                  onTap: () async {
                    Navigator.pop(context);
                    final userId = await ref.read(storageProvider).read(key: 'user_id') ?? 'unknown';
                    if (context.mounted) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(title: "Admin Support", chatId: userId, isAdminChat: true)));
                    }
                  }
                ),
                // Theme Toggle
                ListTile(
                  leading: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.grey),
                  title: Text(isDark ? 'Light Mode' : 'Dark Mode'),
                  trailing: Switch(
                    value: !isDark, 
                    activeColor: AppTheme.secondaryGreen,
                    onChanged: (val) {
                      ref.read(themeModeProvider.notifier).state = val ? ThemeMode.light : ThemeMode.dark;
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // Logout
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Log Out", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              onTap: () => logoutWithConfirmation(context, ref),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _DrawerItem({required this.icon, required this.title, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[700]),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }
}