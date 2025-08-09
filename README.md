# LRU Cache Demo

A minimal Flutter application demonstrating LRU (Least Recently Used) caching with configurable expiry, built using the same packages as the CRED Flutter app.

## Features

- **LRU Cache Implementation**: Automatically removes least recently used items when cache size limit is exceeded
- **Configurable Expiry**: Set custom expiry times for cache items (10s, 30s, 1min, or no expiry)
- **UserData Storage**: Caches user objects with name and lastname fields
- **Real-time UI**: Interactive interface showing cache status, items, and operations
- **Expiry on Access**: Items are automatically removed when accessed after expiry

## Architecture

This demo follows the same architectural patterns as the reference CRED app:

- **BLoC Pattern**: State management using `flutter_bloc`
- **Repository Pattern**: Data layer abstraction
- **Floor Database**: Local SQLite database with ORM for caching
- **Dependency Injection**: Using `injectable` and `get_it`
- **Clean Architecture**: Separation of concerns

## Cache Configuration

```dart
CacheConfig(
  maxSize: 10,                          // Maximum number of items
  defaultExpiry: Duration(minutes: 5),  // Default expiry time
)
```

## How Caching Works

In a real application, this would work as follows:

1. **App requests data** → Check local cache first
2. **Cache hit (not expired)** → Return cached data immediately
3. **Cache miss or expired** → Fetch from backend database
4. **Store in cache** → Save response for future use
5. **LRU eviction** → Remove old items when cache is full

This demo simulates the caching layer without the backend - you can add items directly to see how the cache management works.

## How It Works

1. **Add Items**: Enter a key, name, lastname, and optional expiry time
2. **Retrieve Items**: Get items by key - expired items are automatically removed
3. **LRU Management**: When cache exceeds max size, least recently used items are removed
4. **Access Tracking**: Each access updates the item's access count and timestamp

## Database Schema

```sql
CREATE TABLE cache_items (
  key TEXT PRIMARY KEY,
  data_json TEXT,       -- UserData serialized as JSON
  created_at INTEGER,
  expires_at INTEGER,   -- Optional expiry timestamp
  access_count INTEGER,
  last_accessed INTEGER
);
```

## Key Components

- `CacheItem`: Database model with Floor annotations
- `UserData`: Simple data class for cached objects
- `CacheRepository`: Handles all cache operations
- `CacheBloc`: Business logic and state management
- `CacheDemoPage`: Interactive UI for testing cache functionality

## Setup and Running

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Generate Code
Run this whenever you modify models, DAOs, or injectable classes:
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3. Run the App
```bash
flutter run
```

## When to Generate Code

You need to run `dart run build_runner build` when:
- Adding new `@Entity` models (Floor database tables)
- Modifying `@Dao` classes (database access objects)
- Adding `@Injectable` or `@Singleton` classes
- Creating new `@JsonSerializable` models
- Adding new `@Freezed` classes

## Real-World Usage

In a production app, this caching layer would sit between your UI and backend API:

```dart
// Repository pattern with cache
class UserRepository {
  final CacheRepository _cache;
  final ApiService _api;

  Future<UserData> getUser(String id) async {
    // Try cache first
    final cached = await _cache.get(id);
    if (cached != null) return cached;

    // Fetch from backend
    final user = await _api.getUser(id);
    
    // Store in cache
    await _cache.put(id, user, expiry: Duration(hours: 1));
    
    return user;
  }
}
```

This demo shows exactly how the caching layer would behave, with LRU eviction and expiry handling working transparently.