import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/character_entity.dart';
import '../providers/character_provider.dart';
import '../widgets/animated_favorite_icon.dart';
import 'edit_character_screen.dart';

class CharacterDetailScreen extends StatelessWidget {
  final CharacterEntity character;

  const CharacterDetailScreen({super.key, required this.character});

  @override
  Widget build(BuildContext context) {
    final currentCharacter = context
        .watch<CharacterProvider>()
        .characters
        .firstWhere((c) => c.id == character.id, orElse: () => character);

    return Scaffold(
      appBar: AppBar(
        title: Text(currentCharacter.name),
        actions: [
          AnimatedFavoriteIcon(
            isFavorite: currentCharacter.isFavorite,
            onTap: () {
              context.read<CharacterProvider>().toggleFavorite(
                currentCharacter,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      EditCharacterScreen(character: currentCharacter),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Hero(
                tag: 'character_image_${currentCharacter.id}',
                child: CachedNetworkImage(
                  imageUrl: currentCharacter.image,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  infoRow('Name', currentCharacter.name),
                  infoRow('Status', currentCharacter.status),
                  infoRow('Species', currentCharacter.species),
                  if (currentCharacter.type.isNotEmpty)
                    infoRow('Type', currentCharacter.type),
                  infoRow('Gender', currentCharacter.gender),
                  infoRow('Origin', currentCharacter.originName),
                  infoRow('Location', currentCharacter.locationName),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}
