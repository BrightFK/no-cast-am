import 'package:flutter/material.dart';

enum BackgroundType { solid, gradient, image }

class RequestTheme {
  final String id;
  final String name;
  final int background;
  final int surface;
  final int accent;
  final int text;
  final int secondaryText;
  final double cornerRadius;
  final bool darkMode;
  final String? backgroundImageUrl;
  final double backgroundOverlayOpacity;

  // Background Studio
  final BackgroundType backgroundType;
  final List<int> gradientColors;
  final double gradientAngle;
  final int overlayColor;
  final double blur;
  final double brightness;
  final double zoom;
  final double imageAlignmentX;
  final double imageAlignmentY;
  final String imageFit;

  const RequestTheme({
    required this.id,
    required this.name,
    required this.background,
    required this.surface,
    required this.accent,
    required this.text,
    required this.secondaryText,
    this.cornerRadius = 18,
    this.darkMode = true,
    this.backgroundImageUrl,
    this.backgroundOverlayOpacity = 0.35,
    this.backgroundType = BackgroundType.solid,
    this.gradientColors = const [],
    this.gradientAngle = 135,
    this.overlayColor = 0xFF000000,
    this.blur = 0,
    this.brightness = 1,
    this.zoom = 1,
    this.imageAlignmentX = 0,
    this.imageAlignmentY = 0,
    this.imageFit = 'cover',
  });

  Color get backgroundColor => Color(background);
  Color get surfaceColor => Color(surface);
  Color get accentColor => Color(accent);
  Color get textColor => Color(text);
  Color get secondaryTextColor => Color(secondaryText);
  Color get overlay => Color(overlayColor);
  List<Color> get gradient => gradientColors.map(Color.new).toList();

  RequestTheme copyWith({
    String? id,
    String? name,
    int? background,
    int? surface,
    int? accent,
    int? text,
    int? secondaryText,
    double? cornerRadius,
    bool? darkMode,
    String? backgroundImageUrl,
    bool clearBackgroundImage = false,
    double? backgroundOverlayOpacity,
    BackgroundType? backgroundType,
    List<int>? gradientColors,
    double? gradientAngle,
    int? overlayColor,
    double? blur,
    double? brightness,
    double? zoom,
    double? imageAlignmentX,
    double? imageAlignmentY,
    String? imageFit,
  }) {
    return RequestTheme(
      id: id ?? this.id,
      name: name ?? this.name,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      accent: accent ?? this.accent,
      text: text ?? this.text,
      secondaryText: secondaryText ?? this.secondaryText,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      darkMode: darkMode ?? this.darkMode,
      backgroundImageUrl: clearBackgroundImage
          ? null
          : backgroundImageUrl ?? this.backgroundImageUrl,
      backgroundOverlayOpacity:
          backgroundOverlayOpacity ?? this.backgroundOverlayOpacity,
      backgroundType: backgroundType ?? this.backgroundType,
      gradientColors: gradientColors ?? this.gradientColors,
      gradientAngle: gradientAngle ?? this.gradientAngle,
      overlayColor: overlayColor ?? this.overlayColor,
      blur: blur ?? this.blur,
      brightness: brightness ?? this.brightness,
      zoom: zoom ?? this.zoom,
      imageAlignmentX: imageAlignmentX ?? this.imageAlignmentX,
      imageAlignmentY: imageAlignmentY ?? this.imageAlignmentY,
      imageFit: imageFit ?? this.imageFit,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'background': background,
    'surface': surface,
    'accent': accent,
    'text': text,
    'secondaryText': secondaryText,
    'cornerRadius': cornerRadius,
    'darkMode': darkMode,
    'backgroundImageUrl': backgroundImageUrl,
    'backgroundOverlayOpacity': backgroundOverlayOpacity,
    'backgroundType': backgroundType.name,
    'gradientColors': gradientColors,
    'gradientAngle': gradientAngle,
    'overlayColor': overlayColor,
    'blur': blur,
    'brightness': brightness,
    'zoom': zoom,
    'imageAlignmentX': imageAlignmentX,
    'imageAlignmentY': imageAlignmentY,
    'imageFit': imageFit,
  };

  factory RequestTheme.fromJson(Map<String, dynamic> json) {
    return RequestTheme(
      id: json['id'],
      name: json['name'],
      background: json['background'],
      surface: json['surface'],
      accent: json['accent'],
      text: json['text'],
      secondaryText: json['secondaryText'],
      cornerRadius: (json['cornerRadius'] as num?)?.toDouble() ?? 18,
      darkMode: json['darkMode'] ?? true,
      backgroundImageUrl: json['backgroundImageUrl'],
      backgroundOverlayOpacity:
          (json['backgroundOverlayOpacity'] as num?)?.toDouble() ?? 0.35,
      backgroundType: BackgroundType.values.firstWhere(
        (e) => e.name == json['backgroundType'],
        orElse: () => json['backgroundImageUrl'] != null
            ? BackgroundType.image
            : BackgroundType.solid,
      ),
      gradientColors: (json['gradientColors'] as List?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      gradientAngle: (json['gradientAngle'] as num?)?.toDouble() ?? 135,
      overlayColor: json['overlayColor'] ?? 0xFF000000,
      blur: (json['blur'] as num?)?.toDouble() ?? 0,
      brightness: (json['brightness'] as num?)?.toDouble() ?? 1,
      zoom: (json['zoom'] as num?)?.toDouble() ?? 1,
      imageAlignmentX: (json['imageAlignmentX'] as num?)?.toDouble() ?? 0,
      imageAlignmentY: (json['imageAlignmentY'] as num?)?.toDouble() ?? 0,
      imageFit: json['imageFit'] ?? 'cover',
    );
  }

  static const List<RequestTheme> presets = [
    RequestTheme(
      id: 'midnight', name: 'Midnight',
      background: 0xFF09090F, surface: 0xFF191827,
      accent: 0xFF9471FF, text: 0xFFFFFFFF,
      secondaryText: 0xFF9291A5,
      backgroundType: BackgroundType.gradient,
      gradientColors: [0xFF09090F, 0xFF241447],
    ),
    RequestTheme(
      id: 'ocean', name: 'Ocean Blue',
      background: 0xFF071521, surface: 0xFF102B40,
      accent: 0xFF36BDF5, text: 0xFFFFFFFF,
      secondaryText: 0xFFA8C4D8,
      backgroundType: BackgroundType.gradient,
      gradientColors: [0xFF071521, 0xFF0B3A5C],
    ),
    RequestTheme(
      id: 'sunset', name: 'Sunset',
      background: 0xFF21100F, surface: 0xFF38201D,
      accent: 0xFFFF8066, text: 0xFFFFFFFF,
      secondaryText: 0xFFD9ACA2,
      backgroundType: BackgroundType.gradient,
      gradientColors: [0xFF21100F, 0xFF7A2E2E],
    ),
    RequestTheme(
      id: 'forest', name: 'Forest',
      background: 0xFF0B1912, surface: 0xFF172A1E,
      accent: 0xFF65D995, text: 0xFFFFFFFF,
      secondaryText: 0xFFA5C4AD,
      backgroundType: BackgroundType.gradient,
      gradientColors: [0xFF0B1912, 0xFF1E4D33],
    ),
    RequestTheme(
      id: 'minimal', name: 'Minimal Light',
      background: 0xFFF4F2EE, surface: 0xFFFFFFFF,
      accent: 0xFF6553C7, text: 0xFF20202A,
      secondaryText: 0xFF777481,
      darkMode: false,
    ),
  ];
}