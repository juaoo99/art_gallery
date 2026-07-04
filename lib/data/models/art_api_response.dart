class ArtApiResponse {
  final Pagination pagination;
  final List<ArtworkModel> data;
  final ArtConfig config;

  ArtApiResponse({
    required this.pagination,
    required this.data,
    required this.config,
  });

factory ArtApiResponse.fromJson(Map<String, dynamic> json) {
    return ArtApiResponse(
      pagination: json['pagination'] != null 
          ? Pagination.fromJson(json['pagination'])
          : Pagination(total: 0, limit: 0, offset: 0, totalPages: 0, currentPage: 1),
      
      data: (json['data'] as List? ?? [])
          .map((item) => ArtworkModel.fromJson(item))
          .toList(),
          
      config: json['config'] != null 
      ? ArtConfig.fromJson(json['config']) 
      : ArtConfig(iiifUrl: 'https://www.artic.edu/iiif/2'),
    );
  }
}

class Pagination {
  final int total;
  final int limit;
  final int offset;
  final int totalPages;
  final int currentPage;

  Pagination({
    required this.total,
    required this.limit,
    required this.offset,
    required this.totalPages,
    required this.currentPage,
  });

factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: (json['total'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
      offset: (json['offset'] as num?)?.toInt() ?? 0,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 0,
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
    );
  }
}

class ArtConfig {
  final String iiifUrl;

  ArtConfig({required this.iiifUrl});

  factory ArtConfig.fromJson(Map<String, dynamic> json) {
    return ArtConfig(
      iiifUrl: json['iiif_url'] ?? 'https://www.artic.edu/iiif/2',
    );
  }
}

class ArtworkModel {
final int id;
  final String title;
  final String dateDisplay;
  final String? artistTitle;
  final String? artistDisplay;
  final String mediumDisplay;
  final String dimensions;
  final String? imageId;
  final ArtworkThumbnail? thumbnail;
  final String? classificationTitle;
  final List<String> categoryTitles;
  final String place_of_origin;
  final String? description; // Alterado para String? para aceitar nulos da API com segurança
  final String inscriptions;

  ArtworkModel({
    required this.id,
    required this.title,
    required this.dateDisplay,
    this.artistTitle,
    this.artistDisplay,
    required this.mediumDisplay,
    required this.dimensions,
    this.imageId,
    this.thumbnail,
    this.classificationTitle,
    required this.place_of_origin,
    this.description, // Removido o required daqui
    required this.categoryTitles,
    required this.inscriptions,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'dateDisplay': dateDisplay,
      'artistTitle': artistTitle,
      'artist_display': artistDisplay,
      'date_display': dateDisplay,
      'place_of_origin': place_of_origin,
      'description': description,
      'dimensions': dimensions,
      'medium_display': mediumDisplay,
      'inscriptions': inscriptions,
      'categoryTitles': categoryTitles,
    };
  }

    factory ArtworkModel.fromJson(Map<String, dynamic> json) {

    return ArtworkModel(
        id: json['id'] ?? 0,
        title: json['title'] ?? 'Obra Sem Título',
        dateDisplay: json['date_display'] ?? 'Data desconhecida',
        artistTitle: json['artist_title'],
        artistDisplay: json['artist_display'],
        mediumDisplay: json['medium_display'] ?? 'Material não especificado',
        dimensions: json['dimensions'] ?? '',
        imageId: json['image_id'],
        thumbnail: json['thumbnail'] != null 
            ? ArtworkThumbnail.fromJson(json['thumbnail'] as Map<String, dynamic>) 
            : null,
        classificationTitle: json['classification_title'],
        categoryTitles: List<String>.from(json['category_titles'] ?? []),
        place_of_origin: json['place_of_origin'] ?? 'Desconhecido',
        description: json['description'], // Se você adicionar na URL, este campo deixará de ser null
        inscriptions: json['inscriptions'] ?? 'Sem inscrições',
      );
  }

  String? imageUrl(String baseIiifUrl) {
    if (imageId == null || imageId!.trim().isEmpty) return null;

    // Em vez de usar o servidor IIIF complexo que joga 403, 
    // acessamos o cluster direto de imagens flat do museu.
    return 'https://www.artic.edu/iiif/2/${imageId!.trim()}/full/200,/0/default.jpg';
  }
}

class ArtworkThumbnail {
  final String lqip; // Base64 para placeholder blur
  final int width;
  final int height;
  final String? altText;

  ArtworkThumbnail({
    required this.lqip,
    required this.width,
    required this.height,
    this.altText,
  });

  factory ArtworkThumbnail.fromJson(Map<String, dynamic> json) {
    return ArtworkThumbnail(
      lqip: json['lqip'] ?? '',
      width: json['width'] ?? 100,
      height: json['height'] ?? 100,
      altText: json['alt_text'],
    );
  }
}