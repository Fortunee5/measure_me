import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/features/gigs/data/gig_repository.dart';
import 'package:measure_me/features/gigs/presentation/widgets/gig_card.dart';

final myPostedGigsProvider = FutureProvider.autoDispose((ref) => ref.read(gigRepositoryProvider).getMyPostedGigs());

class MyPostedGigsScreen extends ConsumerWidget {
  const MyPostedGigsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gigsAsync = ref.watch(myPostedGigsProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(myPostedGigsProvider),
        child: gigsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
          data: (gigs) {
            if (gigs.isEmpty) return const Center(child: Text("You haven't posted any gigs."));
            
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: gigs.length,
              itemBuilder: (context, index) {
                return GigCard(gig: gigs[index], isMyGig: true); // Enable Edit/Delete options
              },
            );
          },
        ),
      ),
    );
  }
}