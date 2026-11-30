import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../../../config/assets.dart';
import '../../../domain/models/fixed/sketch_composition.dart';

/// [SketchComposition]의 레이어별 파츠 이미지를 오프스크린 캔버스에 합성해 PNG 바이트로 렌더링하는 렌더러 클래스입니다.
class SketchImageRenderer {
  const SketchImageRenderer();

  /// [composition]에 정의된 파츠를 순서대로 합성해 지정된 크기([width] x [height])의 PNG 이미지 바이트를 반환합니다. (렌더링된 파츠가 없으면 [Assets.sampleSketch]로 폴백)
  Future<Uint8List?> renderSketch({
    required SketchComposition composition,
    double width = 512,
    double height = 512,
  }) async {
    final ordered = composition.orderedParts;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder, Rect.fromLTWH(0, 0, width, height));
    var drawnAny = false;

    for (final part in ordered) {
      try {
        final byteData = await rootBundle.load(part.assetPath);
        final codec = await ui.instantiateImageCodec(
          byteData.buffer.asUint8List(),
        );
        final frame = await codec.getNextFrame();
        final image = frame.image;
        final sourceRect = Rect.fromLTWH(
          0,
          0,
          image.width.toDouble(),
          image.height.toDouble(),
        );
        final destinationRect = Rect.fromLTWH(0, 0, width, height);

        final basePaint = ui.Paint()..isAntiAlias = true;
        if (part.supportsTint &&
            composition.tintColors.containsKey(part.slot)) {
          final tintColorValue = composition.tintColors[part.slot]!;
          final tintPaint = ui.Paint()
            ..isAntiAlias = true
            ..colorFilter = ui.ColorFilter.mode(
              ui.Color(tintColorValue),
              ui.BlendMode.color,
            );

          // 알파 채널이 없는 색상 블렌딩 시 투명 영역이 채워지지 않도록 별도 레이어에서 dstIn 마스킹을 수행합니다.
          canvas.saveLayer(destinationRect, basePaint);

          canvas.drawImageRect(image, sourceRect, destinationRect, tintPaint);

          final maskPaint = ui.Paint()
            ..isAntiAlias = true
            ..blendMode = ui.BlendMode.dstIn;
          canvas.drawImageRect(image, sourceRect, destinationRect, maskPaint);

          canvas.restore();
        } else {
          canvas.drawImageRect(image, sourceRect, destinationRect, basePaint);
        }
        drawnAny = true;
      } catch (_) {
        // 아직 추가되지 않은 에셋이나 로드 실패 파일은 무시하고 안전하게 진행
      }
    }
    if (!drawnAny) {
      try {
        final fallbackData = await rootBundle.load(Assets.sampleSketch);
        return fallbackData.buffer.asUint8List();
      } catch (_) {
        return null;
      }
    }
    final picture = recorder.endRecording();
    final renderedImage = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await renderedImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    return byteData?.buffer.asUint8List();
  }
}
