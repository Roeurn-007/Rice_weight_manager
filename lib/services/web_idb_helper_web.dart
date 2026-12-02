import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

@JS('indexedDB')
external _IDBFactory? get _indexedDB;

@JS('JSON.parse')
external JSAny? _jsonParse(JSString text);

@JS('JSON.stringify')
external JSString _jsonStringify(JSAny? value);

extension type _IDBFactory._(JSObject _) implements JSObject {
  external _IDBOpenDBRequest open(String name, int version);
}

extension type _IDBOpenDBRequest._(JSObject _) implements JSObject {
  external set onupgradeneeded(JSFunction? handler);
  external set onsuccess(JSFunction? handler);
  external set onerror(JSFunction? handler);
  external _IDBDatabase get result;
  external JSAny? get error;
}

extension type _IDBDatabase._(JSObject _) implements JSObject {
  external _DOMStringList get objectStoreNames;
  external _IDBObjectStore createObjectStore(String name, _IDBObjectStoreParameters options);
  external _IDBTransaction transaction(JSAny storeNames, String mode);
}

extension type _DOMStringList._(JSObject _) implements JSObject {
  external bool contains(String name);
}

extension type _IDBObjectStoreParameters._(JSObject _) implements JSObject {
  external factory _IDBObjectStoreParameters({String? keyPath});
}

extension type _IDBTransaction._(JSObject _) implements JSObject {
  external _IDBObjectStore objectStore(String name);
  external set oncomplete(JSFunction? handler);
  external set onerror(JSFunction? handler);
  external set onabort(JSFunction? handler);
  external JSAny? get error;
}

extension type _IDBObjectStore._(JSObject _) implements JSObject {
  external _IDBRequest put(JSAny? value);
  external _IDBRequest delete(JSAny key);
  external _IDBRequest clear();
  external _IDBRequest getAll();
}

extension type _IDBRequest._(JSObject _) implements JSObject {
  external set onsuccess(JSFunction? handler);
  external set onerror(JSFunction? handler);
  external JSAny? get result;
  external JSAny? get error;
}

/// Browser IndexedDB persistence backend for Flutter Web.
class WebIdbStore {
  static const String _dbName = 'rice_weight_manager_db';
  static const int _dbVersion = 1;
  static const Map<String, String> _stores = {
    'app_settings': 'key',
    'harvest_records': 'id',
    'weight_groups': 'id',
    'weight_entries': 'id',
  };

  _IDBDatabase? _db;
  Future<void>? _opening;

  Future<void> init() async {
    if (_db != null) return;
    if (_opening != null) {
      await _opening;
      return;
    }
    _opening = _open();
    try {
      await _opening;
    } finally {
      _opening = null;
    }
  }

  Future<void> _open() async {
    final factory = _indexedDB;
    if (factory == null) return;

    final completer = Completer<void>();
    final request = factory.open(_dbName, _dbVersion);

    request.onupgradeneeded = ((JSAny? _) {
      final db = request.result;
      final existing = db.objectStoreNames;
      for (final entry in _stores.entries) {
        if (!existing.contains(entry.key)) {
          db.createObjectStore(
            entry.key,
            _IDBObjectStoreParameters(keyPath: entry.value),
          );
        }
      }
    }).toJS;

    request.onsuccess = ((JSAny? _) {
      _db = request.result;
      if (!completer.isCompleted) completer.complete();
    }).toJS;

    request.onerror = ((JSAny? _) {
      if (!completer.isCompleted) {
        completer.completeError(
          StateError('Failed to open IndexedDB: ${request.error}'),
        );
      }
    }).toJS;

    await completer.future;
  }

  Future<List<Map<String, dynamic>>> getAll(String storeName) async {
    await init();
    final db = _db;
    if (db == null) return const [];

    final completer = Completer<List<Map<String, dynamic>>>();
    final tx = db.transaction(storeName.toJS, 'readonly');
    final store = tx.objectStore(storeName);
    final req = store.getAll();

    req.onsuccess = ((JSAny? _) {
      try {
        final rawJson = _jsonStringify(req.result).toDart;
        final decoded = jsonDecode(rawJson);
        if (decoded is List) {
          final rows = decoded
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
          if (!completer.isCompleted) completer.complete(rows);
        } else {
          if (!completer.isCompleted) completer.complete(const []);
        }
      } catch (e) {
        if (!completer.isCompleted) completer.completeError(e);
      }
    }).toJS;

    req.onerror = ((JSAny? _) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('IndexedDB getAll error: ${req.error}'));
      }
    }).toJS;

    return completer.future;
  }

  Future<void> put(String storeName, Map<String, dynamic> record) async {
    await init();
    final db = _db;
    if (db == null) return;

    final completer = Completer<void>();
    final tx = db.transaction(storeName.toJS, 'readwrite');
    final store = tx.objectStore(storeName);
    final jsValue = _jsonParse(jsonEncode(record).toJS);
    store.put(jsValue);

    tx.oncomplete = ((JSAny? _) {
      if (!completer.isCompleted) completer.complete();
    }).toJS;
    tx.onerror = ((JSAny? _) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('IndexedDB put error: ${tx.error}'));
      }
    }).toJS;
    tx.onabort = ((JSAny? _) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('IndexedDB put aborted: ${tx.error}'));
      }
    }).toJS;

    await completer.future;
  }

  Future<void> delete(String storeName, Object key) async {
    await init();
    final db = _db;
    if (db == null) return;

    final completer = Completer<void>();
    final tx = db.transaction(storeName.toJS, 'readwrite');
    final store = tx.objectStore(storeName);
    final JSAny jsKey = key is int ? key.toJS : key.toString().toJS;
    store.delete(jsKey);

    tx.oncomplete = ((JSAny? _) {
      if (!completer.isCompleted) completer.complete();
    }).toJS;
    tx.onerror = ((JSAny? _) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('IndexedDB delete error: ${tx.error}'));
      }
    }).toJS;
    tx.onabort = ((JSAny? _) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('IndexedDB delete aborted: ${tx.error}'));
      }
    }).toJS;

    await completer.future;
  }

  Future<void> clear(String storeName) async {
    await init();
    final db = _db;
    if (db == null) return;

    final completer = Completer<void>();
    final tx = db.transaction(storeName.toJS, 'readwrite');
    tx.objectStore(storeName).clear();

    tx.oncomplete = ((JSAny? _) {
      if (!completer.isCompleted) completer.complete();
    }).toJS;
    tx.onerror = ((JSAny? _) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('IndexedDB clear error: ${tx.error}'));
      }
    }).toJS;

    await completer.future;
  }
}
