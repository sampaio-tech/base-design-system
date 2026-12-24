import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

bool _loadedMedium = false;

TextStyle primaryActionStyle(BuildContext context, TextStyle standard) {
  if (_loadedMedium || Theme.of(context).brightness != Brightness.dark) {
    return standard;
  }
  final compact = standard.fontSize == 17;
  return standard.copyWith(
    fontFamily: 'Inter',
    fontWeight: FontWeight.bold,
    fontSize: compact ? 15.6 : 16.4,
    letterSpacing: .4,
    height: 1.3,
  );
}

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
      if (family == 'UberMoveText-Medium') _loadedMedium = true;
    }
  }
}
