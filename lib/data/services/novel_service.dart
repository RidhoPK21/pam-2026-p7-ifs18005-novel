// lib/data/services/novel_service.dart

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/novel_model.dart';
import '../models/api_response_model.dart';
import '../../core/constants/api_constants.dart';

class NovelService {
  NovelService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<ApiResponse<List<NovelModel>>> getNovels({String search = ''}) async {
    // Pastikan ApiConstants.novels sudah didefinisikan di file api_constants.dart
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.novels}')
        .replace(queryParameters: search.isNotEmpty ? {'search': search} : null);

    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final dataMap = body['data'] as Map<String, dynamic>;
      // Kunci disesuaikan dengan response backend untuk novel
      final List<dynamic> jsonList = dataMap['novels'] as List<dynamic>;
      final novels = jsonList
          .map((e) => NovelModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Berhasil.',
        data: novels,
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  Future<ApiResponse<NovelModel>> getNovelById(String id) async {
    // Pastikan ApiConstants.novelById(id) sudah didefinisikan
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.novelById(id)}');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final dataMap = body['data'] as Map<String, dynamic>;
      final novel = NovelModel.fromJson(dataMap['novel'] as Map<String, dynamic>);
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Berhasil.',
        data: novel,
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  // POST /novels — multipart/form-data
  // Mobile : gunakan imageFile (File)
  // Web    : gunakan imageBytes (Uint8List)
  Future<ApiResponse<String>> createNovel({
    required String nama,
    required String deskripsi,
    required String genre,
    required String karakterUtama,
    required String penulis,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.novels}');

    final request = http.MultipartRequest('POST', uri)
      ..fields['nama'] = nama
      ..fields['deskripsi'] = deskripsi
      ..fields['genre'] = genre
      ..fields['karakterUtama'] = karakterUtama
      ..fields['penulis'] = penulis;

    if (kIsWeb && imageBytes != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'file', imageBytes, filename: imageFilename,
      ));
    } else if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 201 || response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final dataMap = body['data'] as Map<String, dynamic>;
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Novel berhasil ditambahkan.',
        data: dataMap['novelId'] as String,
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  // PUT /novels/:id — multipart/form-data
  // file opsional: jika null di keduanya, server pertahankan gambar lama
  Future<ApiResponse<void>> updateNovel({
    required String id,
    required String nama,
    required String deskripsi,
    required String genre,
    required String karakterUtama,
    required String penulis,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.novelById(id)}');

    final request = http.MultipartRequest('PUT', uri)
      ..fields['nama'] = nama
      ..fields['deskripsi'] = deskripsi
      ..fields['genre'] = genre
      ..fields['karakterUtama'] = karakterUtama
      ..fields['penulis'] = penulis;

    if (kIsWeb && imageBytes != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'file', imageBytes, filename: imageFilename,
      ));
    } else if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return ApiResponse(
        success: true,
        message: body['message'] as String? ?? 'Novel berhasil diperbarui.',
      );
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  Future<ApiResponse<void>> deleteNovel(String id) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.novelById(id)}');
    final response = await _client.delete(uri);

    if (response.statusCode == 200 || response.statusCode == 204) {
      return const ApiResponse(success: true, message: 'Novel berhasil dihapus.');
    }

    return ApiResponse(success: false, message: _parseErrorMessage(response));
  }

  String _parseErrorMessage(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return body['message'] as String? ?? 'Gagal. Kode: ${response.statusCode}';
    } catch (_) {
      return 'Gagal. Kode: ${response.statusCode}';
    }
  }

  void dispose() => _client.close();
}