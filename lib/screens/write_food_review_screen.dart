// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart' show MaxLengthEnforcement;

import '../data/food_store.dart';
import '../models/food_place.dart';
import '../theme/app_colors.dart';
import '../widgets/primary_button.dart';
import '../widgets/rating_input_row.dart';
import '../widgets/rating_stars.dart';

String? foodReviewCommentError(String comment) {
  final length = comment.trim().length;
  if (length < 10) {
    return 'Please write at least 10 characters';
  }
  if (length > 1000) {
    return 'Please keep your review to 1000 characters or fewer';
  }
  return null;
}

class WriteFoodReviewScreen extends StatefulWidget {
  final String placeId;
  final String? reviewerName;

  const WriteFoodReviewScreen({
    super.key,
    required this.placeId,
    this.reviewerName,
  });

  @override
  State<WriteFoodReviewScreen> createState() => _WriteFoodReviewScreenState();
}

class _WriteFoodReviewScreenState extends State<WriteFoodReviewScreen> {
  final GlobalKey _ratingsCardKey = GlobalKey();
  final GlobalKey _feedbackCardKey = GlobalKey();
  final TextEditingController _feedbackController = TextEditingController();

  int? _taste;
  int? _hygiene;
  int? _value;
  String? _ratingsError;
  String? _feedbackError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _feedbackController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  bool get _allRated => _taste != null && _hygiene != null && _value != null;

  double get _averageRating {
    if (!_allRated) return 0;
    return ((_taste! + _hygiene! + _value!) / 3 * 10).round() / 10.0;
  }

  String get _reviewerName {
    final name = widget.reviewerName?.trim();
    return name == null || name.isEmpty ? 'Anonymous boarder' : name;
  }

  String get _reviewerInitials {
    final words = _reviewerName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2);
    final initials = words.map((word) => word[0].toUpperCase()).join();
    return initials.isEmpty ? 'AB' : initials;
  }

  Future<void> _scrollTo(GlobalKey key) async {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _submitReview() async {
    if (_saving) return;
    setState(() {
      _ratingsError = null;
      _feedbackError = null;
    });

    final trimmedFeedback = _feedbackController.text.trim();
    if (!_allRated ||
        !_averageRating.isFinite ||
        _averageRating < 1 ||
        _averageRating > 5) {
      setState(() => _ratingsError = 'Please rate all 3 categories');
      _scrollTo(_ratingsCardKey);
      return;
    }
    final commentError = foodReviewCommentError(trimmedFeedback);
    if (commentError != null) {
      setState(() => _feedbackError = commentError);
      _scrollTo(_feedbackCardKey);
      return;
    }

    final place = FoodStore.instance.placeById(widget.placeId);
    if (place == null) return;

    final newReview = FoodReviewItem(
      reviewerName: _reviewerName,
      initials: _reviewerInitials,
      relativeDate: 'Just now',
      overall: _averageRating,
      taste: _taste!,
      hygiene: _hygiene!,
      value: _value!,
      comment: trimmedFeedback,
    );

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await FoodStore.instance.addReview(widget.placeId, newReview);
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Thanks, your review has been added.'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final isPermissionDenied = error.toString().contains('permission-denied');
      if (isPermissionDenied) {
        debugPrint('Food review save failed: $error');
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            isPermissionDenied
                ? 'Could not save your review. Please try again later.'
                : error is String
                ? error
                : error.toString(),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _backButton(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back',
      child: Material(
        color: AppColors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Navigator.of(context).maybePop(),
          child: const SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Icon(
                LucideIcons.chevronLeft,
                size: 22,
                color: AppColors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _unavailable(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: AppBar(
        leading: _backButton(context),
        title: const SizedBox.shrink(),
      ),
      body: const Center(child: Text('This place is not available')),
    );
  }

  Widget _ratingRow({
    required String title,
    required String hint,
    required int? rating,
    required ValueChanged<int> onChanged,
    required bool last,
  }) {
    return Column(
      children: [
        RatingInputRow(
          title: title,
          hint: hint,
          rating: rating,
          onRatingChanged: onChanged,
        ),
        if (!last)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Container(height: 1, color: AppColors.border),
          ),
      ],
    );
  }

  Widget _reviewForm(BuildContext context, FoodPlace place) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: AppColors.beige,
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.only(
                top: topPadding > 0 ? topPadding + 8 : 16,
                left: 20,
                right: 20,
                bottom: 12,
              ),
              child: Row(
                children: [
                  _backButton(context),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Write a review',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Reviewing ${place.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSub,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 12,
                  bottom: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      key: _ratingsCardKey,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          _ratingRow(
                            title: 'Taste',
                            hint: 'How was the food?',
                            rating: _taste,
                            onChanged: (rating) => setState(() {
                              _taste = rating;
                              _ratingsError = null;
                            }),
                            last: false,
                          ),
                          _ratingRow(
                            title: 'Hygiene',
                            hint: 'How clean was the place?',
                            rating: _hygiene,
                            onChanged: (rating) => setState(() {
                              _hygiene = rating;
                              _ratingsError = null;
                            }),
                            last: false,
                          ),
                          _ratingRow(
                            title: 'Value',
                            hint: 'Was it worth the price?',
                            rating: _value,
                            onChanged: (rating) => setState(() {
                              _value = rating;
                              _ratingsError = null;
                            }),
                            last: true,
                          ),
                        ],
                      ),
                    ),
                    if (_ratingsError != null) ...[
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          _ratingsError!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                    if (_allRated) ...[
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          children: [
                            const Text(
                              'Overall',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(width: 8),
                            RatingStars(rating: _averageRating, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              _averageRating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Container(
                      key: _feedbackCardKey,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your feedback',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            padding: const EdgeInsets.all(14),
                            child: TextField(
                              controller: _feedbackController,
                              minLines: 5,
                              maxLines: 8,
                              maxLength: 1000,
                              maxLengthEnforcement: MaxLengthEnforcement.none,
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.text,
                              ),
                              decoration: const InputDecoration(
                                hintText:
                                    'Share your experience with this place',
                                hintStyle: TextStyle(
                                  fontSize: 15,
                                  color: AppColors.textSub,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                counterText: '',
                              ),
                              onChanged: (_) {
                                if (_feedbackError != null) {
                                  setState(() => _feedbackError = null);
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${_feedbackController.text.length} / 1000',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSub,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_feedbackError != null) ...[
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          _feedbackError!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              height: 84,
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PrimaryButton(
                      label: _saving ? '' : 'Submit review',
                      height: 54,
                      radius: 16,
                      onPressed: _saving ? null : _submitReview,
                    ),
                    if (_saving)
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FoodStore.instance,
      builder: (context, _) {
        final place = FoodStore.instance.placeById(widget.placeId);
        if (place == null) return _unavailable(context);
        return _reviewForm(context, place);
      },
    );
  }
}
