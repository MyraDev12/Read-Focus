import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/reading_session.dart';

class SessionListItem extends StatelessWidget {
  final ReadingSession session;
  final String bookTitle;
  final VoidCallback onDelete;

  const SessionListItem({
    Key? key,
    required this.session,
    required this.bookTitle,
    required this.onDelete,
  }) : super(key: key);

  String get formattedDate {
    try {
      return DateFormat.yMMMEd().format(session.dateTime.toLocal());
    } catch (_) {
      return session.dateTime.toLocal().toIso8601String();
    }
  }

  String get notesPreview {
    if (session.notes.isEmpty) return '-';
    if (session.notes.length <= 40) return session.notes;
    return '${session.notes.substring(0, 40)}...';
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(session.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        color: Colors.redAccent,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formattedDate,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    'Duration: ${session.durationMinutes} min',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Book: $bookTitle',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (session.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Notes: $notesPreview',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
