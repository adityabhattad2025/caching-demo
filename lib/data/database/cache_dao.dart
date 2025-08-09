import 'package:floor/floor.dart';

import '../models/cache_item.dart';

@dao
abstract class CacheDao {
  @Query('SELECT * FROM cache_items WHERE `key` = :key LIMIT 1')
  Future<CacheItem?> getCacheItem(String key);

  @Query('SELECT * FROM cache_items ORDER BY last_accessed DESC')
  Future<List<CacheItem>> getAllItems();

  @Query('SELECT COUNT(*) FROM cache_items')
  Future<int?> getItemCount();

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertCacheItem(CacheItem item);

  @Update()
  Future<void> updateCacheItem(CacheItem item);

  @Query('DELETE FROM cache_items WHERE `key` = :key')
  Future<void> deleteCacheItem(String key);

  @Query('DELETE FROM cache_items WHERE expires_at IS NOT NULL AND expires_at < :currentTime')
  Future<void> deleteExpiredItems(int currentTime);

  @Query('DELETE FROM cache_items WHERE `key` NOT IN (SELECT `key` FROM cache_items ORDER BY last_accessed DESC LIMIT :limit)')
  Future<void> keepOnlyRecentItems(int limit);

  @Query('DELETE FROM cache_items')
  Future<void> clearAll();

  @Query('SELECT * FROM cache_items ORDER BY last_accessed ASC LIMIT :count')
  Future<List<CacheItem>> getLeastRecentlyUsedItems(int count);
}