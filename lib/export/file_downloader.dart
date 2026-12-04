import 'file_downloader_stub.dart' if (dart.library.js_interop) 'file_downloader_web.dart' as impl;

/// Downloads [content] as a file named [filename] on Flutter Web.
/// Returns true if a browser download was triggered, false on non-web platforms.
bool downloadTextFile(String filename, String content) => impl.downloadTextFile(filename, content);
