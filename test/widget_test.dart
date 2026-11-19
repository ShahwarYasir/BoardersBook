import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:boardersbook/data/mock_hostels.dart';
import 'package:boardersbook/data/review_store.dart';
import 'package:boardersbook/models/hostel_photo.dart';
import 'package:boardersbook/repositories/hostel_photo_repository.dart';
import 'package:boardersbook/screens/hostel_detail_screen.dart';
import 'package:boardersbook/screens/hostel_gallery_screen.dart';
import 'package:boardersbook/screens/hostel_list_screen.dart';
import 'package:boardersbook/screens/login_screen.dart';
import 'package:boardersbook/screens/photo_viewer_screen.dart';
import 'package:boardersbook/screens/splash_screen.dart';
import 'package:boardersbook/theme/app_theme.dart';
import 'package:boardersbook/widgets/empty_reviews_card.dart';
import 'package:boardersbook/widgets/menu_card.dart';
import 'package:boardersbook/widgets/photo_grid.dart';
import 'package:boardersbook/widgets/room_row.dart';

Widget createTestApp(Widget home) {
  return ChangeNotifierProvider.value(
    value: ReviewStore.instance,
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: home,
    ),
  );
}

void setPhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  tester.view.devicePixelRatio = 2.0;
}

class FakePhotoRepo implements HostelPhotoRepository {
  final Map<String, List<HostelPhoto>> data;
  FakePhotoRepo(this.data);

  @override
  Future<List<HostelPhoto>> photosFor(String hostelId) async {
    return data[hostelId] ?? [];
  }
}

void main() {
  testWidgets('Splash screen displays logo and navigates to login after 2.5s',
      (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createTestApp(const SplashScreen()));

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Login screen validates inputs and navigates to HostelListScreen',
      (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createTestApp(const LoginScreen()));

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Log in to read and write honest hostel reviews.'),
        findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);

    // Tap Log in with empty fields -> shows validation SnackBar
    await tester.tap(find.text('Log in'));
    await tester.pump();
    expect(find.text('Please enter both email and password.'), findsOneWidget);

    // Enter email and password
    final textFields = find.byType(TextField);
    await tester.enterText(textFields.at(0), 'student@example.com');
    await tester.enterText(textFields.at(1), 'secretpassword');
    await tester.pump();

    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.byType(HostelListScreen), findsOneWidget);
  });

  testWidgets('HostelListScreen displays 4 real hostels and filters work',
      (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(createTestApp(const HostelListScreen()));

    expect(find.text('Find your hostel'), findsOneWidget);
    expect(find.text('Hostel City, Islamabad'), findsOneWidget);

    // 4 hostels present in mock data
    expect(find.text('The Premium Hostels'), findsOneWidget);
    expect(find.text('Bread and Bed Group of Hostels'), findsOneWidget);

    // Scroll down to see remaining hostels
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Palmetto Heights'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('White Palace'), findsOneWidget);

    // Scroll back to top
    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();

    // Check pricing display and missing data handling
    expect(find.textContaining('Rs 18,000', findRichText: true), findsWidgets);
    expect(find.text('No reviews'), findsWidgets); // All start with 0 reviews

    // Test Search filtering by name
    await tester.enterText(find.byType(TextField), 'Palmetto');
    await tester.pumpAndSettle();
    expect(find.text('Palmetto Heights'), findsOneWidget);
    expect(find.text('The Premium Hostels'), findsNothing);

    // Test Search filtering by street
    await tester.enterText(find.byType(TextField), 'Street 5');
    await tester.pumpAndSettle();
    expect(find.text('The Premium Hostels'), findsOneWidget);
    expect(find.text('Bread and Bed Group of Hostels'), findsOneWidget);

    // Clear search
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();

    // Test Boys filter chip
    await tester.tap(find.text('Boys'));
    await tester.pumpAndSettle();
    expect(find.text('Bread and Bed Group of Hostels'), findsOneWidget);
    expect(find.text('Palmetto Heights'), findsOneWidget);
    expect(find.text('The Premium Hostels'), findsNothing);
    expect(find.text('White Palace'), findsNothing);

    // Test Girls filter chip
    await tester.tap(find.text('Girls'));
    await tester.pumpAndSettle();
    expect(find.text('The Premium Hostels'), findsOneWidget);
    expect(find.text('Bread and Bed Group of Hostels'), findsNothing);
    expect(find.text('Palmetto Heights'), findsNothing);

    // Test All filter chip
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('The Premium Hostels'), findsOneWidget);
    expect(find.text('Bread and Bed Group of Hostels'), findsOneWidget);

    // Test Budget filter chip
    await tester.ensureVisible(find.text('Budget'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Budget'));
    await tester.pumpAndSettle();
    expect(find.text('The Premium Hostels'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('White Palace'), findsOneWidget);
  });

  testWidgets(
      'HostelDetailScreen displays full details and EmptyReviewsCard for real hostel',
      (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final premium = mockHostels.firstWhere((h) => h.id == 'premium_hostels');
    final fakeRepo = FakePhotoRepo({
      'premium_hostels': [
        const HostelPhoto(
          path: 'assets/hostels/premium_hostels/building_1.jpg',
          category: PhotoCategory.building,
          order: 1,
        ),
        const HostelPhoto(
          path: 'assets/hostels/premium_hostels/bi_1.jpg',
          category: PhotoCategory.bi,
          order: 1,
        ),
        const HostelPhoto(
          path: 'assets/hostels/premium_hostels/tri_1.jpg',
          category: PhotoCategory.tri,
          order: 1,
        ),
        const HostelPhoto(
          path: 'assets/hostels/premium_hostels/mess_1.jpg',
          category: PhotoCategory.mess,
          order: 1,
        ),
        const HostelPhoto(
          path: 'assets/hostels/premium_hostels/washroom_1.jpg',
          category: PhotoCategory.washroom,
          order: 1,
        ),
        const HostelPhoto(
          path: 'assets/hostels/premium_hostels/menu_1.jpg',
          category: PhotoCategory.menu,
          order: 1,
        ),
      ],
    });

    await tester.pumpWidget(
      createTestApp(
        HostelDetailScreen(
          hostelId: premium.id,
          photoRepository: fakeRepo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Title Block
    expect(find.text('The Premium Hostels'), findsOneWidget);
    expect(find.text('Street 5'), findsOneWidget);
    expect(find.text('No reviews yet'), findsWidgets);
    expect(find.text('Make yourself at home'), findsOneWidget);
    expect(find.text('Girls only'), findsOneWidget);

    // 2. Rooms and rent
    expect(find.text('Rooms and rent'), findsOneWidget);
    expect(find.text('Bi sharing'), findsOneWidget);
    expect(find.text('Tri sharing'), findsOneWidget);
    expect(find.textContaining('Rs 22,000', findRichText: true), findsOneWidget);
    expect(find.text('Deposit Rs 6,000 · First month Rs 28,000'), findsOneWidget);
    expect(find.text('Deposit Rs 6,000 · First month Rs 24,000'), findsOneWidget);
    expect(find.byType(RoomRow), findsNWidgets(2));

    // 3. Facilities
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Facilities'), findsOneWidget);
    expect(find.text('WiFi'), findsOneWidget);
    expect(find.text('Generator Backup'), findsOneWidget);
    expect(find.text('Water Supply 24/7'), findsOneWidget);
    expect(find.text('Cooking Allowed'), findsOneWidget);

    // 4. Photos
    expect(find.text('Photos'), findsOneWidget);

    // 5. Mess menu
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Mess menu'), findsOneWidget);
    expect(find.byType(MenuCard), findsOneWidget);
    expect(find.text('View full menu'), findsOneWidget);

    // 6. Ratings
    expect(find.text('Ratings'), findsOneWidget);
    expect(find.byType(EmptyReviewsCard), findsOneWidget);
    expect(
        find.text('Be the first boarder to review this hostel.'), findsOneWidget);

    // Bottom Bar
    expect(find.text('Starting from'), findsOneWidget);
    expect(find.text('Write a review'), findsWidgets);
  });

  testWidgets('HostelDetailScreen handles White Palace missing data gracefully',
      (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final whitePalace = mockHostels.firstWhere((h) => h.id == 'white_palace');
    final fakeRepo = FakePhotoRepo({'white_palace': []});

    await tester.pumpWidget(
      createTestApp(
        HostelDetailScreen(
          hostelId: whitePalace.id,
          photoRepository: fakeRepo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('White Palace'), findsOneWidget);
    expect(find.text('Street 5'), findsOneWidget);
    expect(find.text('No reviews yet'), findsWidgets);

    // Hidden sections because of missing data:
    expect(find.text('Rooms and rent'), findsNothing);
    expect(find.text('Facilities'), findsNothing);
    expect(find.text('Photos'), findsNothing);
    expect(find.text('Mess menu'), findsNothing);

    // Ratings empty state card is present:
    expect(find.text('Ratings'), findsOneWidget);
    expect(find.byType(EmptyReviewsCard), findsOneWidget);

    // Bottom bar shows Rent not listed:
    expect(find.text('Rent not listed'), findsOneWidget);
  });

  testWidgets('HostelGalleryScreen shows filtered grid and handles empty state',
      (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final premium = mockHostels.firstWhere((h) => h.id == 'premium_hostels');
    final fakeRepo = FakePhotoRepo({
      'premium_hostels': [
        const HostelPhoto(
          path: 'assets/hostels/premium_hostels/building_1.jpg',
          category: PhotoCategory.building,
          order: 1,
        ),
        const HostelPhoto(
          path: 'assets/hostels/premium_hostels/bi_1.jpg',
          category: PhotoCategory.bi,
          order: 1,
        ),
        const HostelPhoto(
          path: 'assets/hostels/premium_hostels/tri_1.jpg',
          category: PhotoCategory.tri,
          order: 1,
        ),
        const HostelPhoto(
          path: 'assets/hostels/premium_hostels/menu_1.jpg',
          category: PhotoCategory.menu,
          order: 1,
        ),
      ],
      'white_palace': [],
    });

    // 1. With photos
    await tester.pumpWidget(
      createTestApp(
        HostelGalleryScreen(
          hostel: premium,
          photoRepository: fakeRepo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('The Premium Hostels'), findsOneWidget);
    expect(find.text('All (3)'), findsOneWidget); // excludes menu
    expect(find.text('Building (1)'), findsOneWidget);
    expect(find.text('Bi sharing (1)'), findsOneWidget);
    expect(find.text('Tri sharing (1)'), findsOneWidget);
    expect(find.text('Menu (1)'), findsOneWidget);
    expect(find.byType(PhotoGrid), findsOneWidget);

    // Tap "Building (1)" chip
    await tester.tap(find.text('Building (1)'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoGrid), findsOneWidget);

    // 2. Empty state (White Palace)
    final whitePalace = mockHostels.firstWhere((h) => h.id == 'white_palace');
    await tester.pumpWidget(
      createTestApp(
        HostelGalleryScreen(
          hostel: whitePalace,
          photoRepository: fakeRepo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No photos yet'), findsOneWidget);
    expect(find.text('Photos will appear here once they are added.'),
        findsOneWidget);
  });

  testWidgets('PhotoViewerScreen displays counter, close button, and category',
      (tester) async {
    setPhoneSize(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const photos = [
      HostelPhoto(
        path: 'assets/hostels/premium_hostels/building_1.jpg',
        category: PhotoCategory.building,
        order: 1,
      ),
      HostelPhoto(
        path: 'assets/hostels/premium_hostels/bi_1.jpg',
        category: PhotoCategory.bi,
        order: 1,
      ),
    ];

    await tester.pumpWidget(
      createTestApp(
        const PhotoViewerScreen(
          photos: photos,
          initialIndex: 0,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Building'), findsOneWidget);
    expect(find.bySemanticsLabel('Close photo viewer'), findsOneWidget);
  });
}
