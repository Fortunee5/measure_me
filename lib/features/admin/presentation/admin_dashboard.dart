import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/features/admin/data/admin_repository.dart';
import 'package:measure_me/features/chat/presentation/chat_screen.dart';
import 'package:measure_me/features/gigs/data/gig_repository.dart';
import 'package:measure_me/features/home/presentation/widgets/custom_drawer.dart'; // Import Shared Logout

// Reuse the same providers
final allUsersProvider = FutureProvider.autoDispose((ref) => ref.read(adminRepositoryProvider).getAllUsers());
final allGigsProvider = FutureProvider.autoDispose((ref) => ref.read(gigRepositoryProvider).getMeasurements());

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: AppTheme.primaryTeal,
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => logoutWithConfirmation(context, ref),
            )
          ],
          bottom: const TabBar(
            indicatorColor: AppTheme.secondaryGreen,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Users', icon: Icon(Icons.people)),
              Tab(text: 'Moderation', icon: Icon(Icons.security)),
              Tab(text: 'Live Chat', icon: Icon(Icons.chat)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const _AdminUsersTab(),
            const _AdminModerationTab(),
            const _AdminChatTab(),
          ],
        ),
      ),
    );
  }
}

class _AdminUsersTab extends ConsumerWidget {
  const _AdminUsersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(allUsersProvider);

    return usersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error loading users: $e')),
      data: (users) {
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.grey.shade100,
              child: Column(
                children: [
                  const Text('Total Registered Users', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text('${users.length}', style: const TextStyle(color: AppTheme.primaryTeal, fontSize: 32, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: users.length,
                separatorBuilder: (_,__) => const Divider(),
                itemBuilder: (context, index) {
                  final user = users[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryTeal,
                      child: Text(user.firstName.isNotEmpty ? user.firstName[0] : 'U', style: const TextStyle(color: Colors.white)),
                    ),
                    title: Text('${user.firstName} ${user.lastName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.email, style: const TextStyle(color: Colors.black87)),
                        if(user.phoneNumber != null) Text(user.phoneNumber!, style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AdminModerationTab extends ConsumerWidget {
  const _AdminModerationTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gigsAsync = ref.watch(allGigsProvider);

    return gigsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => const Center(child: Text('No gigs found or error')),
      data: (gigs) {
        if(gigs.isEmpty) return const Center(child: Text("No active gigs to moderate"));
        
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: gigs.length,
          itemBuilder: (context, index) {
            final gig = gigs[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(gig.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("Posted by User ID: ${gig.ownerId}\nPrice: ₦${gig.budget}"),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.block, color: Colors.red),
                  onPressed: () async {
                    await ref.read(gigRepositoryProvider).deleteMeasurement(gig.id);
                    ref.invalidate(allGigsProvider);
                    if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gig Deleted")));
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _AdminChatTab extends ConsumerWidget {
  const _AdminChatTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We reuse the Users List to simulate chat threads, as we don't have a "Get Conversations" endpoint.
    // This allows admin to click any user and chat with them.
    final usersAsync = ref.watch(allUsersProvider);

    return usersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
      data: (users) {
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          separatorBuilder: (_,__) => const Divider(),
          itemBuilder: (context, index) {
            final user = users[index];
            return ListTile(
              leading: const CircleAvatar(backgroundColor: Colors.orange, child: Icon(Icons.chat_bubble, color: Colors.white, size: 18)),
              title: Text('${user.firstName} ${user.lastName}', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text("Tap to message this user"),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // Open Chat Screen tied to THIS user's ID
                Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(
                  title: "${user.firstName} ${user.lastName}", 
                  chatId: user.id, // Group messages by this ID
                  isAdminChat: true
                )));
              },
            );
          },
        );
      },
    );
  }
}