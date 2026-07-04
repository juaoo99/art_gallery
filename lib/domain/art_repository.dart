import '../../data/models/art_api_response.dart';

abstract class ArtRepository {
  Future<ArtApiResponse> getInitialArtworks();

  Future<ArtworkModel> getArtworkDetails(int id);
  
  Future<ArtApiResponse> searchArtworks(String query);
}

