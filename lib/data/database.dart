import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;
  Database get db => _db!;
  Future<String> get filePath async { final rows=await db.rawQuery('PRAGMA database_list'); return rows.first['file'] as String; }
  Future<void> close() async { await _db?.close(); _db=null; }

  Future<void> open() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    _db = await databaseFactory.openDatabase(p.join(dir.path, 'playhub_manager.sqlite'),
      options: OpenDatabaseOptions(version: 1, onCreate: _create, onUpgrade: _upgrade,
        onConfigure: (db) async { await db.execute('PRAGMA foreign_keys = ON'); await db.execute('PRAGMA journal_mode = WAL'); }));
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('CREATE TABLE app_meta (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
    await db.execute('CREATE TABLE users (id TEXT PRIMARY KEY, username TEXT UNIQUE NOT NULL, password_hash TEXT NOT NULL, role TEXT NOT NULL, must_change INTEGER NOT NULL DEFAULT 1, failed_attempts INTEGER NOT NULL DEFAULT 0, locked_until TEXT, active INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE partitions (id TEXT PRIMARY KEY, room_name TEXT NOT NULL, device_type TEXT NOT NULL DEFAULT "PS4", model TEXT, room_type TEXT NOT NULL DEFAULT "normal", hourly_price REAL, status TEXT NOT NULL DEFAULT "available", archived INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE products (id TEXT PRIMARY KEY, name TEXT NOT NULL, category TEXT NOT NULL CHECK(category IN ("hot","cold","food","snacks")), sale_price REAL NOT NULL CHECK(sale_price>=0), active INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE sessions (id TEXT PRIMARY KEY, partition_id TEXT NOT NULL REFERENCES partitions(id), employee_id TEXT REFERENCES users(id), session_type TEXT NOT NULL, started_at TEXT NOT NULL, paused_at TEXT, accumulated_pause_seconds INTEGER NOT NULL DEFAULT 0, ended_at TEXT, hourly_price_snapshot REAL NOT NULL, rounding_minutes INTEGER NOT NULL DEFAULT 1, status TEXT NOT NULL, game_amount REAL NOT NULL DEFAULT 0, created_at TEXT NOT NULL)');
    await db.execute('CREATE UNIQUE INDEX one_open_session_per_partition ON sessions(partition_id) WHERE status IN ("running","paused")');
    await db.execute('CREATE TABLE order_items (id TEXT PRIMARY KEY, session_id TEXT NOT NULL REFERENCES sessions(id), product_id TEXT REFERENCES products(id), product_name_snapshot TEXT NOT NULL, unit_price_snapshot REAL NOT NULL, quantity INTEGER NOT NULL CHECK(quantity>0), total REAL NOT NULL, created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE invoices (id TEXT PRIMARY KEY, session_id TEXT UNIQUE REFERENCES sessions(id), subtotal REAL NOT NULL, discount REAL NOT NULL DEFAULT 0, additions REAL NOT NULL DEFAULT 0, total REAL NOT NULL, paid REAL NOT NULL, change_due REAL NOT NULL DEFAULT 0, payment_method TEXT NOT NULL, cash_amount REAL NOT NULL DEFAULT 0, electronic_amount REAL NOT NULL DEFAULT 0, employee_id TEXT REFERENCES users(id), created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE shifts (id TEXT PRIMARY KEY, employee_id TEXT NOT NULL REFERENCES users(id), opened_at TEXT NOT NULL, opening_cash REAL NOT NULL, closed_at TEXT, closing_cash REAL, expected_cash REAL, difference REAL)');
    await db.execute('CREATE TABLE cash_movements (id TEXT PRIMARY KEY, shift_id TEXT REFERENCES shifts(id), kind TEXT NOT NULL, amount REAL NOT NULL, note TEXT, invoice_id TEXT REFERENCES invoices(id), employee_id TEXT REFERENCES users(id), created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE audit_log (id TEXT PRIMARY KEY, actor_id TEXT, action TEXT NOT NULL, entity TEXT NOT NULL, entity_id TEXT, before_json TEXT, after_json TEXT, created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE diagnostics_log (id TEXT PRIMARY KEY, level TEXT NOT NULL, message TEXT NOT NULL, detail TEXT, created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE customers (id TEXT PRIMARY KEY, name TEXT NOT NULL, phone TEXT, created_at TEXT NOT NULL, total_minutes INTEGER NOT NULL DEFAULT 0, total_spend REAL NOT NULL DEFAULT 0, loyalty_points INTEGER NOT NULL DEFAULT 0)');
    await db.execute('CREATE TABLE packages (id TEXT PRIMARY KEY, name TEXT NOT NULL, package_type TEXT NOT NULL, price REAL NOT NULL, minutes INTEGER, balance REAL, expires_at TEXT, active INTEGER NOT NULL DEFAULT 1)');
    await db.execute('CREATE TABLE customer_balances (id TEXT PRIMARY KEY, customer_id TEXT NOT NULL REFERENCES customers(id), package_id TEXT REFERENCES packages(id), delta_minutes INTEGER, delta_amount REAL, reason TEXT NOT NULL, created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE inventory_movements (id TEXT PRIMARY KEY, product_id TEXT NOT NULL REFERENCES products(id), quantity REAL NOT NULL, movement_type TEXT NOT NULL, reason TEXT, created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE maintenance_records (id TEXT PRIMARY KEY, partition_id TEXT REFERENCES partitions(id), controller_code TEXT, issue TEXT NOT NULL, repair_cost REAL NOT NULL DEFAULT 0, technician TEXT, status TEXT NOT NULL, notes TEXT, created_at TEXT NOT NULL, completed_at TEXT)');
    await db.execute('CREATE TABLE tournaments (id TEXT PRIMARY KEY, name TEXT NOT NULL, game TEXT NOT NULL, format TEXT NOT NULL, entry_fee REAL NOT NULL DEFAULT 0, status TEXT NOT NULL, created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE tournament_players (id TEXT PRIMARY KEY, tournament_id TEXT NOT NULL REFERENCES tournaments(id), customer_id TEXT REFERENCES customers(id), display_name TEXT NOT NULL, wins INTEGER NOT NULL DEFAULT 0, losses INTEGER NOT NULL DEFAULT 0, score REAL NOT NULL DEFAULT 0)');
    await db.execute('CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
    await db.insert('app_meta', {'key':'schema_version','value':'1'});
  }

  Future<void> _upgrade(Database db, int oldVersion, int newVersion) async {
    // Versioned migration entry point. Future migrations must be sequential and transactional.
    if (oldVersion < 1) await _create(db, newVersion);
  }

  Future<T> transaction<T>(Future<T> Function(Transaction txn) action) => db.transaction(action);
}
