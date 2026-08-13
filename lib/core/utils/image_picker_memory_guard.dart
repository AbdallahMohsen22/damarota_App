import 'package:flutter/painting.dart';

Future<T?> runCameraPickerWithMemoryHeadroom<T>(
  Future<T?> Function() pick,
) async {
  PaintingBinding.instance.imageCache.clearLiveImages();
  await Future<void>.delayed(const Duration(milliseconds: 250));
  return pick();
}
