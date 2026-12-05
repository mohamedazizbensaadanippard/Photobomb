import 'photo.dart';

/// PagePhotos de l'API (pagination).
class PagePhotos {
  const PagePhotos({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
  });

  final List<Photo> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  factory PagePhotos.fromJson(Map<String, dynamic> json) => PagePhotos(
        content: (json['content'] as List<dynamic>? ?? [])
            .map((e) => Photo.fromJson(e as Map<String, dynamic>))
            .toList(),
        page: (json['page'] as num?)?.toInt() ?? 0,
        size: (json['size'] as num?)?.toInt() ?? 0,
        totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
        totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      );
}
