import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

class RequestForm extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController requestController;
  final TextEditingController messageController;
  final VoidCallback onChanged;

  const RequestForm({
    super.key,
    required this.nameController,
    required this.requestController,
    required this.messageController,
    required this.onChanged,
  });

  Widget _field(String label, String hint, TextEditingController c,
      {int lines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: muted, fontSize: 11, letterSpacing: 1.4,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: c,
          maxLines: lines,
          onChanged: (_) => onChanged(),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: muted),
            filled: true,
            fillColor: panel2,
            contentPadding: const EdgeInsets.all(16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: purple, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field('YOUR NAME', 'e.g. Bright', nameController),
        const SizedBox(height: 18),
        _field('YOUR REQUEST', 'What do you want to ask?', requestController),
        const SizedBox(height: 18),
        _field('MESSAGE', 'Add a message for them...', messageController,
            lines: 3),
      ],
    );
  }
}