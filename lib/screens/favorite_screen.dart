import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/candi_data.dart';
import '../providers/favorite_provider.dart';
import 'detail_screen.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoriteProvider = context.watch<FavoriteProvider>();

    final favoriteCandis = candiList
        .where((candi) => favoriteProvider.isFavorite(candi.name))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Candi Favorit'),
      ),
      body: favoriteCandis.isEmpty
          ? const Center(
        child: Text(
          'Belum ada candi favorit.',
          style: TextStyle(fontSize: 16),
        ),
      )
          : ListView.builder(
        itemCount: favoriteCandis.length,
        itemBuilder: (context, index) {
          final candi = favoriteCandis[index];
          return Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  candi.imageAsset,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(
                candi.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(candi.location),
              trailing: IconButton(
                icon: const Icon(Icons.favorite, color: Colors.red),
                onPressed: () {
                  context.read<FavoriteProvider>().toggle(candi.name);
                },
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailScreen(candi: candi),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}