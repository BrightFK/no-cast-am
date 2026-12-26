import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../studio/models/request_templates.dart';
import '../../studio/presentation/studio_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _openStudio(BuildContext context, {RequestTemplate? template}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StudioPage(initialTemplate: template)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.75, -0.65),
                  radius: 1.15,
                  colors: [purple.withValues(alpha: 0.24), bg],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 48),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _topBar(context),
                      const SizedBox(height: 64),
                      _hero(context),
                      const SizedBox(height: 72),
                      _templates(context),
                      const SizedBox(height: 64),
                      _howItWorks(),
                      const SizedBox(height: 56),
                      const Center(
                        child: Text(
                          'NoCastAm - because rejection should at least be funny.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: muted, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: purple,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        const Text(
          'NoCastAm',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const Spacer(),
        TextButton(
          onPressed: () => _openStudio(context),
          child: const Text('Open Studio'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () => _openStudio(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: purple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          child: const Text(
            'Create free',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _hero(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: purple.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: purple.withValues(alpha: 0.35)),
          ),
          child: const Text(
            'THE DODGING BUTTON REQUEST BUILDER',
            style: TextStyle(
              color: purple,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Make "No" the\nhardest button\nto press.',
          style: TextStyle(
            fontSize: 58,
            height: 1.02,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Create a request, program every dodge, dress it up, '
          'then send it to somebody who was planning to reject you in peace.',
          style: TextStyle(color: muted, fontSize: 18, height: 1.55),
        ),
        const SizedBox(height: 30),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: () => _openStudio(context),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('Create a request'),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 19,
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () {
                final index = math.Random().nextInt(allRequestTemplates.length);
                _openStudio(context, template: allRequestTemplates[index]);
              },
              icon: const Icon(Icons.favorite_rounded),
              label: const Text('Try a random template'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: borderColor),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 19,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Wrap(
          spacing: 18,
          runSpacing: 10,
          children: [
            _HeroPoint('You control every dodge'),
            _HeroPoint('Live phone preview'),
            _HeroPoint('No coding needed'),
          ],
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 860) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              text,
              const SizedBox(height: 44),
              const Center(child: _PhonePreview()),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(flex: 6, child: text),
            const SizedBox(width: 56),
            const Expanded(flex: 5, child: Center(child: _PhonePreview())),
          ],
        );
      },
    );
  }

  Widget _templates(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'START WITH A TEMPLATE',
          style: TextStyle(
            color: purple,
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.6,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Pick your trap.',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Every word, dodge, reaction, color, and background is already filled. '
          'Tap one, edit anything, then make it yours.',
          style: TextStyle(color: muted, fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 28),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1020
                ? 3
                : constraints.maxWidth >= 640
                ? 2
                : 1;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: allRequestTemplates.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: columns == 1 ? 380 : 420,
              ),
              itemBuilder: (context, i) {
                final template = allRequestTemplates[i];
                return _TemplateCard(
                  template: template,
                  onTap: () => _openStudio(context, template: template),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _howItWorks() {
    const steps = [
      (
        Icons.edit_note_rounded,
        '1. Set the scene',
        'Write the request they were not expecting.',
      ),
      (
        Icons.directions_run_rounded,
        '2. Program the dodge',
        'Choose how many times No runs and what it says each time.',
      ),
      (
        Icons.ios_share_rounded,
        '3. Send the trap',
        'Share it and watch them chase rejection across the screen.',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = [
          for (final step in steps)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: panel.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(step.$1, color: purple, size: 26),
                  const SizedBox(height: 16),
                  Text(
                    step.$2,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    step.$3,
                    style: const TextStyle(color: muted, height: 1.45),
                  ),
                ],
              ),
            ),
        ];

        if (constraints.maxWidth < 760) {
          return Column(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                cards[i],
                if (i != cards.length - 1) const SizedBox(height: 14),
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              Expanded(child: cards[i]),
              if (i != cards.length - 1) const SizedBox(width: 14),
            ],
          ],
        );
      },
    );
  }
}

class _HeroPoint extends StatelessWidget {
  final String text;
  const _HeroPoint(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle_rounded, color: purple, size: 17),
        const SizedBox(width: 7),
        Text(text, style: const TextStyle(color: muted, fontSize: 14)),
      ],
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final RequestTemplate template;
  final VoidCallback onTap;

  const _TemplateCard({required this.template, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final draft = template.draft;
    final theme = draft.theme;
    final colors = theme.gradientColors.map(Color.new).toList();
    final left = draft.choices.first;
    final right = draft.choices[1];

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(template.icon, color: Colors.white, size: 22),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${right.dodgeTexts.length} dodges',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            Text(
              template.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              template.subtitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.82),
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '"${draft.request}"',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Flexible(
                  child: _MiniButton(
                    label: left.label,
                    background: theme.accentColor,
                    foreground: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                _MiniButton(
                  label: right.label,
                  background: theme.surfaceColor,
                  foreground: const Color(0xFF17131F),
                ),
                const Spacer(),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _MiniButton({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: foreground, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _PhonePreview extends StatelessWidget {
  const _PhonePreview();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.025,
      child: Container(
        width: 330,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF11101A),
          borderRadius: BorderRadius.circular(42),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          boxShadow: [
            BoxShadow(
              color: purple.withValues(alpha: 0.28),
              blurRadius: 60,
              offset: const Offset(0, 28),
            ),
          ],
        ),
        child: Container(
          height: 560,
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2B0A2E), Color(0xFF7B1746), Color(0xFFFF6B8A)],
            ),
            borderRadius: BorderRadius.circular(32),
          ),
          child: Stack(
            children: [
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'From Bright',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 34),
                  const Text(
                    'Will you go out\nwith me this\nSaturday?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Wait. Are you sure?\nThink about the food.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFFFD3DE),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
              const Positioned(
                left: 8,
                bottom: 92,
                child: _MiniButton(
                  label: 'Yes!',
                  background: Color(0xFFFF4D7D),
                  foreground: Colors.white,
                ),
              ),
              const Positioned(
                right: 0,
                top: 330,
                child: _MiniButton(
                  label: 'No',
                  background: Color(0xFFFFF1F5),
                  foreground: Color(0xFF35101F),
                ),
              ),
              const Positioned(
                right: 34,
                bottom: 34,
                child: Text(
                  'No is running...',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
