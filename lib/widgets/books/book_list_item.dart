import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/book.dart';

class BookListItem extends StatelessWidget {
  final Book book;
  final int totalReadingMinutes;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const BookListItem({
    Key? key,
    required this.book,
    required this.totalReadingMinutes,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  double get progress {
    if (book.totalPages == 0) return 0;
    final pagesReadEstimated = totalReadingMinutes / 1; // Assume 1 min per page for example
    return (pagesReadEstimated / book.totalPages).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final progressPercent = (progress * 100).toInt();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              height: 40,
              child: BarChart(
                BarChartData(
                  maxY: 1,
                  minY: 0,
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(show: false),
                  gridData: FlGridData(show: false),
                  barGroups: [
                    BarChartGroupData(
                      x: 0,
                      barRods: [
                        BarChartRodData(
                          toY: progress,
                          color: Theme.of(context).primaryColor,
                          width: 12,
                          borderRadius: BorderRadius.circular(6),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: 1,
                            color: Colors.grey.shade300,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    book.author,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total pages: ${book.totalPages}',
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  Text(
                    'Reading progress: $progressPercent%',
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: onEdit,
              tooltip: 'Edit book',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: onDelete,
              tooltip: 'Delete book',
              color: Colors.redAccent,
            ),
          ],
        ),
      ),
    );
  }
}
