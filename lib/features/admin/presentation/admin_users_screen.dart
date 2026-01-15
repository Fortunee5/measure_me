import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/features/admin/data/admin_repository.dart';

// Provider to fetch users
final usersListProvider = FutureProvider.autoDispose((ref) => ref.read(adminRepositoryProvider).getAllUsers());

class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(usersListProvider);

    return Scaffold(
      body: usersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
        data: (users) {
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return ListTile(
                leading: CircleAvatar(backgroundImage: user.profileImageUrl != null ? NetworkImage(user.profileImageUrl!) : null, child: user.profileImageUrl == null ? Text(user.firstName[0]) : null),
                title: Text('${user.firstName} ${user.lastName}'),
                subtitle: Text(user.email),
                trailing: IconButton(
                  icon: const Icon(Icons.block, color: Colors.red),
                  onPressed: () {
                    ref.read(adminRepositoryProvider).blockUser(user.id);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User Blocked')));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}