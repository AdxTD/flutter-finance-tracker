import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finance_tracker/core/theme/theme_service.dart';
import 'package:finance_tracker/presentation/theme/theme_cubit.dart';

/// Service locator instance for dependency injection
final sl = GetIt.instance;

/// Initialize all dependencies
Future<void> init() async {
  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // Core services
  sl.registerLazySingleton(() => ThemeService(sl()));

  // Cubits
  sl.registerFactory(() => ThemeCubit(sl()));

  // TODO: Register transaction-related dependencies here
  // Example:
  // sl.registerFactory(() => TransactionBloc(sl()));
  // sl.registerLazySingleton(() => TransactionRepository(sl()));
}
