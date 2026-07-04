// lib/presentation/components/top_grid.dart
import 'package:flutter/material.dart';
import '../../data/models/art_api_response.dart';

class MosaicItemConfig {
  final int artworkIndex;
  final double height;
  final BorderRadius borderRadius;

  const MosaicItemConfig({
    required this.artworkIndex,
    required this.height,
    required this.borderRadius,
  });
}

class ArtOnboardingMosaic extends StatelessWidget {
  final List<ArtworkModel> artworks;
  final String baseUrl;

  const ArtOnboardingMosaic({
    super.key,
    required this.artworks,
    required this.baseUrl,
  });

  @override
  Widget build(BuildContext context) {
    if (artworks.isEmpty || artworks.length < 10) {
      return const SizedBox(
        height: 400,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final List<List<MosaicItemConfig>> columnsConfig = [
      [
        MosaicItemConfig(artworkIndex: 0, height: 140, borderRadius: const BorderRadius.all(Radius.circular(20)),),
        MosaicItemConfig(artworkIndex: 1, height: 220, borderRadius: BorderRadius.circular(20)),
        MosaicItemConfig(artworkIndex: 2, height: 150, borderRadius: BorderRadius.circular(20)),
      ],
      [
        MosaicItemConfig(artworkIndex: 3, height: 150, borderRadius: BorderRadius.circular(20)),
        MosaicItemConfig(artworkIndex: 4, height: 140, borderRadius: BorderRadius.circular(20)),
        MosaicItemConfig(artworkIndex: 5, height: 180, borderRadius: BorderRadius.circular(20))
      ],
      [
        MosaicItemConfig(artworkIndex: 6, height: 150, borderRadius: const BorderRadius.all(Radius.circular(20)),),
        MosaicItemConfig(artworkIndex: 7, height: 200, borderRadius: BorderRadius.circular(20)),       
        MosaicItemConfig(artworkIndex: 8, height: 230, borderRadius: BorderRadius.circular(20)),
      ],
    ];

    return Stack(
        alignment: Alignment.topCenter,
        children: [
          SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(columnsConfig.length, (columnIndex) {
                  final columnItems = columnsConfig[columnIndex];
                  final isCenterColumn = columnIndex == 1;

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: columnIndex > 0 ? 5 : 0.0,
                      ),
                      child: Column(
                        children: [
                          if (isCenterColumn) const SizedBox(height: 4),
                          
                          ...List.generate(columnItems.length, (index) {
                              final config = columnItems[index];
                              final isLastItem = index == columnItems.length - 1;
                            return Padding(
                              padding: EdgeInsets.only(bottom: isLastItem ? 0.0 : 5.0),
                              child: _buildMosaicImage(
                                imageUrl: artworks[config.artworkIndex].imageUrl(baseUrl),
                                height: config.height,
                                borderRadius: config.borderRadius,
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
    );
  }

Widget _buildMosaicImage({
  required String? imageUrl,
  required double height,
  required BorderRadius borderRadius,
}) {
  return ClipRRect(
    borderRadius: borderRadius,
    child: imageUrl != null
        ? Image.network(
            imageUrl,
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            headers: const {
              'AIC-User-Agent': 'MeuAppDeArtes (seu-email@dominio.com)',
              'Accept': 'image/avif,image/webp,image/apng,image/*,*/*;q=0.8',
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                height: height,
                color: const Color(0xFF1E1E1E),
                child: const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white24),
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              debugPrint('❌ Erro ao baixar imagem: $imageUrl | Motivo: $error');
              return _buildPlaceholder(height);
            },
          )
        : _buildPlaceholder(height),
  );
}

  Widget _buildPlaceholder(double height) {
    return Container(
      height: height,
      color: const Color(0xFF1E1E1E),
      child: const Center(
        child: Icon(Icons.image, color: Colors.white24),
      ),
    );
  }
}