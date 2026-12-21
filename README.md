# GeoExplorer

**Discover the world, one city at a time.**

GeoExplorer is an iOS application built with SwiftUI that allows users to explore cities around the world using geographical data from the GeoDB Cities API. It combines city discovery, interactive maps, personalized favorites, and a profile experience in a clean and modern interface.

## Demo

Watch the application demonstration:

[![GeoExplorer — App Demo](https://img.youtube.com/vi/aTj7zvLlSH0/maxresdefault.jpg)](https://www.youtube.com/watch?v=aTj7zvLlSH0)

*Click the preview to watch the full demonstration on YouTube.*

## Features

### Explore Cities
- Browse cities from around the world using the GeoDB Cities API.
- Search and filter cities.
- Sort results by population, elevation, and name.
- Navigate through results using previous and next pagination.
- View loading indicators and error states.

### City Details
- Access detailed information about each city.
- Explore geographical and demographic information, including country, region, population, elevation, time zone, and coordinates.
- Navigate between the city list and individual city details.

### Favorites
- Save and remove favorite cities from both the Explore and Details screens.
- Persist favorites locally using UserDefaults.
- Access saved cities from a dedicated Favorites section.

### Interactive Map
- Explore nearby cities using MapKit.
- Discover cities based on the visible map region.
- View the nearest city and its distance from the map center.
- Navigate from map annotations to city details.

### Profile
- Personalized profile screen with a portrait and introduction.
- Interactive visual timeline of places lived.
- Overview of personal interests.

### Localization and Orientation
- English and Spanish localization.
- iPhone-only application.
- Portrait orientation throughout the application, with landscape support on the Map screen.


## Technology Stack

| Technology | Purpose |
|---|---|
| Swift | Programming language |
| SwiftUI | User interface |
| Swift Observation | Reactive state management |
| MapKit | Interactive maps and geographical features |
| URLSession | HTTP networking |
| async/await | Asynchronous operations |
| UserDefaults | Local favorites persistence |
| XCTest | Unit testing |
| GeoDB Cities API | Geographical data provider |

**Minimum deployment target:** iOS 17.0

**Platform:** iPhone

**External dependencies:** None. The application uses Apple frameworks and native technologies.

## Architecture

The project follows the **Model-View-ViewModel (MVVM)** architectural pattern combined with the Repository Pattern.

The architecture separates presentation, business logic, data access, and networking responsibilities.

```text
GeoExplorer/
├── App/
│   ├── GeoExplorerApp.swift
│   ├── AppDependencies.swift
│   └── OrientationManager.swift
│
├── Models/
│
├── Networking/
│   ├── APIClient.swift
│   ├── APIConfiguration.swift
│   ├── APIError.swift
│   └── GeoDBService.swift
│
├── Data/
│   ├── DTOs/
│   ├── Repositories/
│   └── Persistence/
│
├── Features/
│   ├── Explore/
│   ├── CityDetails/
│   ├── Favorites/
│   ├── Map/
│   └── Profile/
│
└── Resources/
    └── Assets.xcassets
```

### Key Architectural Decisions

- **MVVM:** Separates UI presentation from application logic.
- **Repository Pattern:** Decouples data access from ViewModels.
- **Dependency Injection:** Centralizes dependency creation through `AppDependencies`.
- **DTO Mapping:** Keeps API response models separate from domain models.
- **Concurrency:** Uses Swift concurrency with async/await.
- **Persistence:** Stores favorite cities locally using UserDefaults.

## API Configuration

GeoExplorer uses the [GeoDB Cities API](https://rapidapi.com/wirefreethought/api/geodb-cities) through RapidAPI.

To run the application, you need your own RapidAPI account and an active subscription to the GeoDB Cities API.

### Setup

1. Create an account on [RapidAPI](https://rapidapi.com/).
2. Subscribe to the GeoDB Cities API.
3. Obtain your RapidAPI key.
4. Create a local `Config.xcconfig` file in the project configuration directory.
5. Add the following configuration:

```text
RAPIDAPI_KEY = YOUR_RAPIDAPI_KEY
RAPIDAPI_HOST = wft-geo-db.p.rapidapi.com
```

6. Ensure the configuration is correctly referenced by the Xcode project.
7. Build and run the application.

**Important:** `Config.xcconfig` contains local credentials and must never be committed to the repository.

## Running the Project

1. Clone the repository:

```bash
git clone https://github.com/EEEEERIKO/geo-explorer-ios/
```

2. Open `GeoExplorer.xcodeproj` in Xcode.
3. Configure your local RapidAPI credentials as described above.
4. Select an iPhone simulator or connected iPhone running iOS 17.0 or later.
5. Build and run the application.

## Unit Tests

The project includes unit tests for its core business logic, covering:

- City repository data mapping and pagination.
- Explore ViewModel loading, pagination, and error handling.
- Favorites persistence and management.
- City details loading and error handling.
- Map ViewModel geographical filtering, nearest-city calculation, and error handling.

To execute the test suite:

1. Open the project in Xcode.
2. Select the `GeoExplorer` scheme.
3. Run **Product → Test** (`⌘U`).

## Project Requirements

- SwiftUI.
- Minimum deployment target: iOS 17.0.
- iPhone only.
- English and Spanish localization.
- Portrait orientation, except for the Map screen.
- No third-party libraries.

## Author

**Erik Valencia Cardona**

Computer Engineering Student | iOS Developer

[GitHub](https://github.com/EEEEERIKO)

---

*GeoExplorer — Explore the world through data and technology.*
