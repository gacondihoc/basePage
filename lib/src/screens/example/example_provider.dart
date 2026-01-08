// Project: Sport Vision

// ============================================================
// 📝 HƯỚNG DẪN SỬ DỤNG FILE NÀY LÀM TEMPLATE
// ============================================================
// ✏️ PHẢI SỬA (REQUIRED):
//   - Tên class: ExampleState → YourScreenState
//   - Tên class: ExampleNotifier → YourScreenNotifier
//   - Fields trong State: Thay đổi theo nhu cầu screen của bạn
//   - Methods nghiệp vụ: Viết logic riêng cho screen
//
// ⚠️ GIỮ NGUYÊN (KEEP):
//   - Pattern: extends BaseProvider<State>
//   - Pattern: StateNotifierProvider
//   - Cấu trúc: init(), dispose(), copyWith()
//   - Import statements (trừ khi không dùng)
//
// 🎨 TÙY CHỈNH (OPTIONAL):
//   - TextEditingController: Thêm/bớt tùy form
//   - Database helper: Chỉ dùng nếu cần DB
//   - Initial state values: Tùy logic nghiệp vụ
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/base/base_provider.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/services/database.dart';

// ============================================================
// STATE CLASS - Chứa data của ExampleScreen
// ============================================================
// ✏️ SỬA: Đổi tên class theo screen của bạn (VD: LoginState, ProfileState)
// ✏️ SỬA: Thay đổi các fields bên trong theo nhu cầu
// ⚠️ GIỮ: Pattern constructor và copyWith()
class ExampleState {
  ExampleState({
    required this.counter,
    required this.message,
  });

  // ✏️ SỬA: Thay các fields này bằng data mà screen bạn cần
  // VD: final String username; final bool isLoading; final List<Item> items;
  // 🎯 MỤC ĐÍCH: Lưu trữ data hiển thị trên UI
  // 🔍 DÙNG NHƯ NÀO: Trong Screen dùng watch.counter để hiển thị
  final int counter;
  final String message;

  // ⚠️ GIỮ NGUYÊN: copyWith() pattern (chỉ sửa tên fields bên trong)
  // Pattern này BẮT BUỘC để Riverpod hoạt động đúng
  // 🎯 MỤC ĐÍCH: Tạo State mới với một số fields thay đổi (immutable pattern)
  // 🔍 CÁCH DÙNG: state = state.copyWith(counter: 5, message: 'New')
  // 💡 LƯU Ý: KHÔNG được modify state trực tiếp (state.counter = 5 ❌)
  ExampleState copyWith({
    // ✏️ SỬA: Thêm/bớt parameters theo fields của bạn
    // 🔍 Type?: Nullable để biết field nào được truyền vào
    //    - int? counter: Có thể null hoặc int
    //    - Nếu null: giữ giá trị cũ (this.counter)
    //    - Nếu có giá trị: dùng giá trị mới
    int? counter,
    String? message,
  }) {
    return ExampleState(
      // 🔍 ?? operator: Nếu counter null thì dùng this.counter (giá trị cũ)
      // 📝 PATTERN: field: newValue ?? this.field
      // ✏️ SỬA: Thêm/bớt dòng này theo fields của bạn
      counter: counter ?? this.counter,
      message: message ?? this.message,
    );
  }
}

// ============================================================
// PROVIDER CLASS - Logic nghiệp vụ của ExampleScreen
// ============================================================
// ✏️ SỬA: Đổi tên class (VD: LoginNotifier, ProfileNotifier)
// ⚠️ GIỮ: Pattern extends BaseProvider<YourState>
class ExampleNotifier extends BaseProvider<ExampleState> {
  // ⚠️ GIỮ NGUYÊN: Constructor pattern này (chỉ sửa State bên trong)
  ExampleNotifier(Ref ref)
      : super(
          // ✏️ SỬA: Initial values của state theo nhu cầu
          ExampleState(
            counter: 0,
            message: 'Chào mừng đến Example Screen',
          ),
          ref,
        );

  // ⚠️ GIỮ NGUYÊN: Pattern static provider (chỉ đổi tên class)
  // BẮT BUỘC có để Screen truy cập được Provider
  static final provider = StateNotifierProvider<ExampleNotifier, ExampleState>(
    (ref) => ExampleNotifier(ref),
  );

  // 🎨 TÙY CHỈNH: Chỉ giữ nếu cần truy cập database
  // Xóa dòng này nếu screen không dùng DB
  // 🔍 TỪ ĐÂU: locator<DatabaseHelper>() từ base/di/locator.dart
  //    - GetIt dependency injection pattern
  //    - Singleton instance của DatabaseHelper
  // 🔍 CÁCH DÙNG:
  //    - databaseHelper.db.select('SELECT * FROM users')
  //    - databaseHelper.db.execute('INSERT INTO ...')
  // 💡 MẸO: Import services/database.dart để có type DatabaseHelper
  final databaseHelper = locator<DatabaseHelper>();

  // 🎨 TÙY CHỈNH: Thêm/bớt controllers tùy số lượng TextField
  // VD: _emailController, _passwordController, _nameController
  // Xóa nếu screen không có form input
  // 🔍 GIẢI THÍCH:
  //    - late: Khởi tạo sau (trong init())
  //    - TextEditingController: Quản lý text trong TextField
  //    - _textController: Private (chỉ dùng trong Provider)
  //    - get textController: Public getter để Screen truy cập
  // 🔍 CÁCH DÙNG TRONG SCREEN:
  //    - AppTextField(controller: read.textController)
  //    - Lấy giá trị: read.textController.text
  //    - Set giá trị: read.textController.text = 'New value'
  // 💡 LƯU Ý: PHẢI dispose() trong dispose() method
  late TextEditingController _textController;
  TextEditingController get textController => _textController;

  // ============================================================
  // INIT - Khởi tạo Provider
  // ============================================================
  // ⚠️ GIỮ: Phải có method init() và được gọi từ Screen initState()
  // ✏️ SỬA: Nội dung bên trong tùy nhu cầu
  // 🔍 KHI NÀO CHẠY: Được gọi từ Screen initState() (line ~69 example_screen.dart)
  // 🎯 MỤC ĐÍCH: Khởi tạo controllers, load data ban đầu
  void init() {
    // ✏️ SỬA: Khởi tạo controllers theo số lượng TextField của bạn
    // 📝 PATTERN: _controllerName = TextEditingController();
    // 💡 MẸO: Có thể set giá trị ban đầu:
    //    _textController = TextEditingController(text: 'Initial value');
    // 💡 LƯU Ý: Mỗi controller phải có dispose() tương ứng
    _textController = TextEditingController();

    // ⚠️ GIỮ: Gọi clear() để reset state về ban đầu
    // 🎯 MỤC ĐÍCH: Đảm bảo state sạch khi màn hình mở
    clear();

    // ⚠️ GIỮ: Pattern addPostFrameCallback này
    // ✏️ SỬA: Logic load data bên trong
    // 🔍 GIẢI THÍCH:
    //    - WidgetsBinding.instance: Singleton quản lý Flutter widgets
    //    - addPostFrameCallback: Chạy callback SAU khi frame đầu render xong
    //    - (_) async: Tham số không dùng, hàm async để dùng await
    // 🎯 MỤC ĐÍCH: Tránh gọi async operations trong initState trực tiếp
    // 💡 MẸO: Thích hợp cho: gọi API, đọc DB, load shared preferences
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Gọi API, load từ DB, hoặc logic khởi tạo khác
      // ✏️ SỬA: Thêm/xóa method calls theo nhu cầu
      // 📝 VÍ DỤ:
      //    await _fetchUserData();
      //    await _loadSettings();
      //    await _checkAuthentication();
      await _loadInitialData();
    });
  }

  // ============================================================
  // DISPOSE - Giải phóng tài nguyên
  // ============================================================
  // ⚠️ GIỮ: Phải có dispose() và gọi super.dispose()
  // ✏️ SỬA: Dispose tất cả controllers bạn đã tạo
  // 🔍 KHI NÀO CHẠY: Khi màn hình bị đóng/destroy
  // 🎯 MỤC ĐÍCH: Giải phóng bộ nhớ, tránh memory leak
  // 💡 QUAN TRỌNG: Mỗi controller được tạo PHẢI được dispose
  @override
  void dispose() {
    // ✏️ SỬA: Dispose tất cả controllers
    // 📝 PATTERN: _controllerName.dispose();
    // 💡 QUY TẮC: Mỗi dòng init controller PHẢI có tương ứng dispose
    //    - init(): _textController = TextEditingController();
    //    - dispose(): _textController.dispose();
    _textController.dispose();
    // Thêm dispose cho controllers khác nếu có
    // _emailController.dispose();
    // _passwordController.dispose();

    // ⚠️ BẮT BUỘC: Phải gọi super.dispose() ở cuối
    // 🎯 MỤC ĐÍCH: Gọi dispose của BaseProvider và StateNotifier
    super.dispose();
  }

  // ============================================================
  // BUSINESS LOGIC METHODS
  // ============================================================
  // ✏️ THAY THẾ TOÀN BỘ: Viết lại các methods theo logic screen của bạn
  // VD: login(), logout(), fetchData(), updateProfile(), etc.
  // Các methods dưới đây CHỈ LÀ VÍ DỤ - xóa và viết lại
  // 🔍 CÁCH DÙNG TRONG SCREEN:
  //    - final read = ref.read(_provider.notifier);
  //    - onPressed: () { read.methodName(); }
  // 💡 PATTERN QUAN TRỌNG: Luôn dùng state = state.copyWith(...)

  // ✏️ XÓA/SỬA: Method mẫu - thay bằng logic của bạn
  // 📝 TÊN METHOD: _loadInitialData (private, chỉ dùng trong Provider)
  //    - Prefix _ = private
  //    - Không prefix = public (gọi được từ Screen)
  Future<void> _loadInitialData() async {
    try {
      // 🔍 GIẢI THÍCH:
      //    - Future.delayed: Mô phỏng async operation (API, DB)
      //    - Duration(milliseconds: 500): Đợi 0.5 giây
      // ✏️ SỬA: Thay bằng logic thật:
      //    - final response = await api.fetchData();
      //    - final result = databaseHelper.db.select('SELECT ...');
      await Future.delayed(const Duration(milliseconds: 500));

      // ⚠️ if (!mounted) return: Check widget còn tồn tại không
      // 🎯 MỤC ĐÍCH: Tránh update state khi widget đã bị destroy
      // 💡 QUAN TRỌNG: Luôn check mounted trước khi update state trong async
      if (!mounted) return;

      // 💡 CỰC KỲ QUAN TRỌNG: state = state.copyWith(...)
      // 🔍 GIẢI THÍCH:
      //    - state: State hiện tại (ExampleState)
      //    - state.copyWith(): Tạo State mới với một số fields thay đổi
      //    - state =: Gán State mới (trigger rebuild UI)
      // ❌ SAI: state.message = 'New'; (KHÔNG được modify trực tiếp)
      // ✅ ĐÚNG: state = state.copyWith(message: 'New');
      // 📝 PATTERN: state = state.copyWith(field1: value1, field2: value2);
      state = state.copyWith(
        message: 'Dữ liệu đã được tải',
      );
    } catch (e) {
      // 🔍 catch (e): Bắt lỗi nếu có
      //    - e: Object chứa thông tin lỗi
      // 💡 MẸO: Có thể log lỗi: print('Error: $e');
      if (!mounted) return;
      state = state.copyWith(
        message: 'Lỗi khi tải dữ liệu: $e',
      );
    }
  }

  // ✏️ XÓA/SỬA: Method mẫu - thay bằng logic của bạn
  // QUAN TRỌNG: Luôn dùng state = state.copyWith(...) để update state
  // 🔍 CÁCH DÙNG: onPressed: () { read.incrementCounter(); }
  // 🎯 MỤC ĐÍCH: Tăng counter lên 1
  void incrementCounter() {
    // 💡 PATTERN: state = state.copyWith(...)
    // 🔍 GIẢI THÍCH:
    //    - state.counter: Giá trị hiện tại (VD: 5)
    //    - state.counter + 1: Giá trị mới (VD: 6)
    //    - copyWith(counter: 6): Tạo State mới với counter = 6
    //    - state =: Gán State mới → UI tự động rebuild
    // 📝 KẾT QUẢ: UI hiển thị watch.counter sẽ tự động cập nhật
    state = state.copyWith(
      counter: state.counter + 1,
      message: 'Counter đã tăng lên ${state.counter + 1}',
    );
  }

  // ✏️ XÓA/SỬA: Method mẫu
  // 🔍 CÁCH DÙNG: onPressed: () { read.resetCounter(); }
  void resetCounter() {
    state = state.copyWith(
      counter: 0,
      message: 'Counter đã được reset',
    );
  }

  // ✏️ XÓA/SỬA: Method mẫu
  // 🔍 CÁCH DÙNG: onPressed: () { read.updateMessage(); }
  // 🎯 MỤC ĐÍCH: Lấy text từ TextField và update vào State
  void updateMessage() {
    // 🔍 _textController.text: Lấy text hiện tại trong TextField
    //    - .text: Property của TextEditingController
    //    - .trim(): Xóa khoảng trắng đầu/cuối
    // 📝 VÍ DỤ: "  Hello  " → "Hello"
    final text = _textController.text.trim();

    // 🔍 isEmpty: Check text có rỗng không
    //    - true: text = ""
    //    - false: text có ký tự
    // 💡 MẸO: Dùng isNotEmpty để check ngược lại
    if (text.isEmpty) {
      state = state.copyWith(
        message: 'Vui lòng nhập message',
      );
      return; // Dừng method, không chạy code phía dưới
    }

    // Nếu text không rỗng, update vào State
    state = state.copyWith(
      message: text,
    );
  }

  // ⚠️ GIỮ: Method clear() để reset state về ban đầu
  // ✏️ SỬA: Values bên trong theo state của bạn
  // 🔍 KHI NÀO CHẠY: Được gọi trong init() (line ~74)
  // 🎯 MỤC ĐÍCH: Reset tất cả fields về giá trị mặc định
  // 🔍 CÁCH DÙNG: Có thể gọi thủ công từ Screen:
  //    - onPressed: () { read.clear(); }
  // 💡 MẸO: Hữu ích khi muốn reset form, clear data sau logout, etc.
  void clear() {
    // 🔍 GIẢI THÍCH:
    //    - state = ExampleState(...): Tạo State hoàn toàn mới
    //    - KHÔNG dùng copyWith() vì muốn reset TẤT CẢ fields
    // ✏️ SỬA: Thay values thành giá trị mặc định của bạn
    // 📝 PATTERN: Giống như initial values trong constructor (line ~52-54)
    state = ExampleState(
      counter: 0,
      message: 'Chào mừng đến Example Screen',
    );
  }
}
