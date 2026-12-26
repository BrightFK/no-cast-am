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
                        : _reactionScreen(theme, selected!),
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
                color: theme.secondaryTextColor,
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

  Widget _reactionScreen(RequestTheme theme, RequestChoice choice) {
    return Column(
      key: ValueKey('reaction-${choice.id}'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.theater_comedy_rounded, color: theme.accentColor, size: 56),
        const SizedBox(height: 20),
        Text(
          choice.reactionTitle.isEmpty ? choice.label : choice.reactionTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.textColor,
            fontSize: 28,
            height: 1.15,
            fontWeight: FontWeight.w900,
          ),
        ),
        if (choice.reactionMessage.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            choice.reactionMessage,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: theme.secondaryTextColor,
              fontSize: 16,
              height: 1.4,
            ),
          ),
        ],
        const SizedBox(height: 28),
        TextButton.icon(
          onPressed: () => setState(() {
            selected = null;
            dodgeCounts.clear();
            lastDodgeId = null;
            _dodgeRoute = [];
          }),
          icon: Icon(Icons.arrow_back_rounded, color: theme.secondaryTextColor),
          label: Text(
            'Back',
            style: TextStyle(color: theme.secondaryTextColor),
          ),
        ),
      ],
    );
  }
}
