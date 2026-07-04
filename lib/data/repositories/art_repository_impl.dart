import '../api/art_remote_data_source.dart';
import '../models/art_api_response.dart';

class ArtRepositoryImpl {
  final ArtRemoteDataSource remoteDataSource;

  ArtRepositoryImpl({required this.remoteDataSource});

  Future<ArtApiResponse> getInitialArtworks() async {
    return await remoteDataSource.fetchArtworks(page: 2, limit: 100);
  }

  Future<ArtworkModel> getArtworkDetails(int id) async {
    final data = await remoteDataSource.fetchArtworkById(id);
    return ArtworkModel.fromJson(data);
  }

  Future<ArtApiResponse> searchArtworks(String query) async {
  return await remoteDataSource.searchArtworks(query);
}

  Future<ArtApiResponse> getMoreArtworks(int nextPage) async {
    return await remoteDataSource.fetchArtworks(page: nextPage, limit: 100);
  }
}