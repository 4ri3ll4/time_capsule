# Time Capsule

**Preserve today for tomorrow.** A secure digital vault where friends and family can seal messages, photos, and voice notes to be opened on a specific future date.

## Download
[Download the latest APK](https://github.com/4ri3ll4/time_capsule/releases/latest)

## Features
- **Secure Authentication:** Create an account and log in with Firebase.
- **Time-Locked Vaults:** Set a specific date and time in the future for a capsule to unlock.
- **Friend Search:** Find other users by their unique display name.
- **Rich Memories:** Add text, photos (via Cloudinary), and voice notes to your memories.
- **Memory Wall:** Once unlocked, view a beautiful scrapbook of everyone's memories.
- **Social Interactions:** Like and comment on memories inside the unlocked vault.
- **Privacy First:** Firebase Security Rules ensure a capsule is strictly locked until the timer runs out.
- **Dark Mode:** Toggle between the elegant light and dark themes.
- **Smart Notifications:** Get a local push notification when a capsule is ready to open.

## Screenshots

| Login | Profile | Received Vaults |
|:---:|:---:|:---:|
| <img src="screenshots/login.png" width="250"> | <img src="screenshots/profile.png" width="250"> | <img src="screenshots/received.png" width="250"> |

| Create a Vault | Sent Vaults | Sealed Capsule |
|:---:|:---:|:---:|
| <img src="screenshots/create.png" width="250"> | <img src="screenshots/sent.png" width="250"> | <img src="screenshots/sealed_capsule.png" width="250"> |

| Like & Comment |
|:---:|
| <img src="screenshots/like_comment.png" width="250"> |

## How it is built
- **Frontend:** Flutter & Dart
- **State Management:** Provider (4-layer architecture: models, repositories, state, screens)
- **Backend:** Firebase Authentication & Cloud Firestore
- **Storage:** Cloudinary (Photos and Audio)
- **Local Notifications:** `flutter_local_notifications` with timezone scheduling

## Run it yourself
1. Clone the repository.
2. Run `flutter pub get`.
3. Set up a Firebase project and add your `google-services.json` to `android/app/`.
4. Enable Email/Password authentication and Firestore in production mode.
5. Publish the Firestore Security Rules (found in the repository).
6. Run `flutter run`.

## Author
**RUREBWAYIRE AMPOZE Ariella** - 27640