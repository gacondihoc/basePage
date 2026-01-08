// Project: Sport Vision

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/base/base_provider.dart';

// ════════════════════════════════════════════════════════════
// Provider quản lý màn Kết quả test mắt
// ════════════════════════════════════════════════════════════

// ┌─────────────────────────────────────────────────────────┐
// │ TẠI SAO BaseProvider<EyeTestResultState> ?              │
// └─────────────────────────────────────────────────────────┘
//
// BaseProvider<T> = Generic Type (Type tham số)
// → Mỗi Provider con có STATE KHÁC NHAU
//
// VÍ DỤ ĐƠN GIẢN:
// Giống như "Hộp chứa" có nhiều loại:
// - Hộp<Táo> → Chứa táo
// - Hộp<Cam> → Chứa cam
// - Hộp<Xoài> → Chứa xoài
//
// BaseProvider<T> = "Hộp chứa"
// T = Loại đồ bên trong
//
// ═══════════════════════════════════════════════════════════
// TRONG PROJECT:
// ═══════════════════════════════════════════════════════════
//
// BaseProvider<EyeTestResultState>  ← State của màn này
// BaseProvider<StartState>          ← State của màn Start
// BaseProvider<SignInState>         ← State của màn SignIn
//
// Mỗi màn có STATE RIÊNG:
// - EyeTestResultState: results, isLoading...
// - StartState: listTarget, settingSquare...
// - SignInState: email, password, errorMessage...
//
// ═══════════════════════════════════════════════════════════
// BaseProvider CÓ GÌ?
// ═══════════════════════════════════════════════════════════
//
// 1. Ref ref → Gọi providers khác
// 2. showLoading() → Hiện loading
// 3. closeLoading() → Đóng loading
// 4. utilsProvider → Truy cập utils
//
// +
//
// 5. StateNotifier<T> → Quản lý STATE type T
//    → BaseProvider<EyeTestResultState>
//    → StateNotifier<EyeTestResultState>
//    → Biết đang quản lý state type EyeTestResultState
//
// VÍ DỤ CODE:
// abstract class BaseProvider<T> extends StateNotifier<T> {
//   //                        ↑                         ↑
//   //      T = Type tham số                    Quản lý state type T
//
//   BaseProvider(T initialState, this.ref) : super(initialState);
//   //           ↑
//   //     State ban đầu phải cùng type T
//
//   final Ref ref;
//   void showLoading() { ... }
//   void closeLoading() { ... }
// }
//
// ═══════════════════════════════════════════════════════════
// KHI EXTENDS:
// ═══════════════════════════════════════════════════════════
//
// class EyeTestResultNotifier extends BaseProvider<EyeTestResultState> {
//                                                  ↑
//                            Chỉ định T = EyeTestResultState
//
//   // → BaseProvider biết đang quản lý EyeTestResultState
//   // → StateNotifier<EyeTestResultState>
//   // → state có type EyeTestResultState
//
//   EyeTestResultNotifier(Ref ref)
//       : super(EyeTestResultState(), ref);
//                ↑
//         Phải truyền EyeTestResultState (cùng type T)
//
//   void updateResults() {
//     state = state.copyWith(results: []);  ← state là EyeTestResultState
//     //      ↑
//     //   Biết chính xác type, có autocomplete
//   }
// }
//
// ═════════════════════════════════════════════════════════
// SO SÁNH: CÓ vs KHÔNG CÓ Generic Type
// ═══════════════════════════════════════════════════════════
//
// ❌ KHÔNG CÓ Generic (Khó dùng):
// class BaseProvider extends StateNotifier<dynamic> {
//   //                                      ↑
//   //                              Không biết type gì
//
//   void updateState() {
//     state = ???;  // Không biết state có gì, không có autocomplete
//   }
// }
//
// ✅ CÓ Generic (Dễ dùng):
// class BaseProvider<T> extends StateNotifier<T> {
//   //                ↑                         ↑
//   //       T = Type tham số         Quản lý state type T
//
//   void updateState(T newState) {
//     state = newState;  // Đúng type, có autocomplete, có type checking
//   }
// }
//
// ═══════════════════════════════════════════════════════════

// Notifier: Quản lý state + logic nghiệp vụ
// Extends BaseProvider<EyeTestResultState>
// → BaseProvider có: ref, showLoading(), closeLoading()
// → StateNotifier<EyeTestResultState> quản lý state type này
class EyeTestResultNotifier extends BaseProvider<EyeTestResultState> {
  // ══════════════════════════════════════════════════════════
  // CONSTRUCTOR - Tạo Notifier
  // ══════════════════════════════════════════════════════════
  //
  // EyeTestResultNotifier(Ref ref) ← Nhận ref từ bên ngoài
  //       : super(...) ← Gọi constructor của BaseProvider
  //
  // GIỐNG NHƯ:
  // Bạn thuê nhà, chủ nhà (BaseProvider) yêu cầu:
  // 1. Số phòng bạn muốn (State ban đầu)
  // 2. Số điện thoại (Ref để liên lạc)
  //
  EyeTestResultNotifier(Ref ref)
      : super(
          EyeTestResultState(), // ← 1. State ban đầu (rỗng)
          ref, // ← 2. Ref để gọi providers khác
        );
  //
  // CHI TIẾT:
  // super(...) = Gọi constructor của class cha (BaseProvider)
  // EyeTestResultState() = Tạo state rỗng (chưa có data)
  // ref = Truyền ref lên BaseProvider để dùng chung
  //
  // SAU KHI CHẠY:
  // → BaseProvider có ref
  // → StateNotifier quản lý state type EyeTestResultState
  // → Có thể gọi showLoading(), closeLoading()

  // ══════════════════════════════════════════════════════════
  // PROVIDER - "Cổng vào" để truy cập Notifier và State
  // ══════════════════════════════════════════════════════════
  //
  // static final provider = ... ← Biến STATIC (dùng chung)
  //
  // STATIC LÀ GÌ?
  // Biến thuộc CLASS, không thuộc object
  // → Gọi qua tên class: EyeTestResultNotifier.provider
  // → KHÔNG CẦN tạo object
  //
  // GIỐNG NHƯ:
  // Số hotline công ty: 1900-xxxx
  // → Ai cũng gọi được (không cần là nhân viên)
  // → Gọi: TênCôngTy.hotline (không cần object nhân viên)
  //
  // StateNotifierProvider<...> = Loại provider của Riverpod
  // → Quản lý Notifier + State
  //
  static final provider =
      StateNotifierProvider<EyeTestResultNotifier, EyeTestResultState>(
    //                      ↑                        ↑
    //               Type của Notifier        Type của State
    //
    (ref) => EyeTestResultNotifier(ref),
    //  ↑              ↑
    //  Ref      Tạo Notifier mới
    //
    // (ref) => ... = Function nhận ref, trả về Notifier
    // → Riverpod gọi function này để tạo Notifier
  );
  //
  // ═══════════════════════════════════════════════════════════
  // CÁCH DÙNG PROVIDER
  // ═══════════════════════════════════════════════════════════
  //
  // ❌ KHÔNG DÙNG provider để cập nhật state!
  // Provider chỉ là "cổng vào" để truy cập Notifier và State
  //
  // ✅ CÁCH 1: Lấy STATE (xem dữ liệu)
  // final state = ref.watch(EyeTestResultNotifier.provider);
  //                         ↑
  //                   Gọi qua tên class (static)
  // → Lấy EyeTestResultState
  // → Tự động cập nhật UI khi state thay đổi
  //
  // ✅ CÁCH 2: Gọi METHOD (cập nhật dữ liệu)
  // ref.read(EyeTestResultNotifier.provider.notifier).init();
  //                                         ↑          ↑
  //                                    .notifier   Gọi method
  // → Lấy Notifier
  // → Gọi method: init(), loadResults()...
  // → Method bên trong sẽ cập nhật state
  //
  // VÍ DỤ ĐẦY ĐỦ:
  // // Trong screen:
  // final _provider = EyeTestResultNotifier.provider;
  //
  // // Lấy state để hiển thị:
  // final state = ref.watch(_provider);  ← Xem dữ liệu
  //
  // // Gọi method để load data:
  // ref.read(_provider.notifier).loadResults();  ← Cập nhật dữ liệu
  //
  // // Trong Notifier:
  // void loadResults() {
  //   state = state.copyWith(results: [...]);  ← CẬP NHẬT STATE
  //   // → UI tự động rebuild vì ref.watch() đang theo dõi
  // }

  // ══════════════════════════════════════════════════════════
  // INIT - Khởi tạo khi màn hình mở
  // ══════════════════════════════════════════════════════════
  //
  // void init() { ... } ← Method thông thường
  //
  // ═══════════════════════════════════════════════════════════
  // ĐƯỢC GỌI TỪ ĐÂU?
  // ═══════════════════════════════════════════════════════════
  //
  // Trong SCREEN FILE (eye_test_result_screen.dart):
  //
  // class _EyeTestResultState extends ConsumerState<...> {
  //   final _provider = EyeTestResultNotifier.provider;
  //
  //   @override
  //   void initState() {
  //     super.initState();
  //     ref.read(_provider.notifier).init();  ← GỌI Ở ĐÂY!
  //     //                           ↑
  //     //                      Gọi method init()
  //   }
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     final state = ref.watch(_provider);  ← Theo dõi state
  //     return Text('${state.results}');     ← Hiển thị data
  //   }
  // }
  //
  // ═══════════════════════════════════════════════════════════
  // FLOW HOÀN CHỈNH:
  // ═══════════════════════════════════════════════════════════
  //
  // 1. User mở màn "Kết quả test"
  // 2. initState() chạy → ref.read(_provider.notifier).init()
  // 3. init() gọi addPostFrameCallback
  // 4. Flutter vẽ frame đầu tiên (UI rỗng/loading)
  // 5. PostFrameCallback chạy → load data từ DB
  // 6. state thay đổi: state = state.copyWith(results: [...])
  // 7. ref.watch() phát hiện → build() chạy lại
  // 8. UI hiển thị data mới
  //
  // WidgetsBinding.instance.addPostFrameCallback((_) async { ... })
  // → ĐỢI first frame vẽ XONG → RỒI mới chạy code bên trong
  //
  // VÍ DỤ ĐƠN GIẢN:
  // Bạn vào quán ăn:
  // 1. Ngồi xuống ghế ← First frame (vẽ UI)
  // 2. Gọi món ăn    ← PostFrameCallback (load data)
  //
  // TẠI SAO CẦN ĐỢI?
  // - UI cần vẽ trước (user thấy màn hình trắng/loading)
  // - Rồi mới load data (tránh lag khi mở màn)
  //
  void init() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      //                                          ↑      ↑
      //                        _ = Duration   async = Có await
      //
      // CODE TRONG NÀY chạy SAU KHI frame đầu tiên vẽ xong
      //
      // TODO: Load kết quả test từ database
      //
      // VÍ DỤ CODE ĐẦY ĐỦ:
      // showLoading();  ← Hiện loading spinner
      // final db = locator<DatabaseHelper>();
      // final results = db.select('SELECT * FROM eye_test_result');
      // state = state.copyWith(results: results);  ← Update state
      // closeLoading();  ← Đóng loading
      //
      // → Khi state thay đổi → UI tự động rebuild
    });
  }
  //
  // ═══════════════════════════════════════════════════════════

  // Ví dụ methods khác:
  // Future<void> loadResults() async { ... }
  // void deleteResult(int id) async { ... }
}

// ════════════════════════════════════════════════════════════
// STATE CLASS - Chứa dữ liệu của màn hình
// ════════════════════════════════════════════════════════════
//
// HIỆN TẠI: Class rỗng (chưa có properties)
// TODO: Cần thêm properties để lưu data
//
// ═══════════════════════════════════════════════════════════
// VÍ DỤ ĐẦY ĐỦ:
// ═══════════════════════════════════════════════════════════
//
// class EyeTestResultState {
//   final List<EyeTestResult> results;  ← Danh sách kết quả
//   final bool isLoading;               ← Đang loading?
//   final String? errorMessage;         ← Lỗi (nếu có)
//
//   EyeTestResultState({
//     this.results = const [],
//     this.isLoading = false,
//     this.errorMessage,
//   });
//
//   // copyWith để cập nhật state
//   EyeTestResultState copyWith({
//     List<EyeTestResult>? results,
//     bool? isLoading,
//     String? errorMessage,
//   }) {
//     return EyeTestResultState(
//       results: results ?? this.results,
//       isLoading: isLoading ?? this.isLoading,
//       errorMessage: errorMessage ?? this.errorMessage,
//     );
//   }
// }
//
// ═══════════════════════════════════════════════════════════
// SAU KHI THÊM PROPERTIES, DÙNG TRONG SCREEN:
// ═══════════════════════════════════════════════════════════
//
// Widget build(BuildContext context) {
//   final state = ref.watch(_provider);
//
//   if (state.isLoading) {
//     return CircularProgressIndicator();  ← Hiện loading
//   }
//
//   if (state.errorMessage != null) {
//     return Text('Lỗi: ${state.errorMessage}');  ← Hiện lỗi
//   }
//
//   return ListView.builder(
//     itemCount: state.results.length,
//     itemBuilder: (context, index) {
//       final result = state.results[index];
//       return Text('${result.score}');  ← Hiện data
//     },
//   );
// }
//
// ═══════════════════════════════════════════════════════════
// CẬP NHẬT STATE TRONG NOTIFIER:
// ═══════════════════════════════════════════════════════════
//
// void loadResults() async {
//   state = state.copyWith(isLoading: true);  ← Bật loading
//
//   try {
//     final db = locator<DatabaseHelper>();
//     final data = db.select('SELECT * FROM eye_test_result');
//     state = state.copyWith(
//       results: data,         ← Set data
//       isLoading: false,      ← Tắt loading
//     );
//   } catch (e) {
//     state = state.copyWith(
//       errorMessage: e.toString(),  ← Set lỗi
//       isLoading: false,
//     );
//   }
//   // → ref.watch() phát hiện → UI rebuild
// }
//
// ═══════════════════════════════════════════════════════════

class EyeTestResultState {}
// → TẤT CẢ providers đều cùng pattern:
//    - Notifier extends BaseProvider<StateClass>
//    - State class chứa properties
//    - Provider static để screen truy cập
//
// ════════════════════════════════════════════════════════════
