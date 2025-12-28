import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:rickandmorty_test/data/network/models/characters_response.dart';

class CharacterCard extends StatefulWidget {
  const CharacterCard({required this.characterInfo, super.key, this.isFavorite = false, required this.onLikeTap});

  final Character characterInfo;
  final bool isFavorite;

  final VoidCallback onLikeTap;

  @override
  State<CharacterCard> createState() => _CharacterCardState();
}

class _CharacterCardState extends State<CharacterCard> {
  bool isFavorite = false;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10.0, bottom: 5),
                    child: CachedNetworkImage(
                      imageUrl: widget.characterInfo.imageUrl,
                      placeholder: (context, url) => Image.asset('assets/portal.gif'),
                      errorWidget: (context, url, error) => Icon(Icons.error),
                    ),
                  ),
                ),
                Flexible(
                  flex: 1,
                  child: Text(
                    widget.characterInfo.name,
                    textAlign: TextAlign.center,
                  ),
                ),
                Flexible(
                  flex: 1,
                  child: Text(
                    widget.characterInfo.status,
                    style: TextStyle(color: _getColor(widget.characterInfo.status)),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: IconButton(
              onPressed: widget.onLikeTap,
              icon: widget.isFavorite ? Icon(Icons.star) : Icon(Icons.star_border),
            ),
          ),
        ],
      ),
    );
  }

  Color _getColor(String text) {
    return switch (text) {
      'Alive' => Colors.green,
      'Dead' => Colors.red,
      _ => Colors.white,
    };
  }
}
