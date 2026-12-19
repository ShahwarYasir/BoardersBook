import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../data/favorites_store.dart';
import '../data/review_store.dart';
import '../models/hostel.dart';
import '../services/auth_service.dart';
import '../services/boarder_service.dart';
import '../widgets/verify_boarder_sheet.dart';
import '../theme/app_colors.dart';
import '../widgets/primary_button.dart';
import 'hostel_detail_screen.dart';
import 'login_screen.dart';

/// Profile tab body: account info and logout. Guests see a login prompt.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to log in again to write reviews.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await AuthService.instance.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _goToLogin(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    final user = auth.currentUser;
    final loggedIn = user != null;
    final name = loggedIn ? auth.displayName : 'Guest';
    final initials = loggedIn ? auth.initials : 'G';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Profile',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.navy,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.beige,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        loggedIn
                            ? (user.email ?? '')
                            : 'Browsing without an account',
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
          const SizedBox(height: 16),
          if (loggedIn) ...[
            _infoTile(
              LucideIcons.lock,
              'Account',
              'Signed in. Your reviews show under your name.',
            ),
            const SizedBox(height: 24),
            const Text(
              'My hostel',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 10),
            _myHostel(context),
            const SizedBox(height: 24),
            const Text(
              'Saved hostels',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 10),
            _savedHostels(context),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Log out',
              isOutlined: true,
              onPressed: () => _logout(context),
            ),
          ] else ...[
            _infoTile(
              LucideIcons.user,
              'Guest mode',
              'Log in to write reviews and save your favorite hostels.',
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Log in or sign up',
              onPressed: () => _goToLogin(context),
            ),
          ],
        ],
      ),
    );
  }

  Widget _myHostel(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([BoarderService.instance, ReviewStore.instance]),
      builder: (context, _) {
        final id = BoarderService.instance.hostelId;
        if (id == null) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Do you live in a hostel?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Enter your hostel code to become a verified boarder. '
                  'Your reviews get a badge and you can add photos.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSub),
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Verify as boarder',
                  height: 48,
                  onPressed: () async {
                    final ok = await showVerifyBoarderSheet(context);
                    if (ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('You are now a verified boarder.')),
                      );
                    }
                  },
                ),
              ],
            ),
          );
        }
        final name = ReviewStore.instance.hostelById(id)?.name ?? id;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.tagBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.verified, color: AppColors.teal, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const Text(
                      'Verified boarder',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textSub),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => BoarderService.instance.leave(),
                child: const Text('Remove'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _savedHostels(BuildContext context) {
    return ListenableBuilder(
      listenable:
          Listenable.merge([FavoritesStore.instance, ReviewStore.instance]),
      builder: (context, _) {
        final hostels = FavoritesStore.instance.ids
            .map((id) => ReviewStore.instance.hostelById(id))
            .whereType<Hostel>()
            .toList();
        if (hostels.isEmpty) {
          return const Text(
            'No saved hostels yet. Tap the heart on a hostel to save it.',
            style: TextStyle(fontSize: 13, color: AppColors.textSub),
          );
        }
        return Column(
          children: [
            for (final h in hostels)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                // Material (not DecoratedBox) so the ListTile can paint its
                // ink splash and background correctly.
                child: Material(
                  color: AppColors.white,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: ListTile(
                    title: Text(
                      h.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    subtitle: Text(
                      h.locationLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSub,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.favorite,
                      color: AppColors.error,
                      size: 20,
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => HostelDetailScreen(hostelId: h.id),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _infoTile(IconData icon, String title, String body) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.tagBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.teal),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSub,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}