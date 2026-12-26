import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../models/request_draft.dart';
import 'request_player.dart';

enum PreviewDevice {
  smallPhone('Small phone', 360, 740, Icons.phone_android_rounded),
  phone('Phone', 390, 844, Icons.smartphone_rounded),
  tablet('Tablet', 820, 1180, Icons.tablet_rounded),
  desktop('Desktop', 1280, 800, Icons.desktop_windows_rounded);

  final String label;
  final double width;
  final double height;
  final IconData icon;
  const PreviewDevice(this.label, this.width, this.height, this.icon);

  String get sizeLabel => '${width.round()} x ${height.round()}';
}

/// Renders the player at the device's exact logical size,
/// then scales it down to fit the available space.
class LivePreview extends StatelessWidget {
  final RequestDraft draft;
  final Uint8List? backgroundImageBytes;
  final PreviewDevice device;

  const LivePreview({
    super.key,
    required this.draft,
    this.backgroundImageBytes,
    this.device = PreviewDevice.phone,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : maxW * device.height / device.width;
        final scaleW = maxW / device.width;
        final scaleH = maxH / device.height;
        final scale = scaleW < scaleH ? scaleW : scaleH;

        return Center(
          child: Container(
            width: device.width * scale,
            height: device.height * scale,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                  device == PreviewDevice.desktop ? 14 : 28),
              border: Border.all(color: borderColor, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                  device == PreviewDevice.desktop ? 12 : 26),
              child: FittedBox(
                fit: BoxFit.fill,
                child: SizedBox(
                  width: device.width,
                  height: device.height,
                  child: RequestPlayer(
                    draft: draft,
                    backgroundImageBytes: backgroundImageBytes,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}