import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/harvest.dart';
import '../models/weight_entry.dart';
import '../models/weight_group.dart';
import 'web_idb_helper_stub.dart' if (dart.library.js_interop) 'web_idb_helper_web.dart';

/// In-memory fallback used only on Web (e.g. iOS screen preview on Windows),
/// where native SQLite (`sqflite`) is unavailable.
class _InMemoryDatabase {
  final Map<String, String> settings = {};
  final List<Harvest> harvests = [];
  final List<WeightGroup> groups = [];
  final List<WeightEntry> entries = [];

  int _nextHarvestId = 1;
  int _nextGroupId = 1;
  int _nextEntryId = 1;

  void clear() {
    harvests.clear();
    groups.clear();
    entries.clear();
    _nextHarvestId = 1;
    _nextGroupId = 1;
    _nextEntryId = 1;
  }

  void seedIfEmpty() {
    if (harvests.isNotEmpty) return;

    final now = DateTime.now();
    final h1Id = _nextHarvestId++;
    harvests.add(
      Harvest(
        id: h1Id,
        name: 'ស្រែខាងកើត ២០២៦ (Phka Rumduol)',
        harvestDate: now,
        riceFieldCount: 2.5,
        notes: 'ស្រូវល្អ ស្ងួត',
        status: 'in_progress',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final g1Id = _nextGroupId++;
    groups.add(WeightGroup(id: g1Id, harvestId: h1Id, groupNumber: 1, createdAt: now));
    for (final w in [52.5, 51.0, 50.5, 53.0, 49.5]) {
      entries.add(WeightEntry(id: _nextEntryId++, groupId: g1Id, weight: w, createdAt: now, updatedAt: now));
    }
    final g2Id = _nextGroupId++;
    groups.add(WeightGroup(id: g2Id, harvestId: h1Id, groupNumber: 2, createdAt: now));
    for (final w in [51.5, 50.0]) {
      entries.add(WeightEntry(id: _nextEntryId++, groupId: g2Id, weight: w, createdAt: now, updatedAt: now));
    }

    final h2Id = _nextHarvestId++;
    harvests.add(
      Harvest(
        id: h2Id,
        name: 'ស្រែខាងត្បូង (Sen Kra Ob)',
        harvestDate: now.subtract(const Duration(days: 2)),
        riceFieldCount: 1.8,
        notes: 'លក់រួចរាល់',
        status: 'completed',
        pricePerKg: 1150,
        currency: 'KHR',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    );
    final g3Id = _nextGroupId++;
    groups.add(WeightGroup(id: g3Id, harvestId: h2Id, groupNumber: 1, createdAt: now));
    for (final w in [50.0, 50.0, 52.0, 48.5, 51.0]) {
      entries.add(WeightEntry(id: _nextEntryId++, groupId: g3Id, weight: w, createdAt: now, updatedAt: now));
    }
  }
}

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;
  final _InMemoryDatabase _memory = _InMemoryDatabase();
  final WebIdbStore _idb = WebIdbStore();
  bool _webReady = false;
  bool _previewInMemoryOnly = false;
  Future<void>? _webInitFuture;

  DatabaseService._init();

  void seedPreviewDataIfEmpty({bool reset = false}) {
    if (!kIsWeb) return;
    _previewInMemoryOnly = true;
    _webReady = true;
    if (reset) {
      _memory.clear();
    }
    _memory.seedIfEmpty();
  }

  Future<void> _ensureWebReady() async {
    if (!kIsWeb || _webReady || _previewInMemoryOnly) return;
    if (_webInitFuture != null) {
      await _webInitFuture;
      return;
    }
    _webInitFuture = _loadFromIndexedDb();
    try {
      await _webInitFuture;
      _webReady = true;
    } finally {
      _webInitFuture = null;
    }
  }

  Future<void> _loadFromIndexedDb() async {
    try {
      await _idb.init();
      final settingRows = await _idb.getAll('app_settings');
      final harvestRows = await _idb.getAll('harvest_records');
      final groupRows = await _idb.getAll('weight_groups');
      final entryRows = await _idb.getAll('weight_entries');

      _memory.settings.clear();
      for (final row in settingRows) {
        final key = row['key']?.toString();
        final value = row['value']?.toString();
        if (key != null && value != null) {
          _memory.settings[key] = value;
        }
      }

      _memory.clear();
      for (final row in harvestRows) {
        final h = Harvest.fromMap(row);
        _memory.harvests.add(h);
        if ((h.id ?? 0) >= _memory._nextHarvestId) {
          _memory._nextHarvestId = (h.id ?? 0) + 1;
        }
      }
      for (final row in groupRows) {
        final g = WeightGroup.fromMap(row);
        _memory.groups.add(g);
        if ((g.id ?? 0) >= _memory._nextGroupId) {
          _memory._nextGroupId = (g.id ?? 0) + 1;
        }
      }
      for (final row in entryRows) {
        final e = WeightEntry.fromMap(row);
        _memory.entries.add(e);
        if ((e.id ?? 0) >= _memory._nextEntryId) {
          _memory._nextEntryId = (e.id ?? 0) + 1;
        }
      }
    } catch (_) {
      // Fallback safely to in-memory store if browser disables IndexedDB.
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('rice_weight_manager.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          try {
            await db.execute("ALTER TABLE harvest_records ADD COLUMN currency TEXT DEFAULT 'KHR';");
          } catch (_) {}
        }
      },
      onOpen: (db) async {
        // Ensure currency column exists even if database was opened previously without migration
        try {
          await db.execute("ALTER TABLE harvest_records ADD COLUMN currency TEXT DEFAULT 'KHR';");
        } catch (_) {}
        // Ensure app_settings table exists
        try {
          await db.execute("CREATE TABLE IF NOT EXISTS app_settings (key TEXT PRIMARY KEY, value TEXT NOT NULL);");
        } catch (_) {}
        // Performance indexes: Ensure instantaneous queries even with thousands of harvests & millions of sacks
        try {
          await db.execute("CREATE INDEX IF NOT EXISTS idx_weight_groups_harvest_id ON weight_groups(harvest_id);");
          await db.execute("CREATE INDEX IF NOT EXISTS idx_weight_entries_group_id ON weight_entries(group_id);");
          await db.execute("CREATE INDEX IF NOT EXISTS idx_harvest_records_status ON harvest_records(status);");
        } catch (_) {}
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE harvest_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        harvest_date TEXT NOT NULL,
        rice_field_count INTEGER,
        notes TEXT,
        status TEXT NOT NULL,
        price_per_kg REAL,
        currency TEXT DEFAULT 'KHR',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE weight_groups (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        harvest_id INTEGER NOT NULL,
        group_number INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (harvest_id) REFERENCES harvest_records (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE weight_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        group_id INTEGER NOT NULL,
        weight REAL NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (group_id) REFERENCES weight_groups (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('CREATE INDEX IF NOT EXISTS idx_weight_groups_harvest_id ON weight_groups(harvest_id);');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_weight_entries_group_id ON weight_entries(group_id);');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_harvest_records_status ON harvest_records(status);');
  }

  // -------------------------------------------------------------
  // App Settings
  // -------------------------------------------------------------

  Future<void> saveSetting(String key, String value) async {
    if (kIsWeb) {
      await _ensureWebReady();
      _memory.settings[key] = value;
      if (!_previewInMemoryOnly) {
        await _idb.put('app_settings', {'key': key, 'value': value});
      }
      return;
    }
    final db = await database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    if (kIsWeb) {
      await _ensureWebReady();
      return _memory.settings[key];
    }
    final db = await database;
    final results = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (results.isNotEmpty) {
      return results.first['value'] as String?;
    }
    return null;
  }

  // -------------------------------------------------------------
  // Harvest CRUD
  // -------------------------------------------------------------

  Future<int> insertHarvest(Harvest harvest) async {
    if (kIsWeb) {
      await _ensureWebReady();
      final id = _memory._nextHarvestId++;
      final saved = harvest.copyWith(id: id, updatedAt: harvest.updatedAt);
      _memory.harvests.add(saved);
      if (!_previewInMemoryOnly) {
        await _idb.put('harvest_records', saved.toMap());
      }
      return id;
    }
    final db = await database;
    final id = await db.insert('harvest_records', harvest.toMap());
    return id;
  }

  Future<int> updateHarvest(Harvest harvest) async {
    if (kIsWeb) {
      await _ensureWebReady();
      final idx = _memory.harvests.indexWhere((h) => h.id == harvest.id);
      if (idx == -1) return 0;
      final updated = harvest.copyWith(updatedAt: DateTime.now());
      _memory.harvests[idx] = updated;
      if (!_previewInMemoryOnly) {
        await _idb.put('harvest_records', updated.toMap());
      }
      return 1;
    }
    final db = await database;
    return await db.update(
      'harvest_records',
      harvest.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [harvest.id],
    );
  }

  Future<int> deleteHarvest(int harvestId) async {
    if (kIsWeb) {
      await _ensureWebReady();
      final groupIds = _memory.groups.where((g) => g.harvestId == harvestId).map((g) => g.id).whereType<int>().toSet();
      final entryIds = _memory.entries.where((e) => groupIds.contains(e.groupId)).map((e) => e.id).whereType<int>().toList();
      _memory.entries.removeWhere((e) => groupIds.contains(e.groupId));
      _memory.groups.removeWhere((g) => g.harvestId == harvestId);
      final before = _memory.harvests.length;
      _memory.harvests.removeWhere((h) => h.id == harvestId);
      if (!_previewInMemoryOnly) {
        for (final eid in entryIds) {
          await _idb.delete('weight_entries', eid);
        }
        for (final gid in groupIds) {
          await _idb.delete('weight_groups', gid);
        }
        await _idb.delete('harvest_records', harvestId);
      }
      return before - _memory.harvests.length;
    }
    final db = await database;
    return await db.delete(
      'harvest_records',
      where: 'id = ?',
      whereArgs: [harvestId],
    );
  }

  Future<Harvest?> getHarvest(int id) async {
    if (kIsWeb) {
      await _ensureWebReady();
      for (final h in _memory.harvests) {
        if (h.id == id) return h;
      }
      return null;
    }
    final db = await database;
    final results = await db.query(
      'harvest_records',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (results.isNotEmpty) {
      return Harvest.fromMap(results.first);
    }
    return null;
  }

  Future<List<Harvest>> getAllHarvests({
    String? searchQuery,
    String? statusFilter, // 'all', 'in_progress', 'completed'
  }) async {
    if (kIsWeb) {
      await _ensureWebReady();
      final query = searchQuery?.trim().toLowerCase();
      final filtered = _memory.harvests.where((h) {
        if (query != null && query.isNotEmpty && !h.name.toLowerCase().contains(query)) {
          return false;
        }
        if (statusFilter != null && statusFilter != 'all' && h.status != statusFilter) {
          return false;
        }
        return true;
      }).toList()
        ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      return filtered;
    }
    final db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    List<String> conditions = [];
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      conditions.add('name LIKE ?');
      whereArgs.add('%${searchQuery.trim()}%');
    }

    if (statusFilter != null && statusFilter != 'all') {
      conditions.add('status = ?');
      whereArgs.add(statusFilter);
    }

    if (conditions.isNotEmpty) {
      whereClause = conditions.join(' AND ');
    }

    final result = await db.query(
      'harvest_records',
      where: whereClause.isEmpty ? null : whereClause,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'id DESC',
    );

    return result.map((map) => Harvest.fromMap(map)).toList();
  }

  Future<void> updateHarvestStatus(int harvestId, String status) async {
    if (kIsWeb) {
      await _ensureWebReady();
      final idx = _memory.harvests.indexWhere((h) => h.id == harvestId);
      if (idx != -1) {
        final updated = _memory.harvests[idx].copyWith(status: status);
        _memory.harvests[idx] = updated;
        if (!_previewInMemoryOnly) {
          await _idb.put('harvest_records', updated.toMap());
        }
      }
      return;
    }
    final db = await database;
    await db.update(
      'harvest_records',
      {
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [harvestId],
    );
  }

  Future<void> updateHarvestPrice(int harvestId, double? pricePerKg, {String currency = 'KHR'}) async {
    if (kIsWeb) {
      await _ensureWebReady();
      final idx = _memory.harvests.indexWhere((h) => h.id == harvestId);
      if (idx != -1) {
        final existing = _memory.harvests[idx];
        final updated = Harvest(
          id: existing.id,
          name: existing.name,
          harvestDate: existing.harvestDate,
          riceFieldCount: existing.riceFieldCount,
          notes: existing.notes,
          status: existing.status,
          pricePerKg: pricePerKg,
          currency: currency,
          createdAt: existing.createdAt,
          updatedAt: DateTime.now(),
        );
        _memory.harvests[idx] = updated;
        if (!_previewInMemoryOnly) {
          await _idb.put('harvest_records', updated.toMap());
        }
      }
      return;
    }
    final db = await database;
    await db.update(
      'harvest_records',
      {
        'price_per_kg': pricePerKg,
        'currency': currency,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [harvestId],
    );
  }

  // -------------------------------------------------------------
  // Weight Groups & Entries Operations
  // -------------------------------------------------------------

  /// Get all groups for a harvest, with each group containing its entries in order
  Future<List<WeightGroup>> getGroupsWithEntries(int harvestId) async {
    if (kIsWeb) {
      await _ensureWebReady();
      final matchingGroups = _memory.groups
          .where((g) => g.harvestId == harvestId)
          .toList()
        ..sort((a, b) => a.groupNumber.compareTo(b.groupNumber));
      return matchingGroups.map((g) {
        final gEntries = _memory.entries
            .where((e) => e.groupId == g.id)
            .toList()
          ..sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
        return g.copyWith(entries: gEntries);
      }).toList();
    }
    final db = await database;

    final groupMaps = await db.query(
      'weight_groups',
      where: 'harvest_id = ?',
      whereArgs: [harvestId],
      orderBy: 'group_number ASC',
    );

    List<WeightGroup> groups = [];
    for (var gMap in groupMaps) {
      final groupId = gMap['id'] as int;
      final entryMaps = await db.query(
        'weight_entries',
        where: 'group_id = ?',
        whereArgs: [groupId],
        orderBy: 'id ASC',
      );

      final entries = entryMaps.map((e) => WeightEntry.fromMap(e)).toList();
      groups.add(WeightGroup.fromMap(gMap, entries: entries));
    }

    return groups;
  }

  /// Adds a weight entry following the 5-entry group rule:
  /// - Finds the latest group.
  /// - If no group exists or latest has >= 5 entries, automatically creates group N+1.
  /// - Saves to SQLite immediately.
  Future<WeightEntry> addWeightEntry(int harvestId, double weight) async {
    if (kIsWeb) {
      await _ensureWebReady();
      final groups = await getGroupsWithEntries(harvestId);
      final now = DateTime.now();
      int targetGroupId;
      WeightGroup? createdGroup;
      if (groups.isEmpty) {
        targetGroupId = _memory._nextGroupId++;
        createdGroup = WeightGroup(id: targetGroupId, harvestId: harvestId, groupNumber: 1, createdAt: now);
        _memory.groups.add(createdGroup);
      } else {
        final latest = groups.last;
        if (latest.entries.length >= 5) {
          targetGroupId = _memory._nextGroupId++;
          createdGroup = WeightGroup(
            id: targetGroupId,
            harvestId: harvestId,
            groupNumber: latest.groupNumber + 1,
            createdAt: now,
          );
          _memory.groups.add(createdGroup);
        } else {
          targetGroupId = latest.id!;
        }
      }
      final entry = WeightEntry(
        id: _memory._nextEntryId++,
        groupId: targetGroupId,
        weight: weight,
        createdAt: now,
        updatedAt: now,
      );
      _memory.entries.add(entry);
      if (!_previewInMemoryOnly) {
        if (createdGroup != null) {
          await _idb.put('weight_groups', createdGroup.toMap());
        }
        await _idb.put('weight_entries', entry.toMap());
      }
      await _touchMemoryHarvest(harvestId);
      return entry;
    }
    final db = await database;

    final groups = await getGroupsWithEntries(harvestId);

    int targetGroupId;
    if (groups.isEmpty) {
      // Create Group 1
      targetGroupId = await db.insert('weight_groups', {
        'harvest_id': harvestId,
        'group_number': 1,
        'created_at': DateTime.now().toIso8601String(),
      });
    } else {
      final latestGroup = groups.last;
      if (latestGroup.entries.length >= 5) {
        // Create new group
        targetGroupId = await db.insert('weight_groups', {
          'harvest_id': harvestId,
          'group_number': latestGroup.groupNumber + 1,
          'created_at': DateTime.now().toIso8601String(),
        });
      } else {
        targetGroupId = latestGroup.id!;
      }
    }

    final entryId = await db.insert('weight_entries', {
      'group_id': targetGroupId,
      'weight': weight,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    // Touch harvest updated_at
    await db.update(
      'harvest_records',
      {'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [harvestId],
    );

    return WeightEntry(
      id: entryId,
      groupId: targetGroupId,
      weight: weight,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  Future<void> updateWeightEntry(int entryId, double newWeight, int harvestId) async {
    if (kIsWeb) {
      await _ensureWebReady();
      final idx = _memory.entries.indexWhere((e) => e.id == entryId);
      if (idx != -1) {
        final updated = _memory.entries[idx].copyWith(weight: newWeight);
        _memory.entries[idx] = updated;
        if (!_previewInMemoryOnly) {
          await _idb.put('weight_entries', updated.toMap());
        }
      }
      await _touchMemoryHarvest(harvestId);
      return;
    }
    final db = await database;
    await db.update(
      'weight_entries',
      {
        'weight': newWeight,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [entryId],
    );

    await db.update(
      'harvest_records',
      {'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [harvestId],
    );
  }

  Future<void> deleteWeightEntry(int entryId, int groupId, int harvestId) async {
    if (kIsWeb) {
      await _ensureWebReady();
      _memory.entries.removeWhere((e) => e.id == entryId);
      if (!_previewInMemoryOnly) {
        await _idb.delete('weight_entries', entryId);
      }
      final hasRemaining = _memory.entries.any((e) => e.groupId == groupId);
      if (!hasRemaining) {
        _memory.groups.removeWhere((g) => g.id == groupId);
        if (!_previewInMemoryOnly) {
          await _idb.delete('weight_groups', groupId);
        }
        await _renumberMemoryGroups(harvestId);
      }
      await _touchMemoryHarvest(harvestId);
      return;
    }
    final db = await database;
    await db.delete(
      'weight_entries',
      where: 'id = ?',
      whereArgs: [entryId],
    );

    // If the group is now empty, check if we should delete the empty group
    final remainingInGroup = await db.query(
      'weight_entries',
      where: 'group_id = ?',
      whereArgs: [groupId],
    );

    if (remainingInGroup.isEmpty) {
      await db.delete('weight_groups', where: 'id = ?', whereArgs: [groupId]);
      // Re-number remaining groups to keep sequential group numbers
      final remainingGroups = await db.query(
        'weight_groups',
        where: 'harvest_id = ?',
        whereArgs: [harvestId],
        orderBy: 'group_number ASC',
      );
      for (int i = 0; i < remainingGroups.length; i++) {
        final gId = remainingGroups[i]['id'] as int;
        await db.update(
          'weight_groups',
          {'group_number': i + 1},
          where: 'id = ?',
          whereArgs: [gId],
        );
      }
    }

    await db.update(
      'harvest_records',
      {'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [harvestId],
    );
  }

  /// Deletes an entire weight group and all its entries, then re-numbers
  /// subsequent groups to maintain sequential 1, 2, 3... group numbering.
  Future<void> deleteWeightGroup(int groupId, int harvestId) async {
    if (kIsWeb) {
      await _ensureWebReady();
      final entryIds = _memory.entries.where((e) => e.groupId == groupId).map((e) => e.id).whereType<int>().toList();
      _memory.entries.removeWhere((e) => e.groupId == groupId);
      _memory.groups.removeWhere((g) => g.id == groupId);
      if (!_previewInMemoryOnly) {
        for (final eid in entryIds) {
          await _idb.delete('weight_entries', eid);
        }
        await _idb.delete('weight_groups', groupId);
      }
      await _renumberMemoryGroups(harvestId);
      await _touchMemoryHarvest(harvestId);
      return;
    }
    final db = await database;
    // 1. Delete all weight entries belonging to this group
    await db.delete(
      'weight_entries',
      where: 'group_id = ?',
      whereArgs: [groupId],
    );

    // 2. Delete the group record
    await db.delete(
      'weight_groups',
      where: 'id = ?',
      whereArgs: [groupId],
    );

    // 3. Re-number remaining groups sequentially
    final remainingGroups = await db.query(
      'weight_groups',
      where: 'harvest_id = ?',
      whereArgs: [harvestId],
      orderBy: 'group_number ASC',
    );
    for (int i = 0; i < remainingGroups.length; i++) {
      final gId = remainingGroups[i]['id'] as int;
      await db.update(
        'weight_groups',
        {'group_number': i + 1},
        where: 'id = ?',
        whereArgs: [gId],
      );
    }

    // 4. Update harvest timestamp
    await db.update(
      'harvest_records',
      {'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [harvestId],
    );
  }

  // -------------------------------------------------------------
  // Calculations & Summaries
  // -------------------------------------------------------------

  /// Calculates total weight directly from all individual weight entries
  /// strictly avoiding double-counting group subtotals.
  Future<double> getTotalWeightForHarvest(int harvestId) async {
    if (kIsWeb) {
      await _ensureWebReady();
      final groupIds = _memory.groups.where((g) => g.harvestId == harvestId).map((g) => g.id).toSet();
      return _memory.entries
          .where((e) => groupIds.contains(e.groupId))
          .fold<double>(0.0, (sum, e) => sum + e.weight);
    }
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(we.weight) as total_weight
      FROM weight_entries we
      INNER JOIN weight_groups wg ON we.group_id = wg.id
      WHERE wg.harvest_id = ?
    ''', [harvestId]);

    if (result.isNotEmpty && result.first['total_weight'] != null) {
      return (result.first['total_weight'] as num).toDouble();
    }
    return 0.0;
  }

  /// Get home screen dashboard counts
  Future<Map<String, dynamic>> getDashboardCounts() async {
    if (kIsWeb) {
      await _ensureWebReady();
      final total = _memory.harvests.length;
      final inProgress = _memory.harvests.where((h) => h.status == 'in_progress').length;
      final completed = _memory.harvests.where((h) => h.status == 'completed').length;
      return {
        'total': total,
        'in_progress': inProgress,
        'completed': completed,
      };
    }
    final db = await database;
    final totalResult = await db.rawQuery('SELECT COUNT(*) as count FROM harvest_records');
    final inProgressResult = await db.rawQuery(
      "SELECT COUNT(*) as count FROM harvest_records WHERE status = 'in_progress'",
    );
    final completedResult = await db.rawQuery(
      "SELECT COUNT(*) as count FROM harvest_records WHERE status = 'completed'",
    );

    return {
      'total': Sqflite.firstIntValue(totalResult) ?? 0,
      'in_progress': Sqflite.firstIntValue(inProgressResult) ?? 0,
      'completed': Sqflite.firstIntValue(completedResult) ?? 0,
    };
  }

  /// Get distinct weights usually used by the user.
  /// Prioritizes weights used in the current harvest, then across all harvests.
  Future<List<double>> getFrequentWeights({int? harvestId}) async {
    if (kIsWeb) {
      await _ensureWebReady();
      final result = <double>[];
      if (harvestId != null) {
        final groupIds = _memory.groups.where((g) => g.harvestId == harvestId).map((g) => g.id).toSet();
        final current = _memory.entries.where((e) => groupIds.contains(e.groupId)).toList().reversed;
        for (final e in current) {
          if (!result.contains(e.weight)) {
            result.add(e.weight);
            if (result.length >= 6) break;
          }
        }
      }
      if (result.length < 5) {
        for (final e in _memory.entries.reversed) {
          if (!result.contains(e.weight)) {
            result.add(e.weight);
            if (result.length >= 6) break;
          }
        }
      }
      for (final def in [50.0, 51.0, 52.0, 49.0, 48.0]) {
        if (result.length >= 5) break;
        if (!result.contains(def)) result.add(def);
      }
      return result;
    }
    final db = await database;
    final List<double> result = [];

    // 1. Get most recent / frequent weights from current harvest if available
    if (harvestId != null) {
      final currentRows = await db.rawQuery('''
        SELECT we.weight, COUNT(*) as cnt, MAX(we.id) as max_id
        FROM weight_entries we
        INNER JOIN weight_groups wg ON we.group_id = wg.id
        WHERE wg.harvest_id = ?
        GROUP BY we.weight
        ORDER BY max_id DESC, cnt DESC
        LIMIT 6
      ''', [harvestId]);

      for (var row in currentRows) {
        if (row['weight'] != null) {
          final w = (row['weight'] as num).toDouble();
          if (!result.contains(w)) {
            result.add(w);
          }
        }
      }
    }

    // 2. If fewer than 5 weights found, supplement from other harvests
    if (result.length < 5) {
      final allRows = await db.rawQuery('''
        SELECT weight, COUNT(*) as cnt, MAX(id) as max_id
        FROM weight_entries
        GROUP BY weight
        ORDER BY max_id DESC, cnt DESC
        LIMIT 6
      ''');

      for (var row in allRows) {
        if (row['weight'] != null) {
          final w = (row['weight'] as num).toDouble();
          if (!result.contains(w)) {
            result.add(w);
            if (result.length >= 6) break;
          }
        }
      }
    }

    // 3. Fallback defaults if database has no weights recorded yet
    final defaultFallbacks = [50.0, 51.0, 52.0, 49.0, 48.0];
    for (var def in defaultFallbacks) {
      if (result.length >= 5) break;
      if (!result.contains(def)) {
        result.add(def);
      }
    }

    return result;
  }

  Future<void> _touchMemoryHarvest(int harvestId) async {
    final idx = _memory.harvests.indexWhere((h) => h.id == harvestId);
    if (idx != -1) {
      final updated = _memory.harvests[idx].copyWith(updatedAt: DateTime.now());
      _memory.harvests[idx] = updated;
      if (!_previewInMemoryOnly) {
        await _idb.put('harvest_records', updated.toMap());
      }
    }
  }

  Future<void> _renumberMemoryGroups(int harvestId) async {
    final matching = _memory.groups
        .where((g) => g.harvestId == harvestId)
        .toList()
      ..sort((a, b) => a.groupNumber.compareTo(b.groupNumber));
    for (int i = 0; i < matching.length; i++) {
      final idx = _memory.groups.indexWhere((g) => g.id == matching[i].id);
      if (idx != -1) {
        final updated = _memory.groups[idx].copyWith(groupNumber: i + 1);
        _memory.groups[idx] = updated;
        if (!_previewInMemoryOnly) {
          await _idb.put('weight_groups', updated.toMap());
        }
      }
    }
  }
}
