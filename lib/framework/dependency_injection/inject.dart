import 'package:contact_scanner/framework/controller/contacts/contacts_controller.dart';
import 'package:contact_scanner/framework/controller/scanner/scanner_controller.dart';
import 'package:contact_scanner/framework/repository/contacts/contacts_repository.dart';
import 'package:contact_scanner/framework/repository/contacts/contacts_repository_impl.dart';
import 'package:contact_scanner/framework/repository/scanner/scanner_repository.dart';
import 'package:contact_scanner/framework/repository/scanner/scanner_repository_impl.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt getIt = GetIt.instance;

/// Sets up the dependency injection container.
Future<void> configureDependencies() async {
  // ─── External Dependencies ──────────────────────────────────────────────────
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  // ─── Repositories ────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<ScannerRepository>(
    () => ScannerRepositoryImpl(),
  );

  getIt.registerLazySingleton<ContactsRepository>(
    () => ContactsRepositoryImpl(prefs: getIt<SharedPreferences>()),
  );

  // ─── Controllers ─────────────────────────────────────────────────────────────
  getIt.registerFactory<ScannerController>(
    () => ScannerController(repository: getIt<ScannerRepository>()),
  );

  getIt.registerLazySingleton<ContactsController>(
    () => ContactsController(repository: getIt<ContactsRepository>()),
  );
}
