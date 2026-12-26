import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

class ButtonCustomizer extends StatelessWidget {
  final TextEditingController yesController;
  final TextEditingController noController;
  final VoidCallback onChanged;

  const ButtonCustomizer({
    super.key,
    required this.yesController,
    required this.noController,
    required this.onChanged,
  });

  Widget _field(String label, TextEditingController c, Color dot) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(width: 8, height: 8,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
            const SizedBox(width: 7),
            Text(label,
                style: const TextStyle(
                    color: muted, fontSize: 11, letterSpacing: 1.4,
                    fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 8),
          TextField(
            controller: c,
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field('YES BUTTON', yesController, const Color(0xFF65D995)),
        const SizedBox(width: 14),
        _field('NO BUTTON', noController, const Color(0xFFFF8066)),
      ],
    );
  }
}