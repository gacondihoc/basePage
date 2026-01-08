// Project: Sport Vision

// ============================================================
// IMPORTS
// ============================================================
// 📦 Package NGOÀI - Riverpod (State management)
import 'package:flutter_riverpod/flutter_riverpod.dart';
// 🏠 Code TỰ VIẾT
import 'package:sport_vision/src/utils/utils_provider.dart';

// ============================================================
// BASE PROVIDER - Class cha cho tất cả Provider trong app
// ============================================================
// Tất cả Provider (SignInNotifier, StartNotifier,...) sẽ EXTENDS class này
// Giống như "khuôn mẫu" chung cho tất cả Provider
//
// CƠ CHẾ HOẠT ĐỘNG:
// ┌─────────────────────────────────────────────────────────┐
// │ 1. UtilsProvider (utils/utils_provider.dart)           │
// │    └─ extends BaseProvider                             │
// │    └─ @override showLoading() { /* LOGIC THẬT */ }     │
// │    └─ Xử lý: Hiện loading spinner thật sự              │
// ├─────────────────────────────────────────────────────────┤
// │ 2. BaseProvider (base/base_provider.dart - FILE NÀY)   │
// │    └─ showLoading() { ref.read(utilsProvider)... }     │
// │    └─ Vai trò: "Trung chuyển" đến UtilsProvider        │
// ├─────────────────────────────────────────────────────────┤
// │ 3. SignInProvider (screens/sign_in/sign_in_provider)   │
// │    └─ extends BaseProvider                             │
// │    └─ login() { showLoading(); }                       │
// │    └─ Gọi showLoading() từ BaseProvider                │
// └─────────────────────────────────────────────────────────┘
//
// FLOW KHI CHẠY:
// SignInProvider.login()
//    ↓ Gọi showLoading()
//    ↓
// BaseProvider.showLoading() ← FILE NÀY (Trung chuyển)
//    ↓ ref.read(utilsProvider).showLoading()
//    ↓
// UtilsProvider.showLoading() ← LOGIC THẬT Ở ĐÂY!
//    ↓ state.loading = CircularProgressIndicator()
//    ↓
// Hiển thị loading spinner
//
// TÓM TẮT:
// - UtilsProvider: XỬ LÝ LOGIC THẬT (implementation)
// - BaseProvider: TRUNG CHUYỂN (wrapper/template)
// - Screen Providers: GỌI HÀM (consumer)
//
// LỢI ÍCH:
// - Tránh lặp code: Các hàm chung viết 1 lần ở đây
// - Dễ bảo trì: Sửa 1 chỗ → Tất cả Provider đều được cập nhật
// - Consistent: Tất cả Provider hoạt động giống nhau
//
// VÍ DỤ SỬ DỤNG:
// class SignInNotifier extends BaseProvider<SignInState> {
//   SignInNotifier(Ref ref) : super(SignInState(), ref);
//
//   void login() {
//     showLoading();        // ← Gọi từ BaseProvider
//     // ... logic login     //   → Chuyển đến UtilsProvider
//     closeLoading();       //   → UtilsProvider xử lý
//   }
// }
// ============================================================

abstract class BaseProvider<T> extends StateNotifier<T> {
  // Constructor: Nhận state ban đầu và Ref
  BaseProvider(super._state, this.ref);

  // ============================================================
  // REF - "CẦU NỐI" giữa các Provider
  // ============================================================
  // Ref = Reference (Tham chiếu)
  //
  // REF LÀ GÌ?
  // Ref giống như "CÁI ĐIỆN THOẠI" để Provider này gọi đến Provider khác
  //
  // DÙNG ĐỂ LÀM GÌ?
  // 1. ĐỌC dữ liệu từ Provider khác:
  //    final user = ref.read(userProvider);
  //
  // 2. WATCH (theo dõi) Provider khác:
  //    final user = ref.watch(userProvider);  // Tự động rebuild khi thay đổi
  //
  // 3. GỌI hàm từ Provider khác:
  //    ref.read(utilsProvider.notifier).showLoading();
  //
  // VÍ DỤ CỤ THỂ:
  // class SignInNotifier extends BaseProvider<SignInState> {
  //   void login() {
  //     // Dùng ref để gọi hàm từ utilsProvider
  //     ref.read(utilsProvider.notifier).showLoading();  // ← DÙNG REF
  //
  //     // Dùng ref để lấy data từ userProvider
  //     final userData = ref.read(userProvider);  // ← DÙNG REF
  //   }
  // }
  //
  // TẠI SAO CẦN REF?
  // Không có ref → Provider bị "cô lập", không nói chuyện được với nhau
  // Có ref → Provider có thể "gọi điện" cho nhau
  // ============================================================
  Ref ref;

  // utilsProvider: Provider chứa các hàm tiện ích chung
  // (showLoading, closeLoading, showDialog,...)
  //
  // ============================================================
  // CHÚ Ý: UtilsNotifier CŨNG extends BaseProvider!
  // ============================================================
  // UtilsProvider extends BaseProvider → Có hàm showLoading()
  // Các Provider khác extends BaseProvider → Gọi UtilsProvider.showLoading()
  //
  // VÒNG LẶP? KHÔNG!
  // - BaseProvider ĐỊNH NGHĨA hàm showLoading() (template)
  // - UtilsProvider OVERRIDE/THỰC HIỆN hàm showLoading() (implementation)
  // - Các Provider khác GỌI UtilsProvider.showLoading()
  //
  // FLOW:
  // SignInProvider.showLoading()           ← Gọi hàm từ BaseProvider
  //    ↓ (BaseProvider.showLoading)
  //    ↓ ref.read(utilsProvider)          ← Lấy UtilsProvider
  //    ↓ .showLoading()                   ← Gọi hàm UtilsProvider.showLoading()
  //    ↓ (UtilsProvider.showLoading)
  //    ↓ Hiện loading spinner             ← Thực hiện logic
  //
  // VÌ SAO LÀM VẬY?
  // - BaseProvider: Định nghĩa interface chung
  // - UtilsProvider: Implement logic thật sự
  // - Các Provider khác: Gọi qua BaseProvider (đơn giản)
  // ============================================================
  final utilsProvider = UtilsNotifier.provider;

  // ============================================================
  // HÀM CHUNG - Tất cả Provider con đều có thể dùng
  // ============================================================
  //
  // CHÚ Ý: Đây là "HÀM TRUNG CHUYỂN" (Wrapper)
  // Không phải logic thật, mà gọi đến UtilsProvider để thực hiện
  // ============================================================

  /// Hiển thị loading spinner (vòng tròn quay)
  /// Gọi khi đang xử lý: login, fetch data, call API,...
  ///
  /// HÀM NÀY LÀ "TRUNG CHUYỂN":
  /// BaseProvider.showLoading() → UtilsProvider.showLoading()
  ///                              ↑ Logic thật ở đây
  void showLoading() {
    // ref.read() = "Đọc/Lấy giá trị" từ Provider KHÁC
    // KHÔNG phải đọc file! Mà là lấy object từ Provider khác trong memory
    //
    // FLOW:
    // 1. ref.read(utilsProvider.notifier)
    //    → "Gọi đến" UtilsNotifier (Provider khác)
    //    → Lấy instance của UtilsNotifier
    //
    // 2. .showLoading()
    //    → Gọi hàm showLoading() của UtilsNotifier
    //
    // GIỐNG NHƯ:
    // - Gọi điện thoại cho phòng khác (không phải đọc file)
    // - Lấy đồ từ tủ khác (không phải đọc file)
    // - Truy cập class khác trong code (không phải đọc file)
    ref.read(utilsProvider.notifier).showLoading();
  }

  /// Đóng loading spinner
  /// Gọi khi xử lý xong
  void closeLoading() {
    ref.read(utilsProvider.notifier).closeLoading();
  }

  // ============================================================
  // CHỖ NÀO DÙNG CLASS NÀY?
  // ============================================================
  // Tất cả *_provider.dart trong folder screens đều extends:
  // - SignInNotifier extends BaseProvider<SignInState>
  // - SignUpNotifier extends BaseProvider<SignUpState>
  // - StartNotifier extends BaseProvider<StartState>
  // - MyPageNotifier extends BaseProvider<MyPageState>
  // ... và nhiều Provider khác
  // ============================================================
}
