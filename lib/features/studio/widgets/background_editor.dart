import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../models/request_theme.dart';

class BackgroundEditor extends StatelessWidget {
  final RequestTheme theme;
  final ValueChanged<RequestTheme> onChanged;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;
  final TextEditingController imageUrlController;
  final VoidCallback onApplyImageUrl;
  final bool hasUploadedImage;

  const BackgroundEditor({
    super.key,
    required this.theme,
    required this.onChanged,
    required this.onPickImage,
    required this.onRemoveImage,
    required this.imageUrlController,
    required this.onApplyImageUrl,
    required this.hasUploadedImage,
  });

  void _update(RequestTheme t) => onChanged(t);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<BackgroundType>(
          segments: const [
            ButtonSegment(
              value: BackgroundType.solid,
              icon: Icon(Icons.square_rounded),
              label: Text('Solid'),
            ),
            ButtonSegment(
              value: BackgroundType.gradient,
              icon: Icon(Icons.gradient_rounded),
              label: Text('Gradient'),
            ),
          ],
          selected: {
            theme.backgroundType == BackgroundType.image
                ? BackgroundType.gradient
                : theme.backgroundType,
          },
          onSelectionChanged: (s) {
            var t = theme.copyWith(backgroundType: s.first);
            if (s.first == BackgroundType.gradient &&
                t.gradientColors.length < 2) {
              t = t.copyWith(gradientColors: [t.background, t.accent]);
            }
            _update(t);
          },
        ),
        const SizedBox(height: 18),
        if (theme.backgroundType == BackgroundType.solid)
          ColorField(
            label: 'Background color',
            value: theme.background,
            onChanged: (c) => _update(theme.copyWith(background: c)),
          ),
        if (theme.backgroundType != BackgroundType.solid) ...[
          for (var i = 0; i < theme.gradientColors.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: ColorField(
                    label: 'Gradient color ${i + 1}',
                    value: theme.gradientColors[i],
                    onChanged: (c) {
                      final list = [...theme.gradientColors];
                      list[i] = c;
                      _update(theme.copyWith(gradientColors: list));
                    },
                  ),
                ),
                if (theme.gradientColors.length > 2)
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () {
                      final list = [...theme.gradientColors]..removeAt(i);
                      _update(theme.copyWith(gradientColors: list));
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          if (theme.gradientColors.length < 5)
            TextButton.icon(
              onPressed: () => _update(
                theme.copyWith(
                  gradientColors: [...theme.gradientColors, theme.accent],
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add gradient color'),
            ),
          _SliderRow(
            label: 'Gradient angle',
            valueText: '${theme.gradientAngle.round()} deg',
            value: theme.gradientAngle,
            min: 0,
            max: 360,
            onChanged: (v) => _update(theme.copyWith(gradientAngle: v)),
          ),
        ],
      ],
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final String valueText;
  final double value, min, max;
  final ValueChanged<double> onChanged;
  const _SliderRow({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Text(valueText, style: const TextStyle(color: muted)),
        ],
      ),
      Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        activeColor: purple,
        onChanged: onChanged,
      ),
    ],
  );
}

class ColorField extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  const ColorField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  String get _hex =>
      '#${(value & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final picked = await showDialog<int>(
          context: context,
          builder: (_) => _ColorPickerDialog(initial: value),
        );
        if (picked != null) onChanged(picked);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF353044)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Color(value),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: Colors.white24),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(_hex, style: const TextStyle(color: muted)),
            const SizedBox(width: 6),
            const Icon(Icons.colorize_rounded, size: 18, color: muted),
          ],
        ),
      ),
    );
  }
}

class _ColorPickerDialog extends StatefulWidget {
  final int initial;
  const _ColorPickerDialog({required this.initial});
  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late HSVColor hsv;
  late final TextEditingController hexController;

  @override
  void initState() {
    super.initState();
    hsv = HSVColor.fromColor(Color(widget.initial));
    hexController = TextEditingController(text: _hex(hsv.toColor()));
  }

  String _hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  void _set(HSVColor v) => setState(() {
    hsv = v;
    hexController.text = _hex(v.toColor());
  });

  @override
  void dispose() {
    hexController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = hsv.toColor();
    return AlertDialog(
      backgroundColor: panel,
      title: const Text('Pick a color'),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 72,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              const SizedBox(height: 14),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'EXAMPLE COLORS',
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  for (final c in const [
                    0xFF09090F,
                    0xFFFFFFFF,
                    0xFF9471FF,
                    0xFF6D4BD8,
                    0xFF36BDF5,
                    0xFF2563EB,
                    0xFF65D995,
                    0xFF16A34A,
                    0xFFFF8066,
                    0xFFEF4444,
                    0xFFF59E0B,
                    0xFFFACC15,
                    0xFFEC4899,
                    0xFFF9A8D4,
                    0xFF14B8A6,
                    0xFF0F766E,
                    0xFF7C3AED,
                    0xFF312E81,
                    0xFF78350F,
                    0xFFF4F2EE,
                    0xFF1F2937,
                    0xFF6B7280,
                    0xFF0B3A5C,
                    0xFF7A2E2E,
                  ])
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _set(HSVColor.fromColor(Color(c))),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Color(c),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: color.toARGB32() == c
                                ? Colors.white
                                : Colors.white24,
                            width: color.toARGB32() == c ? 2.5 : 1,
                          ),
                        ),
                        child: color.toARGB32() == c
                            ? const Icon(
                                Icons.check,
                                size: 18,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _pickerSlider(
                'Hue',
                hsv.hue,
                0,
                360,
                (v) => _set(hsv.withHue(v)),
              ),
              _pickerSlider(
                'Saturation',
                hsv.saturation,
                0,
                1,
                (v) => _set(hsv.withSaturation(v)),
              ),
              _pickerSlider(
                'Brightness',
                hsv.value,
                0,
                1,
                (v) => _set(hsv.withValue(v)),
              ),
              TextField(
                controller: hexController,
                decoration: const InputDecoration(
                  labelText: 'Hex',
                  hintText: '#9471FF',
                ),
                onSubmitted: (text) {
                  final clean = text.trim().replaceAll('#', '');
                  final parsed = int.tryParse(clean, radix: 16);
                  if (parsed != null && clean.length == 6) {
                    _set(HSVColor.fromColor(Color(0xFF000000 | parsed)));
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, color.toARGB32()),
          child: const Text('Use color'),
        ),
      ],
    );
  }

  Widget _pickerSlider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(width: 86, child: Text(label)),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            activeColor: purple,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
