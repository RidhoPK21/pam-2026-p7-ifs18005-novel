// lib/features/novels/novels_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/route_constants.dart'; // Sekarang terpakai!
import '../../providers/novel_provider.dart';
import '../../shared/widgets/error_widget.dart';
import '../../shared/widgets/loading_widget.dart';
import '../../shared/widgets/top_app_bar_widget.dart';
import '../../data/models/novel_model.dart';

class NovelsDetailScreen extends StatefulWidget {
  const NovelsDetailScreen({super.key, required this.novelId});

  final String novelId;

  @override
  State<NovelsDetailScreen> createState() => _NovelsDetailScreenState();
}

class _NovelsDetailScreenState extends State<NovelsDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NovelProvider>().loadNovelById(widget.novelId);
    });
  }

  Future<void> _confirmDelete(
      BuildContext context, NovelProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Novel'),
        content: const Text('Apakah kamu yakin ingin menghapus novel ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final success = await provider.removeNovel(widget.novelId);
      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Novel berhasil dihapus.')),
        );
        // Menggunakan RouteConstants agar import terpakai
        context.go(RouteConstants.novels);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NovelProvider>(
      builder: (context, provider, _) {
        if (provider.status == NovelStatus.loading ||
            provider.status == NovelStatus.initial) {
          return Scaffold(
            appBar: const TopAppBarWidget(
              title: 'Detail Novel',
              showBackButton: true,
            ),
            body: const LoadingWidget(),
          );
        }

        if (provider.status == NovelStatus.error) {
          return Scaffold(
            appBar: const TopAppBarWidget(
              title: 'Detail Novel',
              showBackButton: true,
            ),
            body: AppErrorWidget(
              message: provider.errorMessage,
              onRetry: () => provider.loadNovelById(widget.novelId),
            ),
          );
        }

        final novel = provider.selectedNovel;
        if (novel == null) {
          return Scaffold(
            appBar: const TopAppBarWidget(
              title: 'Detail Novel',
              showBackButton: true,
            ),
            body: const Center(child: Text('Data tidak ditemukan.')),
          );
        }

        return Scaffold(
          appBar: TopAppBarWidget(
            title: novel.nama,
            showBackButton: true,
            menuItems: [
              TopAppBarMenuItem(
                text: 'Edit',
                icon: Icons.edit_outlined,
                onTap: () async {
                  // Menggunakan RouteConstants agar import terpakai
                  final edited = await context.push<bool>(
                    RouteConstants.novelsEdit(novel.id!),
                  );
                  if (edited == true && context.mounted) {
                    provider.loadNovelById(widget.novelId);
                  }
                },
              ),
              TopAppBarMenuItem(
                text: 'Hapus',
                icon: Icons.delete_outline,
                isDestructive: true,
                onTap: () => _confirmDelete(context, provider),
              ),
            ],
          ),
          body: _NovelsDetailBody(novel: novel),
        );
      },
    );
  }
}

class _NovelsDetailBody extends StatelessWidget {
  const _NovelsDetailBody({required this.novel});

  final NovelModel novel;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    novel.gambar,
                    width: 200,
                    height: 300,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 200,
                      height: 300,
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        Icons.book,
                        size: 80,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  novel.nama,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Oleh: ${novel.penulis}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          Card(
            elevation: 4,
            color: Theme.of(context).colorScheme.surface,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Genre',
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Text(novel.genre,
                            style: Theme.of(context).textTheme.titleMedium),
                      ],
                    ),
                  ),
                  Container(
                      width: 1,
                      height: 40,
                      color: Theme.of(context).colorScheme.outlineVariant),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Karakter Utama',
                              style: Theme.of(context).textTheme.bodySmall),
                          const SizedBox(height: 4),
                          Text(novel.karakterUtama,
                              style: Theme.of(context).textTheme.titleMedium),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _InfoCard(title: 'Sinopsis', content: novel.deskripsi),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.content});

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 4,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Divider(height: 16),
              Text(
                content,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}