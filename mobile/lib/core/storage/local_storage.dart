abstract interface class LocalStorage {
  Future<void> initialize();

  Future<void> clear();

  Future<void> close();
}
