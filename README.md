# LRU Cache Demo with Floor Database

A Flutter demonstration application showcasing **Least Recently Used (LRU)** caching implementation using Floor database and SQLite. This project provides a example of persistent caching with configurable expiration.

## 🎯 Project Overview

This demo application demonstrates the implementation of an LRU cache system with the following key features:

- **LRU (Least Recently Used)** eviction policy
- **Configurable cache size limits**
- **Time-based expiration** with lazy cleanup
- **Persistent storage** using Floor/SQLite
- **Clean Architecture** with BLoC pattern
- **Dependency Injection** using Get_it and Injectable

## 📁 Project Structure

```
lib/
├── core/
│   └── di/                          # Dependency Injection Configuration
│       ├── injection.dart           # GetIt configuration setup
│       ├── injection.config.dart    # Generated DI configuration
│       └── modules.dart            # Injectable modules for database and config
├── data/
│   ├── cache_config.dart           # Cache configuration class (max size, etc.)
│   ├── database/
│   │   ├── app_database.dart       # Floor database configuration
│   │   ├── app_database.g.dart     # Generated Floor database code
│   │   └── cache_dao.dart          # Data Access Object with SQL queries
│   ├── models/
│   │   ├── cache_item.dart         # Cache entity with Floor annotations
│   │   ├── cache_item.g.dart       # Generated JSON serialization
│   │   ├── user_data.dart          # Sample data model for demo
│   │   └── user_data.g.dart        # Generated JSON serialization
│   └── repositories/
│       └── cache_repository.dart   # Repository implementation with LRU logic
├── presentation/
│   ├── bloc/
│   │   ├── cache_bloc.dart         # BLoC for cache operations
│   │   ├── cache_event.dart        # Cache events (Add, Get, Remove, etc.)
│   │   └── cache_state.dart        # Cache states (Loading, Loaded, Error)
│   └── cache_demo_page.dart        # Main UI with cache interaction controls
└── main.dart                       # App entry point with DI initialization

pubspec.yaml                       # Dependencies and project metadata
```

## 🔍 Core Components Deep Dive

### 1. Cache Repository (`lib/data/repositories/cache_repository.dart`)

The heart of the caching system implementing the LRU algorithm:

**Key Features:**
- **LRU Eviction**: Automatically removes least recently used items when cache exceeds `maxSize`
- **Lazy Expiration**: Expired items are cleaned up when accessed, not proactively
- **Access Tracking**: Updates `lastAccessed` timestamp and `accessCount` on every retrieval
- **Atomic Operations**: Ensures data consistency during cache operations

**Core Methods:**
- `get(String key)`: Retrieves data and updates access statistics
- `put(String key, UserData data, {Duration? expiry})`: Stores data with optional expiration
- `_enforceLRULimit()`: Private method handling LRU eviction logic
- `remove(String key)`: Manual removal of cache entries
- `clear()`: Empties the entire cache

### 2. Cache Data Access Object (`lib/data/database/cache_dao.dart`)

Floor-based DAO providing SQL operations:

**Key Queries:**
- **LRU Selection**: `getLeastRecentlyUsedItems(int count)` - Orders by `last_accessed ASC`
- **Access Tracking**: Updates access count and timestamp on retrieval
- **Expiry Handling**: Queries for expired items based on current timestamp
- **Efficient Counting**: Direct SQL count queries for size management

### 3. Cache Item Model (`lib/data/models/cache_item.dart`)

The core entity representing cached data:

**Fields:**
- `key`: Primary key for cache lookups
- `dataJson`: Serialized data storage (supports complex objects)
- `createdAt`: Creation timestamp
- `expiresAt`: Optional expiration timestamp
- `accessCount`: Number of times accessed (for analytics)
- `lastAccessed`: Last access timestamp (crucial for LRU)

**Features:**
- **Floor Entity**: Annotated for database mapping
- **JSON Serialization**: Automatic JSON conversion
- **Expiry Check**: Built-in `isExpired` property
- **Immutable Pattern**: `copyWith` method for updates

### 4. BLoC State Management (`lib/presentation/bloc/`)

**Cache Events:**
- `LoadCacheItems`: Refresh cache display
- `AddCacheItem`: Add new item with optional expiry
- `GetCacheItem`: Retrieve and display specific item
- `RemoveCacheItem`: Delete specific cache entry
- `ClearCache`: Empty entire cache

**Cache States:**
- `CacheInitial`: App startup state
- `CacheLoading`: Operation in progress
- `CacheLoaded`: Success state with current cache data
- `CacheError`: Error state with error message

### 5. User Interface (`lib/presentation/cache_demo_page.dart`)

Interactive demo interface with three main sections:

**Add Section:**
- Key input field
- User data fields (name, lastname)
- Expiry dropdown (10s, 30s, 1m, or no expiry)
- Add button with validation

**Get Section:**
- Key input for retrieval
- Get button
- Refresh and Clear All buttons

**Status Section:**
- Current cache size display
- Operation feedback messages
- Last retrieved item display
- Loading and error states

## 📊 Database Schema

### Cache Items Table
```sql
CREATE TABLE cache_items (
    key TEXT PRIMARY KEY,
    data_json TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    expires_at INTEGER,
    access_count INTEGER NOT NULL DEFAULT 0,
    last_accessed INTEGER NOT NULL
);
```

**Indexes (automatically created by Floor):**
- Primary key index on `key`
- Implicit index on `last_accessed` (used for LRU queries)

## 🔧 Dependencies & Technology Stack

### Core Dependencies
```yaml
# State Management & Architecture
bloc: ^9.0.0              # Business Logic Component
flutter_bloc: ^9.1.1      # Flutter integration for BLoC
equatable: ^2.0.7         # Value equality for objects

# Database & Caching
floor: ^1.4.2             # Type-safe SQLite abstraction
sqflite: ^2.3.3           # SQLite plugin for Flutter

# Dependency Injection
injectable: ^2.5.0         # Code generation for DI
get_it: ^8.0.3            # Service locator

# JSON & Data
json_annotation: ^4.9.0    # JSON serialization annotations
uuid: ^4.5.1              # Unique identifier generation
collection: ^1.19.0       # Additional collection utilities
rxdart: ^0.27.7           # Reactive extensions
```

### Development Dependencies
```yaml
# Code Generation
build_runner: ^2.4.13           # Build system
injectable_generator: ^2.4.1    # DI code generation
json_serializable: ^6.8.0       # JSON code generation
floor_generator: ^1.5.0         # Database code generation

# Testing
flutter_test: sdk: flutter      # Testing framework
sqflite_common_ffi: ^2.3.3     # FFI for testing
```

## 🏭 Alternative Caching Solutions in Flutter

### 1. **Hive** 
```yaml
hive: ^2.2.3
```
- **Pros**: Fast, lightweight, no SQL knowledge required
- **Cons**: Limited querying capabilities, less mature ecosystem
- **Best For**: Simple key-value storage, offline-first apps

### 2. **Shared Preferences**
```yaml
shared_preferences: ^2.2.3
```
- **Pros**: Native platform integration, simple API
- **Cons**: Limited data types, no complex queries, small data only
- **Best For**: User settings, simple configuration

### 3. **Drift (formerly Moor)**
```yaml
drift: ^2.20.0
```
- **Pros**: More features than Floor, better SQL support
- **Cons**: Steeper learning curve, larger bundle size
- **Best For**: Complex database requirements, advanced SQL features

### 4. **ObjectBox**
```yaml
objectbox: ^4.0.2
```
- **Pros**: Extremely fast, native performance
- **Cons**: Commercial licensing for some uses, limited querying vs SQL
- **Best For**: High-performance apps, real-time applications


## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.10.0+
- Dart SDK 3.0.0+

### Installation & Setup

1. **Clone and Setup**
```bash
git clone <repository-url>
cd caching_demo
flutter pub get
```

2. **Generate Code**
```bash
flutter packages pub run build_runner build
```

3. **Run Tests**
```bash
flutter test
```

4. **Run Application**
```bash
flutter run
```

### Usage Examples

**Adding Cache Items:**
```dart
// Add item with 30-second expiry
await cacheRepository.put('user_123', userData, expiry: Duration(seconds: 30));

// Add item without expiry
await cacheRepository.put('permanent_data', userData);
```

**Retrieving Cache Items:**
```dart
// Get item (returns null if expired or not found)
final userData = await cacheRepository.get('user_123');
if (userData != null) {
  print('Found: ${userData.name}');
}
```

**Cache Management:**
```dart
// Check cache size
final size = await cacheRepository.getSize();

// Clear entire cache
await cacheRepository.clear();

// Remove specific item
await cacheRepository.remove('user_123');
```

