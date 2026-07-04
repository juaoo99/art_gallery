import 'package:art_gallery/core/constants/app_colors.dart';
import 'package:art_gallery/presentation/components/art_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import '../../data/api/art_remote_data_source.dart';
import '../../data/repositories/art_repository_impl.dart';
import '../../data/models/art_api_response.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ArtRepositoryImpl _repository = ArtRepositoryImpl(
    remoteDataSource: ArtRemoteDataSource(client: http.Client()),
  );

  final TextEditingController _searchController = TextEditingController();
  
  // O Future fica protegido dentro do estado da classe
  late Future<ArtApiResponse> _artworksFuture;
  
  // Armazena a última pesquisa para evitar loops infinitos de requisição
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    // Inicializa com a listagem padrão da Home
    _artworksFuture = _repository.getMoreArtworks(2);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    final cleanQuery = query.trim();

    if (cleanQuery == _lastQuery) return;

    setState(() {
      _lastQuery = cleanQuery;
      if (cleanQuery.isEmpty) {
        _artworksFuture = _repository.getMoreArtworks(2);
      } else {
        _artworksFuture = _repository.searchArtworks(cleanQuery);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.surface.withValues(alpha: 0.5),
            floating: true,
            pinned: false,
            expandedHeight: 150.0,
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Art Gallery',
                        style: GoogleFonts.instrumentSerif(
                          color: AppColors.textPrimary,
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.background.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.search,
                              color: AppColors.textPrimary.withValues(alpha: 0.4),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                textInputAction: TextInputAction.search,
                                onSubmitted: _performSearch, 
                                onChanged: (value) {
                                  if (value.trim().isEmpty) {
                                    _performSearch('');
                                  }
                                },
                                decoration: InputDecoration(
                                  hintText: 'Search',
                                  hintStyle: TextStyle(
                                    color: AppColors.textPrimary.withValues(alpha: 0.5),
                                    fontSize: 16,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                                style: TextStyle(
                                  color: AppColors.textPrimary.withValues(alpha: 0.8),
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),

          FutureBuilder<ArtApiResponse>(
            future: _artworksFuture, // Só reconstrói quando _artworksFuture receber uma nova instância no setState
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 100),
                    child: Center(child: CircularProgressIndicator(color: Colors.white24)),
                  ),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 100),
                    child: Center(
                      child: Text('Erro ao carregar obras de arte', style: TextStyle(color: Colors.white54)),
                    ),
                  ),
                );
              }

              final response = snapshot.data!;
              final artworksWithImages = response.data
                  .where((art) => art.imageId != null && art.imageId!.isNotEmpty)
                  .toList();

              if (artworksWithImages.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(
                      child: Text('Nenhuma obra de arte encontrada', style: TextStyle(color: Colors.white54)),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 110.0),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.75,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return ArtCard(
                        artwork: artworksWithImages[index],
                        baseUrl: 'https://www.artic.edu/iiif/2',
                      );
                    },
                    childCount: artworksWithImages.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}