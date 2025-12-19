import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Placeholder providers (replace with your actual providers)
final greetingProvider = Provider<String>((ref) {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good Morning';
  if (hour < 18) return 'Good Afternoon';
  return 'Good Evening';
});

// Example aggregated reading stats provider
final readingStatsProvider = Provider<ReadingStats>((ref) {
  // Fixed data (replace with dynamic data logic)
  return ReadingStats(
    totalReadingTimeMinutes: 1234,
    sessionsCount: 45,
    favoriteBookTitle: 'The Great Gatsby',
  );
});

class ReadingStats {
  final int totalReadingTimeMinutes;
  final int sessionsCount;
  final String favoriteBookTitle;

  ReadingStats({
    required this.totalReadingTimeMinutes,
    required this.sessionsCount,
    required this.favoriteBookTitle,
  });
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  String _formatReadingTime(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  Widget _buildStatCard(String label, String value, IconData icon, BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Row(
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color.withOpacity(0.7))),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color)),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationTile(
      {required BuildContext context,
      required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              Text(label, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final greeting = ref.watch(greetingProvider);
    final stats = ref.watch(readingStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('ReadFocus'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$greeting,',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Keep up your reading streak!',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey[700]),
            ),
            const SizedBox(height: 12),
            _buildStatCard(
              'Total Reading Time',
              _formatReadingTime(stats.totalReadingTimeMinutes),
              Icons.timer,
              context,
            ),
            const SizedBox(height: 8),
            _buildStatCard(
              'Sessions Completed',
              stats.sessionsCount.toString(),
              Icons.history,
              context,
            ),
            const SizedBox(height: 8),
            _buildStatCard(
              'Favorite Book',
              stats.favoriteBookTitle,
              Icons.book,
              context,
            ),
            const SizedBox(height: 18),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _buildNavigationTile(
                    context: context,
                    icon: Icons.timer,
                    label: 'Timer',
                    onTap: () {
                      Navigator.pushNamed(context, '/timer');
                    },
                  ),
                  _buildNavigationTile(
                    context: context,
                    icon: Icons.menu_book,
                    label: 'Books',
                    onTap: () {
                      Navigator.pushNamed(context, '/books');
                    },
                  ),
                  _buildNavigationTile(
                    context: context,
                    icon: Icons.history,
                    label: 'History',
                    onTap: () {
                      Navigator.pushNamed(context, '/history');
                    },
                  ),
                  _buildNavigationTile(
                    context: context,
                    icon: Icons.picture_as_pdf,
                    label: 'Export',
                    onTap: () {
                      Navigator.pushNamed(context, '/export');
                    },
                  ),
                  _buildNavigationTile(
                    context: context,
                    icon: Icons.settings,
                    label: 'Settings',
                    onTap: () {
                      Navigator.pushNamed(context, '/settings');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}