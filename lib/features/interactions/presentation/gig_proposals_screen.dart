import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/features/interactions/data/interaction_repository.dart';
import 'package:measure_me/features/interactions/presentation/chat_screen.dart';

// Provider family to get proposals for a specific ID
final gigProposalsProvider = FutureProvider.family.autoDispose<List<ApplicationModel>, String>(
  (ref, gigId) => ref.read(interactionRepositoryProvider).getProposalsForGig(gigId),
);

class GigProposalsScreen extends ConsumerWidget {
  final String gigId;
  final String gigTitle;

  const GigProposalsScreen({super.key, required this.gigId, required this.gigTitle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proposalsAsync = ref.watch(gigProposalsProvider(gigId));

    return Scaffold(
      appBar: AppBar(title: Text('Proposals: $gigTitle')),
      body: proposalsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('No proposals yet or Error: $e')),
        data: (proposals) {
          if (proposals.isEmpty) {
            return const Center(child: Text('No proposals received yet.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: proposals.length,
            itemBuilder: (context, index) {
              final prop = proposals[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Bid: \$${prop.proposedPrice}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.secondaryGreen)),
                          Text(prop.status, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(prop.note, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      if (prop.status == 'Pending')
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                   ref.read(interactionRepositoryProvider).reviewApplication(prop.id, false); // Decline
                                   ref.refresh(gigProposalsProvider(gigId));
                                },
                                child: const Text('Decline'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  await ref.read(interactionRepositoryProvider).reviewApplication(prop.id, true); // Accept
                                  // Refresh to show status change
                                  ref.refresh(gigProposalsProvider(gigId));
                                  if(context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Proposal Accepted! Chat enabled.')));
                                  }
                                },
                                child: const Text('Accept'),
                              ),
                            ),
                          ],
                        )
                      else if (prop.status == 'Approved')
                         SizedBox(
                           width: double.infinity,
                           child: ElevatedButton.icon(
                             icon: const Icon(Icons.chat),
                             label: const Text('Chat with Worker'),
                             onPressed: () {
                               Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen(targetName: 'Worker')));
                             },
                           ),
                         )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}