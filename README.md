# BoardersBook

BoardersBook is a Flutter app that puts hostel and food information for Hostel City, Islamabad in one place. Students can browse hostels with photos, compare rents for single, bi and tri sharing rooms, and read reviews from people who live there. A food section lists nearby eating places with menus, locations and reviews.

It was built as the semester project for Mobile Application Development at COMSATS University Islamabad.

## Features

- Sign up and log in with email and password or with Google. Password reset by email. Guests can browse without an account.
- A hostel list with search, category chips (All, Boys, Girls, Budget, Top rated) and a filter sheet for hostel type, maximum rent, room type and facilities.
- Hostel detail pages with rent and deposit per room type, facilities, a photo gallery (building, rooms, washrooms, mess, menu) and sharing through the phone share sheet.
- Reviews with four ratings (cleanliness, food, security, value) and a written comment. Each user has one review per hostel, and writing again replaces it.
- A Verified boarder badge. A resident enters a secret code for their hostel, and Firestore security rules check it.
- Photos added from the camera or gallery by verified boarders, shown under a Community tab in the gallery.
- Side-by-side comparison of two hostels.
- Favorites saved to the user's account.
- A food section with places, menus and reviews.
- A map with hostel and food markers, built on OpenStreetMap.

## Tech stack

| Layer | Technology |
|---|---|
| App | Flutter and Dart, with Provider for state |
| Authentication | Firebase Authentication (email and password, Google) |
| Database | Cloud Firestore |
| Maps | flutter_map, OpenStreetMap tiles, latlong2 |
| Media | image_picker for camera and gallery, share_plus for sharing |
| Version control | Git and GitHub |

Hostel and food listings are kept in the app as Dart data. Users, reviews, community photos, favorites and verification codes are stored in Firestore. Listing photos are bundled as app assets. Photos added by users are compressed and stored in Firestore, because Firebase Storage needs a paid plan.

## Getting started

You need the Flutter SDK, and the Firebase CLI if you want to use your own Firebase project.

```bash
git clone https://github.com/ShahwarYasir/BoardersBook.git
cd BoardersBook
flutter pub get
flutter run -d chrome
```

The repository includes `lib/firebase_options.dart` and `android/app/google-services.json`, so the app connects to the project's Firebase backend without extra setup.

To build an Android APK:

```bash
flutter build apk
```

### Using your own Firebase project

1. Create a Firebase project. Under Authentication, enable Email/Password and Google (set a support email for Google). Under Firestore Database, create a database.
2. Install the FlutterFire CLI and connect the app:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=<your-project-id> --platforms=android,web
   ```
   This regenerates `lib/firebase_options.dart` and `google-services.json`.
3. Publish the rules. Open Firestore Database, then Rules, paste the contents of `firestore.rules` and click Publish.
4. Create the verification codes (see below).
5. For Google sign-in on an Android phone, add your app's SHA-1 key under Project settings, then your Android app.

### Verification codes

Each hostel has one secret code that its warden or owner gives to residents. In the Firebase console, open Firestore Database, then Data, and create a collection named `hostel_codes`. Add one document per hostel with the hostel id as the document id and a single string field named `code`. The app cannot read this collection. Only the security rules compare it with what a user enters. If a code leaks, edit that one document.

## Project structure

```
lib/
  data/          Hostel and food data, stores for reviews and favorites, map locations
  models/        Hostel, food place and review models
  repositories/  Hostel photo loading
  screens/       All screens
  services/      Authentication service
  theme/         Colors and theme
  utils/         Helpers such as sharing
  widgets/       Reusable widgets, including the filter sheet
assets/
  hostels/<hostel id>/   Photos for each hostel
  images/                Logos and backgrounds
firestore.rules          Firestore security rules
```

## Firestore data

| Path | Contents |
|---|---|
| `users/{uid}` | Name, email, creation time and favorite hostel ids |
| `verified_boarders/{uid}` | The hostel a user has verified for |
| `hostels/{id}/reviews/{uid}` | One review per user, with ratings, comment and verified flag |
| `hostels/{id}/photos/{photoId}` | Community photos from verified boarders |
| `hostel_codes/{id}` | The secret code for a hostel, not readable from the app |
| `food_places/{id}/reviews/{uid}` | One food review per user |

## Security rules

`firestore.rules` defines what the app can do, because the client code can be changed by anyone. In short:

- Anyone can read reviews and photos. Only logged-in users can write, and only under their own user id.
- A comment must be 10 to 1000 characters and a rating must be between 1 and 5.
- A review can carry the verified flag only if the user has entered the correct code for that hostel.
- Only verified boarders of a hostel can add photos to it, with a size limit, and only the uploader can delete a photo.
- Users can read and write only their own profile and favorites.

The rules in the repo do not change the live database. After editing `firestore.rules`, paste it into the Firebase console and publish it.

## Adding or changing a hostel

1. Add the photos to `assets/hostels/<hostel id>/` and register the folder under `assets:` in `pubspec.yaml`.
2. Add the hostel to `lib/data/mock_hostels.dart`. The `id` must match the folder name exactly.
3. Add its coordinates to `lib/data/map_locations.dart` so it appears on the map.
4. Add a document for it in `hostel_codes` if you want boarders to verify.

The gallery sorts photos by file name prefix: `building_`, `single_`, `bi_`, `tri_`, `fourseater_`, `washroom_`, `mess_` (or `kitchen_`) and `menu_`. Keep each image under about 500 KB. Fully restart the app after adding assets, since hot reload does not pick them up.

## Known limitations

- Rents, facilities, floors and descriptions for the Khushal One, Musarat, Nafees, Royal and Shani hostels are sample data. Their names, photos and map coordinates are real.
- Map pins for the original four hostels are approximate.
- Listings are stored in the app, so changing one needs a new build.
- Community photos are stored in Firestore at reduced quality. Removing an inappropriate photo is done by hand in the Firebase console.
- The project is set up for Android and web. An iOS build needs a Mac, iOS Firebase settings and camera permission text in `Info.plist`.

## Authors

- Dur-e-Shahwar (CIIT/SP24-BAI-013/ISB)
- Hasana Zahid (CIIT/SP24-BAI-060/ISB)

BS Artificial Intelligence, 2024-2028, COMSATS University Islamabad.
