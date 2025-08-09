import 'package:flutter_test/flutter_test.dart';
import 'package:caching_demo/data/repositories/cache_repository.dart';
import 'package:caching_demo/data/cache_config.dart';
import 'package:caching_demo/data/database/app_database.dart';
import 'package:caching_demo/data/models/user_data.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late CacheRepository cacheRepository;
  late AppDatabase database;
  late CacheConfig config;

  setUpAll(() {
    // Initialize FFI for testing
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    // Create test database in memory
    config = const CacheConfig(maxSize: 2);
    database = await $FloorAppDatabase.inMemoryDatabaseBuilder().build();
    cacheRepository = CacheRepository(database, config);
  });

  tearDown(() async {
    await database.close();
  });

  group('LRU Cache Repository Tests', () {
    test('basic deletion should work', () async {
      const user1 = UserData(name: 'User', lastname: 'One');
      const user2 = UserData(name: 'User', lastname: 'Two');

      // Add items
      await cacheRepository.put('key1', user1);
      await cacheRepository.put('key2', user2);
      
      var size = await cacheRepository.getSize();
      expect(size, 2);

      // Delete one item manually
      await cacheRepository.remove('key1');
      
      size = await cacheRepository.getSize();
      expect(size, 1, reason: 'Size should be 1 after manual deletion');

      // Verify item is actually gone
      final retrieved = await cacheRepository.get('key1');
      expect(retrieved, isNull, reason: 'Deleted item should not be retrievable');
    });
    test('should respect maxSize limit and delete LRU items', () async {
      const user1 = UserData(name: 'User', lastname: 'One');
      const user2 = UserData(name: 'User', lastname: 'Two');
      const user3 = UserData(name: 'User', lastname: 'Three');

      // Add first item
      await cacheRepository.put('key1', user1);
      var size = await cacheRepository.getSize();
      expect(size, 1);

      // Add second item
      await cacheRepository.put('key2', user2);
      size = await cacheRepository.getSize();
      expect(size, 2);

      // Add third item - this should trigger LRU deletion
      await cacheRepository.put('key3', user3);
      size = await cacheRepository.getSize();
      
      print('Size after adding 3rd item: $size');
      expect(size, 2, reason: 'Cache size should be limited to maxSize (2)');

      // Check that key1 (oldest) was deleted
      final retrievedUser1 = await cacheRepository.get('key1');
      expect(retrievedUser1, isNull, reason: 'Oldest item (key1) should be deleted');

      // Check that key2 and key3 still exist
      final retrievedUser2 = await cacheRepository.get('key2');
      final retrievedUser3 = await cacheRepository.get('key3');
      expect(retrievedUser2, isNotNull, reason: 'key2 should still exist');
      expect(retrievedUser3, isNotNull, reason: 'key3 should still exist');
    });

    test('should update access time when getting items', () async {
      const user1 = UserData(name: 'User', lastname: 'One');
      const user2 = UserData(name: 'User', lastname: 'Two');
      const user3 = UserData(name: 'User', lastname: 'Three');

      // Add two items
      await cacheRepository.put('key1', user1);
      await Future.delayed(const Duration(milliseconds: 10)); // Small delay to ensure different timestamps
      await cacheRepository.put('key2', user2);

      // Access key1 to make it more recently used
      await Future.delayed(const Duration(milliseconds: 10));
      await cacheRepository.get('key1');

      // Add third item - this should delete key2 (not key1) since key1 was accessed more recently
      await Future.delayed(const Duration(milliseconds: 10));
      await cacheRepository.put('key3', user3);

      final size = await cacheRepository.getSize();
      expect(size, 2);

      // key1 should still exist (it was accessed recently)
      final retrievedUser1 = await cacheRepository.get('key1');
      expect(retrievedUser1, isNotNull, reason: 'key1 should still exist after being accessed');

      // key2 should be deleted (it was the LRU item)
      final retrievedUser2 = await cacheRepository.get('key2');
      expect(retrievedUser2, isNull, reason: 'key2 should be deleted as LRU item');

      // key3 should exist (it's the newest)
      final retrievedUser3 = await cacheRepository.get('key3');
      expect(retrievedUser3, isNotNull, reason: 'key3 should exist');
    });

    test('should handle replacing existing keys without changing cache size', () async {
      const user1 = UserData(name: 'User', lastname: 'One');
      const user1Updated = UserData(name: 'User Updated', lastname: 'One');
      const user2 = UserData(name: 'User', lastname: 'Two');

      // Add two items to reach maxSize
      await cacheRepository.put('key1', user1);
      await cacheRepository.put('key2', user2);
      
      var size = await cacheRepository.getSize();
      expect(size, 2);

      // Replace key1 - size should remain 2
      await cacheRepository.put('key1', user1Updated);
      size = await cacheRepository.getSize();
      expect(size, 2);

      // Verify the updated data
      final retrieved = await cacheRepository.get('key1');
      expect(retrieved?.name, 'User Updated');
    });

    test('should correctly identify and delete LRU items', () async {
      const user1 = UserData(name: 'User', lastname: 'One');
      const user2 = UserData(name: 'User', lastname: 'Two');
      const user3 = UserData(name: 'User', lastname: 'Three');
      const user4 = UserData(name: 'User', lastname: 'Four');

      // Add items and track their access patterns
      await cacheRepository.put('key1', user1);
      await Future.delayed(const Duration(milliseconds: 10));
      await cacheRepository.put('key2', user2);
      
      // Both items should exist
      var size = await cacheRepository.getSize();
      expect(size, 2);

      // Access key1 to make it more recent
      await Future.delayed(const Duration(milliseconds: 10));
      await cacheRepository.get('key1');

      // Add key3 - should delete key2 (LRU)
      await Future.delayed(const Duration(milliseconds: 10));
      await cacheRepository.put('key3', user3);

      size = await cacheRepository.getSize();
      expect(size, 2);

      // Verify key2 was deleted and key1, key3 remain
      expect(await cacheRepository.get('key1'), isNotNull);
      expect(await cacheRepository.get('key2'), isNull);
      expect(await cacheRepository.get('key3'), isNotNull);

      // Add key4 - should delete key1 (now LRU after key3 was added)
      await Future.delayed(const Duration(milliseconds: 10));
      await cacheRepository.put('key4', user4);

      size = await cacheRepository.getSize();
      expect(size, 2);

      // Verify final state
      expect(await cacheRepository.get('key1'), isNull);
      expect(await cacheRepository.get('key2'), isNull);
      expect(await cacheRepository.get('key3'), isNotNull);
      expect(await cacheRepository.get('key4'), isNotNull);
    });

    group('Expiry Tests', () {
      test('should return null for expired items', () async {
        const user1 = UserData(name: 'User', lastname: 'One');
        
        // Add item with 50ms expiry
        await cacheRepository.put('key1', user1, expiry: const Duration(milliseconds: 50));
        
        // Should exist immediately
        var retrieved = await cacheRepository.get('key1');
        expect(retrieved, isNotNull);
        expect(retrieved?.name, 'User');
        
        // Wait for expiry
        await Future.delayed(const Duration(milliseconds: 100));
        
        // Should be null after expiry
        retrieved = await cacheRepository.get('key1');
        expect(retrieved, isNull, reason: 'Expired item should return null');
        
        // Should also be removed from cache
        final size = await cacheRepository.getSize();
        expect(size, 0, reason: 'Expired item should be deleted from cache');
      });

      test('should handle items without expiry', () async {
        const user1 = UserData(name: 'User', lastname: 'One');
        
        // Add item without expiry
        await cacheRepository.put('key1', user1);
        
        // Should exist immediately
        var retrieved = await cacheRepository.get('key1');
        expect(retrieved, isNotNull);
        
        // Should still exist after a reasonable time
        await Future.delayed(const Duration(milliseconds: 100));
        retrieved = await cacheRepository.get('key1');
        expect(retrieved, isNotNull, reason: 'Non-expiring item should persist');
      });

      test('should handle mixed expiry and non-expiry items', () async {
        const user1 = UserData(name: 'User', lastname: 'One');
        const user2 = UserData(name: 'User', lastname: 'Two');
        
        // Add items with different expiry settings (only 2 to avoid LRU)
        await cacheRepository.put('key1', user1, expiry: const Duration(milliseconds: 50));
        await cacheRepository.put('key2', user2); // No expiry
        
        // Both should exist initially
        expect(await cacheRepository.get('key1'), isNotNull);
        expect(await cacheRepository.get('key2'), isNotNull);
        
        // Wait for first item to expire
        await Future.delayed(const Duration(milliseconds: 100));
        
        // key1 should be expired, key2 should remain
        expect(await cacheRepository.get('key1'), isNull);
        expect(await cacheRepository.get('key2'), isNotNull);
        
        // Cache should contain 1 item (key1 was cleaned up on access)
        final size = await cacheRepository.getSize();
        expect(size, 1);
      });

      test('expired items are cleaned up lazily when accessed', () async {
        const user1 = UserData(name: 'User', lastname: 'One');
        const user2 = UserData(name: 'User', lastname: 'Two');
        
        // Add items with short expiry (only 2 to avoid LRU)
        await cacheRepository.put('key1', user1, expiry: const Duration(milliseconds: 50));
        await cacheRepository.put('key2', user2, expiry: const Duration(milliseconds: 50));
        
        // Wait for them to expire
        await Future.delayed(const Duration(milliseconds: 100));
        
        // Cache should still contain 2 items in DB (expired ones not cleaned yet)
        var size = await cacheRepository.getSize();
        expect(size, 2, reason: 'Expired items remain until accessed');
        
        // Accessing expired items should return null and clean them up
        expect(await cacheRepository.get('key1'), isNull);
        expect(await cacheRepository.get('key2'), isNull);
        
        // Now cache should have 0 items after lazy cleanup
        size = await cacheRepository.getSize();
        expect(size, 0, reason: 'Expired items cleaned up after access');
      });
    });

    group('Edge Cases', () {
      test('should handle empty and whitespace keys', () async {
        const user1 = UserData(name: 'User', lastname: 'One');
        
        // Test empty key
        await cacheRepository.put('', user1);
        var retrieved = await cacheRepository.get('');
        expect(retrieved, isNotNull, reason: 'Should handle empty key');
        
        // Test whitespace key
        await cacheRepository.put('   ', user1);
        retrieved = await cacheRepository.get('   ');
        expect(retrieved, isNotNull, reason: 'Should handle whitespace key');
        
        // Test key with special characters
        await cacheRepository.put('key-with_special.chars@123', user1);
        retrieved = await cacheRepository.get('key-with_special.chars@123');
        expect(retrieved, isNotNull, reason: 'Should handle special characters in key');
      });

      test('should handle very long keys', () async {
        const user1 = UserData(name: 'User', lastname: 'One');
        
        // Create a very long key
        final longKey = 'a' * 1000; // 1000 character key
        
        await cacheRepository.put(longKey, user1);
        final retrieved = await cacheRepository.get(longKey);
        expect(retrieved, isNotNull, reason: 'Should handle very long keys');
        expect(retrieved?.name, 'User');
      });

      test('should handle unicode keys', () async {
        const user1 = UserData(name: 'User', lastname: 'One');
        
        // Test unicode key
        const unicodeKey = '测试键🔑emojis_and_中文';
        
        await cacheRepository.put(unicodeKey, user1);
        final retrieved = await cacheRepository.get(unicodeKey);
        expect(retrieved, isNotNull, reason: 'Should handle unicode keys');
        expect(retrieved?.name, 'User');
      });

      test('should handle accessing non-existent keys', () async {
        final retrieved = await cacheRepository.get('non_existent_key');
        expect(retrieved, isNull, reason: 'Non-existent key should return null');
        
        // Size should remain 0
        final size = await cacheRepository.getSize();
        expect(size, 0);
      });

      test('should handle concurrent access correctly', () async {
        const user1 = UserData(name: 'User', lastname: 'One');
        const user2 = UserData(name: 'User', lastname: 'Two');
        
        // Concurrent puts
        await Future.wait([
          cacheRepository.put('key1', user1),
          cacheRepository.put('key2', user2),
        ]);
        
        // Concurrent gets
        final results = await Future.wait([
          cacheRepository.get('key1'),
          cacheRepository.get('key2'),
        ]);
        
        expect(results[0], isNotNull);
        expect(results[1], isNotNull);
        expect(results[0]?.name, 'User');
        expect(results[1]?.name, 'User');
      });

      test('should handle rapid successive operations', () async {
        const user1 = UserData(name: 'User', lastname: 'One');
        
        // Rapid put/get/put sequence
        await cacheRepository.put('key1', user1);
        var retrieved = await cacheRepository.get('key1');
        expect(retrieved, isNotNull);
        
        const updatedUser = UserData(name: 'Updated', lastname: 'User');
        await cacheRepository.put('key1', updatedUser);
        
        retrieved = await cacheRepository.get('key1');
        expect(retrieved?.name, 'Updated', reason: 'Should handle rapid updates');
      });

      test('should maintain data integrity with complex user data', () async {
        const complexUser = UserData(
          name: 'John "The Test" O\'Malley', 
          lastname: 'Complex\\nLastname\twith\rspecial\bchars'
        );
        
        await cacheRepository.put('complex_key', complexUser);
        final retrieved = await cacheRepository.get('complex_key');
        
        expect(retrieved, isNotNull);
        expect(retrieved?.name, complexUser.name);
        expect(retrieved?.lastname, complexUser.lastname);
      });
    });

    group('Cache Size and Memory Tests', () {
      test('should handle cache size of 1', () async {
        // Create repository with size 1
        final smallDatabase = await $FloorAppDatabase.inMemoryDatabaseBuilder().build();
        final smallConfig = const CacheConfig(maxSize: 1);
        final smallCache = CacheRepository(smallDatabase, smallConfig);
        
        const user1 = UserData(name: 'User', lastname: 'One');
        const user2 = UserData(name: 'User', lastname: 'Two');
        
        await smallCache.put('key1', user1);
        expect(await smallCache.getSize(), 1);
        
        // Adding second item should evict first
        await smallCache.put('key2', user2);
        expect(await smallCache.getSize(), 1);
        
        // key1 should be evicted
        expect(await smallCache.get('key1'), isNull);
        expect(await smallCache.get('key2'), isNotNull);
        
        await smallDatabase.close();
      });

      test('should handle large cache sizes', () async {
        // Create repository with large size
        final largeDatabase = await $FloorAppDatabase.inMemoryDatabaseBuilder().build();
        final largeConfig = const CacheConfig(maxSize: 100);
        final largeCache = CacheRepository(largeDatabase, largeConfig);
        
        // Add many items
        for (int i = 0; i < 50; i++) {
          final user = UserData(name: 'User$i', lastname: 'Test');
          await largeCache.put('key$i', user);
        }
        
        expect(await largeCache.getSize(), 50);
        
        // All items should be retrievable
        for (int i = 0; i < 50; i++) {
          final retrieved = await largeCache.get('key$i');
          expect(retrieved, isNotNull);
          expect(retrieved?.name, 'User$i');
        }
        
        await largeDatabase.close();
      });
    });
  });
}