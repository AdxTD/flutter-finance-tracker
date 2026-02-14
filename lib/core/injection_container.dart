import 'package:finance_tracker/data/models/transaction_model.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finance_tracker/core/theme/theme_service.dart';
import 'package:finance_tracker/data/datasources/transaction_local_data_source.dart';
import 'package:finance_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:finance_tracker/domain/repositories/transaction_repository.dart';
import 'package:finance_tracker/presentation/bloc/transaction_bloc.dart';
import 'package:finance_tracker/presentation/theme/theme_cubit.dart';

/// Service locator instance for dependency injection
final sl = GetIt.instance;

/// Initialize all dependencies
Future<void> init() async {
  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // Initialize Hive
  if (!kIsWeb) {
    final appDocumentDir = await getApplicationDocumentsDirectory();
    await Hive.initFlutter(appDocumentDir.path);
  } else {
    await Hive.initFlutter();
  }
  
  // Register Hive Adapters
  Hive.registerAdapter(TransactionModelAdapter());
  
  // Open Hive Boxes
  final transactionBox = await Hive.openBox<TransactionModel>('transactions');
  sl.registerLazySingleton(() => transactionBox);

  // Core services
  sl.registerLazySingleton(() => ThemeService(sl()));

  // Data Sources
  sl.registerLazySingleton<TransactionLocalDataSource>(
    () => TransactionLocalDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(sl()),
  );

  // Cubits
  sl.registerFactory(() => ThemeCubit(sl()));
  
  // Blocs
  sl.registerFactory(() => TransactionBloc(sl()));
}

