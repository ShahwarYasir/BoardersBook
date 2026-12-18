// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/food_store.dart';

class WriteFoodReviewScreen extends StatelessWidget {
  final String placeId;

  const WriteFoodReviewScreen({super.key, required this.placeId});

  @override
  Widget build(BuildContext context) {
    final placeName =
        FoodStore.instance.placeById(placeId)?.name ?? 'Food place';

    // TODO: Phase 4 replaces this placeholder.
    return Scaffold(
      appBar: AppBar(title: Text(placeName)),
      body: const SizedBox.shrink(),
    );
  }
}
