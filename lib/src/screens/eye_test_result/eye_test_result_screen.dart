// Project: Sport Vision

// ════════════════════════════════════════════════════════════
// IMPORTS
// ════════════════════════════════════════════════════════════
import 'package:flutter/material.dart'; // 📦 Flutter framework
import 'package:flutter_riverpod/flutter_riverpod.dart'; // 📦 Riverpod state management
import 'package:sport_vision/src/screens/eye_test_result/eye_test_result_provider.dart'; // 🏠 Provider
import 'package:sport_vision/src/widgets/app_layout.dart'; // 🏠 Widget layout chung
import 'package:sport_vision/src/widgets/app_text.dart'; // 🏠 Widget text tùy chỉnh

// ════════════════════════════════════════════════════════════
// GIẢI THÍCH ĐƠN GIẢN VỚI VÍ DỤ FACEBOOK
// ════════════════════════════════════════════════════════════
//
// ┌─────────────────────────────────────────────────────────┐
// │ 1. RIVERPOD = KHO DỮ LIỆU CHUNG                         │
// └─────────────────────────────────────────────────────────┘
//
// Giống như: Kho dữ liệu trên SERVER FACEBOOK
// - Tên user: "John"
// - Số bạn bè: 500
// - Số thông báo: 3
//
// Provider = Kho này, lưu ở 1 chỗ
// Tất cả màn hình đều lấy từ kho này
//
// ┌─────────────────────────────────────────────────────────┐
// │ 2. ref = CÔNG CỤ ĐỂ LẤY DỮ LIỆU TỪ KHO                  │
// └─────────────────────────────────────────────────────────┘
//
// ref = Cái điện thoại bạn đang cầm
// Provider = Server Facebook
// → Dùng điện thoại để xem dữ liệu từ server
//
// ┌─────────────────────────────────────────────────────────┐
// │ 3. ref.watch() = XEM VÀ TỰ ĐỘNG CẬP NHẬT                │
// └─────────────────────────────────────────────────────────┘
//
// VÍ DỤ: Màn hình đếm số thông báo Facebook
//
// final notificationCount = ref.watch(notificationProvider);
// Text('Thông báo: $notificationCount');  // Hiện "3"
//
// → Khi có thông báo mới (server đổi từ 3 → 4)
// → Màn hình TỰ ĐỘNG cập nhật: "Thông báo: 4"
//
// GIỐNG NHƯ:
// - Bạn mở app Facebook
// - Nó tự động cập nhật số thông báo mới
// - Không cần bạn F5 hay tải lại
//
// ┌─────────────────────────────────────────────────────────┐
// │ 4. ref.read() = CHỈ LẤY RA DÙNG, KHÔNG THEO DÕI         │
// └─────────────────────────────────────────────────────────┘
//
// VÍ DỤ: Nhấn button "Thích" bài viết Facebook
//
// ElevatedButton(
//   onPressed: () {
//     ref.read(postProvider.notifier).likePost();
//   },
//   child: Text('👍 Thích'),
// )
//
// → Nhấn button → Gọi hàm likePost() → Xong
// → KHÔNG cần theo dõi số like có thay đổi không
//
// GIỐNG NHƯ:
// - Bạn nhấn nút "Thích"
// - Nó gọi server Facebook: "User này thích bài này"
// - Không quan tâm bao nhiêu người thích (số like)
//
// ═══════════════════════════════════════════════════════════
// TÓM TẮT CỰC NGẮN:
// ═══════════════════════════════════════════════════════════
//
// Riverpod = Kho dữ liệu chung (giống server Facebook)
// ref = Điện thoại để truy cập kho
//
// ref.watch() = XEM + TỰ ĐỘNG CẬP NHẬT
// → Dùng khi: Hiển thị số thông báo, số bạn bè...
// → Số thay đổi → Màn hình tự động đổi
//
// ref.read() = CHỈ LẤY DÙNG 1 LẦN
// → Dùng khi: Nhấn button thích, gửi tin nhắn...
// → Gọi hàm xong → Thôi
//
// ═══════════════════════════════════════════════════════════
// VÍ DỤ TRONG PROJECT NÀY:
// ═══════════════════════════════════════════════════════════
//
// Provider có: Danh sách kết quả test mắt
//
// ref.watch() → Hiển thị danh sách lên màn hình
// → Có kết quả mới → Danh sách tự động cập nhật
//
// ref.read() → Nhấn button "Xóa kết quả"
// → Gọi hàm deleteResult() → Xong
//
// ════════════════════════════════════════════════════════════

// ════════════════════════════════════════════════════════════
// EYE TEST RESULT SCREEN - Màn hình hiển thị kết quả test mắt
// ════════════════════════════════════════════════════════════
//
// FILE NÀY LÀ GÌ?
// Screen (View) hiển thị kết quả của bài test mắt
//
// MVVM PATTERN:
// ┌─────────────────────────────────────────────────────┐
// │ eye_test_result_screen.dart (FILE NÀY)              │ ← VIEW (UI)
// │ - Hiển thị kết quả test                             │
// │ - Lắng nghe state từ Provider                       │
// │ - Không chứa logic nghiệp vụ                        │
// └─────────────────────────────────────────────────────┘
//                      ↕
// ┌─────────────────────────────────────────────────────┐
// │ eye_test_result_provider.dart                       │ ← VIEWMODEL (Logic)
// │ - Quản lý state                                     │
// │ - Xử lý logic nghiệp vụ                             │
// └─────────────────────────────────────────────────────┘
//
// ════════════════════════════════════════════════════════════

// ════════════════════════════════════════════════════════════
// SCREEN WIDGET - ConsumerStatefulWidget
// ════════════════════════════════════════════════════════════
//
// ┌─────────────────────────────────────────────────────────┐
// │ CONSUMERSTATEFULWIDGET LÀ GÌ?                          │
// └─────────────────────────────────────────────────────────┘
//
// ConsumerStatefulWidget = StatefulWidget + Riverpod
//
// So sánh các loại Widget:
//
// ╔════════════════════════════╦═══════════╦════════════════╗
// ║ Widget Type                ║ Có State? ║ Dùng Riverpod? ║
// ╠════════════════════════════╬═══════════╬════════════════╣
// ║ StatelessWidget            ║ ❌ Không  ║ ❌ Không       ║
// ║ StatefulWidget             ║ ✅ Có     ║ ❌ Không       ║
// ║ ConsumerWidget             ║ ❌ Không  ║ ✅ Có          ║
// ║ ConsumerStatefulWidget ✅  ║ ✅ Có     ║ ✅ Có          ║
// ╚════════════════════════════╩═══════════╩════════════════╝
//
// KHI NÀO DÙNG GÌ?
//
// StatelessWidget:
// - Không cần state, không dùng Riverpod
// - VD: Icon, Text tĩnh
//
// StatefulWidget:
// - Có state riêng (counter, input text...)
// - KHÔNG cần chia sẻ state với màn khác
// - VD: Checkbox, TextField đơn giản
//
// ConsumerWidget:
// - Cần lấy state từ Riverpod provider
// - KHÔNG có state riêng
// - VD: Hiển thị username từ provider
//
// ConsumerStatefulWidget: ← ĐANG DÙNG ✅
// - Có state riêng (scroll controller, animation...)
// - VÀ cần lấy state từ Riverpod provider
// - VD: List với infinite scroll + data từ provider
//
class EyeTestResultScreen extends ConsumerStatefulWidget {
  // ══════════════════════════════════════════════════════════
  // CONSTRUCTOR
  // ══════════════════════════════════════════════════════════
  //
  // super.key: Key cho Widget (optional)
  // const: Constructor constant → Tối ưu performance
  //
  const EyeTestResultScreen({super.key});

  // ══════════════════════════════════════════════════════════
  // CREATE STATE
  // ══════════════════════════════════════════════════════════
  //
  // Tạo State object cho widget này
  // ConsumerState<EyeTestResultScreen>: State có thể dùng Riverpod
  //
  @override
  ConsumerState<EyeTestResultScreen> createState() => _EyeTestResultState();
}

// ════════════════════════════════════════════════════════════
// STATE CLASS - Quản lý lifecycle và UI của screen
// ════════════════════════════════════════════════════════════
//
// ConsumerState<EyeTestResultScreen>:
// - Quản lý lifecycle (initState, dispose, build...)
// - Có thể dùng ref để watch/read providers
//
class _EyeTestResultState extends ConsumerState<EyeTestResultScreen> {
  // ══════════════════════════════════════════════════════════
  // PROVIDER REFERENCE
  // ══════════════════════════════════════════════════════════
  //
  // Lưu reference đến provider để dễ sử dụng
  //
  final _provider = EyeTestResultNotifier.provider;
  //
  // ┌─────────────────────────────────────────────────────────┐
  // │ ref LÀ GÌ? - "Cầu nối" để truy cập providers            │
  // └─────────────────────────────────────────────────────────┘
  //
  // ref = Reference object (có sẵn trong ConsumerState)
  // → Dùng để "nói chuyện" với providers
  //
  // 🏠 TƯƠNG TỰ NHƯ:
  // ref = Remote điều khiển TV
  // Provider = TV
  // → Dùng remote để xem TV, đổi kênh, tăng âm lượng
  //
  // ┌─────────────────────────────────────────────────────────┐
  // │ 2 CÁCH DÙNG ref: watch vs read                          │
  // └─────────────────────────────────────────────────────────┘
  //
  // ═══════════════════════════════════════════════════════════
  // 1. ref.watch() - LẮNG NGHE và TỰ ĐỘNG CẬP NHẬT
  // ═══════════════════════════════════════════════════════════
  //
  // ref.watch(_provider) = "Theo dõi" provider
  // → Khi provider thay đổi → build() TỰ ĐỘNG chạy lại
  //
  // DÙNG KHI:
  // - Cần HIỂN THỊ dữ liệu lên UI
  // - Muốn UI TỰ ĐỘNG cập nhật khi data thay đổi
  //
  // VÍ DỤ:
  // Widget build(BuildContext context) {
  //   final state = ref.watch(_provider);  ← "Theo dõi" state
  //   //                ↑
  //   //        Khi state thay đổi → build() chạy lại
  //
  //   return Text('Results: ${state.results.length}');
  //   //                      ↑
  //   //            Hiển thị data từ state
  // }
  //
  // TIMELINE:
  // 1. Provider thay đổi state: state = state.copyWith(results: [1,2,3])
  // 2. ref.watch phát hiện thay đổi
  // 3. build() TỰ ĐỘNG chạy lại
  // 4. UI cập nhật với data mới
  //
  // ⚠️ CHÚ Ý:
  // - KHÔNG dùng ref.watch() trong initState() ❌
  // - CHỈ dùng trong build() ✅
  //
  // ═══════════════════════════════════════════════════════════
  // 2. ref.read() - ĐỌC 1 LẦN, KHÔNG LẮNG NGHE
  // ═══════════════════════════════════════════════════════════
  //
  // ref.read(_provider) = "Đọc" provider 1 lần
  // → KHÔNG theo dõi thay đổi
  // → build() KHÔNG tự động chạy lại
  //
  // DÙNG KHI:
  // - Cần GỌI METHOD của provider (không cần data)
  // - Đọc data 1 lần trong event handler
  // - initState(), onPressed(), onTap()...
  //
  // VÍ DỤ 1: Gọi method trong initState
  // void initState() {
  //   super.initState();
  //   ref.read(_provider.notifier).init();  ← Gọi method init()
  //   //     ↑                      ↑
  //   //   Đọc 1 lần          Lấy notifier để gọi method
  // }
  //
  // VÍ DỤ 2: Gọi method khi nhấn button
  // ElevatedButton(
  //   onPressed: () {
  //     ref.read(_provider.notifier).deleteResult(id);
  //     //     ↑
  //     //   Đọc 1 lần, gọi method
  //   },
  //   child: Text('Delete'),
  // )
  //
  // ⚠️ CHÚ Ý:
  // - KHÔNG dùng ref.read() trong build() (trừ event handlers) ❌
  // - Dùng trong initState(), onPressed(), onTap()... ✅
  //
  // ═══════════════════════════════════════════════════════════
  // SO SÁNH ref.watch vs ref.read
  // ═══════════════════════════════════════════════════════════
  //
  // ╔═══════════════╦═══════════════════╦══════════════════════╗
  // ║               ║ ref.watch()       ║ ref.read()           ║
  // ╠═══════════════╬═══════════════════╬══════════════════════╣
  // ║ Mục đích      ║ Lắng nghe + Hiển  ║ Gọi method           ║
  // ║               ║ thị data          ║                      ║
  // ╠═══════════════╬═══════════════════╬══════════════════════╣
  // ║ Auto rebuild? ║ ✅ Có             ║ ❌ Không             ║
  // ╠═══════════════╬═══════════════════╬══════════════════════╣
  // ║ Dùng ở đâu?   ║ build()           ║ initState(),         ║
  // ║               ║                   ║ onPressed()          ║
  // ╠═══════════════╬═══════════════════╬══════════════════════╣
  // ║ VD            ║ Hiển thị counter  ║ Tăng counter         ║
  // ║               ║ lên Text          ║ khi nhấn button      ║
  // ╚═══════════════╩═══════════════════╩══════════════════════╝
  //
  // VÍ DỤ KẾT HỢP:
  // class CounterScreen extends ConsumerWidget {
  //   Widget build(context, ref) {
  //     // ✅ watch: Hiển thị counter
  //     final counter = ref.watch(counterProvider);
  //
  //     return Column([
  //       Text('Count: $counter'),  ← Tự động cập nhật
  //       ElevatedButton(
  //         onPressed: () {
  //           // ✅ read: Gọi method tăng counter
  //           ref.read(counterProvider.notifier).increment();
  //         },
  //         child: Text('+'),
  //       ),
  //     ]);
  //   }
  // }
  //
  // ═══════════════════════════════════════════════════════════

  // ══════════════════════════════════════════════════════════
  // INIT STATE - Chạy 1 lần khi màn hình được tạo
  // ══════════════════════════════════════════════════════════
  //
  // LIFECYCLE:
  // 1. Constructor
  // 2. initState() ← CHẠY Ở ĐÂY (1 lần duy nhất)
  // 3. build()
  // 4. dispose()
  //
  // DÙNG ĐỂ:
  // - Gọi provider.init() để load dữ liệu ban đầu
  // - Setup listeners, controllers
  // - Khởi tạo các giá trị cần thiết
  //
  @override
  void initState() {
    super.initState(); // ← Luôn gọi super.initState() trước

    // Gọi init() của provider để load dữ liệu
    // ref.read(): Đọc provider KHÔNG lắng nghe changes
    // .notifier: Lấy Notifier object để gọi methods
    ref.read(_provider.notifier).init();

    // VÍ DỤ KHÁC:
    // ref.read(_provider.notifier).loadTestResults();
    // ref.read(_provider.notifier).setupListeners();
  }

  // ══════════════════════════════════════════════════════════
  // BUILD - Xây dựng UI
  // ══════════════════════════════════════════════════════════
  //
  // CHẠY KHI NÀO?
  // - Lần đầu màn hình hiển thị
  // - Mỗi khi state thay đổi (nếu dùng ref.watch)
  // - Khi setState() được gọi
  //
  // CÁCH DÙNG ref:
  // - ref.watch(_provider): Lắng nghe state, rebuild khi thay đổi
  // - ref.read(_provider): Đọc state 1 lần, không rebuild
  //
  @override
  Widget build(BuildContext context) {
    // ════════════════════════════════════════════════════════
    // NẾU CẦN LẮNG NGHE STATE:
    // ════════════════════════════════════════════════════════
    // final state = ref.watch(_provider);
    //
    // Khi state thay đổi → build() tự động chạy lại
    //
    // VÍ DỤ:
    // if (state.isLoading) {
    //   return CircularProgressIndicator();
    // }
    //
    // return ListView.builder(
    //   itemCount: state.results.length,
    //   itemBuilder: (context, index) {
    //     final result = state.results[index];
    //     return ListTile(
    //       title: Text('Score: ${result.score}'),
    //       subtitle: Text('Date: ${result.createdAt}'),
    //     );
    //   },
    // );
    // ════════════════════════════════════════════════════════

    // AppLayout: Widget layout chung (có header, background...)
    // AppText: Widget text tùy chỉnh
    return const AppLayout(
      child: AppText('EyeTestResultNotifier'), // ← TODO: Thay bằng UI thực tế
    );
  }

  // ══════════════════════════════════════════════════════════
  // DISPOSE - Dọn dẹp khi màn hình bị hủy
  // ══════════════════════════════════════════════════════════
  //
  // DÙNG ĐỂ:
  // - Dispose controllers (TextEditingController, AnimationController...)
  // - Hủy listeners
  // - Giải phóng resources
  //
  // @override
  // void dispose() {
  //   _textController.dispose();
  //   _animationController.dispose();
  //   super.dispose();  ← Luôn gọi super.dispose() cuối cùng
  // }
  //
}

// ════════════════════════════════════════════════════════════
// LUỒNG HOẠT ĐỘNG:
// ════════════════════════════════════════════════════════════
//
// 1. User navigate đến màn EyeTestResult
//    ↓
// 2. EyeTestResultScreen được tạo
//    ↓
// 3. initState() chạy
//    → Gọi provider.init()
//    → Provider load dữ liệu từ database
//    ↓
// 4. build() chạy lần đầu
//    → Hiển thị UI
//    ↓
// 5. Provider update state (state.copyWith(...))
//    ↓
// 6. ref.watch() phát hiện state thay đổi
//    ↓
// 7. build() chạy lại
//    → UI tự động cập nhật
//
// ════════════════════════════════════════════════════════════
// SO SÁNH VỚI CÁC SCREEN KHÁC:
// ════════════════════════════════════════════════════════════
//
// TẤT CẢ screens trong project đều có pattern giống nhau:
//
// - eye_test_result_screen.dart (file này)
// - start_screen.dart
// - sign_in_screen.dart
// - home_screen.dart
//
// Đều có:
// 1. ConsumerStatefulWidget
// 2. ConsumerState
// 3. Provider reference
// 4. initState() gọi provider.init()
// 5. build() với ref.watch() hoặc ref.read()
//
// ════════════════════════════════════════════════════════════
