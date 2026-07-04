import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../data/repositories/art_repository_impl.dart';  // Ajuste seus imports
import '../../data/models/art_api_response.dart';
import '../../core/constants/app_colors.dart';
import '../../data/api/art_remote_data_source.dart';

class DetailsScreen extends StatefulWidget {
  final int artworkId;
  final String baseUrl;

  const DetailsScreen({
    super.key,
    required this.artworkId,
    required this.baseUrl,
  });

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late final ArtRepositoryImpl _repository;
  late final Future<ArtworkModel> _futureDetails;

  @override
  void initState() {
    super.initState();
    _repository = ArtRepositoryImpl(
      remoteDataSource: ArtRemoteDataSource(client: http.Client()),
    );
   _futureDetails = _repository.getArtworkDetails(widget.artworkId);
  }

  String _parseHtmlString(String? htmlString) {
    if (htmlString == null) return 'No description available.';
    return htmlString
        .replaceAll('<p>', '')
        .replaceAll('</p>', '\n\n')
        .replaceAll('<strong>', '')
        .replaceAll('</strong>', '')
        .replaceAll(RegExp(r'<a[^>]*>|</a>'), '') // Remove tags de links se houver
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: FutureBuilder<ArtworkModel>(
        future: _futureDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          // 2. Estado de Erro
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Erro ao carregar detalhes.',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  TextButton(
                    onPressed: () => setState(() {}), // Tenta recarregar
                    child: const Text('Tentar Novamente'),
                  )
                ],
              ),
            );
          }

          final artwork = snapshot.data!;
          final imageUrl = artwork.imageUrl(widget.baseUrl);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: MediaQuery.of(context).size.height * 0.45,
                pinned: true,
                backgroundColor: AppColors.surface,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: AppColors.background,
                    child: IconButton(
                      icon: const Icon(CupertinoIcons.back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: imageUrl != null
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          headers: const {
                            'AIC-User-Agent': 'MeuAppDeArtes (seu-email@dominio.com)',
                          },
                        )
                      : const Center(
                          child: Icon(Icons.image, color: Colors.white24, size: 64),
                        ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20.0, 24.0, 20.0, 60.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        artwork.title,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        artwork.artistDisplay ?? 'Artist Unknown',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textPrimary.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 24),

                      if (artwork.description != null && artwork.description!.isNotEmpty) ...[
                        const Text(
                          'ABOUT THE ARTWORK',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white38,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _parseHtmlString(artwork.description),
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary.withValues(alpha: 0.85),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      const Divider(color: Colors.white10),
                      const SizedBox(height: 16),

                      _buildDetailRow('Date', artwork.dateDisplay),
                      _buildDetailRow('Place of Origin', artwork.place_of_origin),
                      _buildDetailRow('Medium', artwork.mediumDisplay),
                      _buildDetailRow('Dimensions', artwork.dimensions),
                      _buildDetailRow('Inscriptions', artwork.inscriptions),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white38),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 15, color: AppColors.textPrimary.withValues(alpha: 0.9)),
          ),
        ],
      ),
    );
  }
}