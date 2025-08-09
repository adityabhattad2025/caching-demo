import 'package:equatable/equatable.dart';

import '../../data/models/user_data.dart';

abstract class CacheEvent extends Equatable {
  const CacheEvent();

  @override
  List<Object?> get props => [];
}

class LoadCacheItems extends CacheEvent {}

class AddCacheItem extends CacheEvent {
  final String key;
  final UserData userData;
  final Duration? expiry;

  const AddCacheItem({
    required this.key,
    required this.userData,
    this.expiry,
  });

  @override
  List<Object?> get props => [key, userData, expiry];
}

class GetCacheItem extends CacheEvent {
  final String key;

  const GetCacheItem(this.key);

  @override
  List<Object> get props => [key];
}

class RemoveCacheItem extends CacheEvent {
  final String key;

  const RemoveCacheItem(this.key);

  @override
  List<Object> get props => [key];
}

class ClearCache extends CacheEvent {}