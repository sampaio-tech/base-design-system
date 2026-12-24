import 'package:flutter/services.dart';

Future<void> loadJourneyFonts() async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  final assets = manifest.listAssets();
  for (final family in const [
    'UberMove-Bold',
    'UberMoveText-Medium',
    'UberMoveText-Regular',
    'UberMoveText-Bold',
  ]) {
    final path = 'assets/fonts/$family.ttf';
    if (assets.contains(path)) {
      final loader = FontLoader(family)..addFont(rootBundle.load(path));
      await loader.load();
    }
  }
}
