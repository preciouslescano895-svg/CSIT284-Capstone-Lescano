
# Lost & Found Board

**Project:** X6 - Lost & Found Board  
**Name:** Precious S. Lescano  
**Workstation Number:** YOUR WORKSTATION NUMBER

## Project Description

Lost & Found Board is a Flutter application designed to help
students report lost belongings and find items within the
school community.

Users can post lost or found items by providing a photo,
item name, description, location, and contact information.
They can also browse, search, filter, edit, and delete their
own posts. Items can be marked as claimed once they have
been returned to their owners.

The application uses Firebase to store and retrieve data.
Users can access the application directly without manually
logging in or creating an account.

## Project Objectives

- Provide a convenient way to report lost and found items.
- Help students recover their missing belongings.
- Allow users to easily search and browse reported items.
- Store and retrieve item information using Firebase.
- Provide a simple and user-friendly interface.

## Features

- Lost and Found Dashboard
- Create Lost or Found Posts
- Upload Photos from Gallery
- Image URL Support
- Item Description and Location
- Contact Information
- Browse and Search Items
- Filter Lost and Found Items
- View Item Details
- Edit Own Posts
- Delete Own Posts
- Mark Items as Claimed
- Real-time Firebase Data Updates
- Automatic Firebase Anonymous Authentication
- Home, Browse, and Post Navigation

## CRUD Functionality

| Operation | Description |
|-----------|-------------|
| Create | Add a new lost or found item. |
| Read | View and browse existing posts. |
| Update | Edit own posts or mark items as claimed. |
| Delete | Remove posts owned by the current user. |

## Technologies Used

- Flutter - Application development framework
- Dart - Programming language
- Firebase Firestore - Database
- Firebase Authentication - Automatic user identification
- Image Picker - Selecting photos from the device
- Visual Studio Code - Code editor
- Git and GitHub - Version control

## User Interface

The application uses a simple and consistent design inspired
by warm and natural colors.

| Color | Hex Code |
|-------|----------|
| Dark Walnut | #392B23 |
| Olive Leather | #565B38 |
| Antique Brass | #B49A60 |
| Textured Plaster | #EAE5DB |

## Project Structure

    lib/
    ├── main.dart
    ├── firebase_options.dart
    ├── models/
    │   └── lost_found_item.dart
    ├── screens/
    │   ├── home_screen.dart
    │   └── post_item_screen.dart
    ├── widgets/
    │   └── item_card.dart
    └── theme/
        └── app_theme.dart

    test/
    └── widget_test.dart

## How to Run the Application

1. Clone or download the GitHub repository.
2. Open the project folder in Visual Studio Code.
3. Make sure Flutter is installed.
4. Configure Firebase if using a different Firebase project.
5. Run the following command to install dependencies:

       flutter pub get

6. Run the application using Chrome:

       flutter run -d chrome

7. The application will open directly to the homepage.

## Development Timeline

### Week 1 - Project Setup

- Created the Flutter project.
- Developed the main application screens.
- Added sample lost and found items.
- Implemented basic navigation.

### Week 2 - Backend Integration

- Connected the application to Firebase.
- Implemented database storage and retrieval.
- Added photo uploading.
- Completed CRUD functionality.
- Configured Firebase security rules.

### Week 3 - UI Improvement and Testing

- Improved the application layout and color palette.
- Added bottom navigation.
- Removed manual login and registration.
- Implemented automatic user identification.
- Tested application features.
- Fixed coding issues.
- Prepared project documentation and demo video.

## Testing Results

| Test | Result |
|------|--------|
| Open application without login | Passed |
| Create a post | Passed |
| View existing posts | Passed |
| Upload a photo | Passed |
| Edit a post | Passed |
| Mark as claimed | Passed |
| Delete a post | Passed |
| Search items | Passed |
| Filter items | Passed |
| Flutter code analysis | No issues found |
| Automated item model test | Passed |

The application was manually tested using Chrome.
Flutter Analyze reported no issues, and the automated
item model test passed successfully.

## Current Limitations

- The application is a classroom prototype.
- It does not include chat or messaging functionality.
- Users communicate through the provided contact information.
- An internet connection is needed for online database operations.
- Uploaded photos are limited to 300 KB after resizing.
- Photos are stored as Base64 data in Firestore.
- Anonymous users may lose access to managing their posts
  when browser data is cleared or when changing devices.
- Older sample posts without ownership information cannot
  be edited or deleted through the application.

## Project Scope

The application focuses on reporting, browsing, searching,
and managing lost and found items. It uses a single user
role and does not include a separate administrator panel
or messaging system.

## Conclusion

Lost & Found Board provides a simple and convenient way
for students to report and recover lost belongings.
Through this project, I learned how to develop a Flutter
application, integrate Firebase, implement CRUD operations,
improve the user interface, and test application functionality.

The application meets its core objectives while keeping
the features simple and easy to use.
