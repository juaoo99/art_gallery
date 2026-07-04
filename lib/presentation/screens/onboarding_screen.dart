// lib/presentation/screens/onboarding_screen.dart
import 'package:art_gallery/core/constants/app_colors.dart';
import 'package:art_gallery/presentation/components/bottom_navegation.dart';
import 'package:art_gallery/presentation/components/top_grip.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import '../../data/api/art_remote_data_source.dart';
import '../../data/repositories/art_repository_impl.dart';
import '../../data/models/art_api_response.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final ArtRepositoryImpl _repository;

  @override
  void initState() {
    super.initState();
    _repository = ArtRepositoryImpl(
      remoteDataSource: ArtRemoteDataSource(client: http.Client()),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.surface,
body: FutureBuilder<ArtApiResponse>(
  future: _repository.getInitialArtworks(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError || !snapshot.hasData) {
      return const Center(child: Text('Erro ao carregar a galeria'));
    }

    final response = snapshot.data!;

    final artworksWithImages = response.data
        .where((art) => art.imageId != null && art.imageId!.isNotEmpty)
        .toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [                  
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.60,
            child: ArtOnboardingMosaic(
              artworks: artworksWithImages,
              baseUrl: response.config.iiifUrl,
            ),
          ),
          Padding(
              padding: const EdgeInsetsGeometry.fromLTRB(24, 20, 24, 10),
              child:Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                   Text(
                      'An Artistic\nExploration',
                      style: TextStyle(
                        fontFamily: GoogleFonts.playfairDisplay().fontFamily,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                
                    const SizedBox(height: 10),
                
                    const Text(
                      'Explore unique collection from The Art Institute of Chicago - Choose your favourite artwork.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                
                    const SizedBox(height: 24),
                
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.push(context, 
                            MaterialPageRoute(builder: (context) => BottomNavScreen()));
                          },
                          child: Text(
                            textAlign: TextAlign.right,
                            'Get Started',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w300,
                              color: AppColors.textPrimary.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          CupertinoIcons.arrow_right,
                          size: 18,
                          color: AppColors.textPrimary.withValues(alpha: 0.6),
                        ),
                      ],
                    ),
                  ],
                ),
              
            ),
          
        ],
      ),
    );
  },
),
    );
  }
}