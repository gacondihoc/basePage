// ============================================================
// IMPORTS - Nhập các thư viện và file cần dùng
// ============================================================

// 📦 Package từ Dart SDK (có sẵn khi cài Dart/Flutter)
import 'dart:async'; // Xử lý bất đồng bộ (async/await, Future)

// 📦 Package từ Flutter Framework (có sẵn khi cài Flutter)
import 'package:flutter/cupertino.dart'; // Widget kiểu iOS
import 'package:flutter/material.dart'; // Widget kiểu Android/Material Design
// 📦 Package NGOÀI - Phải cài thêm qua pubspec.yaml
import 'package:go_router/go_router.dart'; // GoRouter - Thư viện quản lý điều hướng màn hình
// 🏠 Code TỰ VIẾT - Các màn hình trong project này
import 'package:sport_vision/src/screens/confirm_re_test/confirm_re_test_screen.dart';
import 'package:sport_vision/src/screens/eye_test_result/eye_test_result_screen.dart';
import 'package:sport_vision/src/screens/eye_test_result_for_guest/eye_test_result_for_guest_screen.dart';
import 'package:sport_vision/src/screens/home/home_screen.dart';
import 'package:sport_vision/src/screens/instruct_test/instruct_test_screen.dart';
import 'package:sport_vision/src/screens/my_page/my_page_screen.dart';
import 'package:sport_vision/src/screens/not_found_screen/not_fount_screen.dart';
import 'package:sport_vision/src/screens/result_not_login/result_not_login_screen.dart';
import 'package:sport_vision/src/screens/setting/setting_screen.dart';
import 'package:sport_vision/src/screens/sign_in/sign_in_screen.dart';
import 'package:sport_vision/src/screens/sign_up/sign_up_screen.dart';
import 'package:sport_vision/src/screens/start/start_screen.dart';
import 'package:sport_vision/src/screens/top/top_screen.dart';
import 'package:sport_vision/src/utils/constants.dart';

import '../screens/example/example_screen.dart';
import '../screens/result_statistics/result_statistics_screen.dart';

// ============================================================
// GLOBAL KEY - Chìa khóa để truy cập Navigator từ bất kỳ đâu
// ============================================================
// Navigator là cái quản lý việc chuyển màn hình (push/pop)
// GlobalKey giúp ta gọi Navigator từ ngoài widget tree
// VD: shellAppNavigatorKey.currentState?.push(...)
final GlobalKey<NavigatorState> shellAppNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'shellAppNavigatorKey');

// ============================================================
// APP ROUTE PATH - Định nghĩa tất cả đường dẫn màn hình
// ============================================================
// Thay vì hard-code '/home' ở khắp nơi, ta định nghĩa 1 chỗ
// Lợi ích: Dễ sửa, tránh typo, có autocomplete
class AppRoutePath {
  // Các đường dẫn URL của từng màn hình
  static const top = '/top'; // Màn đầu tiên
  static const signIn = '/signIn'; // Đăng nhập
  static const signUp = '/signUp'; // Đăng ký
  static const myPage = '/myPage'; // Trang cá nhân
  static const eyeTestResult = '/eyeTestResult'; // Kết quả test (đã đăng nhập)
  static const eyeTestResultForGuest =
      '/eyeTestResultForGuest'; // Kết quả test (khách)
  static const setting = '/setting'; // Cài đặt
  static const home = '/home'; // Trang chủ
  static const start = '/start'; // Bắt đầu test
  static const result = '/result'; // Thống kê kết quả
  static const resultNotLogin = '/resultNotLogin'; // Kết quả khi chưa đăng nhập
  static const instructTest = '/instruct_test'; // Hướng dẫn test
  static const confirmReTest = '/confirmReTest'; // Xác nhận test lại
  static const route = '/route'; // Route động
  static const pageNotFound = '/page_not_found'; // Trang 404
  static const example = '/example'; // Example screen mẫu
}

// ============================================================
// GO ROUTER - Cấu hình điều hướng chính của app
// ============================================================
// GoRouter là "bản đồ" của app, quy định:
// - Màn nào ở đường dẫn nào
// - Khi mở app thì vào màn nào trước
// - Khi route không tồn tại thì hiển thị gì
GoRouter appRouter = GoRouter(
  // Màn đầu tiên khi mở app
  initialLocation: AppRoutePath.home,

  // Bật log để debug routing (xem route nào đang active)
  debugLogDiagnostics: true,

  // Xử lý lỗi: Khi user vào route không tồn tại → Hiển thị 404
  errorBuilder: (ctx, state) {
    return const NotFoundScreen();
  },

  // ============================================================
  // ROUTES - Danh sách tất cả màn hình
  // ============================================================
  routes: <RouteBase>[
    // ShellRoute: Tạo layout chung cho nhiều màn
    // VD: AppBar, Drawer, BottomNav chung cho tất cả màn con
    // Hiện tại chỉ return child → không có layout chung
    ShellRoute(
      builder: (context, state, child) {
        return child; // Trả về màn hình con không wrap gì thêm
      },
      routes: [
        // ========================================
        // Route đơn giản - Không có parameter
        // ========================================
        GoRoute(
          path: AppRoutePath.top,

          // pageBuilder: Khi user vào route /top
          // GoRouter TỰ ĐỘNG gọi hàm này và TRUYỀN 2 tham số:
          pageBuilder: (ctx, state) {
            // ctx (BuildContext): "Địa chỉ" page hiện tại
            //   - Dùng để lấy Theme: Theme.of(ctx).primaryColor
            //   - Dùng để lấy kích thước: MediaQuery.of(ctx).size
            //   - Dùng để điều hướng: Navigator.of(ctx).pop()
            //   → GoRouter lấy từ Flutter và truyền vào

            // state (GoRouterState): Thông tin route
            //   - state.path: '/top'
            //   - state.pageKey: Key tự động (để Flutter phân biệt page)
            //   - state.pathParameters: Tham số động từ URL
            //   → GoRouter tự tạo và truyền vào

            return noAnimationTransaction(
              state.pageKey,
              const TopScreen(),
            );
          },
        ),
        GoRoute(
          path: AppRoutePath.signIn,
          pageBuilder: (ctx, state) {
            return noAnimationTransaction(
              state.pageKey,
              const SignInScreen(),
            );
          },
        ),
        GoRoute(
          path: AppRoutePath.signUp,
          pageBuilder: (ctx, state) {
            return noAnimationTransaction(
              state.pageKey,
              const SignUpScreen(),
            );
          },
        ),
        GoRoute(
          path: AppRoutePath.myPage,
          pageBuilder: (ctx, state) {
            return noAnimationTransaction(
              state.pageKey,
              const MyPageScreen(),
            );
          },
        ),
        GoRoute(
          path: AppRoutePath.setting,
          pageBuilder: (ctx, state) {
            return noAnimationTransaction(
              state.pageKey,
              const SettingScreen(),
            );
          },
        ),
        GoRoute(
          path: AppRoutePath.eyeTestResult,
          pageBuilder: (ctx, state) {
            return noAnimationTransaction(
              state.pageKey,
              const EyeTestResultScreen(),
            );
          },
        ),
        GoRoute(
          path: AppRoutePath.eyeTestResultForGuest,
          pageBuilder: (ctx, state) {
            return noAnimationTransaction(
              state.pageKey,
              const EyeTestResultForGuestScreen(),
            );
          },
        ),
        GoRoute(
          path: AppRoutePath.home,
          pageBuilder: (ctx, state) {
            return noAnimationTransaction(
              state.pageKey,
              const HomeScreen(),
            );
          },
        ),
        GoRoute(
          path: AppRoutePath.example,
          pageBuilder: (ctx, state) {
            return noAnimationTransaction(
              state.pageKey,
              const ExampleScreen(),
            );
          },
        ),

        // ========================================
        // Route có PARAMETER - Nhận dữ liệu từ URL
        // ========================================
        // Ví dụ: /start/test hoặc /start/practice
        // :mode là parameter động, có thể thay đổi
        GoRoute(
          path: '${AppRoutePath.start}/:mode', // :mode là parameter
          pageBuilder: (ctx, state) {
            // Lấy giá trị mode từ URL
            // VD: /start/test → modeStr = 'test'
            final modeStr =
                state.pathParameters['mode'] ?? StartMode.test.value;

            // Chuyển string thành enum StartMode
            final mode = StartMode.values.firstWhere(
              (e) => e.value == modeStr,
              orElse: () => StartMode.test, // Nếu không tìm thấy → dùng test
            );

            // Truyền mode vào StartScreen
            return noAnimationTransaction(
              state.pageKey,
              StartScreen(mode: mode),
            );
          },
        ),
        GoRoute(
          path: AppRoutePath.result,
          pageBuilder: (ctx, state) {
            return noAnimationTransaction(
              state.pageKey,
              const ResultStatisticsScreen(),
            );
          },
        ),
        GoRoute(
          path: AppRoutePath.resultNotLogin,
          pageBuilder: (ctx, state) {
            return noAnimationTransaction(
              state.pageKey,
              const ResultNotLoginScreen(),
            );
          },
        ),
        GoRoute(
          path: '${AppRoutePath.instructTest}/:mode',
          pageBuilder: (ctx, state) {
            final modeStr =
                state.pathParameters['mode'] ?? StartMode.test.value;
            final mode = StartMode.values.firstWhere(
              (e) => e.value == modeStr,
              orElse: () => StartMode.test,
            );
            return noAnimationTransaction(
              state.pageKey,
              InstructTestScreen(mode: mode),
            );
          },
        ),
        GoRoute(
          path: AppRoutePath.confirmReTest,
          pageBuilder: (ctx, state) {
            return noAnimationTransaction(
              state.pageKey,
              const ConfirmReTestScreen(),
            );
          },
        ),
      ],
    ),
  ],
);

// ============================================================
// HELPER FUNCTIONS - Các hàm hỗ trợ
// ============================================================

/// Tạo màn hình KHÔNG CÓ ANIMATION khi chuyển màn
///
/// THÔNG THƯỜNG khi chuyển màn trong Flutter:
/// - Android: Màn mới trượt từ dưới lên (slide up)
/// - iOS: Màn mới trượt từ phải qua trái (slide right)
/// - Mất 300ms
///
/// APP NÀY: Chuyển màn NGAY LẬP TỨC (0ms) không có hiệu ứng
/// Lý do: App chạy fullscreen, cần tốc độ nhanh
///
/// ============================================================
/// CHỖ NÀO GỌI HÀM NÀY?
/// ============================================================
/// Tất cả pageBuilder trong file này đều gọi:
///
/// pageBuilder: (ctx, state) {
///   return noAnimationTransaction(     // ← GỌI Ở ĐÂY
///     state.pageKey,
///     const TopScreen(),
///   );
/// }
///
/// Tổng cộng: 13 chỗ gọi (mỗi GoRoute đều gọi)
/// ============================================================
///
/// Tham số:
/// - [key]: Key để Flutter nhận diện widget (TỰ ĐỘNG từ state.pageKey)
///          Key giúp Flutter biết khi nào widget là "cùng 1 widget" hay "widget mới"
///          VD: /home (key1) → /signIn (key2) → Flutter biết đây là 2 màn khác nhau
/// - [widget]: Màn hình cần hiển thị (VD: TopScreen, HomeScreen)
CustomTransitionPage<dynamic> noAnimationTransaction(
  LocalKey? key,
  Widget widget,
) {
  return CustomTransitionPage(
    key: key,
    child: widget,

    // TẮT animation bằng cách set duration = 0
    transitionDuration: Duration.zero, // 0 giây = không có animation

    // transitionsBuilder: Hàm tạo hiệu ứng chuyển màn
    // Nhận 4 tham số: context, animation, secondaryAnimation, child
    // ở đây ta BỎ QUA 3 cái đầu (dùng _ để ignore), chỉ trả về child
    transitionsBuilder: (_, __, ___, child) => child,

    // Giải thích: Nếu muốn có animation, ta sẽ wrap child trong:
    // - FadeTransition(opacity: animation, child: child)
    // - SlideTransition(position: animation, child: child)
    // Nhưng ở đây ta chỉ return child → không có gì
  );
}

/// Lấy 1 phần của đường dẫn URL
///
/// VD: getPatchChild('/start/test', positionChild: 2)
/// - Tách: ['', 'start', 'test']
/// - Lấy index 2: 'test'
///
/// ============================================================
/// CHỖ NÀO GỌI HÀM NÀY?
/// ============================================================
/// HIỆN TẠI: KHÔNG CÓ CHỖ NÀO GỌI!
/// Đã search toàn bộ project - Không có file nào dùng hàm này.
///
/// Hàm này có thể là:
/// - Code CŨ không còn dùng
/// - Hoặc DỰ ĐỊNH dùng trong tương lai
///
/// CÓ THỂ XÓA: Vì không ảnh hưởng gì
///
/// Nếu muốn dùng:
/// final mode = getPatchChild('/start/test');  // mode = 'test'
/// ============================================================
///
/// Tham số:
/// - [path]: Đường dẫn đầy đủ VD: '/start/test'
/// - [positionChild]: Vị trí cần lấy (mặc định = 2)
String getPatchChild(String path, {int positionChild = 2}) {
  return path.split('/')[positionChild];
}

/// Kiểm tra tính hợp lệ của parameter trong URL
///
/// Dùng để redirect sang 404 nếu parameter không hợp lệ
/// VD: /profile/abc → Nếu abc không phải số → 404
///
/// ============================================================
/// CHỖ NÀO GỌI HÀM NÀY?
/// ============================================================
/// HIỆN TẠI: KHÔNG CÓ CHỖ NÀO GỌI!
/// Đã search toàn bộ project - Không có file nào dùng hàm này.
///
/// Hàm này để VALIDATE parameter trước khi vào route.
/// Có thể là code CŨ hoặc DỰ ĐỊNH dùng trong tương lai.
///
/// CÓ THỂ XÓA: Vì không ảnh hưởng gì
///
/// Nếu muốn dùng, thêm vào GoRoute:
/// GoRoute(
///   path: '/profile/:id',
///   redirect: validateRedirectUpsertEditUrl,  // ← GỌI Ở ĐÂY
///   pageBuilder: (ctx, state) {...},
/// )
///
/// Khi user vào /profile/abc:
/// → Gọi validateRedirectUpsertEditUrl
/// → Check 'abc' có phải số không?
/// → Không phải → Return '/page_not_found'
/// → GoRouter redirect sang 404
/// ============================================================
///
/// Tham số:
/// - [ctx]: BuildContext
/// - [state]: Trạng thái route hiện tại
/// - [params]: Tên parameter cần validate (mặc định là 'id')
///
/// Trả về:
/// - null: Parameter hợp lệ → Tiếp tục
/// - AppRoutePath.pageNotFound: Parameter không hợp lệ → Chuyển sang 404
FutureOr<String?> validateRedirectUpsertEditUrl(
  BuildContext ctx,
  GoRouterState state, [
  String? params,
]) {
  // Lấy parameter từ URL
  final pathParameter = params != null
      ? state.pathParameters[params] ?? ''
      : num.tryParse(state.pathParameters['id'] ?? '');

  // Nếu parameter null hoặc rỗng → Redirect 404
  if (pathParameter == null) {
    return AppRoutePath.pageNotFound;
  }

  // Parameter hợp lệ → Tiếp tục bình thường
  return null;
}
