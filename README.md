# finance_tracker

## Architectural Decisions

**Layered Clean Architecture**: Chose a three-layer approach (Data, Domain, Presentation) to ensure a strict separation of concerns, making the app easier to test and scale.

**BLoC for State Management**: Utilized flutter_bloc to manage complex states like balance calculations and list filtering. This keeps the UI 'dumb' and purely reactive.

**In-Memory Filtering**: For local data, filtering is performed within the BLoC rather than the database. This provides an instantaneous UI response and reduces unnecessary disk I/O.

**Functional Error Handling**: Implemented the Result Pattern using dartz (Either<Failure, T>). This ensures that errors are treated as first-class citizens and must be handled by the UI layer.

**Dependency Injection**: Used get_it for service discovery, allowing for easy mocking of repositories during unit testing.

## Architectural Trade-offs

* I opted to keep business logic within the BLoC rather than using Use Cases. For an app of this scale, Use Cases would introduce unnecessary boilerplate. By keeping logic in the BLoC, I maintained high testability (as seen in the unit tests) while keeping the codebase lean and readable.
