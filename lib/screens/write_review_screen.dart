import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../data/review_store.dart';
import '../models/hostel.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/primary_button.dart';
import '../widgets/rating_input_row.dart';
import '../widgets/rating_stars.dart';

class WriteReviewScreen extends StatefulWidget {
  final Hostel hostel;

  const WriteReviewScreen({
    super.key,
    required this.hostel,
  });

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  final GlobalKey _ratingsCardKey = GlobalKey();
  final GlobalKey _feedbackCardKey = GlobalKey();

  int? _cleanliness;
  int? _food;
  int? _security;
  int? _value;

  final TextEditingController _feedbackController = TextEditingController();

  bool _submitting = false;
  String? _ratingsError;
  String? _feedbackError;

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

  bool get _allRated =>
      _cleanliness != null &&
      _food != null &&
      _security != null &&
      _value != null;

  double get _averageRating {
    if (!_allRated) return 0.0;
    return (_cleanliness! + _food! + _security! + _value!) / 4.0;
  }

  Future<void> _submitReview() async {
    if (_submitting) return;
    setState(() {
      _ratingsError = null;
      _feedbackError = null;
    });

    final trimmedFeedback = _feedbackController.text.trim();
    bool hasError = false;

    if (!_allRated) {
      setState(() {
        _ratingsError = 'Please rate all 4 categories';
      });
      hasError = true;
    }

    if (trimmedFeedback.length < 10) {
      setState(() {
        _feedbackError = 'Please write at least 10 characters';
      });
      hasError = true;
    }

    if (hasError) {
      // Scroll to the first problem
      if (_ratingsError != null) {
        Scrollable.ensureVisible(
          _ratingsCardKey.currentContext!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else if (_feedbackError != null) {
        Scrollable.ensureVisible(
          _feedbackCardKey.currentContext!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
      return;
    }

    final auth = AuthService.instance;
    final newReview = ReviewItem(
      reviewerName: auth.displayName,
      initials: auth.initials,
      relativeDate: 'Just now',
      overall: (_averageRating * 10).round() / 10.0,
      cleanliness: _cleanliness!,
      food: _food!,
      security: _security!,
      value: _value!,
      comment: trimmedFeedback,
      verified: false,
    );

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _submitting = true);
    try {
      await ReviewStore.instance
          .addReview(widget.hostel.id, newReview)
          .timeout(const Duration(seconds: 6));
    } on TimeoutException {
      // Slow connection: Firestore keeps the write queued, so carry on.
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Could not save review: $e')),
      );
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Thanks, your review has been added.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.beige,
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            // Top bar
            Container(
              padding: EdgeInsets.only(
                top: topPadding > 0 ? topPadding + 8 : 16,
                left: 20,
                right: 20,
                bottom: 12,
              ),
              child: Row(
                children: [
                  // Back button (44x44 white circle, chevron-left icon)
                  Material(
                    color: AppColors.white,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).pop(),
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
                          widget.hostel.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSub,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Content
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
                    // Ratings Card
                    Container(
                      key: _ratingsCardKey,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RatingInputRow(
                            title: 'Cleanliness',
                            hint: 'Rooms, washrooms and corridors',
                            rating: _cleanliness,
                            onRatingChanged: (val) {
                              setState(() {
                                _cleanliness = val;
                                _ratingsError = null;
                              });
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Container(
                              height: 1,
                              color: AppColors.border,
                            ),
                          ),
                          RatingInputRow(
                            title: 'Food',
                            hint: 'Mess quality and variety',
                            rating: _food,
                            onRatingChanged: (val) {
                              setState(() {
                                _food = val;
                                _ratingsError = null;
                              });
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Container(
                              height: 1,
                              color: AppColors.border,
                            ),
                          ),
                          RatingInputRow(
                            title: 'Security',
                            hint: 'Guards, CCTV and gate rules',
                            rating: _security,
                            onRatingChanged: (val) {
                              setState(() {
                                _security = val;
                                _ratingsError = null;
                              });
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Container(
                              height: 1,
                              color: AppColors.border,
                            ),
                          ),
                          RatingInputRow(
                            title: 'Value',
                            hint: 'Is the rent worth it?',
                            rating: _value,
                            onRatingChanged: (val) {
                              setState(() {
                                _value = val;
                                _ratingsError = null;
                              });
                            },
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

                    // Overall Line (only when all 4 are rated)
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
                            RatingStars(
                              rating: _averageRating,
                              size: 16,
                            ),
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

                    // Feedback Card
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
                              border: Border.all(
                                color: AppColors.border,
                                width: 1,
                              ),
                            ),
                            padding: const EdgeInsets.all(14),
                            child: TextField(
                              controller: _feedbackController,
                              minLines: 5,
                              maxLines: 8,
                              maxLength: 500,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: AppColors.text,
                              ),
                              decoration: const InputDecoration(
                                hintText:
                                    'Tell future boarders what living here is really like',
                                hintStyle: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSub,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                counterText: '',
                              ),
                              onChanged: (_) {
                                if (_feedbackError != null) {
                                  setState(() {
                                    _feedbackError = null;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${_feedbackController.text.length} / 500',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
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

            // Fixed Bottom Bar (84 tall, white, 1px top border, padding 14x20)
            Container(
              height: 84,
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
              child: Center(
                child: PrimaryButton(
                  label: 'Submit review',
                  height: 54,
                  radius: 16,
                  onPressed: _submitReview,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
