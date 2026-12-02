import 'dart:convert';
import 'dart:io';

/// Builds the combined Rice Weight Manager Website + Flutter Web PWA into [outDir].
///
/// Usage:
///   dart run tool/build_site.dart [--base-href=/app/] [--out=build/site] [--skip-flutter-build]
Future<void> main(List<String> args) async {
  String baseHref = '/app/';
  String outDir = 'build/site';
  bool skipFlutterBuild = false;

  for (final arg in args) {
    if (arg.startsWith('--base-href=')) {
      baseHref = arg.substring('--base-href='.length);
    } else if (arg.startsWith('--out=')) {
      outDir = arg.substring('--out='.length);
    } else if (arg == '--skip-flutter-build') {
      skipFlutterBuild = true;
    }
  }

  if (!baseHref.startsWith('/')) baseHref = '/$baseHref';
  if (!baseHref.endsWith('/')) baseHref = '$baseHref/';

  if (!skipFlutterBuild) {
    stdout.writeln('Running: flutter build web --release --pwa-strategy=none --base-href=$baseHref');
    final result = await Process.run(
      Platform.isWindows ? 'flutter.bat' : 'flutter',
      [
        'build',
        'web',
        '--release',
        '--pwa-strategy=none',
        '--no-web-resources-cdn',
        '--base-href=$baseHref',
      ],
      runInShell: Platform.isWindows,
    );
    stdout.write(result.stdout);
    stderr.write(result.stderr);
    if (result.exitCode != 0) {
      exit(result.exitCode);
    }
  }

  final webBuildDir = Directory('build/web');
  final websiteSrcDir = Directory('website');
  if (!webBuildDir.existsSync()) {
    stderr.writeln('Error: build/web not found. Run without --skip-flutter-build.');
    exit(1);
  }
  if (!websiteSrcDir.existsSync()) {
    stderr.writeln('Error: website/ directory not found.');
    exit(1);
  }

  final targetDir = Directory(outDir);
  if (targetDir.existsSync()) {
    targetDir.deleteSync(recursive: true);
  }
  targetDir.createSync(recursive: true);

  // 1. Copy landing website files into <out>/
  _copyDirectory(websiteSrcDir, targetDir);

  // 2. Copy Flutter Web app into <out>/app/
  final appOutDir = Directory('${targetDir.path}${Platform.pathSeparator}app');
  _copyDirectory(webBuildDir, appOutDir);

  // 3. Configure <out>/app/index.html base href and share the unified root manifest & service worker.
  final appIndexFile = File('${appOutDir.path}${Platform.pathSeparator}index.html');
  var appHtml = appIndexFile.readAsStringSync();
  appHtml = appHtml
      .replaceFirst(RegExp(r'<base href="[^"]*">'), '<base href="$baseHref">')
      .replaceAll('href="manifest.json"', 'href="../manifest.json"')
      .replaceAll(
        '</body>',
        '''  <script>
    if ('serviceWorker' in navigator) {
      window.addEventListener('load', function () {
        navigator.serviceWorker.register('../sw.js', { scope: '../' }).catch(function () {});
      });
    }
  </script>
</body>''',
      );
  appIndexFile.writeAsStringSync(appHtml);

  // Ensure CanvasKit loads locally from /app/canvaskit/ so the Service Worker caches it offline.
  final bootstrapFile = File('${appOutDir.path}${Platform.pathSeparator}flutter_bootstrap.js');
  if (bootstrapFile.existsSync()) {
    var bootstrapJs = bootstrapFile.readAsStringSync();
    bootstrapJs = bootstrapJs.replaceAll(
      '_flutter.loader.load();',
      '_flutter.loader.load({config:{canvasKitBaseUrl:"canvaskit/"}});',
    );
    bootstrapFile.writeAsStringSync(bootstrapJs);
  }

  // 4. Collect core precache URLs (exclude .map/.symbols/unused alternate wasm variants).
  final precacheUrls = <String>[
    './',
    './index.html',
    './styles.css',
    './app.js',
    './manifest.json',
    './about.html',
    './privacy.html',
    './terms.html',
    './contact.html',
    './app/',
    './app/index.html',
  ];

  for (final entity in Directory('${targetDir.path}${Platform.pathSeparator}assets').listSync(recursive: true)) {
    if (entity is File) {
      final rel = _toWebRel(targetDir.path, entity.path);
      precacheUrls.add('./$rel');
    }
  }

  for (final entity in appOutDir.listSync(recursive: true)) {
    if (entity is! File) continue;
    final rel = _toWebRel(targetDir.path, entity.path);
    if (rel.endsWith('.map') || rel.endsWith('.symbols') || rel.endsWith('.last_build_id')) {
      continue;
    }
    if (rel == 'app/index.html' || rel == 'app/flutter_service_worker.js') {
      continue;
    }
    // Precache core JS/JSON/asset files; let sw.js runtime-cache the browser-selected CanvasKit WASM.
    if (rel.startsWith('app/canvaskit/') && rel.endsWith('.wasm')) {
      continue;
    }
    precacheUrls.add('./$rel');
  }

  final buildStamp = DateTime.now().toUtc().millisecondsSinceEpoch.toString();
  final swFile = File('${targetDir.path}${Platform.pathSeparator}sw.js');
  var swContent = swFile.readAsStringSync();
  swContent = swContent
      .replaceAll('__BUILD_VERSION__', buildStamp)
      .replaceAll('__PRECACHE_URLS__', const JsonEncoder.withIndent('  ').convert(precacheUrls));
  swFile.writeAsStringSync(swContent);

  // 5. Add .nojekyll for GitHub Pages.
  File('${targetDir.path}${Platform.pathSeparator}.nojekyll').writeAsStringSync('');

  stdout.writeln('Built combined Website + Flutter Web PWA at: ${targetDir.path}');
  stdout.writeln('Precached ${precacheUrls.length} core shell URLs (build $buildStamp).');
}

void _copyDirectory(Directory src, Directory dst) {
  if (!dst.existsSync()) {
    dst.createSync(recursive: true);
  }
  for (final entity in src.listSync(recursive: false)) {
    final name = entity.uri.pathSegments.where((s) => s.isNotEmpty).last;
    final newPath = '${dst.path}${Platform.pathSeparator}$name';
    if (entity is Directory) {
      _copyDirectory(entity, Directory(newPath));
    } else if (entity is File) {
      entity.copySync(newPath);
    }
  }
}

String _toWebRel(String rootPath, String filePath) {
  var rel = filePath.substring(rootPath.length).replaceAll('\\', '/');
  if (rel.startsWith('/')) rel = rel.substring(1);
  return rel;
}
