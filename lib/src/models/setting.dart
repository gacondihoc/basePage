// Project: sport_vision

// ============================================================
// IMPORTS
// ============================================================
import 'package:sqlite3/sqlite3.dart';

// ============================================================
// SETTING MODEL - Active Record Pattern
// ============================================================
//
// ĐÂY LÀ GÌ?
// Model đại diện cho 1 bản ghi (record) trong table "setting"
// Lưu thông tin cài đặt của bài test mắt
//
// ACTIVE RECORD PATTERN:
// Class này vừa là:
// 1. Data Model (chứa dữ liệu: settingId, group, position...)
// 2. Database Logic (chứa methods: insert, update, delete, createTables)
//
// → Model TỰ biết cách tạo table, thêm/sửa/xóa chính nó
//
// CẤU TRÚC FILE:
// ├── Properties (Thuộc tính) - Các field của table
// ├── Constructor - Khởi tạo object
// ├── copyWith() - Tạo bản sao với thay đổi
// ├── fromMap() - Chuyển từ database → object
// ├── toMap() - Chuyển từ object → database
// ├── createTables() - Tạo table trong database
// └── CRUD methods - Create, Read, Update, Delete
//
// ============================================================

class Setting {
  // ============================================================
  // CONSTRUCTOR - Khởi tạo object
  // ============================================================
  //
  // GIẢI THÍCH CÚ PHÁP:
  //
  // Setting({                    ← Named Constructor (gọi theo tên parameter)
  //   required this.settingId,   ← 3 keyword: required + this + final
  // });
  //
  // ════════════════════════════════════════════════════════════
  // 1. KEYWORD "required" - BẮT BUỘC
  // ════════════════════════════════════════════════════════════
  // → Parameter này BẮT BUỘC phải truyền, không được bỏ qua
  //
  // VÍ DỤ:
  // ✅ ĐÚNG:
  // Setting(settingId: 1, group: 2, ...);  ← Truyền đầy đủ
  //
  // ❌ SAI:
  // Setting(group: 2, ...);  ← Thiếu settingId → LỖI compile
  //
  // So sánh KHÔNG có required:
  // Setting({this.settingId});  ← Optional, có thể bỏ qua
  // Setting();  ← OK, nhưng settingId = null
  //
  // ════════════════════════════════════════════════════════════
  // 2. KEYWORD "this" - SHORTHAND SYNTAX (Cú pháp rút gọn)
  // ════════════════════════════════════════════════════════════
  // → Tự động gán giá trị vào property cùng tên
  //
  // CÁCH VIẾT ĐẦY ĐỦ (Dài dòng):
  // final int settingId;
  // Setting({required int settingId}) {
  //   this.settingId = settingId;  ← Gán thủ công
  //   //   ↑            ↑
  //   // Property    Parameter
  // }
  //
  // CÁCH VIẾT RÚT GỌN (Ngắn gọn):
  // final int settingId;
  // Setting({required this.settingId});
  // //                ↑
  // //    Tự động gán parameter vào property
  //
  // → "this.settingId" = "property settingId của class này"
  // → Dart tự động: this.settingId = settingId (parameter)
  //
  // ════════════════════════════════════════════════════════════
  // 3. KEYWORD "final" - BẤT BIẾN (Immutable)
  // ════════════════════════════════════════════════════════════
  // → Giá trị CHỈ gán 1 LẦN duy nhất (trong constructor)
  // → Sau đó KHÔNG THỂ thay đổi
  //
  // VÍ DỤ:
  // final setting = Setting(settingId: 1, group: 2, ...);
  //
  // ✅ ĐỌC được:
  // print(setting.settingId);  → 1
  //
  // ❌ SỬA KHÔNG được:
  // setting.settingId = 5;  → LỖI: "settingId can't be used as a setter"
  //
  // So sánh với biến thường (không final):
  // int settingId;  ← Có thể sửa
  // setting.settingId = 5;  ← OK
  //
  // LỢI ÍCH của final:
  // ✅ Dữ liệu an toàn, không bị sửa đổi bất ngờ
  // ✅ Code dễ đọc, dễ debug (giá trị không thay đổi)
  // ✅ Immutable pattern → Thread-safe (đa luồng an toàn)
  //
  // ════════════════════════════════════════════════════════════
  // TÓM TẮT KẾT HỢP:
  // ════════════════════════════════════════════════════════════
  // required this.settingId
  //    ↓       ↓       ↓
  //    │       │       └─ Property name (tên thuộc tính)
  //    │       └───────── "this" = Gán tự động vào property
  //    └───────────────── "required" = Bắt buộc phải truyền
  //
  // + final int settingId  ← Property không thể sửa sau khi tạo
  //
  // → Kết quả: Parameter bắt buộc, tự động gán, không sửa được
  //
  Setting({
    required this.settingId, // Bắt buộc + Auto gán + Không sửa được
    required this.group,
    required this.scoreIndex,
    required this.position,
    required this.contrast,
    required this.createdAt,
  });

  // ════════════════════════════════════════════════════════════
  // PROPERTIES - Thuộc tính của model (Các cột trong table)
  // ════════════════════════════════════════════════════════════

  final int settingId; // ID duy nhất của setting (PRIMARY KEY)
  final int group; // Nhóm test (group_index trong DB)
  final int scoreIndex; // Chỉ số điểm (score_index trong DB)
  final int? position; // Vị trí hiển thị (nullable - có thể null)
  final int? contrast; // Độ tương phản (nullable - có thể null)
  final DateTime createdAt; // Thời gian tạo

  // ════════════════════════════════════════════════════════════
  // COPYWITH - Tạo bản sao với thay đổi 1 vài field
  // ════════════════════════════════════════════════════════════
  //
  // ┌─────────────────────────────────────────────────────────┐
  // │ COPYWITH LÀ GÌ?                                         │
  // └─────────────────────────────────────────────────────────┘
  //
  // copyWith() = Tạo object MỚI từ object CŨ, chỉ thay đổi 1 hoặc vài field
  //
  // ⚠️ QUAN TRỌNG:
  // copyWith() DÙNG KHI CHỈ SỬA 1-2 FIELDS, KHÔNG PHẢI TẤT CẢ!
  //
  // ✅ DÙNG copyWith khi:
  // - Chỉ thay đổi 1 field: position
  // - Hoặc 2-3 fields: position + contrast
  // - Các field khác GIỮ NGUYÊN
  //
  // ❌ KHÔNG DÙNG copyWith khi:
  // - Thay đổi TẤT CẢ hoặc NHIỀU fields
  // → Lúc đó tạo object mới bằng constructor thông thường
  //
  // 🏠 TƯƠNG TỰ NHƯ:
  // Bạn có 1 ngôi nhà (object cũ)
  // - Sửa màu cửa → copyWith() ✅ (chỉ đổi 1 thứ)
  // - Sửa toàn bộ nhà → Constructor mới ❌ (đổi nhiều thứ)
  //
  // ┌─────────────────────────────────────────────────────────┐
  // │ SO SÁNH: copyWith vs Constructor mới                    │
  // └─────────────────────────────────────────────────────────┘
  //
  // ═══════════════════════════════════════════════════════════
  // 1. DÙNG copyWith - Chỉ đổi 1 field (position)
  // ═══════════════════════════════════════════════════════════
  // final oldSetting = Setting(
  //   settingId: 1,
  //   group: 2,
  //   scoreIndex: 5,
  //   position: 100,     ← Muốn đổi field này
  //   contrast: 50,
  //   createdAt: DateTime(2024, 1, 1),
  // );
  //
  // ✅ Dùng copyWith (Ngắn gọn):
  // final newSetting = oldSetting.copyWith(position: 200);
  // // → Chỉ position thay đổi, 5 fields khác giữ nguyên
  //
  // ═══════════════════════════════════════════════════════════
  // 2. DÙNG Constructor mới - Đổi NHIỀU fields
  // ═══════════════════════════════════════════════════════════
  // final oldSetting = Setting(
  //   settingId: 1,
  //   group: 2,
  //   scoreIndex: 5,
  //   position: 100,
  //   contrast: 50,
  //   createdAt: DateTime(2024, 1, 1),
  // );
  //
  // // Muốn đổi: settingId, group, scoreIndex, position (4 fields)
  // ❌ KHÔNG nên dùng copyWith (Dài dòng):
  // final newSetting = oldSetting.copyWith(
  //   settingId: 10,
  //   group: 5,
  //   scoreIndex: 8,
  //   position: 200,
  // );
  //
  // ✅ NÊN dùng Constructor mới (Rõ ràng hơn):
  // final newSetting = Setting(
  //   settingId: 10,         ← Đổi
  //   group: 5,              ← Đổi
  //   scoreIndex: 8,         ← Đổi
  //   position: 200,         ← Đổi
  //   contrast: 50,          ← Giữ nguyên
  //   createdAt: DateTime(2024, 1, 1),  ← Giữ nguyên
  // );
  //
  // ┌─────────────────────────────────────────────────────────┐
  // │ TẠI SAO CẦN COPYWITH?                                   │
  // └─────────────────────────────────────────────────────────┘
  //
  // Vì các properties là "final" → KHÔNG THỂ SỬA TRỰC TIẾP
  //
  // ❌ KHÔNG THỂ LÀM:
  // final setting = Setting(settingId: 1, position: 5, ...);
  // setting.position = 10;  ← LỖI! "position can't be used as a setter"
  //
  // ✅ PHẢI DÙNG copyWith:
  // final setting = Setting(settingId: 1, position: 5, ...);
  // final newSetting = setting.copyWith(position: 10);  ← OK!
  // // newSetting = Setting mới, giống setting, chỉ khác position = 10
  //
  // ┌─────────────────────────────────────────────────────────┐
  // │ VÍ DỤ THỰC TẾ TRONG PROJECT                             │
  // └─────────────────────────────────────────────────────────┘
  //
  // Trong file: start_provider.dart (dòng 100)
  //
  // TÌNH HUỐNG: Random vị trí của target khi bắt đầu test
  //
  // final settings = [
  //   Setting(settingId: 1, group: 0, position: 100, ...),
  //   Setting(settingId: 2, group: 0, position: 200, ...),
  //   Setting(settingId: 3, group: 1, position: 300, ...),
  // ];
  //
  // // Chỉ muốn thay đổi position của group 0 thành số random
  // final random = Random();
  // final updatedSettings = settings.map((item) {
  //   if (item.group == 0) {
  //     // Tạo Setting mới, giống item, chỉ khác position
  //     return item.copyWith(position: random.nextInt(1225));
  //     //                            ↑
  //     //              Position mới = số random từ 0-1224
  //   }
  //   return item;  // ← Giữ nguyên nếu group != 0
  // }).toList();
  //
  // // KẾT QUẢ:
  // // updatedSettings = [
  // //   Setting(settingId: 1, group: 0, position: 523, ...),  ← Đã đổi
  // //   Setting(settingId: 2, group: 0, position: 891, ...),  ← Đã đổi
  // //   Setting(settingId: 3, group: 1, position: 300, ...),  ← Giữ nguyên
  // // ]
  //
  // ┌─────────────────────────────────────────────────────────┐
  // │ SO SÁNH: KHÔNG CÓ vs CÓ copyWith                        │
  // └─────────────────────────────────────────────────────────┘
  //
  // ❌ NẾU KHÔNG CÓ copyWith (Phải tạo lại thủ công):
  // final oldSetting = Setting(
  //   settingId: 1,
  //   group: 0,
  //   scoreIndex: 5,
  //   position: 100,
  //   contrast: 50,
  //   createdAt: DateTime(2024, 1, 1),
  // );
  //
  // // Muốn đổi position thành 200
  // final newSetting = Setting(
  //   settingId: oldSetting.settingId,      ← Copy thủ công
  //   group: oldSetting.group,              ← Copy thủ công
  //   scoreIndex: oldSetting.scoreIndex,    ← Copy thủ công
  //   position: 200,                        ← CHỈ DÒNG NÀY KHÁC
  //   contrast: oldSetting.contrast,        ← Copy thủ công
  //   createdAt: oldSetting.createdAt,      ← Copy thủ công
  // );
  // // ❌ Dài dòng! Phải copy 5 fields để đổi 1 field
  //
  // ✅ CÓ copyWith (Ngắn gọn):
  // final oldSetting = Setting(...);
  // final newSetting = oldSetting.copyWith(position: 200);
  // // ✅ Ngắn gọn! Chỉ cần 1 dòng
  //
  // ┌─────────────────────────────────────────────────────────┐
  // │ CÁCH HOẠT ĐỘNG BÊN TRONG copyWith                       │
  // └─────────────────────────────────────────────────────────┘
  //
  // Khi gọi: oldSetting.copyWith(position: 200)
  //
  // BƯỚC 1: Nhận parameter mới (position: 200)
  // BƯỚC 2: Tạo Setting mới bằng constructor
  // BƯỚC 3: Copy TẤT CẢ fields từ object cũ
  // BƯỚC 4: CHỈ thay đổi field được truyền vào (position)
  //
  // return Setting(
  //   settingId: this.settingId,    ← Giữ nguyên từ object cũ
  //   group: this.group,            ← Giữ nguyên từ object cũ
  //   scoreIndex: this.scoreIndex,  ← Giữ nguyên từ object cũ
  //   position: position,           ← DÙNG GIÁ TRỊ MỚI (200)
  //   contrast: this.contrast,      ← Giữ nguyên từ object cũ
  //   createdAt: this.createdAt,    ← Giữ nguyên từ object cũ
  // );
  //
  // ┌─────────────────────────────────────────────────────────┐
  // │ LỢI ÍCH CỦA IMMUTABLE PATTERN                           │
  // └─────────────────────────────────────────────────────────┘
  //
  // ✅ An toàn: Object cũ không bị thay đổi
  // ✅ Dễ debug: Theo dõi lịch sử thay đổi
  // ✅ Undo/Redo: Giữ các version trước
  // ✅ Thread-safe: Đa luồng không conflict
  //
  // VÍ DỤ:
  // final setting1 = Setting(position: 100, ...);
  // final setting2 = setting1.copyWith(position: 200);
  // final setting3 = setting2.copyWith(position: 300);
  //
  // print(setting1.position);  // 100 ← Vẫn giữ nguyên
  // print(setting2.position);  // 200
  // print(setting3.position);  // 300
  //
  // → Có thể quay lại setting1 bất kỳ lúc nào (Undo)
  //
  Setting copyWith({int? position}) {
    return Setting(
      settingId: settingId, // ← Giữ nguyên từ object cũ
      group: group, // ← Giữ nguyên từ object cũ
      scoreIndex: scoreIndex, // ← Giữ nguyên từ object cũ
      position:
          position, // ← Dùng giá trị MỚI (nếu có) hoặc cũ (nếu không truyền)
      contrast: contrast, // ← Giữ nguyên từ object cũ
      createdAt: createdAt, // ← Giữ nguyên từ object cũ
    );
  }

  // ════════════════════════════════════════════════════════════
  // FROM MAP - Chuyển từ Database Row → Dart Object
  // ════════════════════════════════════════════════════════════
  //
  // CHÍNH XÁC! Map là "cầu nối" giữa Database và Object:
  //
  // ┌──────────────┐   fromMap()   ┌──────────────┐   Xử lý   ┌──────────────┐
  // │   DATABASE   │  ──────────►  │     MAP      │  ──────►  │    OBJECT    │
  // │   (SQLite)   │               │ (Dictionary) │           │  (Setting)   │
  // └──────────────┘               └──────────────┘           └──────────────┘
  //
  // LÝ DO CẦN Map:
  // - Database trả về Row dạng Map<String, dynamic>
  // - Không thể dùng trực tiếp vì không có type safety
  // - Chuyển sang Object (Setting) để xử lý dễ dàng trong code
  //
  // DÙNG KHI NÀO?
  // Khi query database, kết quả trả về là Map<String, dynamic>
  // → Dùng fromMap() để chuyển thành Setting object
  //
  // VÍ DỤ THỰC TẾ:
  // ═══════════════════════════════════════════════════════════
  // 1. Query database:
  // final rows = db.select('SELECT * FROM setting WHERE setting_id = 1');
  // // rows = [
  // //   {
  // //     'setting_id': 1,
  // //     'group_index': 2,
  // //     'score_index': 5,
  // //     'position': 10,
  // //     'contrast': 100,
  // //     'created_at': '2024-01-07T10:30:00'
  // //   }
  // // ]
  //
  // 2. Chuyển Map → Object:
  // final setting = Setting.fromMap(rows.first);
  // // setting = Setting {
  // //   settingId: 1,
  // //   group: 2,
  // //   scoreIndex: 5,
  // //   position: 10,
  // //   contrast: 100,
  // //   createdAt: DateTime(2024, 1, 7, 10, 30)
  // // }
  //
  // 3. Xử lý object (có type safety):
  // print(setting.settingId);  // ✅ Có autocomplete, biết type
  // if (setting.position > 5) { ... }  // ✅ Có type checking
  //
  // So sánh nếu KHÔNG chuyển sang object:
  // print(rows.first['setting_id']);  // ❌ Không có autocomplete
  // if (rows.first['postion'] > 5) { ... }  // ❌ Gõ sai "postion" → lỗi runtime
  //
  factory Setting.fromMap(Map<String, dynamic> map) {
    return Setting(
      settingId: map['setting_id'] as int, // Tên cột DB → Property
      group: map['group_index'] as int, // Tên cột DB → Property
      scoreIndex: map['score_index'] as int, // Tên cột DB → Property
      position: map['position'] as int, // Tên cột DB → Property
      contrast: map['contrast'] as int, // Tên cột DB → Property
      createdAt:
          DateTime.parse(map['created_at'] as String), // String → DateTime
    );
  }

  // ════════════════════════════════════════════════════════════
  // TO MAP - Chuyển từ Dart Object → Database Row
  // ════════════════════════════════════════════════════════════
  //
  // CHÍNH XÁC! NGƯỢC LẠI với fromMap():
  //
  // ┌──────────────┐   toMap()   ┌──────────────┐   INSERT   ┌──────────────┐
  // │    OBJECT    │  ────────►  │     MAP      │  ────────►  │   DATABASE   │
  // │  (Setting)   │             │ (Dictionary) │             │   (SQLite)   │
  // └──────────────┘             └──────────────┘             └──────────────┘
  //
  // LÝ DO CẦN Map:
  // - Database chỉ nhận dữ liệu dạng Map/List
  // - Object (Setting) không thể lưu trực tiếp vào DB
  // - Phải chuyển sang Map để insert/update vào database
  //
  // DÙNG KHI NÀO?
  // Khi cần insert/update object vào database
  // → Chuyển object thành Map để lưu vào DB
  //
  // VÍ DỤ THỰC TẾ:
  // ═══════════════════════════════════════════════════════════
  // 1. Có object (đã xử lý xong):
  // final setting = Setting(
  //   settingId: 1,
  //   group: 2,
  //   scoreIndex: 5,
  //   position: 10,
  //   contrast: 100,
  //   createdAt: DateTime.now(),
  // );
  //
  // 2. Chuyển Object → Map:
  // final map = setting.toMap();
  // // map = {
  // //   'setting_id': 1,
  // //   'group': 2,
  // //   'score_index': 5,
  // //   'position': 10,
  // //   'contrast': 100,
  // //   'created_at': '2024-01-07T10:30:00.000'
  // // }
  //
  // 3. Lưu vào database:
  // db.execute('INSERT INTO setting VALUES (?, ?, ...)', [
  //   map['setting_id'],
  //   map['group'],
  //   map['score_index'],
  //   ...
  // ]);
  //
  Map<String, dynamic> toMap() {
    return {
      'setting_id': settingId, // Property → Tên cột DB
      'group': group, // Property → Tên cột DB
      'score_index': scoreIndex, // Property → Tên cột DB
      'position': position, // Property → Tên cột DB
      'contrast': contrast, // Property → Tên cột DB
      'created_at': createdAt.toIso8601String(), // DateTime → String ISO format
    };
  }

  // ============================================================
  // CREATE TABLES - Tạo cấu trúc table trong database
  // ============================================================
  //
  // STATIC METHOD: Gọi qua class, không cần object
  // Setting.createTables(db);  ← Gọi trực tiếp
  //
  // ĐƯỢC GỌI TỪ ĐÂU?
  // services/database.dart trong DatabaseHelper constructor:
  // Setting.createTables(db);  ← Tạo table khi app khởi động
  //
  // SQL GIẢI THÍCH:
  // CREATE TABLE IF NOT EXISTS → Tạo nếu chưa có (không lỗi nếu đã có)
  // INTEGER PRIMARY KEY AUTOINCREMENT → ID tự tăng
  // INTEGER NOT NULL → Bắt buộc phải có giá trị
  // DEFAULT 100 → Giá trị mặc định là 100
  // DATETIME DEFAULT CURRENT_TIMESTAMP → Tự động lấy thời gian hiện tại
  //
  static void createTables(Database db) {
    db.execute('''
      CREATE TABLE IF NOT EXISTS setting (
        setting_id INTEGER PRIMARY KEY AUTOINCREMENT,
        group_index INTEGER NOT NULL,
        score_index INTEGER NOT NULL,
        position INTEGER NOT NULL,
        contrast INTEGER NOT NULL DEFAULT 100,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (setting_id) REFERENCES setting(setting_id)
      );
    ''');
  }

  // ============================================================
  // INSERT SETTING - Thêm setting mới vào database
  // ============================================================
  //
  // VÍ DỤ DÙNG:
  // final setting = Setting(settingId: 0, group: 1, ...);
  // await setting.insertSetting(db);
  // → Thêm 1 record mới vào table setting
  //
  // ? = Placeholder (tránh SQL Injection)
  // [settingId, scoreIndex, ...] = Giá trị thay thế cho ?
  //
  Future<void> insertSetting(Database db) async {
    db.execute(
      '''
      INSERT INTO setting (group_index, score_index, position, contrast) 
      VALUES (?, ?, ?, ?)
      ''',
      [settingId, scoreIndex, position, contrast],
      //    ↑           ↑         ↑          ↑
      //   Thay ?1     Thay ?2   Thay ?3   Thay ?4
    );
  }

  // ============================================================
  // UPDATE SETTING - Cập nhật setting trong database
  // ============================================================
  //
  // VÍ DỤ DÙNG:
  // final setting = Setting(settingId: 5, group: 2, ...);
  // await setting.updateSetting(db);
  // → Cập nhật record có setting_id = 5
  //
  // WHERE setting_id = ? → Chỉ update record có ID này
  //
  Future<void> updateSetting(Database db) async {
    db.execute(
      '''
      UPDATE setting 
      SET group_index = ? , score_index = ?, position = ?, contrast = ?
      WHERE setting_id = ?
      ''',
      [group, scoreIndex, position, settingId, contrast],
      //  ↑         ↑         ↑          ↑          ↑
      // Thay ?1   Thay ?2   Thay ?3   Thay ?4   Thay ?5 (WHERE)
    );
  }

  // ============================================================
  // DELETE SETTING BY GROUP - Xóa tất cả settings của 1 nhóm
  // ============================================================
  //
  // VÍ DỤ DÙNG:
  // final setting = Setting(group: 3, ...);
  // await setting.deleteSettingByGroup(db);
  // → Xóa TẤT CẢ settings có group_index = 3
  //
  // LƯU Ý: Xóa theo group, không phải theo setting_id
  //
  Future<void> deleteSettingByGroup(Database db) async {
    db.execute(
      'DELETE FROM setting WHERE group_index = ?',
      [group], // ← Xóa tất cả records có group = giá trị này
    );
  }
}
