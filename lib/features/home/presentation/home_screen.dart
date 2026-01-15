import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/features/gigs/data/gig_repository.dart';
import 'package:measure_me/features/gigs/presentation/widgets/gig_card.dart';

final gigsProvider = FutureProvider.autoDispose((ref) => ref.read(gigRepositoryProvider).getMeasurements());

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gigsAsync = ref.watch(gigsProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(gigsProvider),
        child: gigsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
          data: (gigs) {
            if (gigs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 80, color: Colors.grey.withOpacity(0.3)),
                    const SizedBox(height: 10),
                    const Text("No live gigs available."),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => ref.refresh(gigsProvider),
                      child: const Text("Refresh"),
                    )
                  ],
                ),
              );
            }
            
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: gigs.length,
              itemBuilder: (context, index) {
                return GigCard(gig: gigs[index]);
              },
            );
          },
        ),
      ),
    );
  }
}