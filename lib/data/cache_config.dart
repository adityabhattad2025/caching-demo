class CacheConfig {
  final int maxSize;

  const CacheConfig({
    this.maxSize = 100,
  });

  CacheConfig copyWith({
    int? maxSize,
  }) {
    return CacheConfig(
      maxSize: maxSize ?? this.maxSize,
    );
  }
}