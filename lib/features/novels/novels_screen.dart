// lib/features/novels/novels_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/route_constants.dart'; // Sekarang ini akan terpakai!
import '../../data/models/novel_model.dart';
import '../../providers/novel_provider.dart';
import '../../shared/widgets/error_widget.dart';
import '../../shared/widgets/loading_widget.dart';
import '../../shared/widgets/top_app_bar_widget.dart';

class NovelsScreen extends StatefulWidget {
  const NovelsScreen({super.key});

  @override
  State<NovelsScreen> createState() => _NovelsScreenState();
}

class _NovelsScreenState extends State<NovelsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NovelProvider>().loadNovels();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NovelProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: TopAppBarWidget(
            title: 'Novels',
            withSearch: true,
            searchQuery: provider.searchQuery,
            onSearchQueryChange: provider.updateSearchQuery,
          ),
          body: _buildBody(provider),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              // Menggunakan RouteConstants
              final added =
              await context.push<bool>(RouteConstants.novelsAdd);
              if (added == true && context.mounted) {
                provider.loadNovels();
              }
            },
            tooltip: 'Tambah Novel',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildBody(NovelProvider provider) {
    return switch (provider.status) {
      NovelStatus.loading || NovelStatus.initial => const LoadingWidget(),
      NovelStatus.error => AppErrorWidget(
        message: provider.errorMessage,
        onRetry: () => provider.loadNovels(),
      ),
      NovelStatus.success => _NovelsBody(
        novels: provider.novels,
        // Menggunakan RouteConstants
        onOpen: (id) => context.go(RouteConstants.novelsDetail(id)),
      ),
    };
  }
}

class _NovelsBody extends StatelessWidget {
  const _NovelsBody({required this.novels, required this.onOpen});

  final List<NovelModel> novels;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    if (novels.isEmpty) {
      return Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Tidak ada data novel!',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<NovelProvider>().loadNovels(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: novels.length,
        itemBuilder: (context, index) {
          return _NovelItemCard(
            novel: novels[index],
            onOpen: onOpen,
          );
        },
      ),
    );
  }
}

class _NovelItemCard extends StatelessWidget {
  const _NovelItemCard({required this.novel, required this.onOpen});

  final NovelModel novel;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    print('URL GAMBAR NOVEL ${novel.nama} : ${novel.gambar}');
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onOpen(novel.id!),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  novel.gambar,
                  width: 65,
                  height: 95,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 65,
                    height: 95,
                    color: colorScheme.primaryContainer,
                    child: Icon(Icons.book, color: colorScheme.primary),
                  ),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return SizedBox(
                      width: 65,
                      height: 95,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                              : null,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      novel.nama,
                      style:
                      Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Oleh: ${novel.penulis} • ${novel.genre}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      novel.deskripsi,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}