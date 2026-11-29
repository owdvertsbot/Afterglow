import 'dart:io';

import 'package:afterglow/app/showcase/showcase_artwork.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

bool _fontsLoaded = false;

/// Loads Afterglow's bundled variable OFL sans-serif & monospace fonts
/// (*Plus Jakarta Sans* and *JetBrains Mono*) plus Flutter's `MaterialIcons`
/// into the test engine so Golden snapshots render genuine typography and icons.
Future<void> loadAfterglowTestFonts() async {
  if (_fontsLoaded) {
    return;
  }

  await _registerFontFamily('PlusJakartaSans', const <String>[
    'assets/fonts/PlusJakartaSans/PlusJakartaSans-Variable.ttf',
    'assets/fonts/PlusJakartaSans/PlusJakartaSans-Italic-Variable.ttf',
  ]);
  await _registerFontFamily('JetBrainsMono', const <String>[
    'assets/fonts/JetBrainsMono/JetBrainsMono-Variable.ttf',
    'assets/fonts/JetBrainsMono/JetBrainsMono-Italic-Variable.ttf',
  ]);

  final File materialIconsFile = _findMaterialIconsFont();
  if (materialIconsFile.existsSync()) {
    final String iconFamily = Icons.bookmark_rounded.fontPackage != null
        ? 'packages/${Icons.bookmark_rounded.fontPackage}/${Icons.bookmark_rounded.fontFamily}'
        : (Icons.bookmark_rounded.fontFamily ?? 'MaterialIcons');
    await _registerFontFamily(iconFamily, <String>[materialIconsFile.path]);
  }

  _fontsLoaded = true;
}

Future<void> _registerFontFamily(String family, List<String> paths) async {
  final FontLoader loader = FontLoader(family);
  for (final String path in paths) {
    final File file = File(path);
    if (!file.existsSync()) {
      throw StateError('Missing required font asset for tests: $path');
    }
    final Uint8List bytes = await file.readAsBytes();
    loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

File _findMaterialIconsFont() {
  final String? flutterRoot = Platform.environment['FLUTTER_ROOT'];
  final List<String> candidates = <String>[
    if (flutterRoot != null)
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    '/opt/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ];
  for (final String candidate in candidates) {
    final File f = File(candidate);
    if (f.existsSync()) {
      return f;
    }
  }
  return File(candidates.last);
}

/// Decodes all bundled showcase posters/backdrops and mounted [ResizeImage]
/// providers inside `runAsync` so Golden tests capture crisp decoded photography.
Future<void> precacheShowcaseArtwork(
  WidgetTester tester,
  BuildContext context,
) async {
  final Set<ImageProvider<Object>> providers = <ImageProvider<Object>>{
    for (final String asset in ShowcaseArtwork.allAssetPaths) AssetImage(asset),
    for (final Image img in tester.widgetList<Image>(find.byType(Image)))
      img.image,
  };
  await tester.runAsync(() async {
    for (final ImageProvider<Object> provider in providers) {
      await precacheImage(provider, context);
    }
  });
}
