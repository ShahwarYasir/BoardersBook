// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/food_store.dart';
import '../models/food_place.dart';
import '../theme/app_colors.dart';
import '../widgets/app_text_field.dart';
import '../widgets/food_card.dart';
import 'food_detail_screen.dart';
import 'map_screen.dart';

class FoodListScreen extends StatefulWidget {
  const FoodListScreen({super.key});

  @override
  State<FoodListScreen> createState() => _FoodListScreenState();
}

class _FoodListScreenState extends State<FoodListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FoodPlace> _filteredPlaces(List<FoodPlace> source) {
    final query = _searchQuery.trim().toLowerCase();
    var places = source.where((place) {
      final matchesFilter = switch (_selectedFilter) {
        'All' || 'Budget' || 'Top rated' => true,
        _ =>
          place.category.label.toLowerCase() == _selectedFilter.toLowerCase(),
      };
      final matchesSearch =
          query.isEmpty ||
          place.name.toLowerCase().contains(query) ||
          place.area.toLowerCase().contains(query) ||
          place.category.label.toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();

    if (_selectedFilter == 'Budget') {
      places.sort((first, second) {
        final firstPrice = first.startingPrice;
        final secondPrice = second.startingPrice;
        if (firstPrice == null && secondPrice == null) return 0;
        if (firstPrice == null) return 1;
        if (secondPrice == null) return -1;
        return firstPrice.compareTo(secondPrice);
      });
    } else if (_selectedFilter == 'Top rated') {
      places.sort((first, second) {
        final firstRating = first.reviewCount > 0 ? first.ratingAverage : null;
        final secondRating = second.reviewCount > 0
            ? second.ratingAverage
            : null;
        if (firstRating == null && secondRating == null) return 0;
        if (firstRating == null) return 1;
        if (secondRating == null) return -1;
        return secondRating.compareTo(firstRating);
      });
    }

    return places;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: ListenableBuilder(
        listenable: FoodStore.instance,
        builder: (context, _) {
          final sourcePlaces = FoodStore.instance.places;
          final places = _filteredPlaces(sourcePlaces);
          final filters = _filterLabels(sourcePlaces);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 56, left: 20, right: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.mapPin,
                          size: 14,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 4),
                        const Expanded(
                          child: Text(
                            'COMSATS, Islamabad',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSub,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Semantics(
                          button: true,
                          label: 'Open map',
                          child: Material(
                            color: AppColors.white,
                            shape: const CircleBorder(),
                            child: InkWell(
                              key: const ValueKey('food-open-map'),
                              customBorder: const CircleBorder(),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const MapScreen(),
                                ),
                              ),
                              child: const SizedBox(
                                width: 44,
                                height: 44,
                                child: Icon(
                                  LucideIcons.map,
                                  size: 20,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Find food',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _searchController,
                      hintText: 'Search by name or area',
                      prefixIcon: LucideIcons.search,
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: filters.map((filter) {
                          final isSelected = _selectedFilter == filter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Semantics(
                              key: ValueKey('food-filter-$filter'),
                              button: true,
                              selected: isSelected,
                              label: filter,
                              child: InkWell(
                                onTap: () {
                                  setState(() => _selectedFilter = filter);
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 44,
                                    minWidth: 44,
                                  ),
                                  child: Container(
                                    height: 40,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.navy
                                          : AppColors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: isSelected
                                          ? null
                                          : Border.all(
                                              color: AppColors.border,
                                              width: 1,
                                            ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      filter,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: isSelected
                                            ? AppColors.white
                                            : AppColors.text,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: places.isEmpty
                    ? const Center(
                        child: Text(
                          'No food places found',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSub,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(
                          left: 20,
                          right: 20,
                          bottom: 16,
                        ),
                        itemCount: places.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final place = places[index];
                          return FoodCard(
                            key: ValueKey('food-card-${place.id}'),
                            place: place,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      FoodDetailScreen(placeId: place.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<String> _filterLabels(List<FoodPlace> places) {
    final categories = FoodCategory.values
        .where((category) => places.any((place) => place.category == category))
        .map((category) => category.label);
    return ['All', ...categories, 'Budget', 'Top rated'];
  }
}
