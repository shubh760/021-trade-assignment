# Stock Watchlist — Flutter Assignment

A Flutter application built as part of an assignment to demonstrate **Clean Architecture** and **BLoC** state management. The app allows users to view a stock watchlist, search and filter stocks, and manage their watchlist by reordering, adding, and deleting stocks.

---

## Screens

### Screen 1 — Watchlist
- Horizontally scrollable market index cards (S&P 500, Nifty 50, NASDAQ) with custom sparkline charts
- Search bar to filter stocks by symbol or company name
- Category tabs: Watchlist 1, Tech Stocks, Dividend Kings, My Portfolio
- Stock list with symbol, company name, mini sparkline chart, price, and % change
- "Sort & Edit" button to navigate to the Edit screen
- Bottom navigation bar (Watchlist, Portfolio, Orders, Profile)

### Screen 2 — Edit Watchlist
- Drag-to-reorder stocks using `ReorderableListView`
- Delete individual stocks via a trash icon button
- Add new stocks from a modal bottom sheet
- Editable watchlist name field
- "Save Changes" button (enabled only when edits are pending)
- "Manage All Watchlists" button

---

## Architecture — Clean Architecture + BLoC

The project strictly follows **Clean Architecture** with three clearly separated layers that only communicate inward (presentation → domain ← data).

```
lib/
├── core/
│   ├── constants/app_colors.dart        # Unified color system
│   ├── error/failures.dart              # Domain-level error types
│   └── usecases/usecase.dart            # Abstract UseCase<T, Params> interface
├── features/watchlist/
│   ├── data/
│   │   ├── datasources/                 # Mock in-memory dataset (15 stocks, 3 indices)
│   │   ├── models/                      # StockModel, MarketIndexModel (with serialization)
│   │   └── repositories/               # WatchlistRepositoryImpl
│   ├── domain/
│   │   ├── entities/                    # Stock, MarketIndex (pure Dart, no Flutter)
│   │   ├── repositories/               # Abstract WatchlistRepository interface
│   │   └── usecases/                   # 6 single-responsibility use cases
│   └── presentation/
│       ├── bloc/                        # WatchlistBloc, Events, States
│       ├── widgets/                     # SparklineChart, MarketIndexCard, StockListTile, TabBar
│       └── screens/                     # WatchlistScreen, EditWatchlistScreen
└── injection_container.dart             # get_it DI wiring all layers
```

### Layer Responsibilities

| Layer | Responsibility |
|---|---|
| **Domain** | Pure Dart entities, abstract repository interface, use cases. Zero Flutter dependencies. |
| **Data** | Implements the repository contract, provides the local mock datasource and models. |
| **Presentation** | BLoC handles all state. Widgets read from BLoC state only — no `setState` for business logic. |

### State Management — BLoC

All state mutations go through BLoC events. There is **no `setState`** used for business logic in any screen.

| Event | Purpose |
|---|---|
| `LoadWatchlistEvent` | Loads all watchlist data on startup |
| `SwitchTabEvent` | Switches the active category tab |
| `SearchStocksEvent` | Filters stocks by query |
| `ChangeBottomNavEvent` | Updates the bottom nav selection |
| `InitEditModeEvent` | Seeds the draft copy for the edit screen |
| `DraftReorderEvent` | Reorders a stock within the draft list |
| `DraftRemoveStockEvent` | Removes a stock from the draft |
| `DraftAddStockEvent` | Adds a stock to the draft |
| `SaveWatchlistEvent` | Commits the draft to the persistent store |

### Dependency Injection

`get_it` is used as the service locator. The DI graph is initialised once in `main()` before `runApp`, wiring datasource → repository → use cases → BLoC in the correct dependency order.

---

## Packages Used

| Package | Version | Purpose |
|---|---|---|
| `flutter_bloc` | ^9.1.1 | BLoC state management |
| `equatable` | ^2.0.7 | Value equality for entities and states |
| `get_it` | ^8.0.3 | Service locator / dependency injection |

---

## Data Source

No external stock API is used. The app ships with a static in-memory dataset of **15 stocks** across 3 sectors (Tech Stocks, Dividend Kings, My Portfolio) and **3 market indices** (S&P 500, Nifty 50, NASDAQ). Each stock entry includes a sparkline data series (8 data points) used to render the mini charts.

---

## How to Run

```bash
# Install dependencies
flutter pub get

# Run on a connected device or simulator
flutter run

# Verify no analysis issues
flutter analyze
```

---

## AI Assistance Disclosure

AI assistance was used in limited and specific parts of this project:

- **Mock dataset** — The static stock data (symbols, prices, sparkline data points, sector tags) was generated with the help of AI to produce realistic-looking values quickly.
- **Sparkline chart implementation** — The `CustomPainter`-based sparkline widget (`SparklineChart`) involved AI assistance for the canvas drawing logic (path construction, gradient fill, coordinate normalisation).
- **Use case boilerplate** — AI provided partial assistance in writing the repetitive use case class structures, following the established `UseCase<T, Params>` pattern.

All architectural decisions, BLoC design (events, states, draft pattern), dependency injection wiring, screen layouts, and widget composition were done independently.

README.MD is also perfected by AI agent.