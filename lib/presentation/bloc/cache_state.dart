import 'package:equatable/equatable.dart';

import '../../data/models/cache_item.dart';
import '../../data/models/user_data.dart';

abstract class CacheState extends Equatable {
  const CacheState();

  @override
  List<Object?> get props => [];
}

class CacheInitial extends CacheState {}

class CacheLoading extends CacheState {}

class CacheLoaded extends CacheState {
  final List<CacheItem> items;
  final int size;
  final UserData? lastRetrievedItem;
  final String? message;

  const CacheLoaded({
    required this.items,
    required this.size,
    this.lastRetrievedItem,
    this.message,
  });

  @override
  List<Object?> get props => [items, size, lastRetrievedItem, message];

  CacheLoaded copyWith({
    List<CacheItem>? items,
    int? size,
    UserData? lastRetrievedItem,
    String? message,
    bool clearLastRetrievedItem = false,
  }) {
    return CacheLoaded(
      items: items ?? this.items,
      size: size ?? this.size,
      lastRetrievedItem: clearLastRetrievedItem ? null : (lastRetrievedItem ?? this.lastRetrievedItem),
      message: message ?? this.message,
    );
  }
}

class CacheError extends CacheState {
  final String message;

  const CacheError(this.message);

  @override
  List<Object> get props => [message];
}