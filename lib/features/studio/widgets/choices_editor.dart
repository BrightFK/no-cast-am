import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../models/request_draft.dart';

class ChoicesEditor extends StatelessWidget {
  final List<RequestChoice> choices;
  final ValueChanged<List<RequestChoice>> onChanged;

  const ChoicesEditor({
    super.key,
    required this.choices,
    required this.onChanged,
  });

  void _update(int i, RequestChoice c) {
    final list = [...choices.take(2)];
    list[i] = c;
    onChanged(list);
  }

  Widget _field(
    String fieldKey,
    String label,
    String value,
    ValueChanged<String> onChanged, {
    int lines = 1,
  }) {
    return TextFormField(
      key: ValueKey(fieldKey),
      initialValue: value,
      maxLines: lines,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: muted),
        filled: true,
        fillColor: panel2,
        contentPadding: const EdgeInsets.all(14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: purple, width: 1.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < choices.length && i < 2; i++) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: panel2.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == 0 ? purple : borderColor,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      i == 0 ? 'Left button' : 'Right button',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: 14),
                _field(
                  '${choices[i].id}-label',
                  'Button label',
                  choices[i].label,
                  (v) => _update(i, choices[i].copyWith(label: v)),
                ),
                const SizedBox(height: 12),
                _field(
                  '${choices[i].id}-title',
                  'When tapped, show title',
                  choices[i].reactionTitle,
                  (v) => _update(i, choices[i].copyWith(reactionTitle: v)),
                ),
                const SizedBox(height: 12),
                _field(
                  '${choices[i].id}-message',
                  'When tapped, show message',
                  choices[i].reactionMessage,
                  (v) => _update(i, choices[i].copyWith(reactionMessage: v)),
                  lines: 2,
                ),
                const SizedBox(height: 8),
                if (i == 0)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'Na the main button be this. E no dey dodge.',
                      style: TextStyle(color: muted, fontSize: 13),
                    ),
                  )
                else
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'This button go dodge',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Button go dodge before e finally gree. You fit choose how many times, and program every step.',
                    ),
                    value: choices[i].dodgeTexts.isNotEmpty,
                    onChanged: (on) => _update(
                      i,
                      choices[i].copyWith(
                        dodgeTexts: on
                            ? const [
                                'Wait first. You sure?',
                                'Ah ah. Try again, maybe na mistake.',
                                'The button sef no gree.',
                                'You dey really chase rejection like this?',
                                'Okay last chance. Think am well.',
                              ]
                            : const [],
                      ),
                    ),
                  ),
                if (choices[i].dodgeTexts.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  const Text(
                    'How many times e go dodge?',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'After ${choices[i].dodgeTexts.length} dodge${choices[i].dodgeTexts.length == 1 ? '' : 's'}, the next tap go finally land.',
                    style: const TextStyle(color: muted, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var n = 1; n <= 8; n++)
                        ChoiceChip(
                          label: Text('$n'),
                          selected: choices[i].dodgeTexts.length == n,
                          onSelected: (_) {
                            const fillers = [
                              'Wait first. You sure?',
                              'Ah ah. Try again, maybe na mistake.',
                              'The button sef no gree.',
                              'You dey really chase rejection like this?',
                              'Okay last chance. Think am well.',
                              'You still dey chase am?',
                              'This button get stamina pass you.',
                              'Alright, you don try. One more.',
                            ];
                            final current = choices[i].dodgeTexts;
                            final resized = List<String>.generate(
                              n,
                              (d) => d < current.length
                                  ? current[d]
                                  : fillers[d % fillers.length],
                            );
                            _update(
                              i,
                              choices[i].copyWith(dodgeTexts: resized),
                            );
                          },
                        ),
                    ],
                  ),
                  for (var d = 0; d < choices[i].dodgeTexts.length; d++) ...[
                    const SizedBox(height: 10),
                    _field(
                      '${choices[i].id}-dodge-$d',
                      'Dodge ${d + 1} text',
                      choices[i].dodgeTexts[d],
                      (v) {
                        final list = [...choices[i].dodgeTexts];
                        list[d] = v;
                        _update(i, choices[i].copyWith(dodgeTexts: list));
                      },
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}
