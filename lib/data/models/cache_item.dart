import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:floor/floor.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cache_item.g.dart';

@JsonSerializable()
@Entity(tableName: 'cache_items')
class CacheItem extends Equatable {
  @primaryKey
  final String key;
  
  @ColumnInfo(name: 'data_json')
  final String dataJson;
  
  @ColumnInfo(name: 'created_at')
  final int createdAt;
  
  @ColumnInfo(name: 'expires_at')
  final int? expiresAt;
  
  @ColumnInfo(name: 'access_count')
  final int accessCount;
  
  @ColumnInfo(name: 'last_accessed')
  final int lastAccessed;

  const CacheItem({
    required this.key,
    required this.dataJson,
    required this.createdAt,
    this.expiresAt,
    this.accessCount = 0,
    required this.lastAccessed,
  });

  factory CacheItem.fromJson(Map<String, dynamic> json) => _$CacheItemFromJson(json);
  Map<String, dynamic> toJson() => _$CacheItemToJson(this);

  Map<String, dynamic> get data => json.decode(dataJson);

  CacheItem copyWith({
    String? key,
    String? dataJson,
    int? createdAt,
    int? expiresAt,
    int? accessCount,
    int? lastAccessed,
  }) {
    return CacheItem(
      key: key ?? this.key,
      dataJson: dataJson ?? this.dataJson,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      accessCount: accessCount ?? this.accessCount,
      lastAccessed: lastAccessed ?? this.lastAccessed,
    );
  }

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().millisecondsSinceEpoch > expiresAt!;
  }

  @override
  List<Object?> get props => [key, dataJson, createdAt, expiresAt, accessCount, lastAccessed];
}