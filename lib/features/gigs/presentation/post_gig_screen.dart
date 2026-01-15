import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/features/gigs/presentation/widgets/gig_form_dialog.dart';
import 'dart:math' as math;

class PostGigScreen extends StatelessWidget {
  const PostGigScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.post_add, size: 100, color: Colors.grey),
            const SizedBox(height: 20),
            const Text(
              "Post a Gig Now",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.secondaryGreen),
            ),
            const SizedBox(height: 10),
            const Text(
              "Click the button to start",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            
            // Arrow pointing South-East (towards FAB)
            Transform.rotate(
              angle: -math.pi / 4, 
              child: const Icon(Icons.arrow_forward, size: 60, color: AppTheme.secondaryGreen),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
             .move(begin: const Offset(-5, -5), end: const Offset(5, 5), duration: 1000.ms),
          ],
        ),
      ),
      // FAB Moved up to avoid bottom nav overlap completely
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90, right: 20),
        child: SizedBox(
          width: 70,
          height: 70,
          child: FloatingActionButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const GigFormDialog(),
              );
            },
            backgroundColor: AppTheme.secondaryGreen,
            elevation: 10,
            shape: const CircleBorder(),
            child: const Icon(Icons.add, size: 40, color: Colors.black),
          ),
        ),
      ),
    );
  }
}