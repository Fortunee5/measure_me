import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/features/admin/data/admin_repository.dart';
import 'package:measure_me/features/gigs/data/gig_repository.dart';
import 'package:measure_me/features/home/presentation/home_screen.dart'; // for gigsProvider

class AdminGigsScreen extends ConsumerWidget {
  const AdminGigsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gigsAsync = ref.watch(gigsProvider);

    return gigsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
      data: (gigs) {
        return ListView.builder(
          itemCount: gigs.length,
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final gig = gigs[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
              leading: Container(
                width: 50, height: 50,
                decoration: BoxDecoration(color: AppTheme.surfaceDark, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.straighten, color: Colors.grey),
              ),
              title: Text(gig.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(gig.id, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: AppTheme.errorRed),
                onPressed: () async {
                   final confirm = await showDialog<bool>(
                     context: context,
                     builder: (_) => AlertDialog(
                       title: const Text('Delete Gig?'),
                       content: const Text('This action cannot be undone.'),
                       actions: [
                         TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                         TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                       ],
                     )
                   );
                   
                   if (confirm == true) {
                     await ref.read(adminRepositoryProvider).deleteGig(gig.id);
                     ref.refresh(gigsProvider);
                   }
                },
              ),
            );
          },
        );
      },
    );
  }
}