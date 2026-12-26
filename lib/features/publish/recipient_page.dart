import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../home/presentation/home_page.dart';
import '../studio/models/request_draft.dart';
import '../studio/widgets/request_player.dart';

class RecipientPage extends StatelessWidget {
  final RequestDraft draft;

  const RecipientPage({super.key, required this.draft});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          Positioned.fill(child: RequestPlayer(draft: draft)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 14,
            child: Center(
              child: TextButton.icon(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomePage()),
                    (_) => false,
                  );
                },
                icon: const Icon(Icons.bolt_rounded, size: 16),
                label: const Text('Make your own with NoCastAm'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.black.withValues(alpha: 0.28),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
