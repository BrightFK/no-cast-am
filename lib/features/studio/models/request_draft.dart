import 'request_theme.dart';

class RequestChoice {
  final String id;
  final String label;
  final String reactionTitle;
  final String reactionMessage;
  final List<String> dodgeTexts;

  const RequestChoice({
    required this.id,
    required this.label,
    this.reactionTitle = '',
    this.reactionMessage = '',
    this.dodgeTexts = const [],
  });

  RequestChoice copyWith({
    String? label,
    String? reactionTitle,
    String? reactionMessage,
    List<String>? dodgeTexts,
  }) {
    return RequestChoice(
      id: id,
      label: label ?? this.label,
      reactionTitle: reactionTitle ?? this.reactionTitle,
      reactionMessage: reactionMessage ?? this.reactionMessage,
      dodgeTexts: dodgeTexts ?? this.dodgeTexts,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'reactionTitle': reactionTitle,
    'reactionMessage': reactionMessage,
    'dodgeTexts': dodgeTexts,
  };

  factory RequestChoice.fromJson(Map<String, dynamic> json) {
    return RequestChoice(
      id: json['id'] ?? '',
      label: json['label'] ?? '',
      reactionTitle: json['reactionTitle'] ?? '',
      reactionMessage: json['reactionMessage'] ?? '',
      dodgeTexts:
          (json['dodgeTexts'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
    );
  }

  static const List<RequestChoice> defaults = [
    RequestChoice(
      id: 'yes',
      label: 'YES!',
      reactionTitle: 'E don cast! You don agree!',
      reactionMessage:
          'No take-backs. Screenshot don already save for evidence.',
    ),
    RequestChoice(
      id: 'no',
      label: 'No',
      reactionTitle: 'Ah. E pain me small.',
      reactionMessage: 'No wahala. I go just dey here dey look ceiling.',
      dodgeTexts: [
        'Wait first. You sure?',
        'Ah ah. Try again, maybe na mistake.',
        'The button sef no gree.',
        'You dey really chase rejection like this?',
        'Okay last chance. Think am well.',
      ],
    ),
  ];
}

class RequestDraft {
  final String senderName;
  final String request;
  final String message;
  final List<RequestChoice> choices;
  final RequestTheme theme;

  const RequestDraft({
    required this.senderName,
    required this.request,
    required this.message,
    required this.choices,
    required this.theme,
  });

  Map<String, dynamic> toJson() => {
    'senderName': senderName,
    'request': request,
    'message': message,
    'choices': choices.map((c) => c.toJson()).toList(),
    'theme': theme.toJson(),
  };

  factory RequestDraft.fromJson(Map<String, dynamic> json) {
    final rawChoices = json['choices'] as List?;
    return RequestDraft(
      senderName: json['senderName'] ?? '',
      request: json['request'] ?? '',
      message: json['message'] ?? '',
      choices: rawChoices != null
          ? rawChoices
                .map(
                  (e) => RequestChoice.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : [
              RequestChoice(id: 'yes', label: json['yesLabel'] ?? 'YES!'),
              RequestChoice(id: 'no', label: json['noLabel'] ?? 'No'),
            ],
      theme: RequestTheme.fromJson(
        Map<String, dynamic>.from(json['theme'] ?? {}),
      ),
    );
  }
}
