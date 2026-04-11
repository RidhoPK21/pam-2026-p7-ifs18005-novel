// lib/data/services/novel_repository.dart

import 'dart:io';
import 'dart:typed_data';
import '../models/novel_model.dart';
import '../models/api_response_model.dart';
import 'novel_service.dart';

class NovelRepository {
  NovelRepository({NovelService? service})
      : _service = service ?? NovelService();

  final NovelService _service;

  Future<ApiResponse<List<NovelModel>>> getNovels({String search = ''}) async {
    try {
      return await _service.getNovels(search: search);
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<NovelModel>> getNovelById(String id) async {
    try {
      return await _service.getNovelById(id);
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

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
    try {
      return await _service.createNovel(
        nama: nama,
        deskripsi: deskripsi,
        genre: genre,
        karakterUtama: karakterUtama,
        penulis: penulis,
        imageFile: imageFile,
        imageBytes: imageBytes,
        imageFilename: imageFilename,
      );
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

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
    try {
      return await _service.updateNovel(
        id: id,
        nama: nama,
        deskripsi: deskripsi,
        genre: genre,
        karakterUtama: karakterUtama,
        penulis: penulis,
        imageFile: imageFile,
        imageBytes: imageBytes,
        imageFilename: imageFilename,
      );
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }

  Future<ApiResponse<void>> deleteNovel(String id) async {
    try {
      return await _service.deleteNovel(id);
    } catch (e) {
      return ApiResponse(success: false, message: 'Terjadi kesalahan jaringan: $e');
    }
  }
}