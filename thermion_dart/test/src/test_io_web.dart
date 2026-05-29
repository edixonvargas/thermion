import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:thermion_dart/thermion_dart.dart' show Backend;
import 'package:thermion_dart/src/bindings/src/thermion_dart_js_interop.g.dart'
    show NativeLibrary;

export 'dart:typed_data';

/// On web the JS-interop bindings must be pointed at the emscripten module
/// (loaded onto `globalThis.thermion_dart` by the host page) before use. The
/// host page exposes `globalThis.__thermionReady`, a promise that resolves once
/// the module is instantiated; we wait for (and on) it before binding.
Future<void> initTestBindings() async {
  var ready = globalContext['__thermionReady'];
  // The host page sets the promise during body parse; the compiled test may
  // reach here first, so poll briefly for it to appear.
  for (var i = 0; ready == null && i < 2000; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
    ready = globalContext['__thermionReady'];
  }
  if (ready != null) {
    await (ready as JSPromise).toDart;
  }
  NativeLibrary.initBindings("thermion_dart");
}

/// WebGL is the only backend available in the browser.
Backend get defaultTestBackend => Backend.OPENGL;

bool get platformIsWindows => false;
bool get platformIsLinux => false;
bool get isWeb => true;
String get currentDirPath => ".";

/// Assets are served over HTTP and fetched relative to the page URL.
Future<Uint8List> loadResourceBytes(String uri) async {
  if (uri.startsWith("file://")) {
    throw UnsupportedError("file:// URIs are not supported on web: $uri");
  }
  final response = await http.get(Uri.parse(uri));
  return response.bodyBytes;
}

Uint8List readFileBytesSync(String path) => throw UnsupportedError(
    "Synchronous file reads are not supported on web: $path. "
    "Use loadResourceBytes (async, HTTP-backed) instead.");

/// No filesystem on web. Captured output / goldens are handled out-of-band.
void writeFileBytesSync(String path, Uint8List bytes) {}

void createDirSync(String path) {}

/// Returns a dummy file URI. The package-root path is only used to derive
/// filesystem locations for assets/output, which are unused on web (assets are
/// fetched over HTTP, output is dropped). Must be a `file:` URI so callers can
/// safely invoke `.toFilePath()`.
Uri findPackageRoot(String packageName) => Uri.file("/");
