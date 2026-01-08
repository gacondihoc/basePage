// Project: Sport Vision

// ============================================================
// IMPORTS
// ============================================================
// 📦 Package NGOÀI - GetIt (Dependency Injection)
import 'package:get_it/get_it.dart';
// 🏠 Code TỰ VIẾT
import 'package:sport_vision/src/services/database.dart';

// ============================================================
// DEPENDENCY INJECTION (DI) - Tiêm phụ thuộc
// ============================================================
//
// KHÁI NIỆM ĐƠN GIẢN:
// Thay vì mỗi lần dùng DatabaseHelper phải tạo mới:
//   final db = DatabaseHelper();  // ← Tạo mới mỗi lần
//
// Ta đăng ký 1 LẦN duy nhất, sau đó lấy ra dùng ở bất kỳ đâu:
//   final db = locator<DatabaseHelper>();  // ← Lấy instance đã tạo
//
// LỢI ÍCH:
// ✅ Singleton: Chỉ có 1 instance DatabaseHelper trong toàn app
// ✅ Không cần truyền qua constructor nhiều tầng
// ✅ Dễ test: Có thể thay thế bằng mock object
// ✅ Loose coupling: Code ít phụ thuộc vào nhau
//
// ============================================================

// ============================================================
// GetIt - SERVICE LOCATOR PATTERN
// ============================================================
// GetIt là package giúp quản lý Singleton pattern
//
// CÁCH HOẠT ĐỘNG BÊN TRONG GetIt:
// GetIt có 1 Map (dictionary) bên trong lưu tất cả instances:
//
// class GetIt {
//   final Map<Type, dynamic> _instances = {};  // ← "Kho chứa"
//
//   registerLazySingleton<T>(T Function() factory) {
//     _instances[T] = factory;  // ← Lưu "công thức tạo"
//   }
//
//   T get<T>() {
//     if (_instances[T] is Function) {
//       _instances[T] = _instances[T]();  // ← Tạo instance lần đầu
//     }
//     return _instances[T];  // ← Trả về instance
//   }
// }
//
// KHI GỌI locator<DatabaseHelper>():
// 1. GetIt kiểm tra Map: _instances[DatabaseHelper] có chưa?
// 2. CHƯA CÓ → Chạy factory function: DatabaseHelper()
//    → Lưu instance vào Map
//    → Trả về instance
// 3. ĐÃ CÓ → Lấy instance từ Map
//    → Trả về luôn (không tạo mới)
//
// ĐÂY LÀ LÝ DO db1, db2, db3... đều là cùng 1 instance!
// ============================================================

// locator: "Kho chứa" tất cả các instance/service
// Giống như "túi đựng đồ" - Bỏ vào 1 lần, lấy ra nhiều lần
// Thực chất là GetIt.instance (1 Map bên trong)
GetIt locator = GetIt.instance;

// ============================================================
// SETUP INJECTOR - Đăng ký các service
// ============================================================
// Hàm này được gọi 1 LẦN duy nhất khi app khởi động
//
// ============================================================
// CHỖ NÀO GỌI setUpInjector()?
// ============================================================
// File: lib/src/app/app.dart (dòng 30)
//
// static Future<void> run() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   usePathUrlStrategy();
//
//   setUpInjector();  ← GỌI Ở ĐÂY (Khi app start)
//
//   await EasyLocalization.ensureInitialized();
//   ...
// }
// ============================================================
// 3. Khi cần dùng ở bất kỳ đâu:
//    final db = locator<DatabaseHelper>();
// 4. locator trả về ĐÚNG INSTANCE đã đăng ký
// ============================================================

void setUpInjector() {
  // registerLazySingleton: Đăng ký Singleton "lười"
  // - Singleton: Chỉ có 1 instance trong toàn app
  // - Lazy: Chỉ tạo instance khi lần đầu tiên gọi
  //
  // VD:
  // - App start → Chưa tạo DatabaseHelper
  // - Lần đầu gọi locator<DatabaseHelper>() → Mới tạo
  // - Lần 2, 3, 4,... → Trả về instance đã tạo ở lần 1
  locator.registerLazySingleton(() => DatabaseHelper());

  // ============================================================
  // NẾU CẦN THÊM SERVICE KHÁC:
  // ============================================================
  // locator.registerLazySingleton(() => AuthService());
  // locator.registerLazySingleton(() => ApiService());
  // locator.registerLazySingleton(() => StorageService());
  // ============================================================
}

// ============================================================
// CÁCH DÙNG TRONG CODE:
// ============================================================
// 
// ============================================================
// CHỖ NÀO GỌI locator<DatabaseHelper>()?
// ============================================================
// Tổng cộng: 14 file gọi!
// 
// 1. screens/sign_in/sign_in_provider.dart (dòng 98)
//    final databaseHelper = locator<DatabaseHelper>();
// 
// 2. screens/sign_up/sign_up_provider.dart (dòng 63)
//    final databaseHelper = locator<DatabaseHelper>();
// 
// 3. screens/home/home_provider.dart (dòng 79)
//    final databaseHelper = locator<DatabaseHelper>();
// 
// 4. screens/start/start_provider.dart (dòng 45)
//    final databaseHelper = locator<DatabaseHelper>();
// 
// 5. screens/top/top_provider.dart (dòng 21)
//    final databaseHelper = locator<DatabaseHelper>();
// 
// 6. screens/setting/setting_provider.dart (dòng 36)
//    final databaseHelper = locator<DatabaseHelper>();
// 
// 7. screens/result_statistics/result_statistics_provider.dart (dòng 47)
//    final databaseHelper = locator<DatabaseHelper>();
// 
// 8. screens/result_not_login/result_not_login_provider.dart (dòng 33)
//    final databaseHelper = locator<DatabaseHelper>();
// 
// 9. screens/instruct_test/instruct_test_provider.dart (dòng 20)
//    final databaseHelper = locator<DatabaseHelper>();
// 
// 10. screens/confirm_re_test/confirm_re_test_provider.dart (dòng 20)
//     final databaseHelper = locator<DatabaseHelper>();
// 
// 11. utils/utils.dart (dòng 11)
//     final databaseHelper = locator<DatabaseHelper>();
//
// ... và nhiều file khác
// ============================================================
// 
// // Trong Provider:
// class SignInNotifier extends BaseProvider<SignInState> {
//   final databaseHelper = locator<DatabaseHelper>();  // ← Lấy ra dùng
//   
//   void login() {
//     final users = databaseHelper.db.select('SELECT * FROM users');
//   }
// }
//
// // Hoặc dùng trực tiếp:
// final db = locator<DatabaseHelper>();
// db.db.execute('INSERT INTO...');
//
// ============================================================
