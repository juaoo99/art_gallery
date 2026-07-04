// lib/data/api/art_remote_data_source.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/art_api_response.dart';

class ArtRemoteDataSource {
  final http.Client client;

  ArtRemoteDataSource({required this.client});

  Future<ArtApiResponse> fetchArtworksOnBoarding({int page = 2, int limit = 100}) async {
    final url = Uri.parse(
      'https://api.artic.edu/api/v1/artworks/search'
      '?query[term][is_public_domain]=true'
      '&page=$page'
      '&limit=$limit'
      '&fields=id,title,image_id'
    );
    try {
      final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Accept': 'application/json'});
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonMap = jsonDecode(response.body);
        return ArtApiResponse.fromJson(jsonMap);
      } else {
        throw Exception('Falha ao carregar obras de arte: Status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro de conexão ou parseamento: $e');
    }
  }

    Future<Map<String, dynamic>> fetchArtworkById(int id) async {
      final url = Uri.parse('https://api.artic.edu/api/v1/artworks/$id');
      final response = await client.get(url);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded['data'] as Map<String, dynamic>;
      } else {
        throw Exception('Erro ao carregar detalhes da obra no servidor.');
      }
    }


    Future<ArtApiResponse> searchArtworks(String query, {int page = 1, int limit = 20}) async {
  if (query.trim().isEmpty) {
    return ArtApiResponse(
      pagination: Pagination(total: 0, limit: limit, offset: 0, totalPages: 0, currentPage: page),
      data: [],
      config: ArtConfig(iiifUrl: 'https://www.artic.edu/iiif/2'),
    );
  }

  final encodedQuery = Uri.encodeComponent(query);
  final url = Uri.parse(
    'https://api.artic.edu/api/v1/artworks/search'
    '?q=$encodedQuery'
    '&page=$page'
    '&limit=$limit'
    '&fields=id,title,image_id'
  );

  try {
    final response = await client.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonMap = jsonDecode(response.body);
      return ArtApiResponse.fromJson(jsonMap);
    } else {
      throw Exception('Falha ao pesquisar obras: Status ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Erro na requisição de pesquisa: $e');
  }
}

  Future<ArtApiResponse> fetchArtworks({int page = 2, int limit = 100}) async {
    final url = Uri.parse(
      'https://api.artic.edu/api/v1/artworks/search'
      '?query[term][is_public_domain]=true'
      '&page=$page'
      '&limit=$limit'
      '&fields=id,title,image_id'
    );
    try {
      print('==== [API REQUISIÇÃO] Buscando Artworks ====');
      print('URL utilizada: $url');

      final response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('==== [API RESPOSTA] Status Code: ${response.statusCode} ====');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonMap = jsonDecode(response.body);
        
        // Log para auditoria do formato retornado
        if (jsonMap['data'] != null && (jsonMap['data'] as List).isNotEmpty) {
          print('Formato do primeiro item em "data": ${jsonMap['data'][0]}');
        }

        return ArtApiResponse.fromJson(jsonMap);
      } else {
        print('❌ Erro na resposta da API: ${response.body}');
        throw Exception('Falha ao carregar obras de arte: Status ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      print('❌ [API ERRO EXCEÇÃO]: $e');
      print('Stacktrace: $stackTrace');
      throw Exception('Erro de conexão ou parseamento: $e');
    }
  }
}