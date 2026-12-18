import 'package:flutter/material.dart';

import '../data/food_store.dart';

class FoodDetailScreen extends StatelessWidget {
  final String placeId;

  const FoodDetailScreen({super.key, required this.placeId});

  @override
  Widget build(BuildContext context) {
    final placeName =
        FoodStore.instance.placeById(placeId)?.name ?? 'Food place';

    // TODO: Phase 3 replaces this placeholder.
    return Scaffold(
      appBar: AppBar(title: Text(placeName)),
      body: const SizedBox.shrink(),
    );
  }
}
