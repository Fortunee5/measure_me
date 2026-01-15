import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/features/gigs/data/gig_repository.dart';
import 'package:measure_me/features/gigs/presentation/widgets/gig_card.dart';

final myPostedGigsProvider = FutureProvider.autoDispose((ref) => ref.read(gigRepositoryProvider).getMyPostedGigs());

class MyGigsScreen extends ConsumerWidget {
  const MyGigsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color darkTeal = Color(0xFF00695C);
    
    final gigsAsync = ref.watch(myPostedGigsProvider);

    return Scaffold(
      // AppBar with NO Title, just for layout
      appBar: AppBar(
        toolbarHeight: 0, // Hides the toolbar part (Title)
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: gigsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("Error: $e")),
        data: (myGigs) {
          // Filter MY gigs into categories
          final liveGigs = myGigs.where((g) => g.isLive).toList();
          final archivedGigs = myGigs.where((g) => g.isArchived).toList();
          final acceptedGigs = myGigs.where((g) => g.isAccepted || g.isCompleted).toList();

          return DefaultTabController(
            length: 3,
            child: Column(
              children: [
                // Clean Tab Bar
                Container(
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
                  ),
                  child: const TabBar(
                    labelColor: darkTeal,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: darkTeal,
                    tabs: [
                      Tab(text: 'Live'),
                      Tab(text: 'Archive'),
                      Tab(text: 'Accepted'),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _GigsList(gigs: liveGigs, type: "Live"),
                      _GigsList(gigs: archivedGigs, type: "Archived"),
                      _GigsList(gigs: acceptedGigs, type: "Accepted"),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GigsList extends StatelessWidget {
  final List<MeasurementModel> gigs;
  final String type;

  const _GigsList({required this.gigs, required this.type});

  @override
  Widget build(BuildContext context) {
    if (gigs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open, size: 80, color: Colors.grey.withOpacity(0.3)),
            const SizedBox(height: 20),
            Text('No $type gigs found', style: const TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: gigs.length,
      itemBuilder: (context, index) {
        return GigCard(gig: gigs[index], isMyGig: true);
      },
    );
  }
}