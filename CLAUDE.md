# Project: Whitney Explorer

## Overview
An explorer app for the Whitney Museum of American Art, built on their public API. Features three main tabs for browsing Artworks, Artists, and Exhibitions with client-side search functionality.

### Design Philosophy
The UI should reflect Whitney's brand identity:
- **Minimal & Clean**: Generous whitespace, restrained color palette
- **Typography-Forward**: Bold, confident type hierarchy (Whitney uses clean sans-serif)
- **Art-First**: Images should breathe—no cramped grids
- **Subtle Interactions**: Refined animations, nothing flashy
- **Black & White Foundation**: Accent sparingly with the Whitney's signature red (#ED1C24)

### Color Palette
```
Primary Black:     #000000
Primary White:     #FFFFFF
Whitney Red:       #ED1C24 (use sparingly for accents)
Light Gray:        #F5F5F5 (backgrounds)
Medium Gray:       #999999 (secondary text)
```

## Tech Stack
- **Platform**: iOS 17+
- **Language**: Swift, latest version
- **UI**: SwiftUI
- **Architecture**: MVVM with @Observable
- **Project Generator**: Tuist
- **Testing**: Swift Testing

## Tuist Commands
```bash
tuist generate      # Generate .xcodeproj (run after changing Project.swift)
tuist edit          # Edit manifest with autocomplete
tuist clean         # Clear generated files
```

**Rule**: Never edit .xcodeproj directly — Project.swift is the source of truth.

## xclaude-plugin Tools
| Task | MCP | Tool |
|------|-----|------|
| Build | xc-build | `xcode_build` |
| Run in sim | xc-launch | `simulator_build_and_run` |
| Screenshot | xc-launch | `simulator_screenshot` |
| UI inspection | xc-interact | `idb_describe` |

## Project Structure
```
WhitneyExplorer/
├── Project.swift              # Tuist manifest
├── Sources/
│   ├── App/
│   │   └── WhitneyExplorerApp.swift
│   ├── Features/
│   │   ├── Artworks/
│   │   │   ├── Views/
│   │   │   │   ├── ArtworksTab.swift
│   │   │   │   ├── ArtworkListView.swift
│   │   │   │   ├── ArtworkDetailView.swift
│   │   │   │   └── ArtworkCard.swift
│   │   │   ├── ViewModels/
│   │   │   │   └── ArtworksViewModel.swift
│   │   │   └── Models/
│   │   │       └── Artwork.swift
│   │   ├── Artists/
│   │   │   ├── Views/
│   │   │   │   ├── ArtistsTab.swift
│   │   │   │   ├── ArtistListView.swift
│   │   │   │   ├── ArtistDetailView.swift
│   │   │   │   └── ArtistRow.swift
│   │   │   ├── ViewModels/
│   │   │   │   └── ArtistsViewModel.swift
│   │   │   └── Models/
│   │   │       └── Artist.swift
│   │   └── Exhibitions/
│   │       ├── Views/
│   │       │   ├── ExhibitionsTab.swift
│   │       │   ├── ExhibitionListView.swift
│   │       │   ├── ExhibitionDetailView.swift
│   │       │   └── ExhibitionCard.swift
│   │       ├── ViewModels/
│   │       │   └── ExhibitionsViewModel.swift
│   │       └── Models/
│   │           └── Exhibition.swift
│   ├── Core/
│   │   ├── Networking/
│   │   │   ├── WhitneyAPIClient.swift
│   │   │   ├── APIClientProtocol.swift
│   │   │   ├── Endpoints.swift
│   │   │   └── APIError.swift
│   │   ├── Extensions/
│   │   │   ├── View+Extensions.swift
│   │   │   └── Color+Whitney.swift
│   │   └── Utilities/
│   │       ├── ImageCache.swift
│   │       └── Debouncer.swift
│   ├── Shared/
│   │   ├── Components/
│   │   │   ├── SearchBar.swift
│   │   │   ├── LoadingView.swift
│   │   │   ├── ErrorView.swift
│   │   │   ├── AsyncImageView.swift
│   │   │   └── EmptyStateView.swift
│   │   └── Styles/
│   │       ├── WhitneyButtonStyle.swift
│   │       └── WhitneyTextStyles.swift
│   └── Resources/
│       └── Assets.xcassets
└── Tests/
    ├── ArtworksViewModelTests.swift
    ├── ArtistsViewModelTests.swift
    ├── ExhibitionsViewModelTests.swift
    └── Mocks/
        └── MockAPIClient.swift
```

## Architecture Rules

### MVVM Pattern
```swift
// View → owns → ViewModel → uses → Repository → calls → APIClient
//                              ↑
//                         (protocol)
```

### ViewModel Template
```swift
@Observable
@MainActor
final class [Feature]ViewModel {
    private let apiClient: APIClientProtocol
    
    var items: [Item] = []
    var filteredItems: [Item] = []  // For client-side search
    var searchText: String = "" {
        didSet { filterItems() }
    }
    var isLoading = false
    var error: Error?
    var hasMorePages = true
    private var currentPage = 1
    
    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }
    
    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            items = try await apiClient.fetch(endpoint: ...)
            filterItems()
        } catch {
            self.error = error
        }
    }
    
    func loadMore() async {
        guard hasMorePages, !isLoading else { return }
        // Pagination logic
    }
    
    private func filterItems() {
        // Client-side search filtering
        guard !searchText.isEmpty else {
            filteredItems = items
            return
        }
        filteredItems = items.filter { /* search logic */ }
    }
}
```

### Protocol-First for Testability
```swift
protocol APIClientProtocol: Sendable {
    func fetchArtworks(page: Int) async throws -> PaginatedResponse<Artwork>
    func fetchArtwork(id: Int) async throws -> Artwork
    func fetchArtists(page: Int) async throws -> PaginatedResponse<Artist>
    func fetchArtist(id: String) async throws -> Artist
    func fetchArtistArtworks(id: String) async throws -> [Artwork]
    func fetchArtistExhibitions(id: String) async throws -> [Exhibition]
    func fetchExhibitions(page: Int) async throws -> PaginatedResponse<Exhibition>
    func fetchExhibition(id: Int) async throws -> Exhibition
}
```

## Coding Standards

### Do
- Use `async/await` for all async work
- Use `@Observable` (not ObservableObject)
- Use `NavigationStack` with type-safe routes
- Use `guard` for early exits
- Extract views > 50 lines into subviews
- Depend on protocols, not concrete types
- Implement infinite scroll with pagination
- Cache images for smooth scrolling

### Don't
- Force unwrap (`!`) without justification
- Put business logic in Views
- Use singletons — inject dependencies
- Use deprecated APIs (NavigationView, etc.)
- Edit .xcodeproj manually
- Overcrowd the UI with elements

## Testing Approach
```swift
import Testing

@Test func viewModel_loadsData_successfully() async {
    let mockClient = MockAPIClient(result: .success([.sample]))
    let vm = ArtworksViewModel(apiClient: mockClient)
    
    await vm.load()
    
    #expect(vm.items.count == 1)
    #expect(vm.isLoading == false)
    #expect(vm.error == nil)
}

@Test func viewModel_filtersItems_bySearchText() async {
    let mockClient = MockAPIClient(result: .success([
        Artwork(id: 1, title: "Moon River"),
        Artwork(id: 2, title: "Sunrise")
    ]))
    let vm = ArtworksViewModel(apiClient: mockClient)
    
    await vm.load()
    vm.searchText = "moon"
    
    #expect(vm.filteredItems.count == 1)
    #expect(vm.filteredItems.first?.title == "Moon River")
}
```

Focus on: ViewModel logic, search/filtering, pagination, error states.
Skip for now: UI tests, snapshot tests.

## Git Workflow
```bash
git add . && git commit -m "descriptive message"
```
Commit after each working milestone.

---

## Whitney Museum API Reference

**Base URL**: `https://whitney.org/api`

**Response Format**: JSON (follows JSON API specification)

**Pagination**: Use `?page=N` parameter. Response includes `links` object with `prev`, `next`, `first`, `last` URLs.

### Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/artworks` | GET | All collected works in online collection |
| `/api/artworks/:id` | GET | Single artwork by tms_id |
| `/api/artists` | GET | All publicly listed artists |
| `/api/artists/:id` | GET | Single artist (ID may be tms_id or "T"-prefixed internal ID) |
| `/api/artists/:id/artworks` | GET | All artworks by specific artist |
| `/api/artists/:id/exhibitions` | GET | All exhibitions featuring specific artist |
| `/api/exhibitions` | GET | List of museum exhibitions |
| `/api/exhibitions/:id` | GET | Single exhibition details |

### Search & Sort Query Parameters

All search/sort params are nested under `q` parameter and must be URL encoded.

**Search Matchers** (format: `q[field_matcher]=value`):
| Matcher | Description | Example |
|---------|-------------|---------|
| `eq` | Equals | `q[classification_eq]=Paintings` |
| `not_eq` | Not equals | `q[classification_not_eq]=Sculpture` |
| `cont` | Contains | `q[title_cont]=moon` |
| `not_cont` | Does not contain | `q[title_not_cont]=untitled` |
| `true` | Boolean true | `q[on_view_true]=1` |
| `false` | Boolean false | `q[on_view_false]=1` |
| `gt` | Greater than | `q[year_gt]=2000` |
| `gteq` | Greater than or equal | `q[year_gteq]=2000` |
| `lt` | Less than | `q[year_lt]=1950` |
| `lteq` | Less than or equal | `q[year_lteq]=1950` |

**Sorting** (format: `q[s]=field+direction`):
| Direction | Description | Example |
|-----------|-------------|---------|
| `asc` | Ascending | `q[s]=title+asc` |
| `desc` | Descending | `q[s]=year+desc` |
| `random` | Random order | `q[s]=random` |

### Example API Calls
```
# Artworks with "moon" in title
/api/artworks?q%5Btitle_cont%5D=moon

# Paintings with "moon" in title
/api/artworks?q%5Btitle_cont%5D=moon&q%5Bclassification_eq%5D=Paintings

# All artworks sorted by title descending
/api/artworks?q%5Bs%5D=title+desc

# Exhibitions in random order
/api/exhibitions?q%5Bs%5D=random

# Page 2 of artists
/api/artists?page=2
```

### ID Conventions
- **Artworks**: Use `tms_id` (returned as both `id` and `tms_id`)
- **Artists**: Use reference ID (either mirrors `tms_id` or "T"-prefixed internal ID)
- **Exhibitions/Events**: Use internal CMS ID

### Expected Response Structure
```json
{
  "data": [ ... ],
  "links": {
    "first": "/api/artworks?page=1",
    "prev": null,
    "next": "/api/artworks?page=2",
    "last": "/api/artworks?page=50"
  }
}
```

---

## UI/UX Design Specifications

### Tab Bar
- Three tabs: **Artworks**, **Artists**, **Exhibitions**
- Minimal icons (line-based, not filled)
- Label below icon
- Active state: Black icon + label
- Inactive state: Gray (#999999)

### Artworks Tab
**List View**:
- Vertical scroll, one artwork per row (not grid)
- Large image (full width, 4:3 aspect ratio)
- Title below image in bold, medium size
- Artist name + year in lighter gray below title
- Generous vertical padding between items
- Pull-to-refresh

**Search**:
- Sticky search bar at top
- Searches title, artist name, classification (client-side)
- Debounced input (300ms)

**Detail View**:
- Full-width hero image (zoomable)
- Title (large, bold)
- Artist name (tappable → navigates to artist)
- Date/Year
- Medium
- Dimensions
- Classification
- Credit line
- Accession number

### Artists Tab
**List View**:
- Alphabetical index on right edge (A-Z scrubber)
- Simple list: Name only, right-aligned birth/death years
- No images in list (keep it typographic)
- Section headers by first letter

**Search**:
- Searches name only (client-side)

**Detail View**:
- Name (large, centered, bold)
- Birth/death years
- Nationality (if available)
- Biography paragraph
- **Artworks Section**: Horizontal scroll of artwork thumbnails
- **Exhibitions Section**: Vertical list of exhibitions

### Exhibitions Tab
**List View**:
- Vertical scroll
- Card layout: Image (if available) with title overlay
- Date range below
- Past exhibitions have subtle opacity/desaturation
- Sort toggle: Date (newest first) / Alphabetical

**No search** (per requirements—only Artworks and Artists have search)

**Detail View**:
- Hero image (full bleed)
- Title overlay on image
- Date range
- Description/overview text
- Related artists list (tappable)

### Empty States
- Minimal illustration or Whitney "W" logo
- Brief, helpful message
- "No results for '[query]'" for search

### Loading States
- Subtle, animated loading indicator
- Skeleton screens for lists (optional enhancement)

### Error States
- Clean error message
- "Try Again" button
- No aggressive red colors—use typography

---

## Current Task

[Describe the current implementation task here]
