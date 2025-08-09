import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import '../models/cache_item.dart';
import 'cache_dao.dart';

part 'app_database.g.dart';

@Database(version: 1, entities: [CacheItem])
abstract class AppDatabase extends FloorDatabase {
  CacheDao get cacheDao;
}