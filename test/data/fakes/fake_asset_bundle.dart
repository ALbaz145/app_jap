import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// In-memory [AssetBundle] that serves a fixed map of assets.
///
/// Missing keys fail the same way the platform bundle does, and every read is
/// counted so tests can assert caching behaviour.
class FakeAssetBundle extends AssetBundle {
  FakeAssetBundle(this.assets);

  final Map<String, String> assets;
  final List<String> reads = [];

  @override
  Future<ByteData> load(String key) async {
    reads.add(key);
    final content = assets[key];
    if (content == null) {
      throw FlutterError('Unable to load asset: $key');
    }
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(content)));
  }
}
