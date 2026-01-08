// Project: Sport Vision

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/base/base_provider.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/models/users.dart';
import 'package:sport_vision/src/services/database.dart';
import 'package:sport_vision/src/services/local/shared_prefs.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/constants.dart';
import 'package:sport_vision/src/utils/dialog.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/utils/utils.dart';
import 'package:sport_vision/src/widgets/app_button.dart';
import 'package:sport_vision/src/widgets/app_custom_board.dart';

// ✅ HomeState: State class chứa data của HomeScreen
// State này được quản lý bởi HomeNotifier (StateNotifier<HomeState>)
// Khi state thay đổi, UI sẽ rebuild nếu dùng ref.watch()
class HomeState {
  HomeState({
    required this.isUserIdEmpty,
    required this.isUserIdFormat,
  });

  // ✅ isUserIdEmpty: Flag check ID có rỗng không
  // ⚠️ LƯU Ý: Field này chưa được dùng trong home_screen.dart
  bool isUserIdEmpty;

  // ✅ isUserIdFormat: Flag check ID có đúng format không (max 11 chars)
  // ⚠️ LƯU Ý: Field này chưa được dùng trong home_screen.dart
  bool isUserIdFormat;

  // ✅ copyWith(): Method để tạo state mới với một số field thay đổi
  // Pattern immutable state: không modify state trực tiếp mà tạo copy mới
  // Dùng: state = state.copyWith(isUserIdEmpty: true)
  HomeState copyWith({
    bool? isUserIdEmpty,
    bool? isUserIdFormat,
  }) {
    return HomeState(
      isUserIdEmpty: isUserIdEmpty ?? this.isUserIdEmpty,
      isUserIdFormat: isUserIdFormat ?? this.isUserIdFormat,
    );
  }
}

// ✅ HomeNotifier: Provider class quản lý logic và state của HomeScreen
// Kế thừa BaseProvider<HomeState> (từ base_provider.dart)
// BaseProvider extends StateNotifier<HomeState> (từ flutter_riverpod)
class HomeNotifier extends BaseProvider<HomeState> {
  // ✅ Constructor: Khởi tạo HomeNotifier với initial state
  HomeNotifier(Ref ref)
      : super(
          // Initial state: cả 2 flag đều false
          HomeState(
            isUserIdEmpty: false,
            isUserIdFormat: false,
          ),
          ref, // Ref được pass từ StateNotifierProvider
        );

  // ✅ provider: Static StateNotifierProvider để Screen truy cập
  // StateNotifierProvider<HomeNotifier, HomeState>:
  //   - HomeNotifier: Class Provider (chứa methods)
  //   - HomeState: Class State (chứa data)
  // Screen dùng: final _provider = HomeNotifier.provider
  // Screen gọi: ref.read(HomeNotifier.provider.notifier).init()
  static final provider = StateNotifierProvider<HomeNotifier, HomeState>(
    (ref) => HomeNotifier(ref),
  );

  // ✅ databaseHelper: Instance DatabaseHelper từ Dependency Injection
  // locator<DatabaseHelper>(): Get singleton từ GetIt (locator.dart line 9-11)
  // Dùng để query/insert/update/delete database
  final databaseHelper = locator<DatabaseHelper>();

  // ✅ _userId: TextEditingController private (chỉ dùng trong Provider)
  // late: Khởi tạo sau (trong init())
  late TextEditingController _userId;

  // ✅ userId: Getter public để Screen truy cập _userId
  // Screen dùng: read.userId (home_screen.dart line 106)
  // Return: TextEditingController để bind với AppTextField
  TextEditingController get userId => _userId;

  // ✅ init(): Method khởi tạo Provider
  // Gọi từ: home_screen.dart initState() (line 40)
  // Chạy khi HomeScreen được tạo
  void init() {
    // Khởi tạo TextEditingController
    _userId = TextEditingController();

    // Reset state về mặc định
    clear();

    // ✅ addPostFrameCallback: Chạy callback SAU KHI UI được render
    // Dùng để load data từ DB sau khi màn hình hiển thị
    // ⚠️ LƯU Ý: Callback này đang empty (chưa dùng)
    WidgetsBinding.instance.addPostFrameCallback((_) async {});
  }

  // ✅ dispose(): Override method từ StateNotifier
  // Tự động gọi khi Provider bị destroy (Screen bị remove khỏi widget tree)
  @override
  void dispose() {
    // ✅ Dispose TextEditingController để free memory
    _userId.dispose();

    // Gọi dispose của BaseProvider
    super.dispose();
  }

  // ✅ clear(): Reset state và SharedPrefs
  // Gọi từ: init() method
  void clear() async {
    // Reset flag "onceAgain" trong SharedPrefs (dùng cho re-test feature)
    await SharedPrefs.setOnceAgain(false);

    // ✅ Reset state về false (không dùng copyWith vì direct assignment)
    // Pattern này OK vì đây là internal method, không trigger rebuild
    state
      ..isUserIdEmpty = false
      ..isUserIdFormat = false;
  }

  // ✅ showErrorUserDialog(): Hiển thị error dialog với custom message
  // Gọi từ: checkErrorUser() method (line 123, 128, 135)
  // Parameters:
  //   - context: BuildContext để show dialog
  //   - text: Error message (日本語)
  void showErrorUserDialog(BuildContext context, String text) {
    showDialog(
      context: context,
      barrierDismissible: false, // User phải nhấn OK mới đóng được
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.all(40),
        // Icon error
        title: Image.asset(
          'assets/icons/error.png',
          width: getWidthSize(80),
          height: getHeightSize(80),
        ),
        // Error message
        content: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            color: AppColors.CL_000000,
          ),
        ),
        // OK button
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppButton(
                text: 'OK',
                width: 250,
                borderRadius: 25,
                height: 50,
                backgroundColor: AppColors.CL_Color_12,
                textColor: AppColors.CL_000000,
                onPressed: () {
                  Navigator.of(context).pop(); // Đóng dialog
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ✅ checkErrorUser(): Validate User ID và navigate nếu OK
  // Gọi từ: home_screen.dart Button "ログイン" (line 133)
  // Thực hiện 3 validation checks:
  //   1. Check ID có rỗng không
  //   2. Check ID format (max 11 chars)
  //   3. Check ID có tồn tại trong DB không
  void checkErrorUser(BuildContext context) {
    // ✅ Check 1: ID rỗng
    // _userId.text: Lấy text từ TextEditingController
    if (_userId.text.isEmpty) {
      // Show error dialog
      showErrorUserDialog(context, "IDを入力してください。");
      return; // Stop execution
    }

    // ✅ Check 2: ID format (max 11 chars)
    // isUserIdValid(): Method ở line 161-163
    if (_userId.text.isNotEmpty ? !isUserIdValid() : false) {
      showErrorUserDialog(context, "IDの形式が正しくありません。");
      return;
    }

    // ✅ Check 3: Query database xem ID có tồn tại không
    // databaseHelper.db.select(): Query SQLite database
    // SELECT * FROM users WHERE user_id = ?
    final result = databaseHelper.db.select(
      'SELECT * FROM users WHERE user_id = ?',
      [_userId.text], // Parameter để prevent SQL injection
    );

    // Nếu result.isEmpty → ID không tồn tại
    if (result.isEmpty) {
      showErrorUserDialog(context, "IDが存在しません。");
    } else {
      // ✅ ID hợp lệ → Navigate đến SignInScreen
      // context.go(): Navigation từ go_router
      // AppRoutePath.signIn: '/signIn' (router.dart line 26)
      // extra: _userId.text: Pass userId sang SignInScreen
      context.go(AppRoutePath.signIn, extra: _userId.text);
    }
  }

  // ✅ getUserById(): Query user từ database by ID
  // ⚠️ LƯU Ý: Method này KHÔNG được gọi trong home_screen.dart
  // Có thể dùng cho future feature hoặc dead code
  // Return: Users object hoặc null nếu không tìm thấy
  Future<Users?> getUserById() async {
    try {
      // Query database
      final List<Map<String, Object?>> maps = databaseHelper.db.select(
        'SELECT * FROM users WHERE user_id = ?',
        [_userId.text],
      );

      // Check result empty
      if (maps.isEmpty) {
        throw Exception('IDが存在しません。');
      }

      // Convert Map to Users object (users.dart line 34-50)
      return maps.map((row) => Users.fromMap(row)).first;
    } catch (e) {
      return null; // Return null nếu có lỗi
    }
  }

  // ✅ isUserIdValid(): Check User ID có hợp lệ không
  // Gọi từ: checkErrorUser() method (line 127)
  // Rule: Max 11 characters
  // Return: true nếu <= 11 chars, false nếu > 11 chars
  bool isUserIdValid() {
    return _userId.text.length <= 11;
  }

  // ✅ checkGroupIsSet(): Check setting có được config chưa trước khi test (Guest mode)
  // Gọi từ: home_screen.dart Button "登録なしで測定" (line 164)
  // Check 2 điều kiện:
  //   1. Có target nào trong setting table chưa
  //   2. Đã set group 1 và group 2 chưa (isSetGroup() từ utils.dart)
  void checkGroupIsSet(BuildContext context) {
    // Call function từ utils.dart để check groups
    final isCheck = isSetGroup();

    // Query tất cả settings từ database
    final result = databaseHelper.db.select('SELECT * FROM setting');

    // ✅ Check 1: Table rỗng → Chưa có target nào
    if (result.isEmpty) {
      // showErrorGroupDialog: Function từ dialog.dart
      showErrorGroupDialog(context, '開始する前に、ターゲットを設定してください。');
    } else {
      // ✅ Check 2: Có target nhưng chưa set group 1,2
      if (!isCheck) {
        showErrorGroupDialog(context, '開始する前に、グループ1とグループ2を設定してください。');
      } else {
        // ✅ Pass tất cả checks → Navigate to InstructTestScreen
        // StartMode.notLogin.value: 'not_login' (constants.dart line 21)
        // Route: /instruct_test/not_login
        context.go('${AppRoutePath.instructTest}/${StartMode.notLogin.value}');
      }
    }
  }

  // ✅ handleLogin(): Save userId vào SharedPreferences
  // Gọi từ: home_screen.dart Button "ログイン" (line 140)
  // Parameters:
  //   - context: BuildContext (chưa dùng, có thể remove)
  //   - userId: User ID string
  void handleLogin(BuildContext context, String userId) {
    // Save vào SharedPrefs với key 'isLoggedInfo'
    // SharedPrefs.saveUserId(): static method từ shared_prefs.dart line 25-28
    SharedPrefs.saveUserId(userId);
  }

  // ✅ showCustomBoard(): Hiển thị custom keyboard dialog
  // Gọi từ: home_screen.dart AppTextField onTap (line 119)
  // Dùng để nhập ID vì AppTextField set readOnly: true
  // Parameters:
  //   - context: BuildContext để show dialog
  //   - type: Type keyboard (1: alphanumeric, 2: numeric, etc.)
  //   - key: TextEditingController để update value
  void showCustomBoard(
      BuildContext context, int type, TextEditingController key) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: IntrinsicWidth(
            child: IntrinsicHeight(
              child: CustomBoard(
                // ✅ onOkPressed: Callback khi user nhấn OK
                // value: String user đã nhập
                onOkPressed: (value) {
                  // Update TextEditingController
                  key.text = value;
                  // Đóng dialog
                  Navigator.pop(ctx);
                },
                type: type,
              ),
            ),
          ),
        );
      },
    );
  }
}
