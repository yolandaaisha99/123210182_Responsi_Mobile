// ignore_for_file: unused_import, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game.dart';
import '../services/api_service.dart';
import '../services/library_service.dart';
import '../widgets/app_theme.dart';

class DetailPage extends StatefulWidget {
  final int gameId;

  const DetailPage({
    super.key,
    required this.gameId,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Game? _game;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isLibrary = false;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      final game = await ApiService.fetchGameDetail(widget.gameId);

      if (!mounted) return;

      setState(() {
        _game = game;
        _isLibrary = LibraryService.isLibrary(game.id);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat detail game.';
      });
    }
  }

  Future<void> _toggleLibrary() async {
    if (_game == null) return;

    await LibraryService.toggleLibrary(_game!);

    setState(() {
      _isLibrary = LibraryService.isLibrary(_game!.id);
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isLibrary
              ? '❤️ Ditambahkan ke library!'
              : '💔 Dihapus dari library',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor:
            _isLibrary ? AppColors.primary : AppColors.card,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? _buildLoading()
          : _errorMessage != null
              ? _buildError()
              : _buildContent(),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.textMuted,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            _errorMessage!,
            style: GoogleFonts.poppins(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadDetail,
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final game = _game!;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar(game),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (game.genres.isNotEmpty || game.platform != null)
                  _buildTopChips(game),

                const SizedBox(height: 14),

                Text(
                  game.name,
                  style: GoogleFonts.poppins(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 14),

                _buildInfoRow(game),

                const SizedBox(height: 20),

                _buildLibraryButton(),

                const SizedBox(height: 24),

                if (game.screenshots != null &&
                    game.screenshots!.isNotEmpty)
                  _buildScreenshots(game.screenshots!),

                if (game.summary != null) ...[
                  const SizedBox(height: 8),

                  Text(
                    'Overview',
                    style: GoogleFonts.poppins(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Html(
                    data: game.summary,
                    style: {
                      "body": Style(
                        color: AppColors.textSecondary,
                        fontFamily:
                            GoogleFonts.poppins().fontFamily,
                        fontSize: FontSize(14),
                        lineHeight: const LineHeight(1.6),
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                      ),
                    },
                  ),
                ],

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSliverAppBar(Game game) {
    final imageUrl = game.mediumImageUrl ?? game.imageUrl;

    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      backgroundColor: AppColors.background,
      elevation: 0,

      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),

      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,

        title: Text(
          'Detail',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),

        background: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl != null)
              Image.network(
                imageUrl,
                fit: BoxFit.cover,

                filterQuality: FilterQuality.low,

                errorBuilder: (_, __, ___) {
                  return Container(
                    color: AppColors.surface,
                    child: const Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.textMuted,
                      size: 64,
                    ),
                  );
                },
              )
            else
              Container(
                color: AppColors.surface,
                child: const Icon(
                  Icons.videogame_asset_outlined,
                  color: AppColors.textMuted,
                  size: 72,
                ),
              ),

            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.background,
                    Color(0x88000000),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopChips(Game game) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (game.genres.isNotEmpty)
          _chip(game.genres.first),

        if (game.platform != null)
          _chip(
            game.platform!.contains('Windows')
                ? 'Windows'
                : game.platform!,
          ),
      ],
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildInfoRow(Game game) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          if (game.releaseDate != null)
            _infoColumn(
              'Release Date',
              game.releaseDate!,
            ),

          if (game.publisher != null) ...[
            const SizedBox(width: 28),
            _infoColumn(
              'Publisher',
              game.publisher!,
            ),
          ],

          if (game.developer != null) ...[
            const SizedBox(width: 28),
            _infoColumn(
              'Developer',
              game.developer!,
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: AppColors.textMuted,
            fontSize: 11,
          ),
        ),

        const SizedBox(height: 2),

        Text(
          value,
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildLibraryButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: _toggleLibrary,

        icon: Icon(
          _isLibrary
              ? Icons.check_rounded
              : Icons.add_rounded,
          size: 20,
        ),

        label: Text(
          _isLibrary ? 'In Library' : 'Get',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),

        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor:
              _isLibrary
                  ? AppColors.card
                  : AppColors.primary,
          foregroundColor:
              _isLibrary
                  ? AppColors.primary
                  : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _buildScreenshots(List<String> screenshots) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Screenshots',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: screenshots.length > 4
                ? 4
                : screenshots.length,

            separatorBuilder: (_, __) =>
                const SizedBox(width: 10),

            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(10),

                child: Image.network(
                  screenshots[index],
                  width: 200,
                  height: 120,
                  fit: BoxFit.cover,

                  filterQuality: FilterQuality.low,

                  loadingBuilder:
                      (context, child, progress) {
                    if (progress == null) return child;

                    return Container(
                      width: 200,
                      height: 120,
                      color: AppColors.surface,
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  },

                  errorBuilder: (_, __, ___) {
                    return Container(
                      width: 200,
                      height: 120,
                      color: AppColors.surface,
                      child: const Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.textMuted,
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}