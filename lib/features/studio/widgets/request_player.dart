import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/request_draft.dart';
import '../models/request_theme.dart';

/// The actual recipient experience. This same widget will be used
/// for the published link later, so preview = real thing.
class RequestPlayer extends StatefulWidget {
  final RequestDraft draft;
  final Uint8List? backgroundImageBytes;

  const RequestPlayer({
    super.key,
    required this.draft,
    this.backgroundImageBytes,
  });

  @override
  State<RequestPlayer> createState() => _RequestPlayerState();
}

class _RequestPlayerState extends State<RequestPlayer> {
  RequestChoice? selected;
  final Map<String, int> dodgeCounts = {};
  String? lastDodgeId;
  List<int> _dodgeRoute = [];
  final _random = math.Random();

  // Preplanned positions inside the stage.
  // x: 0 = left, 1 = right. y: 0 = top, 1 = bottom.
  static const _dodgePositions = <Offset>[
    Offset(0.00, 0.00), // 0 top-left
    Offset(1.00, 0.00), // 1 top-right
    Offset(0.00, 0.45), // 2 middle-left
    Offset(1.00, 0.45), // 3 middle-right
    Offset(0.00, 1.00), // 4 bottom-left
    Offset(1.00, 1.00), // 5 bottom-right
    Offset(0.50, 0.00), // 6 top-centre
    Offset(0.50, 1.00), // 7 bottom-centre
    Offset(0.15, 0.75), // 8 lower-left
    Offset(0.85, 0.75), // 9 lower-right
    Offset(0.12, 0.15), // 10 upper-left
    Offset(0.88, 0.15), // 11 upper-right
  ];

  // Each route is planned so consecutive positions are far apart.
  static const _dodgeRoutes = <List<int>>[
    [10, 3, 8, 1, 4, 9, 0, 5],
    [11, 2, 9, 0, 5, 8, 1, 4],
    [6, 4, 11, 8, 3, 0, 7, 1],
    [2, 11, 4, 6, 5, 10, 3, 0],
  ];

  @override
  void didUpdateWidget(RequestPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the creator edits/deletes the choice being previewed, go back.
    if (selected != null &&
        !widget.draft.choices.any((c) => c.id == selected!.id)) {
      selected = null;
    } else if (selected != null) {
      selected = widget.draft.choices.firstWhere((c) => c.id == selected!.id);
    }
  }

  Widget _background(RequestTheme theme) {
    final url = theme.backgroundImageUrl?.trim() ?? '';
    ImageProvider? image;
    if (widget.backgroundImageBytes != null) {
      image = MemoryImage(widget.backgroundImageBytes!);
    } else if (url.startsWith('https://') || url.startsWith('http://')) {
      image = NetworkImage(url);
    }

    if (theme.backgroundType == BackgroundType.image && image != null) {
      final fit = switch (theme.imageFit) {
        'contain' => BoxFit.contain,
        'fill' => BoxFit.fill,
        'fitWidth' => BoxFit.fitWidth,
        'fitHeight' => BoxFit.fitHeight,
        _ => BoxFit.cover,
      };

      Widget img = Image(
        image: image,
        fit: fit,
        alignment: Alignment(theme.imageAlignmentX, theme.imageAlignmentY),
        errorBuilder: (context, error, stackTrace) =>
            ColoredBox(color: theme.backgroundColor),
      );

      if (theme.zoom != 1) {
        img = Transform.scale(scale: theme.zoom, child: img);
      }
      if (theme.blur > 0) {
        img = ImageFiltered(
          imageFilter: ui.ImageFilter.blur(
            sigmaX: theme.blur,
            sigmaY: theme.blur,
          ),
          child: img,
        );
      }

      return Stack(
        children: [
          Positioned.fill(child: ClipRect(child: img)),
          Positioned.fill(
            child: ColoredBox(
              color: theme.overlay.withValues(
                alpha: theme.backgroundOverlayOpacity,
              ),
            ),
          ),
        ],
      );
    }

    if (theme.backgroundType == BackgroundType.gradient &&
        theme.gradient.length >= 2) {
      final rad = theme.gradientAngle * math.pi / 180;
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-math.cos(rad), -math.sin(rad)),
            end: Alignment(math.cos(rad), math.sin(rad)),
            colors: theme.gradient,
          ),
        ),
      );
    }

    return ColoredBox(color: theme.backgroundColor);
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final theme = draft.theme;

    return Stack(
      children: [
        Positioned.fill(child: _background(theme)),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Container(
                  padding: EdgeInsets.zero,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.transparent),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: selected == null
                        ? _askScreen(draft, theme)
                        : _reactionScreen(draft, theme, selected!),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _askScreen(RequestDraft draft, RequestTheme theme) {
    final choices = draft.choices.take(2).toList();

    String? dodgeText;
    if (lastDodgeId != null) {
      for (final c in choices) {
        final count = dodgeCounts[c.id] ?? 0;
        if (c.id == lastDodgeId && count > 0 && c.dodgeTexts.length >= count) {
          dodgeText = c.dodgeTexts[count - 1];
        }
      }
    }

    Widget pill(int i) {
      final choice = choices[i];
      final labelText = choice.label.isEmpty ? 'Choice ${i + 1}' : choice.label;
      const pillWidth = 132.0;
      return SizedBox(
        width: pillWidth,
        child: ElevatedButton(
          onPressed: () {
            final count = dodgeCounts[choice.id] ?? 0;
            if (i == 1 &&
                choice.dodgeTexts.isNotEmpty &&
                count < choice.dodgeTexts.length) {
              setState(() {
                dodgeCounts[choice.id] = count + 1;
                if (count == 0) {
                  _dodgeRoute =
                      _dodgeRoutes[_random.nextInt(_dodgeRoutes.length)];
                }
                lastDodgeId = choice.id;
              });
            } else {
              setState(() => selected = choice);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: i == 0 ? theme.accentColor : theme.surfaceColor,
            foregroundColor: i == 0
                ? Colors.white
                : theme.surfaceColor.computeLuminance() > 0.5
                ? const Color(0xFF17131F)
                : Colors.white,
            elevation: 6,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            minimumSize: const Size(132, 54),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            side: i == 0
                ? BorderSide.none
                : BorderSide(
                    color: theme.secondaryTextColor.withValues(alpha: 0.5),
                  ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          child: Text(labelText, textAlign: TextAlign.center, softWrap: true),
        ),
      );
    }

    return Column(
      key: const ValueKey('ask'),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (draft.senderName.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: theme.surfaceColor.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: theme.secondaryTextColor.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              'From ${draft.senderName}',
              style: TextStyle(
                color: theme.textColor.withValues(alpha: 0.85),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        const SizedBox(height: 26),
        Text(
          draft.request.isEmpty
              ? 'Your request will appear here.'
              : draft.request,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.textColor,
            fontSize: 36,
            height: 1.15,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Text(
            dodgeText ?? draft.message,
            key: ValueKey(dodgeText ?? draft.message),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: dodgeText != null
                  ? theme.accentColor
                  : theme.secondaryTextColor,
              fontSize: dodgeText != null ? 17 : 16,
              fontWeight: dodgeText != null
                  ? FontWeight.bold
                  : FontWeight.normal,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 44),
        if (choices.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) {
              final stageW = constraints.maxWidth;
              const stageH = 430.0;
              final widths = List<double>.filled(choices.length, 132.0);
              final heights = [
                for (final choice in choices)
                  ((choice.label.length / 14).ceil() * 20 + 34)
                      .clamp(54, 120)
                      .toDouble(),
              ];
              final btnW = 132.0;
              const startY = 130.0;

              Offset initialPos(int i) {
                if (i == 0) return Offset(stageW / 2 - widths[0] - 10, startY);
                if (i == 1) return Offset(stageW / 2 + 10, startY);
                // Extra choices: centered row below
                final extraIndex = i - 2;
                final extraCount = choices.length - 2;
                final totalW = extraCount * btnW + (extraCount - 1) * 12;
                return Offset(
                  (stageW - totalW) / 2 + extraIndex * (btnW + 12),
                  startY + 74,
                );
              }

              Offset posFor(int i) {
                final start = initialPos(i);
                final count = dodgeCounts[choices[i].id] ?? 0;
                if (i != 1 || count == 0 || _dodgeRoute.isEmpty) {
                  return start;
                }

                final routeIndex = (count - 1).clamp(0, _dodgeRoute.length - 1);
                final planned = _dodgePositions[_dodgeRoute[routeIndex]];

                return Offset(
                  planned.dx * (stageW - btnW),
                  planned.dy *
                      (stageH - (heights.length > 1 ? heights[1] : 54.0)),
                );
              }

              return SizedBox(
                height: stageH,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < choices.length; i++)
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutBack,
                        left: posFor(i).dx,
                        top: posFor(i).dy,
                        child: pill(i),
                      ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _reactionScreen(
    RequestDraft draft,
    RequestTheme theme,
    RequestChoice choice,
  ) {
    final isYes =
        draft.choices.isNotEmpty && draft.choices.first.id == choice.id;
    final totalDodges = dodgeCounts.values.fold<int>(0, (a, b) => a + b);
    final title = choice.reactionTitle.isEmpty
        ? choice.label
        : choice.reactionTitle;
    final message = choice.reactionMessage.isNotEmpty
        ? choice.reactionMessage
        : isYes
        ? 'Decision locked. No take-backs.'
        : 'You chased it down. Respect.';
    final onSurface = theme.surfaceColor.computeLuminance() > 0.5
        ? const Color(0xFF17131F)
        : Colors.white;
    final badgeText = isYes ? 'YES LOCKED IN' : 'NO FINALLY CAUGHT';
    final icon = isYes
        ? Icons.celebration_rounded
        : Icons.theater_comedy_rounded;

    return TweenAnimationBuilder<double>(
      key: ValueKey('reaction-${choice.id}'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.scale(scale: 0.85 + (0.15 * value), child: child),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: theme.accentColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badgeText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: 160,
            height: 160,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 6,
                  left: 18,
                  child: _dot(theme.accentColor, 12),
                ),
                Positioned(
                  top: 18,
                  right: 12,
                  child: _dot(theme.secondaryTextColor, 9),
                ),
                Positioned(
                  bottom: 14,
                  left: 8,
                  child: _dot(theme.secondaryTextColor, 8),
                ),
                Positioned(
                  bottom: 4,
                  right: 24,
                  child: _dot(theme.accentColor, 11),
                ),
                Container(
                  width: 116,
                  height: 116,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.surfaceColor.withValues(alpha: 0.75),
                    border: Border.all(
                      color: theme.accentColor.withValues(alpha: 0.55),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: theme.accentColor.withValues(alpha: 0.35),
                        blurRadius: 34,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(icon, color: theme.accentColor, size: 58),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: theme.textColor,
              fontSize: 34,
              height: 1.12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: theme.surfaceColor.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: theme.secondaryTextColor.withValues(alpha: 0.25),
              ),
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: onSurface, fontSize: 16, height: 1.45),
            ),
          ),
          if (totalDodges > 0) ...[
            const SizedBox(height: 16),
            Text(
              totalDodges == 1
                  ? 'The No button dodged 1 time before this ending.'
                  : 'The No button dodged $totalDodges times before this ending.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.textColor.withValues(alpha: 0.85),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: () => setState(() {
              selected = null;
              dodgeCounts.clear();
              lastDodgeId = null;
              _dodgeRoute = [];
            }),
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('Play again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.accentColor,
              foregroundColor: Colors.white,
              elevation: 6,
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.75),
      ),
    );
  }
}
