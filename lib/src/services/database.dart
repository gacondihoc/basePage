// Project: sport_vision

import 'dart:io';

import 'package:path/path.dart';
import 'package:sport_vision/src/models/eye_test_result.dart';
import 'package:sport_vision/src/models/eye_test_result_for_guest.dart';
import 'package:sport_vision/src/models/setting.dart';
import 'package:sport_vision/src/models/setting_other.dart';
import 'package:sport_vision/src/models/users.dart';
import 'package:sport_vision/src/models/video_setting.dart';
import 'package:sqlite3/sqlite3.dart';

// ============================================================
// DATABASE HELPER - Quản lý SQLite Database
// ============================================================
//
// SINGLETON PATTERN:
// Constructor này chỉ chạy 1 LẦN duy nhất trong suốt vòng đời app
// Nhờ vào Dependency Injection (DI) trong locator.dart:
//   locator.registerLazySingleton(() => DatabaseHelper());
//
// CÁCH HOẠT ĐỘNG:
// 1. Lần ĐẦU gọi locator<DatabaseHelper>():
//    → Constructor chạy
//    → Mở file miru.db
//    → Tạo 6 tables (Users, Setting, EyeTestResult...)
//    → Lưu instance vào "kho" DI
//
// 2. Các lần SAU gọi locator<DatabaseHelper>():
//    → KHÔNG chạy constructor
//    → CHỈ lấy instance đã tạo từ lần đầu
//    → Database đã mở sẵn, tables đã có
//
// LỢI ÍCH:
// ✅ Hiệu suất: Không mở database nhiều lần
// ✅ Tránh lỗi: Không tạo nhiều connection đến cùng file DB
// ✅ Tiết kiệm RAM: Chỉ 1 instance trong bộ nhớ
// ✅ Đồng bộ: Tất cả code đều dùng chung 1 database connection
//
// ĐƯỢC GỌI TỪ:
// 14 files gọi locator<DatabaseHelper>() nhưng constructor chỉ chạy 1 lần:
// - sign_in_provider.dart
// - sign_up_provider.dart
// - home_provider.dart
// - start_provider.dart
// - setting_provider.dart
// - result_statistics_provider.dart
// ... (và 8 files khác)
//
// ============================================================

class DatabaseHelper {
  // Database instance - Chỉ được tạo 1 lần
  late final Database db;

  // ============================================================
  // CONSTRUCTOR - CHỈ CHẠY 1 LẦN duy nhất
  // ============================================================
  // Khởi tạo database và tạo tất cả tables ban đầu
  DatabaseHelper() {
    // 1. Tìm đường dẫn file database
    final dbPath = join(Directory.current.path, 'miru.db');

    // 2. Mở hoặc tạo file miru.db
    db = sqlite3.open(dbPath);

    // 3. Tạo tất cả tables (nếu chưa có)
    // Mỗi model tự tạo table của mình (Active Record pattern)
    Users.createTables(db); // Table: users
    Setting.createTables(db); // Table: setting
    EyeTestResult.createTables(db); // Table: eye_test_result
    EyeTestResultForGuest.createTables(db); // Table: eye_test_result_for_guest
    SettingOther.createTables(db); // Table: setting_other
    VideoSetting.createTables(db); // Table: video_setting

    // Từ đây trở đi, db sẵn sàng để query/insert/update/delete
  }
}
