# Rick and Morty Explorer

A Flutter application that allows users to explore characters from the Rick and Morty universe, manage favorites, and perform local edits. This project follows Clean Architecture principles and supports full offline functionality.

## Setup Instructions

1.  **Clone the Repository**:
    ```bash
    git clone [repository_url]
    cd rick_and_morty
    ```
2.  **Install Dependencies**:
    Ensure you have Flutter installed on your machine.
    ```bash
    flutter pub get
    ```
3.  **Run the Applications**:
    Connect a device or start an emulator and run:
    ```bash
    flutter run
    ```

## State Management Choice

**Choice**: [Provider](https://pub.dev/packages/provider) with `ChangeNotifier`.

**Reasoning**:
`Provider` was chosen for its simplicity, efficiency, and official recommendation by the Flutter team. It provides a clean way to manage app state and dependencies while maintaining a clear separation between the presentation layer and business logic (use cases). Using `ChangeNotifier` allows for easy state updates that reactively rebuild the UI when data changes.

## Storage Approach

The application uses a hybrid storage approach to ensure a seamless "offline-first" experience:

-   **Remote Storage**: Data is fetched from the [Rick and Morty API](https://rickandmortyapi.com/) using the `Dio` HTTP client.
-   **Local Storage (Persistence)**:
    -   **sqflite**: A robust SQLite database is used for:
        -   **Caching**: Api responses are cached locally to support offline browsing.
        -   **Favorites**: User-marked favorite characters are persisted across sessions.
        -   **Local Edits**: Any changes made to character details are stored locally.
-   **Offline Syncing**: The `connectivity_plus` package is used to detect network status. When offline, the application automatically falls back to the local SQLite database. Edits and favorites are merged with fetched data (regardless of status) to provide a consistent view of the user's data.

## Known Limitations

-   **Local-Only Edits**: Since the Rick and Morty API is a read-only public service, any character "edits" (e.g., changing a name or status) are stored only in the local SQLite database. They are not synced back to the remote server.
-   **Page-Based Caching**: Character caching is currently tied to the page numbers returned by the API.
-   **Limited Editable Fields**: Only a specific set of character fields (Name, Status, Species, etc.) are available for editing in the current version.
