import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// Model for Reading Session
class ReadingSession {
  final String bookTitle;
  final DateTime dateTime;
  final int durationMinutes;
  final String? notes;

  ReadingSession({
    required this.bookTitle,
    required this.dateTime,
    required this.durationMinutes,
    this.notes,
  });
}

// Provider managing list of reading sessions (replace with your real provider)
final sessionsProvider = Provider<List<ReadingSession>>((ref) {
  return [
    // Sample data
    ReadingSession(
      bookTitle: 'Sample Book 1',
      dateTime: DateTime.now().subtract(const Duration(days: 1)),
      durationMinutes: 30,
      notes: 'Interesting chapter on history.',
    ),
    ReadingSession(
      bookTitle: 'Sample Book 2',
      dateTime: DateTime.now().subtract(const Duration(days: 2)),
      durationMinutes: 45,
    ),
  ];
});

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  bool _isGenerating = false;

  Future<Uint8List> _generatePdf(List<ReadingSession> sessions) async {
    final pdf = pw.Document();

    final dateFormat = DateFormat.yMMMd().add_jm();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text('ReadFocus Reading History Report',
                style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
          ),
          pw.Text(
              'Generated on ${DateFormat.yMMMMd().add_jms().format(DateTime.now())}\n\n'),
          if (sessions.isEmpty)
            pw.Center(
              child: pw.Text('No reading sessions available.',
                  style: const pw.TextStyle(fontSize: 16)),
            )
          else
            pw.Table.fromTextArray(
              headers: [
                'Date & Time',
                'Book Title',
                'Duration',
                'Notes',
              ],
              data: sessions.map((s) {
                return [
                  dateFormat.format(s.dateTime),
                  s.bookTitle,
                  '${s.durationMinutes} min',
                  s.notes ?? '',
                ];
              }).toList(),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blueGrey800,
              ),
              cellAlignment: pw.Alignment.centerLeft,
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.blueGrey100,
              ),
              cellHeight: 25,
              columnWidths: {
                0: const pw.FlexColumnWidth(2),
                1: const pw.FlexColumnWidth(3),
                2: const pw.FlexColumnWidth(1),
                3: const pw.FlexColumnWidth(3),
              },
            ),
        ],
      ),
    );

    return pdf.save();
  }

  Future<void> _onExportPressed() async {
    setState(() {
      _isGenerating = true;
    });

    try {
      final sessions = ref.read(sessionsProvider);
      final pdfData = await _generatePdf(sessions);

      await Printing.sharePdf(bytes: pdfData, filename: 'reading_history.pdf');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to generate PDF: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Reading History'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: _isGenerating
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Generating PDF... Please wait'),
                  ],
                )
              : ElevatedButton.icon(
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('Export to PDF'),
                  onPressed: _onExportPressed,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(180, 48),
                  ),
                ),
        ),
      ),
    );
  }
}