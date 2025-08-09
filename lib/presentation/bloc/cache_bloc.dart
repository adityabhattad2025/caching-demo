import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import '../../data/repositories/cache_repository.dart';
import 'cache_event.dart';
import 'cache_state.dart';

@injectable
class CacheBloc extends Bloc<CacheEvent, CacheState> {
  final CacheRepository _cacheRepository;

  CacheBloc(this._cacheRepository) : super(CacheInitial()) {
    on<LoadCacheItems>(_onLoadCacheItems);
    on<AddCacheItem>(_onAddCacheItem);
    on<GetCacheItem>(_onGetCacheItem);
    on<RemoveCacheItem>(_onRemoveCacheItem);
    on<ClearCache>(_onClearCache);
  }

  Future<void> _onLoadCacheItems(
    LoadCacheItems event,
    Emitter<CacheState> emit,
  ) async {
    try {
      emit(CacheLoading());
      final items = await _cacheRepository.getAllItems();
      final size = await _cacheRepository.getSize();
      
      emit(CacheLoaded(
        items: items,
        size: size,
      ));
    } catch (e) {
      emit(CacheError(e.toString()));
    }
  }

  Future<void> _onAddCacheItem(
    AddCacheItem event,
    Emitter<CacheState> emit,
  ) async {
    try {
      await _cacheRepository.put(
        event.key,
        event.userData,
        expiry: event.expiry,
      );
      
      final items = await _cacheRepository.getAllItems();
      final size = await _cacheRepository.getSize();
      
      if (state is CacheLoaded) {
        emit((state as CacheLoaded).copyWith(
          items: items,
          size: size,
          message: 'Added "${event.key}" to cache',
        ));
      } else {
        emit(CacheLoaded(
          items: items,
          size: size,
          message: 'Added "${event.key}" to cache',
        ));
      }
    } catch (e) {
      emit(CacheError(e.toString()));
    }
  }

  Future<void> _onGetCacheItem(
    GetCacheItem event,
    Emitter<CacheState> emit,
  ) async {
    try {
      final userData = await _cacheRepository.get(event.key);
      final items = await _cacheRepository.getAllItems();
      final size = await _cacheRepository.getSize();
      
      if (state is CacheLoaded) {
        emit((state as CacheLoaded).copyWith(
          items: items,
          size: size,
          lastRetrievedItem: userData,
          message: userData != null 
              ? 'Retrieved "${event.key}": ${userData.toString()}'
              : 'Key "${event.key}" not found or expired',
        ));
      } else {
        emit(CacheLoaded(
          items: items,
          size: size,
          lastRetrievedItem: userData,
          message: userData != null 
              ? 'Retrieved "${event.key}": ${userData.toString()}'
              : 'Key "${event.key}" not found or expired',
        ));
      }
    } catch (e) {
      emit(CacheError(e.toString()));
    }
  }

  Future<void> _onRemoveCacheItem(
    RemoveCacheItem event,
    Emitter<CacheState> emit,
  ) async {
    try {
      await _cacheRepository.remove(event.key);
      
      final items = await _cacheRepository.getAllItems();
      final size = await _cacheRepository.getSize();
      
      if (state is CacheLoaded) {
        emit((state as CacheLoaded).copyWith(
          items: items,
          size: size,
          message: 'Removed "${event.key}" from cache',
          clearLastRetrievedItem: true,
        ));
      } else {
        emit(CacheLoaded(
          items: items,
          size: size,
          message: 'Removed "${event.key}" from cache',
        ));
      }
    } catch (e) {
      emit(CacheError(e.toString()));
    }
  }

  Future<void> _onClearCache(
    ClearCache event,
    Emitter<CacheState> emit,
  ) async {
    try {
      await _cacheRepository.clear();
      
      emit(const CacheLoaded(
        items: [],
        size: 0,
        message: 'Cache cleared',
      ));
    } catch (e) {
      emit(CacheError(e.toString()));
    }
  }
}