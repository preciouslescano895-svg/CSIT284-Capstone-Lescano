
# Lost & Found Board

## Developer Information

- Student Name: Precious S. Lescano
- Course: CSIT284 - Platform-based Development (Mobile)
- Section: G01
- Program: Bachelor of Science in Information Technology
- University: Cebu Institute of Technology - University
- Workstation Number: 16
- Project: X6 - Lost & Found Board

## Project Overview

Lost & Found Board is a Flutter application designed to help
students report lost belongings and find items within the
school community.

Students sometimes lose personal belongings on campus and
have difficulty locating them or contacting the person who
found them. This application provides a centralized platform
where students can report, browse, and search for lost and
found items.

Users can create posts by providing an item name, photo,
description, location, and contact information. They can
also edit and delete their own posts and mark items as
claimed once they have been returned.

The application uses Firebase to store and retrieve data.
It opens directly to the homepage without requiring users
to manually log in or create an account.

## Project Objectives

- Provide a convenient platform for reporting lost and found items.
- Help students recover their missing belongings.
- Allow users to browse, search, and filter reported items.
- Implement Create, Read, Update, and Delete (CRUD) operations.
- Store and retrieve item information using Firebase.
- Provide a simple, accessible, and user-friendly interface.

## Features

### Homepage and Dashboard

- Display the total number of lost and found items.
- Display reported items with photos and status indicators.
- Provide quick access to search and category filters.
- Display a responsive item gallery.

### Browse and Search

- Browse all reported items.
- Search items by name or description.
- Filter items by All Items, Lost, or Found.
- Display a message when no matching items are found.

### Create a Post

- Select Lost Item or Found Item.
- Enter the item name and description.
- Provide contact information.
- Upload a photo from the device.
- Add a photo using an image URL.
- Validate required information before publishing.

### Item Details

- View the item photo and complete description.
- View contact information.
- Copy contact information using the copy button.
- View the item's category and current status.
- Edit or delete posts owned by the current user.
- Mark an item as claimed.

### Backend Features

- Real-time database updates.
- Persistent data storage.
- Automatic Firebase anonymous authentication.
- Post ownership identification.
- Firebase security rules.

### Navigation

The application has three main navigation options:

- Home
- Browse
- Post

## CRUD Functionality

| Operation | Implementation |
|-----------|----------------|
| Create | Publish a new lost or found item. |
| Read | Browse, search, filter, and view item information. |
| Update | Edit own posts and mark items as claimed. |
| Delete | Remove posts owned by the current user. |

## Technology Stack

| Technology | Purpose |
|------------|---------|
| Flutter | Application development framework |
| Dart | Programming language |
| Material 3 | User interface components |
| Firebase Core | Firebase initialization |
| Cloud Firestore | Database storage and retrieval |
| Firebase Authentication | Automatic user identification |
| Image Picker | Selecting photos from the device |
| Flutter Test | Automated application model testing |
| Visual Studio Code | Code editor |
| Git | Version control |
| GitHub | Source code repository |

### Flutter Packages

- firebase_core
- cloud_firestore
- firebase_auth
- image_picker
- flutter_test (development dependency)

Flutter's built-in Clipboard functionality is also used
to allow users to copy contact information.

## Installation and Setup Instructions

### Prerequisites

Make sure the following are installed:

- Flutter SDK
- Dart SDK (included with Flutter)
- Visual Studio Code or Android Studio
- Git
- Google Chrome or a configured mobile development environment
- Internet connection

### Step 1: Clone the Repository

```bash
git clone https://github.com/preciouslescano895-svg/CSIT284-Capstone-Lescano.git
```

### Step 2: Open the Flutter Project

```bash
cd CSIT284-Capstone-Lescano/capstone_lescano/lost_found_board
```

Open the project in Visual Studio Code.

### Step 3: Install Dependencies

```bash
flutter pub get
```

### Step 4: Configure Firebase

The application uses Firebase Authentication and Cloud
Firestore.

The Firebase configuration is handled through
lib/firebase_options.dart.

When using a separate Firebase project:

1. Create a Firebase project.
2. Enable Anonymous Authentication.
3. Create a Cloud Firestore database.
4. Configure the Firestore security rules.
5. Configure the Flutter application using FlutterFire CLI.

```bash
flutterfire configure
```

The Firebase CLI and FlutterFire CLI must be installed
before running the configuration command.

### Step 5: Run the Application

To run using Google Chrome:

```bash
flutter run -d chrome
```

To run using a configured mobile device or emulator:

```bash
flutter devices
flutter run
```

Select the appropriate device when prompted.

The application opens directly to the homepage.

The application has been tested using Google Chrome.
Mobile device compatibility should be verified separately.

## Screenshots

The following screenshots will show the main screens and
functionalities of the application.

### Homepage

![Homepage](screenshots/home.png)

The homepage displays the dashboard, item counts, search
bar, category filters, and reported items.

### Browse Screen

![Browse Screen](screenshots/browse.png)

The Browse screen allows users to search and filter
reported items.

### Create a Post

![Create a Post](screenshots/create-post.png)

Users can enter item information and select whether the
item is lost or found.

### Contact Details and Photo Upload

![Contact and Photo Upload](screenshots/photo-upload.png)

Users can provide their contact information and upload
an item photo.

### Item Details

![Item Details](screenshots/item-details.png)

This screen displays the complete item information,
contact details, and current status.

### Edit Post

![Edit Post](screenshots/edit-post.png)

Users can update the information of their own posts.

### Claimed Item

![Claimed Item](screenshots/claimed.png)

The item status changes to Claimed after confirmation.

## Application Architecture

The application uses a simple and organized structure
that separates the data model, screens, widgets,
and application theme.

### System Architecture

```mermaid
flowchart TD
    A[User] --> B[Flutter Application]
    B --> C[Home and Browse Screens]
    B --> D[Create and Edit Post Screen]
    B --> E[Item Details Screen]
    B --> F[Firebase Authentication]
    C --> G[Cloud Firestore]
    D --> C
    E --> G
    F --> G
```

### Navigation Flow

```mermaid
flowchart TD
    A[Open Application] --> B[Home]
    B --> C[Browse]
    B --> D[Create Post]
    C --> E[Item Details]
    B --> E
    D --> B
    E --> F[Edit Post]
    E --> G[Mark as Claimed]
    E --> H[Delete Post]
    F --> E
    G --> E
    H --> B
```

### State Management

The application uses Flutter's built-in state management
approach.

StatefulWidget and setState() are used to manage:

- Search input
- Category filters
- Navigation selection
- Form inputs
- Photo selection

StreamBuilder is used to retrieve and display real-time
updates from Cloud Firestore.

FutureBuilder is used during automatic Firebase user
initialization.

TextEditingController is used to manage user input
in text fields.

## Database Structure

The application uses Cloud Firestore, a NoSQL database,
to store lost and found item information.

### Collection Name

    items

### Document Fields

| Field | Data Type | Description |
|-------|-----------|-------------|
| title | String | Name of the item |
| description | String | Item description and location |
| contact | String | Contact number or email address |
| imageUrl | String | Image URL or Base64 image data |
| type | String | Lost or found category |
| ownerId | String | Firebase user ID of the post creator |
| isClaimed | Boolean | Current claimed status |

Each item has a unique Firestore document ID.

### Sample Document

```json
{
  "title": "Black Umbrella",
  "description": "Found near the school library.",
  "contact": "student@example.com",
  "imageUrl": "https://example.com/umbrella.jpg",
  "type": "found",
  "ownerId": "sample-user-id",
  "isClaimed": false
}
```

This is an example of the database structure and does
not represent an actual Firebase document.

### Firebase Authentication

The application uses anonymous authentication to identify
users automatically without requiring a manual login.

Each user receives a Firebase user ID that is used to
identify the posts they create.

Existing authenticated sessions can also be retained.

### Firebase Security Rules

The database uses security rules with the following
permissions:

- Authenticated users can read reported items.
- Authenticated users can create their own posts.
- Only the post owner can edit or delete their posts.
- Authenticated users can mark available items as claimed.
- Claimed items cannot be changed back to available
  through the current application.

## Project Structure

```text
CSIT284-Capstone-Lescano/
├── README.md
├── screenshots/
└── capstone_lescano/
    └── lost_found_board/
        ├── android/
        ├── ios/
        ├── web/
        ├── lib/
        │   ├── main.dart
        │   ├── firebase_options.dart
        │   ├── models/
        │   │   └── lost_found_item.dart
        │   ├── screens/
        │   │   ├── home_screen.dart
        │   │   └── post_item_screen.dart
        │   ├── widgets/
        │   │   └── item_card.dart
        │   └── theme/
        │       └── app_theme.dart
        ├── test/
        │   └── widget_test.dart
        ├── firebase.json
        ├── pubspec.yaml
        └── pubspec.lock
```

### File Responsibilities

| File | Responsibility |
|------|----------------|
| main.dart | Initializes Firebase and launches the application. |
| firebase_options.dart | Contains Firebase project configuration. |
| lost_found_item.dart | Defines the item model and data conversion. |
| home_screen.dart | Handles navigation, search, filtering, and CRUD operations. |
| post_item_screen.dart | Handles creating and editing posts, form validation, and photo selection. |
| item_card.dart | Displays complete item information and contact actions. |
| app_theme.dart | Defines the application colors and theme. |
| widget_test.dart | Tests item model data conversion. |
| pubspec.yaml | Defines project dependencies and configuration. |

## User Interface Design

The application uses Material 3 components with a warm
and consistent color palette.

| Color | Hex Code |
|-------|----------|
| Dark Walnut | #392B23 |
| Olive Leather | #565B38 |
| Antique Brass | #B49A60 |
| Textured Plaster | #EAE5DB |

The user interface was designed to be simple, organized,
and easy to navigate.

The homepage and item details screen were further polished
to improve spacing, readability, photo presentation, and
responsiveness.

## Error Handling and Validation

The application includes basic error handling and form
validation.

- Empty item names are not accepted.
- Empty descriptions are not accepted.
- Contact information is required.
- A photo or valid image URL is required.
- Oversized uploaded photos are rejected.
- Unavailable images display a placeholder.
- Confirmation messages appear before deleting posts.
- Confirmation messages appear before marking items as claimed.
- Firebase operation errors display feedback messages.
- Successfully completed operations display confirmation messages.

## Development Timeline

### Week 1 - Project Setup

- Created the Flutter project.
- Developed the initial application screens.
- Added dummy data.
- Implemented basic navigation.

### Week 2 - Backend Integration

- Integrated Firebase Firestore.
- Implemented database storage and retrieval.
- Added photo uploading.
- Implemented CRUD operations.
- Configured Firebase security rules.

### Week 3 - UI Improvement and Testing

- Improved the application layout and color palette.
- Added bottom navigation.
- Removed manual login and registration.
- Implemented automatic user identification.
- Tested the application features.
- Fixed coding issues.
- Polished the homepage and item details screen.
- Added the copy-contact feature.
- Prepared project documentation.

## Challenges and Solutions

| Challenge | Solution |
|-----------|----------|
| Data was initially stored temporarily. | Integrated Firebase Firestore for persistent storage. |
| Manual login made the application more complicated. | Used Firebase anonymous authentication. |
| Firebase Storage required billing for the intended setup. | Used Base64 photo data in Firestore for the classroom prototype. |
| Users needed to manage their own posts. | Added ownership IDs and Firebase security rules. |
| The initial interface required excessive scrolling. | Improved the layout and reduced unnecessary spacing. |
| Flutter analysis detected coding issues. | Corrected the reported issues and updated the outdated test. |

## Testing Results

The application was manually tested using Google Chrome.

| Test | Result |
|------|--------|
| Open application without manual login | Passed |
| Create a post | Passed |
| View existing posts | Passed |
| Upload a photo | Passed |
| Edit a post | Passed |
| Mark as claimed | Passed |
| Delete a post | Passed |
| Search items | Passed |
| Category filtering | Passed |
| Display polished interface | Passed |
| Flutter code analysis | No issues found |
| Automated item model test | Passed |

The latest recorded code analysis and automated test
were completed on December 2, 2026.

### Testing Commands

```bash
flutter analyze
flutter test
```

The automated test verifies the conversion of item data
to and from the application's data model.

## Sample Data

The application contains 10 sample posts stored in
Cloud Firestore for demonstration purposes.

- 6 lost items
- 4 found items

The sample posts are demonstration data rather than
actual lost and found reports.

## Known Limitations

- The application is a classroom prototype.
- It does not include chat or messaging functionality.
- Users communicate through the provided contact information.
- An internet connection is needed for online database operations.
- Uploaded photos are limited to 300 KB after resizing.
- Uploaded photos are stored as Base64 data in Firestore.
- Anonymous users may lose access to managing their posts
  when browser data is cleared or when changing devices.
- Older sample posts without ownership information cannot
  be edited or deleted through the application.
- Contact information is visible to authenticated users,
  including automatically authenticated guests.
- Any authenticated user can mark an available item as claimed.
- The application has been tested primarily using Chrome.

## Future Improvements

Possible improvements for future versions include:

- Add school email verification for student accounts.
- Add a My Posts section for easier post management.
- Restrict claimed status updates to authorized users.
- Improve photo storage using Firebase Storage.
- Add date and time information to each post.
- Add more specific item categories.
- Add notifications for matching lost and found items.
- Improve database validation and privacy protection.
- Conduct more testing on Android and iOS devices.

## Conclusion

Lost & Found Board provides a simple and convenient
platform for students to report and recover missing
belongings within the school community.

The application demonstrates Flutter development,
Firebase integration, CRUD operations, state management,
form validation, and responsive user interface design.

Through this project, I improved my programming,
problem-solving, database management, and application
development skills.

The application achieves its main objectives while
keeping the features simple and easy to use.
