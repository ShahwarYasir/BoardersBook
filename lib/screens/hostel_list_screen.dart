import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../data/favorites_store.dart';
import '../data/firestore_food_review_repository.dart';
import '../data/food_store.dart';
import '../data/review_store.dart';
import '../services/auth_service.dart';
import '../models/hostel.dart';
import '../theme/app_colors.dart';
import '../widgets/app_text_field.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/filters_sheet.dart';
import '../widgets/hostel_card.dart';
import 'compare_hostels_screen.dart';
import 'food_list_screen.dart';
import 'hostel_detail_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';

class HostelListScreen extends StatefulWidget {
  const HostelListScreen({super.key});

  @override
  State<HostelListScreen> createState() => _HostelListScreenState();
}

class _HostelListScreenState extends State<HostelListScreen> {
  int _currentTabIndex = 0;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  HostelFilters _filters = const HostelFilters();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    FoodStore.reviewerNameResolver = () => AuthService.instance.displayName;
    FoodStore.instance.useRepository(FirestoreFoodReviewRepository());
  }

  final List<String> _categories = const [
    'All',
    'Boys',
    'Girls',
    'Budget',
    'Top rated',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showStubSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  List<Hostel> _getFilteredHostels(List<Hostel> source) {
    List<Hostel> list = List.from(source);

    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.trim().toLowerCase();
      list = list.where((h) {
        final matchesName = h.name.toLowerCase().contains(query);
        final matchesStreet = h.street.toLowerCase().contains(query);
        final matchesLandmark =
            h.landmark?.toLowerCase().contains(query) ?? false;
        return matchesName || matchesStreet || matchesLandmark;
      }).toList();
    }

    list = _filters.apply(list);

    switch (_selectedCategory) {
      case 'Boys':
        list = list.where((h) => h.gender == Gender.boys).toList();
        break;
      case 'Girls':
        list = list.where((h) => h.gender == Gender.girls).toList();
        break;
      case 'Budget':
        list.sort((a, b) {
          final aRent = a.startingRoom?.monthlyRent;
          final bRent = b.startingRoom?.monthlyRent;
          if (aRent != null && bRent != null) {
            return aRent.compareTo(bRent);
          }
          if (aRent != null) return -1;
          if (bRent != null) return 1;
          return 0;
        });
        break;
      case 'Top rated':
        list.sort((a, b) {
          final aRating = (a.reviewCount > 0) ? a.ratingAverage : null;
          final bRating = (b.reviewCount > 0) ? b.ratingAverage : null;
          if (aRating != null && bRating != null) {
            return bRating.compareTo(aRating);
          }
          if (aRating != null) return -1;
          if (bRating != null) return 1;
          return 0;
        });
        break;
      case 'All':
      default:
        break;
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            Expanded(
              child: _currentTabIndex == 0
                  ? _buildHostelsTab()
                  : _currentTabIndex == 2
                      ? const ProfileScreen()
                      : const FoodListScreen(),
            ),
            BottomNavBar(
              currentIndex: _currentTabIndex,
              onTap: (index) {
                setState(() {
                  _currentTabIndex = index;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHostelsTab() {
    final allHostels = context.watch<ReviewStore>().hostels.toList();
    final hostels = _getFilteredHostels(allHostels);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header (top padding 56 including status bar, horizontal 20, spacing 14)
        Padding(
          padding: const EdgeInsets.only(
            top: 56,
            left: 20,
            right: 20,
            bottom: 0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location & Title
              Row(
                children: [
                  const Icon(
                    LucideIcons.mapPin,
                    size: 14,
                    color: AppColors.teal,
                  ),
                  const SizedBox(width: 4),
                  const Expanded(child: Text(
                    'Hostel City, Islamabad',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSub,
                    ),
                  )),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: 'Open map',
                    child: Material(
                      color: AppColors.white,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MapScreen(
                              hostels: context.read<ReviewStore>().hostels,
                            ),
                          ),
                        ),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(LucideIcons.map, size: 20, color: AppColors.navy),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Find your hostel',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CompareHostelsScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.compare_arrows, size: 20),
                    label: const Text('Compare'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.navy,
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Search row (gap 10)
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _searchController,
                      hintText: 'Search by name or street',
                      prefixIcon: LucideIcons.search,
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Semantics(
                    button: true,
                    label: 'Filters',
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: Material(
                        color: AppColors.navy,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            final all = ReviewStore.instance.hostels;
                            final amenities = <String>{
                              for (final h in all) ...h.amenities,
                            }.toList()
                              ..sort();
                            final result = await showFiltersSheet(
                              context,
                              current: _filters,
                              amenities: amenities,
                            );
                            if (result != null && mounted) {
                              setState(() => _filters = result);
                            }
                          },
                          child: Stack(
                            children: [
                              const Center(
                                child: Icon(
                                  LucideIcons.slidersHorizontal,
                                  size: 22,
                                  color: AppColors.white,
                                ),
                              ),
                              if (_filters.isActive)
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: AppColors.marigold,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Chip row (gap 8, horizontally scrollable)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((category) {
                    final isSelected = _selectedCategory == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Semantics(
                        button: true,
                        selected: isSelected,
                        label: category,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 44),
                            child: Container(
                              height: 40,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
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
                                category,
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

        // List
        Expanded(
          child: hostels.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.search_off,
                          size: 48,
                          color: AppColors.teal,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No hostels match',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Try changing your search or filters.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSub,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => setState(() {
                            _filters = const HostelFilters();
                            _selectedCategory = 'All';
                            _searchQuery = '';
                            _searchController.clear();
                          }),
                          child: const Text('Clear search and filters'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.only(
                    left: 20,
                    right: 20,
                    bottom: 16,
                  ),
                  itemCount: hostels.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final hostel = hostels[index];
                    return HostelCard(
                      hostel: hostel,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => HostelDetailScreen(hostelId: hostel.id),
                          ),
                        );
                      },
                      onFavoriteTap: () async {
                        final msg =
                            await FavoritesStore.instance.toggle(hostel.id);
                        if (mounted) _showStubSnackBar(msg);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
