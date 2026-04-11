// lib/providers/novel_provider.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../data/models/novel_model.dart';
import '../data/services/novel_repository.dart'; // Pastikan Anda sudah membuat repository ini

enum NovelStatus { initial, loading, success, error }

class NovelProvider extends ChangeNotifier {
  NovelProvider({NovelRepository? repository})
      : _repository = repository ?? NovelRepository();

  final NovelRepository _repository;

  NovelStatus _status = NovelStatus.initial;
  List<NovelModel> _novels = [];
  NovelModel? _selectedNovel;
  String _errorMessage = '';
  String _searchQuery = '';

  NovelStatus get status => _status;
  NovelModel? get selectedNovel => _selectedNovel;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<NovelModel> get novels {
    if (_searchQuery.isEmpty) return List.unmodifiable(_novels);
    return _novels
        .where((n) => n.nama.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  Future<void> loadNovels() async {
    _setStatus(NovelStatus.loading);
    final result = await _repository.getNovels();
    if (result.success && result.data != null) {
      _novels = result.data!;
      _setStatus(NovelStatus.success);
    } else {
      _errorMessage = result.message;
      _setStatus(NovelStatus.error);
    }
  }

  Future<void> loadNovelById(String id) async {
    _setStatus(NovelStatus.loading);
    final result = await _repository.getNovelById(id);
    if (result.success && result.data != null) {
      _selectedNovel = result.data;
      _setStatus(NovelStatus.success);
    } else {
      _errorMessage = result.message;
      _setStatus(NovelStatus.error);
    }
  }

  // imageFile  → mobile (Android/iOS)
  // imageBytes → web
  Future<bool> addNovel({
    required String nama,
    required String deskripsi,
    required String genre,
    required String karakterUtama,
    required String penulis,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'image.jpg',
  }) async {
    _setStatus(NovelStatus.loading);
    final result = await _repository.createNovel(
      nama: nama,
      deskripsi: deskripsi,
      genre: genre,
      karakterUtama: karakterUtama,
      penulis: penulis,
      imageFile: imageFile,
      imageBytes: imageBytes,
      imageFilename: imageFilename,
    );
    if (result.success) {
      await loadNovels();
      return true;
    }
    _errorMessage = result.message;
    _setStatus(NovelStatus.error);
    return false;
  }

  // imageFile  → mobile (Android/iOS)
  // imageBytes → web
  // null di keduanya = server pertahankan gambar lama
  Future<bool> editNovel({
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
    _setStatus(NovelStatus.loading);
    final result = await _repository.updateNovel(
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
    if (result.success) {
      await loadNovelById(id);
      return true;
    }
    _errorMessage = result.message;
    _setStatus(NovelStatus.error);
    return false;
  }

  Future<bool> removeNovel(String id) async {
    _setStatus(NovelStatus.loading);
    final result = await _repository.deleteNovel(id);
    if (result.success) {
      _novels.removeWhere((n) => n.id == id);
      _setStatus(NovelStatus.success);
      return true;
    }
    _errorMessage = result.message;
    _setStatus(NovelStatus.error);
    return false;
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSelectedNovel() {
    _selectedNovel = null;
    notifyListeners();
  }

  void _setStatus(NovelStatus status) {
    _status = status;
    notifyListeners();
  }
}