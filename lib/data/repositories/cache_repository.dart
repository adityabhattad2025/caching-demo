import 'dart:convert';
import 'package:injectable/injectable.dart';

import '../cache_config.dart';
import '../database/app_database.dart';
import '../models/cache_item.dart';
import '../models/user_data.dart';

@singleton
class CacheRepository {
  final AppDatabase _database;
  final CacheConfig _config;

  CacheRepository(this._database, this._config);

  Future<UserData?> get(String key) async {
    final item = await _database.cacheDao.getCacheItem(key);
    
    if (item == null) return null;
    
    if (item.isExpired) {
      await _database.cacheDao.deleteCacheItem(key);
      return null;
    }

    await _database.cacheDao.deleteCacheItem(key);
    
    final updatedItem = item.copyWith(
      accessCount: item.accessCount + 1,
      lastAccessed: DateTime.now().millisecondsSinceEpoch,
    );
    
    await _database.cacheDao.insertCacheItem(updatedItem);
    return UserData.fromJson(item.data);
  }

  Future<void> put(String key, UserData userData, {Duration? expiry}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    
    final item = CacheItem(
      key: key,
      dataJson: json.encode(userData.toJson()),
      createdAt: now,
      expiresAt: expiry != null 
          ? now + expiry.inMilliseconds 
          : DateTime(9999, 12, 31).millisecondsSinceEpoch, // Very far future for "no expiry"
      accessCount: 1,
      lastAccessed: now,
    );

    await _database.cacheDao.insertCacheItem(item);
    await _enforceLRULimit();
  }

  Future<void> _enforceLRULimit() async {
    final count = await _database.cacheDao.getItemCount() ?? 0;
    if (count > _config.maxSize) {
      final itemsToDelete = count - _config.maxSize;
      final lruItems = await _database.cacheDao.getLeastRecentlyUsedItems(itemsToDelete);
      for (final lruItem in lruItems) {
        await _database.cacheDao.deleteCacheItem(lruItem.key);
      }
    }
  }

  Future<void> remove(String key) async {
    print('DEBUG: Attempting to delete key: $key');
    final itemsBefore = await _database.cacheDao.getAllItems();
    print('DEBUG: Items before deletion: ${itemsBefore.map((e) => e.key).toList()}');
    
    // Try multiple deletion approaches
    await _database.cacheDao.deleteCacheItem(key);
    print('DEBUG: After DAO delete');
    
    
    final itemsAfter = await _database.cacheDao.getAllItems();
    print('DEBUG: Items after deletion: ${itemsAfter.map((e) => e.key).toList()}');
  }

  Future<List<CacheItem>> getAllItems() async {
    return await _database.cacheDao.getAllItems();
  }

  Future<int> getSize() async {
    final count = await _database.cacheDao.getItemCount();
    return count ?? 0;
  }

  Future<void> clear() async {
    await _database.cacheDao.clearAll();
  }

  Future<void> resetDatabase() async {
    await _database.close();
    // The database will be recreated on next access
  }
}