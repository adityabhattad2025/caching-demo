import 'package:injectable/injectable.dart';

import '../../data/cache_config.dart';
import '../../data/database/app_database.dart';

@module
abstract class RegisterModule {
  @preResolve
  Future<AppDatabase> get database => $FloorAppDatabase.databaseBuilder('cache_demo.db').build();

  @injectable
  CacheConfig get cacheConfig => const CacheConfig(
    maxSize: 10,
    defaultExpiry: Duration(minutes: 5),
  );
}