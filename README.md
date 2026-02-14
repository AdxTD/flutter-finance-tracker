# finance_tracker

## Tech Stack

*   **Database**: Hive (NoSQL) for high-performance local storage.
*   **Persistence**: SharedPreferences for theme settings.
*   **UI**: Material 3 with adaptive Light/Dark mode.
*   **Visuals**: `fl_chart` for category spending breakdowns.

## Architectural Decisions

**Layered Clean Architecture**: Chose a three-layer approach (Data, Domain, Presentation) to ensure a strict separation of concerns, making the app easier to test and scale.

**BLoC for State Management**: Utilized `flutter_bloc` to manage complex states like balance calculations and list filtering. This keeps the UI 'dumb' and purely reactive.

**In-Memory Filtering**: For local data, filtering is performed within the BLoC rather than the database. This provides an instantaneous UI response and reduces unnecessary disk I/O.

**Functional Error Handling**: Implemented the Result Pattern using `dartz` (`Either<Failure, T>`). This ensures that errors are treated as first-class citizens and must be handled by the UI layer.

**Dependency Injection**: Used `get_it` for service discovery, allowing for easy mocking of repositories during unit testing.

## Trade-offs & Shortcuts

*   **Use Cases**: Omitted the Use Case layer for this specific scale to avoid unnecessary boilerplate while maintaining testability in the BLoC.
*   **Balance vs. Filter**: The main balance in the header reflects the Account Total. Category-specific sub-totals were moved into the 'Spending Insights' chart section to maintain a consistent "Source of Truth" for the user.

## Future Improvements

*   **Undo Multi-Delete**: Implement a history stack for restoring multiple deleted items.
*   **Filtered Balance**: Add a sub-header showing the balance of the currently filtered view.
*   **Cloud Sync**: Integrate Supabase or Firebase for cross-device synchronization.
*   **Golden Tests**: Add screenshot testing to ensure the UI remains consistent across different device sizes.

## Estimated Time Spent

*   **Total**: ~4 hours (Core: 2.5h, Bonuses: 1.5h).
