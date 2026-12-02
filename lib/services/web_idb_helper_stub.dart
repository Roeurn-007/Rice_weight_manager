class WebIdbStore {
  Future<void> init() async {}

  Future<List<Map<String, dynamic>>> getAll(String storeName) async => const [];

  Future<void> put(String storeName, Map<String, dynamic> record) async {}

  Future<void> delete(String storeName, Object key) async {}

  Future<void> clear(String storeName) async {}
}
