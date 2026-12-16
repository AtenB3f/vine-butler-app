import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/data/local/app_database.dart';

void main() {
  test('스키마 2에서 3으로 올리면 기존 매물이 유지되고 건물명은 빈 값이다', () async {
    final upgraded = AppDatabase(NativeDatabase.memory(setup: (old) {
    old.execute('''
      CREATE TABLE properties (
        id TEXT NOT NULL PRIMARY KEY, owner_name TEXT NOT NULL, owner_phone TEXT NOT NULL,
        transaction_type TEXT NOT NULL, property_type TEXT NOT NULL, price INTEGER NOT NULL,
        monthly_rent INTEGER, maintenance_cost INTEGER, zip_code TEXT NOT NULL, road_address TEXT NOT NULL,
        lot_address TEXT NOT NULL, sido TEXT NOT NULL, sigungu TEXT NOT NULL, dong_myeon TEXT NOT NULL,
        detail_address TEXT NOT NULL DEFAULT '', latitude REAL NOT NULL, longitude REAL NOT NULL,
        is_surety_insurance_available INTEGER, has_loan INTEGER, is_parking_available INTEGER,
        move_in_date INTEGER, is_flexible_move_in_date INTEGER NOT NULL DEFAULT 0, room_count INTEGER,
        furniture_options TEXT NOT NULL DEFAULT '', memo TEXT NOT NULL DEFAULT '',
        updated_at INTEGER NOT NULL, deleted_at INTEGER, synced_at INTEGER
      );
    ''');
    old.execute('''
      INSERT INTO properties (id, owner_name, owner_phone, transaction_type, property_type, price, zip_code,
        road_address, lot_address, sido, sigungu, dong_myeon, latitude, longitude, updated_at)
      VALUES ('a', '홍길동', '010', 'rent', 'apartment', 1, '06236', '도로', '지번', '서울', '강남구', '역삼동', 37.5, 127.0, 0);
    ''');
    old.execute('PRAGMA user_version = 2');
    }));

    final rows = await upgraded.select(upgraded.propertyTable).get();

    expect(rows.single.id, 'a');
    expect(rows.single.buildingName, '');

    await upgraded.close();
  });
}
