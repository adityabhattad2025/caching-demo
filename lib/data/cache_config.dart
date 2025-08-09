class CacheConfig {
  final int maxSize;
  final Duration? defaultExpiry;
  final bool enableAutoCleanup;
  final Duration cleanupInterval;

  const CacheConfig({
    this.maxSize = 100,
    this.defaultExpiry,
    this.enableAutoCleanup = true,
    this.cleanupInterval = const Duration(minutes: 5),
  });

  CacheConfig copyWith({
    int? maxSize,
    Duration? defaultExpiry,
    bool? enableAutoCleanup,
    Duration? cleanupInterval,
  }) {
    return CacheConfig(
      maxSize: maxSize ?? this.maxSize,
      defaultExpiry: defaultExpiry ?? this.defaultExpiry,
      enableAutoCleanup: enableAutoCleanup ?? this.enableAutoCleanup,
      cleanupInterval: cleanupInterval ?? this.cleanupInterval,
    );
  }
}