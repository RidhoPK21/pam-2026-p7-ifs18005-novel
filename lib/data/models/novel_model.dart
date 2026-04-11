// lib/data/models/novel_model.dart
import '../../core/constants/api_constants.dart';
/// Model data untuk novel
/// Menggunakan immutable class (best practice Flutter/Dart)
class NovelModel {
  const NovelModel({
    this.id,
    required this.nama,
    this.gambar = '',
    this.pathGambar = '',
    required this.deskripsi,
    required this.genre,
    required this.karakterUtama,
    required this.penulis,
  });

  final String? id;
  final String nama;
  final String gambar;
  final String pathGambar;
  final String deskripsi;
  final String genre;
  final String karakterUtama;
  final String penulis;

  factory NovelModel.fromJson(Map<String, dynamic> json) {
    // PERBAIKAN: Coba baca 'id' ATAU 'novelId' (karena Ktor sering pakai novelId)
    final id = (json['id'] ?? json['novelId']) as String?;

    // Rakit URL gambar menggunakan id yang berhasil didapat
    final imageUrl = id != null
        ? '${ApiConstants.baseUrl}/novels/$id/image'
        : '';

    return NovelModel(
      id: id,
      nama: json['nama'] as String? ?? '',
      gambar: imageUrl,
      pathGambar: json['pathGambar'] as String? ?? '',
      deskripsi: json['deskripsi'] as String? ?? '',
      genre: json['genre'] as String? ?? '',
      karakterUtama: json['karakterUtama'] as String? ?? '',
      penulis: json['penulis'] as String? ?? '',
    );
  }

  NovelModel copyWith({
    String? id,
    String? nama,
    String? gambar,
    String? pathGambar,
    String? deskripsi,
    String? genre,
    String? karakterUtama,
    String? penulis,
  }) {
    return NovelModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      gambar: gambar ?? this.gambar,
      pathGambar: pathGambar ?? this.pathGambar,
      deskripsi: deskripsi ?? this.deskripsi,
      genre: genre ?? this.genre,
      karakterUtama: karakterUtama ?? this.karakterUtama,
      penulis: penulis ?? this.penulis,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is NovelModel &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'NovelModel(id: $id, nama: $nama, penulis: $penulis)';
}