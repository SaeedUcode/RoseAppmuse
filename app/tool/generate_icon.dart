// Monogram icon generator for first-build branding.
//
// Usage (run after `flutter create . --platforms=android,ios`):
//   dart run tool/generate_icon.dart --color=0xFF1976D2 --initials=AM
//
// Writes a rounded-square solid-color icon with centered initials as
// PNG files into the standard Android mipmap density folders:
//   android/app/src/main/res/mipmap-mdpi/ic_launcher.png   (48x48)
//   android/app/src/main/res/mipmap-hdpi/ic_launcher.png   (72x72)
//   android/app/src/main/res/mipmap-xhdpi/ic_launcher.png  (96x96)
//   android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png (144x144)
//   android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png(192x192)
//
// Uses only the `image` dev dependency (pure Dart, no platform tooling).
// Safe to re-run — overwrites existing PNGs idempotently.

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const _densities = {
  'mdpi': 48,
  'hdpi': 72,
  'xhdpi': 96,
  'xxhdpi': 144,
  'xxxhdpi': 192,
};

void main(List<String> args) {
  final opts = _parseArgs(args);
  final colorHex = opts['color'] ?? '0xFF1A1A1A';
  final initials = (opts['initials'] ?? 'A').substring(
    0,
    math.min(2, (opts['initials'] ?? 'A').length),
  );
  final outputRoot = opts['output'] ?? 'android/app/src/main/res';

  final bg = _parseHexColor(colorHex);
  final fg = _contrastColor(bg);

  for (final entry in _densities.entries) {
    final density = entry.key;
    final size = entry.value;
    final iconImage = _drawIcon(size, bg, fg, initials);
    final outDir = Directory('$outputRoot/mipmap-$density');
    outDir.createSync(recursive: true);
    final outFile = File('${outDir.path}/ic_launcher.png');
    outFile.writeAsBytesSync(img.encodePng(iconImage));
    stdout.writeln('wrote ${outFile.path} (${size}x${size})');
  }
}

img.Image _drawIcon(int size, img.ColorRgba8 bg, img.ColorRgba8 fg, String initials) {
  final image = img.Image(width: size, height: size, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  final radius = (size * 0.22).round();
  img.fillRect(
    image,
    x1: 0,
    y1: 0,
    x2: size - 1,
    y2: size - 1,
    color: bg,
    radius: radius,
  );
  final fontSize = (size * 0.45).round();
  final font = _pickFont(fontSize);
  if (font != null && initials.isNotEmpty) {
    final textWidth = _estimateTextWidth(font, initials);
    final textHeight = font.lineHeight;
    final tx = ((size - textWidth) / 2).round();
    final ty = ((size - textHeight) / 2).round();
    img.drawString(
      image,
      initials.toUpperCase(),
      font: font,
      x: tx,
      y: ty,
      color: fg,
    );
  }
  return image;
}

img.BitmapFont? _pickFont(int targetPx) {
  final fonts = <img.BitmapFont>[
    img.arial48,
    img.arial24,
    img.arial14,
  ];
  fonts.sort((a, b) =>
      (a.lineHeight - targetPx).abs().compareTo((b.lineHeight - targetPx).abs()));
  return fonts.isEmpty ? null : fonts.first;
}

int _estimateTextWidth(img.BitmapFont font, String text) {
  int width = 0;
  for (final rune in text.runes) {
    final glyph = font.characters[rune];
    if (glyph != null) {
      width += glyph.xAdvance;
    } else {
      width += font.base;
    }
  }
  return width;
}

img.ColorRgba8 _parseHexColor(String raw) {
  var s = raw.trim();
  if (s.startsWith('#')) s = s.substring(1);
  if (s.startsWith('0x') || s.startsWith('0X')) s = s.substring(2);
  if (s.length == 6) s = 'FF$s';
  if (s.length != 8) {
    throw ArgumentError('Expected hex color like #RRGGBB or 0xAARRGGBB, got: $raw');
  }
  final value = int.parse(s, radix: 16);
  final a = (value >> 24) & 0xFF;
  final r = (value >> 16) & 0xFF;
  final g = (value >> 8) & 0xFF;
  final b = value & 0xFF;
  return img.ColorRgba8(r, g, b, a);
}

img.ColorRgba8 _contrastColor(img.ColorRgba8 bg) {
  final luminance = (0.299 * bg.r + 0.587 * bg.g + 0.114 * bg.b) / 255;
  return luminance > 0.55
      ? img.ColorRgba8(20, 20, 20, 255)
      : img.ColorRgba8(255, 255, 255, 255);
}

Map<String, String> _parseArgs(List<String> args) {
  final map = <String, String>{};
  for (final arg in args) {
    if (!arg.startsWith('--')) continue;
    final stripped = arg.substring(2);
    final eqIdx = stripped.indexOf('=');
    if (eqIdx < 0) continue;
    map[stripped.substring(0, eqIdx)] = stripped.substring(eqIdx + 1);
  }
  return map;
}
