// lib/presentation/components/art_card.dart
import 'package:art_gallery/presentation/screens/details_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/art_api_response.dart';
import '../../core/constants/app_colors.dart';

class ArtCard extends StatelessWidget {
  final ArtworkModel artwork;
  final String baseUrl;

  const ArtCard({
    super.key,
    required this.artwork,
    required this.baseUrl,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = artwork.imageUrl(baseUrl);

    return GestureDetector(
      onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DetailsScreen(artworkId: artwork.id, baseUrl: baseUrl),
        ),
      );
    },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: imageUrl != null
                  ? Image.network(
                      imageUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      headers: const {
                        'AIC-User-Agent': 'MeuAppDeArtes (seu-email@dominio.com)',
                        'Accept': 'image/avif,image/webp,image/apng,image/*,*/*;q=0.8',
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white24),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(Icons.broken_image, color: Colors.white24, size: 32),
                        );
                      },
                    )
                  : const Center(
                      child: Icon(Icons.image, color: Colors.white24, size: 32),
                    ),
            ),
            
            Positioned.fill(
              child: Container(
                alignment: Alignment.bottomCenter,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.background.withValues(alpha: 0.85),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    artwork.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: GoogleFonts.playfairDisplay().fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}