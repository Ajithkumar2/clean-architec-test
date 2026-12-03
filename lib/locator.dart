import 'package:cchelper/locator.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

final locator = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  // Initialize SQL Database
  final database = await openDatabase(
    join(await getDatabasesPath(), 'posts_database.db'),
    onCreate: (db, version) async {
      await db.execute("CREATE TABLE posts(id INTEGER PRIMARY KEY, title TEXT, body TEXT)");
      await db.execute("CREATE TABLE users(id INTEGER PRIMARY KEY, name TEXT, email TEXT)");
      await db.execute(
        "CREATE TABLE IF NOT EXISTS meals(id TEXT PRIMARY KEY, user_id TEXT NOT NULL DEFAULT '', date TEXT, meal_type TEXT, name TEXT, reference_url TEXT, notes TEXT)",
      );
    },
    onOpen: (db) async {
      await db.execute(
        "CREATE TABLE IF NOT EXISTS meals(id TEXT PRIMARY KEY, user_id TEXT NOT NULL DEFAULT '', date TEXT, meal_type TEXT, name TEXT, reference_url TEXT, notes TEXT)",
      );
      final columns = await db.rawQuery("PRAGMA table_info(meals)");
      final hasUserId = columns.any((col) => col['name'] == 'user_id');
      if (!hasUserId) {
        await db.execute(
          "ALTER TABLE meals ADD COLUMN user_id TEXT NOT NULL DEFAULT ''",
        );
      }
    },
    version: 1,
  );

  locator.registerSingleton<Database>(database);
  // locator.registerSingleton<PostRepositoryImpl>(PostRepositoryImpl(PostRemoteDatasourceImpl()));
  // locator.registerSingleton<PostLocalDataSource>(PostLocalDataSource(database));
  locator.init(); // This calls the generated code
}