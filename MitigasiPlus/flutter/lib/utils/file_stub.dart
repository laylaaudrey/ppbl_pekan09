// Stub file for dart:io File class on web
// This file is used when dart:io is not available (web platform)
// This stub is never actually used because we check kIsWeb before using File
import 'dart:typed_data';

// This class is never instantiated on web because we use Image.memory instead
class File {
  final String path;
  
  File(this.path);
  
  Future<Uint8List> readAsBytes() async {
    throw UnsupportedError('File.readAsBytes is not supported on web');
  }
}

