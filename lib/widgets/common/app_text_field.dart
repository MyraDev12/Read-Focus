import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextField extends StatelessWidget {
  final String label;
  final String? hintText;
  final TextEditingController controller;
  final String? errorText;
  final TextInputType keyboardType;
  final int? maxLines;
  final bool enabled;

  const AppTextField({
    Key? key,
    required this.label,
    this.hintText,
    required this.controller,
    this.errorText,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final baseStyle = GoogleFonts.inter(
      fontSize: 14,
      color: enabled ? Colors.black87 : Colors.grey,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: enabled ? Colors.grey.shade800 : Colors.grey,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          enabled: enabled,
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: baseStyle,
          decoration: InputDecoration(
            hintText: hintText,
            errorText: errorText,
          ),
        ),
      ],
    );
  }
}
