import 'dart:convert';
import 'dart:io';

import 'package:dhap_flutter_project/core/config/api_config.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/remote/authenticated_client.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;
import 'package:mime/mime.dart' show lookupMimeType, defaultMagicNumbersMaxLength;

/// Uploads proof media to `POST /files/upload` (multipart, key `file`,
/// ≤ 10MB, image/* or video/*). Returns the public URL used inside
/// `proofs[].mediaPaths`.
class FileApiService {
  final http.Client _client;

  FileApiService({http.Client? client})
      : _client = client ?? AuthenticatedClient();

  Future<String> upload(String filePath) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.filesUpload}');
    final request = http.MultipartRequest('POST', uri);

    try {
      request.files.add(await http.MultipartFile.fromPath(
        'file',
        filePath,
        // http defaults the part to application/octet-stream, which the
        // server rejects with 415. Resolve a real image/* or video/* type
        // from the extension, falling back to the file's magic bytes.
        contentType: _mediaTypeFor(filePath),
      ));
    } on FileSystemException {
      throw ApiException('Could not read file: $filePath');
    }

    http.Response response;
    try {
      final streamed = await _client.send(request);
      response = await http.Response.fromStream(streamed);
    } on SocketException {
      throw const ApiException('Cannot reach server. Is the backend running?');
    } on http.ClientException {
      throw const ApiException('Cannot reach server. Is the backend running?');
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final url = (decoded['url'] ?? '') as String;
      if (url.isNotEmpty) return url;
    }

    switch (response.statusCode) {
      case 400:
        throw const ApiException('Upload failed: the file was empty.',
            statusCode: 400);
      case 415:
        throw const ApiException(
            'Unsupported file type. Use an image or video.',
            statusCode: 415);
      default:
        throw ApiException(
            'Upload failed (${response.statusCode}). Please try again.',
            statusCode: response.statusCode);
    }
  }

  /// Resolves the multipart content type for [filePath] from its extension,
  /// then from the file's leading magic bytes when the extension is unknown
  /// (e.g. a gallery file the native layer saved with a generic `.jpg` name).
  MediaType _mediaTypeFor(String filePath) {
    List<int>? header;
    try {
      final raf = File(filePath).openSync();
      try {
        header = raf.readSync(defaultMagicNumbersMaxLength);
      } finally {
        raf.closeSync();
      }
    } on FileSystemException {
      header = null;
    }

    final mime = lookupMimeType(filePath, headerBytes: header);
    if (mime == null) return MediaType('application', 'octet-stream');
    final parts = mime.split('/');
    return MediaType(parts[0], parts.length > 1 ? parts[1] : 'octet-stream');
  }
}
