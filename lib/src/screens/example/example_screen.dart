// Project: Sport Vision

// ============================================================
// 📝 HƯỚNG DẪN SỬ DỤNG FILE NÀY LÀM TEMPLATE
// ============================================================
// ✏️ PHẢI SỬA (REQUIRED):
//   - Tên class: ExampleScreen → YourScreen
//   - Import provider: example_provider → your_provider
//   - Nội dung _buildBody(): Viết UI riêng cho screen
//
// ⚠️ GIỮ NGUYÊN (KEEP):
//   - Pattern: extends ConsumerStatefulWidget
//   - Pattern: ConsumerState<YourScreen>
//   - Cấu trúc: initState() gọi ref.read(_provider.notifier).init()
//   - Cấu trúc: final read = ref.read() và final watch = ref.watch()
//   - Import các widgets: AppLayout, AppButton, AppText, etc.
//
// 🎨 TÙY CHỈNH (OPTIONAL):
//   - AppLayout params: title, isLoggedIn, isClose
//   - Scale calculation: Tùy design requirement
//   - Widget tree: Hoàn toàn tự do thiết kế UI
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
// ✏️ SỬA: Import provider của screen bạn
import 'package:sport_vision/src/screens/example/example_provider.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
// ⚠️ GIỮ: Import các widgets có sẵn (dùng gì import nấy)
import 'package:sport_vision/src/widgets/app_button.dart';
import 'package:sport_vision/src/widgets/app_layout.dart';
import 'package:sport_vision/src/widgets/app_text.dart';
import 'package:sport_vision/src/widgets/app_text_field.dart';

// ============================================================
// EXAMPLE SCREEN - Màn hình mẫu theo format project
// ============================================================

// ⚠️ GIỮ: Pattern extends ConsumerStatefulWidget
// ✏️ SỬA: Tên class theo screen của bạn
class ExampleScreen extends ConsumerStatefulWidget {
  const ExampleScreen({super.key});

  @override
  ConsumerState<ExampleScreen> createState() => _ExampleScreenState();
}

// ⚠️ GIỮ: Pattern extends ConsumerState<YourScreen>
// ✏️ SỬA: Tên class (thường là _YourScreenState)
class _ExampleScreenState extends ConsumerState<ExampleScreen> {
  // ⚠️ GIỮ: Pattern này BẮT BUỘC
  // ✏️ SỬA: Tên provider theo Provider của bạn (VD: LoginNotifier.provider)
  final _provider = ExampleNotifier.provider;

  // ⚠️ GIỮ NGUYÊN: initState() và cách gọi init()
  // Pattern này BẮT BUỘC để Provider hoạt động đúng
  @override
  void initState() {
    super.initState();
    ref.read(_provider.notifier).init();
  }

  // ⚠️ GIỮ NGUYÊN: Cấu trúc build() này
  @override
  Widget build(BuildContext context) {
    // ⚠️ GIỮ: Pattern này BẮT BUỘC
    // read: Để gọi methods (VD: read.login(), read.fetchData())
    final read = ref.read(_provider.notifier);

    // ⚠️ GIỮ: Pattern này BẮT BUỘC
    // watch: Để lắng nghe state thay đổi và auto rebuild UI
    final watch = ref.watch(_provider);

    // 🎨 TÙY CHỈNH: AppLayout params theo nhu cầu
    return AppLayout(
      title: 'Example Screen', // ✏️ SỬA: Title của màn hình
      isLoggedIn: false, // ✏️ SỬA: true nếu cần đăng nhập
      isClose: true, // ✏️ SỬA: false nếu không cần nút đóng
      child: _buildBody(context, read, watch),
    );
  }

  // ============================================================
  // BUILD BODY - Nội dung chính của màn hình
  // ============================================================
  // ✏️ THAY THẾ TOÀN BỘ: Viết lại UI theo design của screen bạn
  // Phần bên dưới CHỈ LÀ VÍ DỤ - tùy chỉnh hoàn toàn
  Widget _buildBody(
    BuildContext context,
    ExampleNotifier read, // ✏️ SỬA: Type theo Notifier của bạn
    ExampleState watch, // ✏️ SỬA: Type theo State của bạn
  ) {
    // ============================================================
    // SCALE - Tỷ lệ hiển thị cho responsive
    // ============================================================
    // 🔍 Từ đâu: MediaQuery.of(context).devicePixelRatio
    //    - Lấy từ thiết bị (VD: 1.0 = HD, 1.5 = Full HD, 2.0 = 4K)
    //    - Nếu > 1.3 thì giới hạn ở 1.3 để chữ không quá nhỏ
    // 📝 Sửa sao: Thay 1.3 thành giá trị khác (VD: 1.5, 2.0) nếu muốn
    // 🎯 Dùng để làm gì: Chiạ cho fontSize để chữ không quá to/nhỏ
    //    VD: fontSize: 48 / scale (nếu scale=1.5 thì fontSize=32)
    final scale = MediaQuery.of(context).devicePixelRatio > 1.3
        ? 1.3
        : MediaQuery.of(context).devicePixelRatio;

    // ============================================================
    // LAYOUT BUILDER - Để responsive theo kích thước màn hình
    // ============================================================
    // ⚠️ GIỮ NGUYÊN: Pattern này nếu muốn responsive
    // 📝 Xóa được: Nếu không cần responsive thì xóa và return thẳng Widget
    return LayoutBuilder(
      builder: (context, constraints) {
        // ============================================================
        // SINGLE CHILD SCROLL VIEW - Để cuộn được khi nội dung dài
        // ============================================================
        // 📝 Xóa được: Nếu màn hình ngắn, không cần scroll
        return SingleChildScrollView(
          child: Padding(
            // 🔍 getSize(32): Helper từ utils/responsive.dart
            //    - Input: 32 (pixel ở thiết kế gốc)
            //    - Output: Pixel đã scale theo màn hình hiện tại
            // 📝 Sửa: Thay 32 thành số khác để tăng/giảm padding
            padding: EdgeInsets.all(getSize(32)),
            child: Column(
              // 🔍 mainAxisAlignment: Sắp xếp theo chiều dọc
              //    - .center: Giữa màn hình
              //    - .start: Đầu màn hình (trên)
              //    - .end: Cuối màn hình (dưới)
              //    - .spaceBetween: Giãn đều
              // 📝 Sửa: Thay .center thành giá trị khác nếu muốn
              mainAxisAlignment: MainAxisAlignment.center,
              // 🔍 crossAxisAlignment: Sắp xếp theo chiều ngang
              //    - .center: Giữa màn hình
              //    - .start: Bên trái
              //    - .end: Bên phải
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ============================================================
                // SIZED BOX - Khoảng trống (spacing)
                // ============================================================
                // 🔍 getHeightSize(40): Helper từ utils/responsive.dart
                //    - Input: 40 (pixel chiều cao ở thiết kế gốc)
                //    - Output: Pixel đã scale theo màn hình
                // 📝 Sửa: Thay 40 thành số khác để tăng/giảm khoảng cách
                // 🎯 Mẹo: Dùng getWidthSize() cho chiều ngang
                SizedBox(height: getHeightSize(40)),

                // ============================================================
                // ✏️ THAY THẾ: Các section UI dưới đây CHỈ LÀ VÍ DỤ
                // Thiết kế lại toàn bộ UI theo màn hình của bạn
                // ============================================================

                // ============================================================
                // VÍ DỤ: HEADER - Tiêu đề màn hình
                // ============================================================
                // 🔍 AppText: Widget tự viết từ widgets/app_text.dart
                //    - Wrapper của Text() với các tiện ích thêm
                AppText(
                  // 🔍 Text hiển thị:
                  //    - Hard-code: 'Example Screen'
                  //    - Từ State: watch.title (nếu có field title trong State)
                  //    - Từ i18n: i18n(Lang.SCREEN_TITLE_EXAMPLE)
                  // 📝 Sửa: Thay 'Example Screen' thành text bạn muốn
                  'Example Screen',
                  style: TextStyle(
                    // 🔍 fontWeight: Độ đậm của chữ
                    //    - FontWeight.bold: Đậm
                    //    - FontWeight.normal: Bình thường
                    //    - FontWeight.w700: Đậm (số từ 100-900)
                    // 📝 Sửa: Thay .bold thành giá trị khác
                    fontWeight: FontWeight.bold,
                    // 🔍 fontSize: Kích thước chữ
                    //    - 48: Kích thước gốc (pixel)
                    //    - / scale: Chia cho scale để responsive
                    //    - VD: 48/1.5 = 32 pixel thực tế
                    // 📝 Sửa: Thay 48 thành số khác (VD: 32, 56, 64)
                    fontSize: 48 / scale,
                    // 🔍 color: Màu chữ từ theme/theme.dart
                    //    - AppColors.CL_Color_1: Màu chính 1 (đen/xám đậm)
                    //    - AppColors.CL_Color_2: Màu 2 (đỏ)
                    //    - AppColors.CL_Color_3: Màu 3 (cam)
                    //    - ... xem thêm trong theme.dart
                    // 📝 Sửa: Thay CL_Color_1 thành màu khác
                    // 🎯 Mẹo: Dùng Colors.red, Colors.blue... nếu không dùng theme
                    color: AppColors.CL_Color_1,
                  ),
                ),

                SizedBox(height: getHeightSize(40)),

                // ============================================================
                // VÍ DỤ: MESSAGE DISPLAY - Hiển thị text từ State
                // ============================================================
                Container(
                  // 🔍 padding: Khoảng cách từ viền đến nội dung bên trong
                  //    - EdgeInsets.all(24): 24 pixel mọi phía
                  //    - EdgeInsets.symmetric(horizontal: 20, vertical: 10)
                  //    - EdgeInsets.only(left: 10, top: 5, ...)
                  // 📝 Sửa: Thay getSize(24) thành số khác
                  padding: EdgeInsets.all(getSize(24)),
                  // 🔍 decoration: Trang trí Container (viền, màu nền, bo góc)
                  decoration: BoxDecoration(
                    // 🔍 color: Màu nền
                    //    - AppColors.CL_Color_2: Màu chính
                    //    - .withOpacity(0.1): Độ mờ 10% (0.0-1.0)
                    // 📝 Sửa: Thay CL_Color_2 và 0.1 theo ý muốn
                    color: AppColors.CL_Color_2.withOpacity(0.1),
                    // 🔍 borderRadius: Bo tròn góc
                    //    - BorderRadius.circular(12): 12 pixel mọi góc
                    //    - BorderRadius.only(topLeft: Radius.circular(12), ...)
                    // 📝 Sửa: Thay 12 thành số khác (VD: 0=vuông, 20=tròn hơn)
                    borderRadius: BorderRadius.circular(12),
                    // 🔍 border: Viền bao quanh
                    border: Border.all(
                      // 🔍 color: Màu viền
                      // 📝 Sửa: Thay CL_Color_2 thành màu khác
                      color: AppColors.CL_Color_2,
                      // 🔍 width: Độ dày viền (pixel)
                      // 📝 Sửa: Thay 2 thành số khác (VD: 1=mỏng, 3=dày)
                      width: 2,
                    ),
                  ),
                  child: AppText(
                    // 💡 QUAN TRỌNG: watch.message
                    // 🔍 Từ đâu: Từ State (example_provider.dart line ~10)
                    //    - watch = ref.watch(_provider) (line 80)
                    //    - watch.message lấy field 'message' từ ExampleState
                    // 📝 Sửa: Thay .message thành field khác trong State của bạn
                    //    - VD: watch.username, watch.title, watch.description
                    // 🎯 Mẹo: Phải khai báo field đó trong State class trước
                    watch.message,
                    style: TextStyle(
                      fontSize: 24 / scale,
                      color: AppColors.CL_Color_1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                SizedBox(height: getHeightSize(40)),

                // ============================================================
                // COUNTER DISPLAY
                // ============================================================
                Container(
                  padding: EdgeInsets.all(getSize(24)),
                  decoration: BoxDecoration(
                    color: AppColors.CL_Color_3.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText(
                        'Counter: ',
                        style: TextStyle(
                          fontSize: 28 / scale,
                          color: AppColors.CL_Color_1,
                        ),
                      ),
                      AppText(
                        '${watch.counter}',
                        style: TextStyle(
                          fontSize: 32 / scale,
                          fontWeight: FontWeight.bold,
                          color: AppColors.CL_Color_3,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: getHeightSize(40)),

                // ============================================================
                // VÍ DỤ: BUTTONS - Gọi methods từ Provider
                // ============================================================
                // 🔍 Row: Sắp xếp ngang (horizontal)
                //    - mainAxisAlignment.center: Căn giữa
                // 🎯 Mẹo: Dùng Column để xếp dọc (vertical)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 🔍 AppButton: Widget tự viết từ widgets/app_button.dart
                    AppButton(
                      // 🔍 text: Chữ trên nút
                      // 📝 Sửa: Thay 'Tăng Counter' thành text bạn muốn
                      // 🎯 Mẹo: Dùng i18n(Lang.BUTTON_SUBMIT) cho đa ngôn ngữ
                      text: 'Tăng Counter',
                      // 🔍 width: Chiều rộng nút
                      //    - getWidthSize(200): 200 pixel (responsive)
                      // 📝 Sửa: Thay 200 thành số khác để nút rộng/hẹp hơn
                      // 🎯 Mẹo: Bỏ param này để nút tự động rộng theo text
                      width: getWidthSize(200),
                      // 🔍 height: Chiều cao nút
                      // 📝 Sửa: Thay 60 thành số khác để nút cao/thấp hơn
                      height: getHeightSize(60),
                      // 🔍 borderRadius: Bo tròn góc nút
                      // 📝 Sửa: Thay 20 thành số khác (0=vuông, 30=tròn hơn)
                      borderRadius: 20,
                      // 🔍 backgroundColor: Màu nền nút
                      // 📝 Sửa: Thay CL_Color_3 thành màu khác
                      //    - Xem các màu có sẵn trong theme/theme.dart
                      //    - AppColors.CL_Color_1 (đen), CL_Color_2 (đỏ), ...
                      backgroundColor: AppColors.CL_Color_3,
                      // 💡 QUAN TRỌNG: onPressed - Hàm chạy khi bấm nút
                      onPressed: () {
                        // 💡 CỰC KỲ QUAN TRỌNG: read.incrementCounter()
                        // 🔍 Từ đâu:
                        //    - read = ref.read(_provider.notifier) (line 79)
                        //    - read là instance của ExampleNotifier
                        //    - .incrementCounter() là method trong Provider
                        //      (example_provider.dart line ~105)
                        // 📝 Sửa: Thay .incrementCounter() thành method khác
                        //    - VD: read.login(), read.fetchData(), read.updateProfile()
                        // 🎯 Mẹo: Phải viết method đó trong Provider trước
                        // 🎯 Lưu ý: Dùng read (KHÔNG dùng watch) cho actions/methods
                        read.incrementCounter();
                      },
                    ),
                    SizedBox(width: getWidthSize(20)),
                    AppButton(
                      text: 'Reset',
                      width: getWidthSize(200),
                      height: getHeightSize(60),
                      borderRadius: 20,
                      backgroundColor: AppColors.CL_Color_4,
                      onPressed: () {
                        read.resetCounter();
                      },
                    ),
                  ],
                ),

                SizedBox(height: getHeightSize(40)),

                // ============================================================
                // VÍ DỤ: TEXT INPUT - Form nhập liệu
                // ============================================================
                SizedBox(
                  // 🔍 width: Chiều rộng của container chứa TextField
                  // 📝 Sửa: Thay 500 thành số khác để TextField rộng/hẹp hơn
                  width: getWidthSize(500),
                  child: Column(
                    children: [
                      // 🔍 AppTextField: Widget tự viết từ widgets/app_text_field.dart
                      AppTextField(
                        // 💡 CỰC KỲ QUAN TRỌNG: controller
                        // 🔍 Từ đâu:
                        //    - read = ref.read(_provider.notifier) (line 79)
                        //    - read.textController là getter trong Provider
                        //      (example_provider.dart line ~42)
                        //    - textController = _textController đã khởi tạo
                        //      trong init() (line ~74)
                        // 📝 Sửa: Thay .textController thành controller khác
                        //    - VD: read.emailController, read.passwordController
                        // 🎯 Mẹo: Phải khai báo controller trong Provider trước:
                        //    - late TextEditingController _emailController;
                        //    - TextEditingController get emailController => _emailController;
                        //    - _emailController = TextEditingController() trong init()
                        //    - _emailController.dispose() trong dispose()
                        controller: read.textController,
                        // 🔍 textAlign: Căn chỉnh text
                        //    - TextAlign.center: Giữa
                        //    - TextAlign.left: Trái
                        //    - TextAlign.right: Phải
                        // 📝 Sửa: Thay .center thành giá trị khác
                        textAlign: TextAlign.center,
                        // 🔍 placeholder: Text gợi ý khi chưa nhập
                        // 📝 Sửa: Thay "Nhập message..." thành text bạn muốn
                        placeholder: "Nhập message...",
                        // 🔍 maxLength: Giới hạn số ký tự nhập được
                        // 📝 Sửa: Thay 100 thành số khác (VD: 50, 200)
                        // 🎯 Mẹo: Bỏ param này nếu không muốn giới hạn
                        maxLength: 100,
                        placeholderStyle: TextStyle(
                          fontSize: 20 / scale,
                          color: AppColors.CL_Color_11,
                        ),
                      ),
                      SizedBox(height: getHeightSize(20)),
                      AppButton(
                        text: 'Cập nhật Message',
                        width: getWidthSize(250),
                        height: getHeightSize(60),
                        borderRadius: 20,
                        backgroundColor: AppColors.CL_Color_2,
                        onPressed: () {
                          read.updateMessage();
                        },
                      ),
                    ],
                  ),
                ),

                SizedBox(height: getHeightSize(60)),

                // ============================================================
                // VÍ DỤ: NAVIGATION BUTTONS - Điều hướng giữa các màn hình
                // ============================================================
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppButton(
                      text: 'Về Trang Chủ',
                      width: getWidthSize(200),
                      height: getHeightSize(60),
                      borderRadius: 20,
                      backgroundColor: AppColors.CL_Color_6,
                      // 🔍 textColor: Màu chữ trên nút (khác với backgroundColor)
                      // 📝 Sửa: Thay CL_Color_11 thành màu khác
                      // 🎯 Mẹo: Bỏ param này để dùng màu mặc định (trắng)
                      textColor: AppColors.CL_Color_11,
                      onPressed: () {
                        // 💡 CỰC KỲ QUAN TRỌNG: ĐIỀU HƯỚNG
                        // 🔍 context.go() vs context.push():
                        //    - context.go(route): THAY THẾ màn hiện tại
                        //      VD: Example -> Home (không quay lại được Example)
                        //    - context.push(route): THÊM vào stack
                        //      VD: Example -> Home (vẫn giữ Example, bấm Back sẽ về)
                        // 🔍 AppRoutePath.home: Route path từ app/router.dart
                        //    - AppRoutePath.home = '/home' (line ~56)
                        //    - Các route khác: .signIn, .setting, .myPage, ...
                        // 📝 Sửa: Thay AppRoutePath.home thành route khác
                        //    - VD: AppRoutePath.setting, AppRoutePath.signIn
                        // 🎯 Mẹo: Xác định route có sẵn trong AppRoutePath class
                        // 🎯 Mẹo: Dùng context.pop() để quay lại màn trước
                        context.go(AppRoutePath.home);
                      },
                    ),
                    SizedBox(width: getWidthSize(20)),
                    AppButton(
                      text: 'Cài Đặt',
                      width: getWidthSize(200),
                      height: getHeightSize(60),
                      borderRadius: 20,
                      backgroundColor: AppColors.CL_Color_6,
                      textColor: AppColors.CL_Color_11,
                      onPressed: () {
                        context.go(AppRoutePath.setting);
                      },
                    ),
                  ],
                ),

                SizedBox(height: getHeightSize(40)),
              ],
            ),
          ),
        );
      },
    );
  }
}
