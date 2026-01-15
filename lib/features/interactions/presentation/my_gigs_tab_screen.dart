import 'package:flutter/material.dart';
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/features/gigs/presentation/my_posted_gigs_screen.dart';
import 'package:measure_me/features/interactions/presentation/my_gigs_screen.dart'; // From Section 5 (renamed/reused)

class MyGigsTabScreen extends StatelessWidget {
  const MyGigsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: Theme.of(context).appBarTheme.backgroundColor,
            child: const TabBar(
              indicatorColor: AppTheme.secondaryGreen,
              labelColor: AppTheme.secondaryGreen,
              unselectedLabelColor: Colors.grey,
              tabs: [
                Tab(text: 'My Posted Gigs'),
                Tab(text: 'My Applications'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [
                MyPostedGigsScreen(), // The screen from Module 2
                MyGigsScreen(), // The screen from Section 5 (List of what I applied to)
              ],
            ),
          ),
        ],
      ),
    );
  }
}