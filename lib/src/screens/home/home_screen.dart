// Project: Sport Vision

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/screens/home/home_provider.dart';
import 'package:sport_vision/src/screens/setting/setting_provider.dart';
import 'package:sport_vision/src/services/local/shared_prefs.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/constants.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/utils/supporting_files/i18n.dart';
import 'package:sport_vision/src/utils/supporting_files/lang.dart';
import 'package:sport_vision/src/widgets/app_button.dart';
import 'package:sport_vision/src/widgets/app_layout.dart';
import 'package:sport_vision/src/widgets/app_text.dart';
import 'package:sport_vision/src/widgets/app_text_field.dart';
import 'package:sport_vision/src/widgets/top_video_overlay.dart';

// ✅ HomeScreen kế thừa ConsumerStatefulWidget (từ flutter_riverpod)
// ConsumerStatefulWidget cho phép truy cập "ref" để tương tác với Providers
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeState();
}

// ✅ _HomeState kế thừa ConsumerState<HomeScreen>
// ConsumerState cung cấp biến "ref" để đọc/watch/listen providers
class _HomeState extends ConsumerState<HomeScreen> {
  // ✅ _provider: Reference đến HomeNotifier.provider (định nghĩa trong home_provider.dart line 48-50)
  // HomeNotifier.provider là StateNotifierProvider<HomeNotifier, HomeState>
  // Dùng để truy cập methods và state của HomeNotifier
  final _provider = HomeNotifier.provider;

  // ✅ _audioPlayer: AudioPlayer local của Screen (không liên quan Provider)
  // Dùng để phát âm thanh khi click keyboard
  final AudioPlayer _audioPlayer = AudioPlayer();

  // ✅ _localDismissed: Local state của Screen (KHÔNG phải Provider state)
  // Dùng để track user đã đóng video overlay chưa
  bool _localDismissed = false;

  // ✅ _isListenerRegistered: Flag để đảm bảo chỉ đăng ký listener 1 lần
  // Tránh duplicate listener khi rebuild
  bool _isListenerRegistered = false;

  @override
  void initState() {
    super.initState();
    // ✅ ref: Biến được cung cấp bởi ConsumerState (từ flutter_riverpod)
    // ref.read(_provider.notifier): Lấy instance của HomeNotifier
    //   - ref.read(): Đọc provider KHÔNG rebuild khi state thay đổi (dùng cho actions)
    //   - _provider: HomeNotifier.provider
    //   - .notifier: Lấy instance HomeNotifier (không phải HomeState)
    // .init(): Gọi method init() trong HomeNotifier (home_provider.dart line 60-68)
    ref.read(_provider.notifier).init();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ read: Instance của HomeNotifier để gọi methods
    // ref.read(_provider.notifier):
    //   - ref: Biến từ ConsumerState
    //   - .read(): Đọc provider, KHÔNG auto rebuild
    //   - _provider: HomeNotifier.provider
    //   - .notifier: Lấy instance HomeNotifier (class có methods)
    // Dùng "read" để gọi methods: read.checkErrorUser(), read.handleLogin(), v.v.
    final read = ref.read(_provider.notifier);

    // ✅ isTopVideoEnabled: State từ SettingProvider (KHÁC provider với HomeProvider!)
    // ref.watch(SettingNotifier.provider).isTopVideoEnabled:
    //   - ref.watch(): Đọc provider VÀ auto rebuild khi state thay đổi
    //   - SettingNotifier.provider: Provider của SettingScreen (setting_provider.dart line 28-30)
    //   - .isTopVideoEnabled: Field bool trong SettingState (setting_provider.dart line 26)
    // UI sẽ rebuild khi SettingState.isTopVideoEnabled thay đổi
    final isTopVideoEnabled =
        ref.watch(SettingNotifier.provider).isTopVideoEnabled;

    // ✅ ref.listen(): Lắng nghe state changes để thực hiện side effects (KHÔNG rebuild UI)
    // Dùng để react khi state thay đổi: show snackbar, navigate, play sound, v.v.
    if (!_isListenerRegistered) {
      _isListenerRegistered = true;
      // ref.listen<SettingState>(SettingNotifier.provider, callback):
      //   - ref.listen(): Lắng nghe state changes
      //   - <SettingState>: Type của state (từ setting_provider.dart)
      //   - SettingNotifier.provider: Provider cần listen
      //   - (prev, next): Previous state và Next state
      ref.listen<SettingState>(SettingNotifier.provider, (prev, next) {
        // Khi isTopVideoEnabled đổi từ false → true
        if (prev != null &&
            prev.isTopVideoEnabled == false &&
            next.isTopVideoEnabled == true) {
          // ✅ Side effect: Reset _localDismissed để hiện lại video
          if (mounted) setState(() => _localDismissed = false);
        }
      });
    }

    return Stack(
      children: [
        AppLayout(
          isLoggedIn: false,
          isClose: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.of(context).devicePixelRatio > 1.3
                  ? 1.3
                  : MediaQuery.of(context).devicePixelRatio;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        SizedBox(height: getHeightSize(50)),
                        AppText(
                          i18n(Lang.COMMON_SPORTS_VISION_MEASUREMENT),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 56 / scale,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Spacer(),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  AppTextField(
                                    // ✅ controller: TextEditingController từ HomeProvider
                                    // read.userId:
                                    //   - read: Instance HomeNotifier (đã khai báo ở trên)
                                    //   - .userId: Getter trong HomeNotifier (home_provider.dart line 58)
                                    //   - Return: _userId (TextEditingController ở line 56)
                                    controller: read.userId,
                                    textAlign: TextAlign.center,
                                    maxLength: 11,
                                    placeholder: "ID入力欄",
                                    readOnly: true,
                                    onTap: () async {
                                      // ✅ Local action: Play sound
                                      await _audioPlayer.stop();
                                      await _audioPlayer.play(
                                        AssetSource('sounds/clickkeyboard.mp3'),
                                      );
                                      // ✅ Gọi method showCustomBoard từ HomeProvider
                                      // read.showCustomBoard(context, 1, read.userId):
                                      //   - read: Instance HomeNotifier
                                      //   - .showCustomBoard(): Method ở home_provider.dart line 171-189
                                      //   - context: BuildContext hiện tại
                                      //   - 1: type (loại keyboard)
                                      //   - read.userId: TextEditingController để update value
                                      read.showCustomBoard(
                                          context, 1, read.userId);
                                    },
                                    enabledBorderSide: AppColors.CL_Color_11,
                                    placeholderStyle: TextStyle(
                                      fontSize: 24 / scale,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.CL_Color_11,
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: getSize(16),
                                      vertical: getSize(28),
                                    ),
                                  ),
                                  SizedBox(height: getHeightSize(50)),
                                  AppButton(
                                    text: 'ログイン',
                                    borderRadius: 25,
                                    backgroundColor: AppColors.CL_Color_2,
                                    onPressed: () {
                                      // ✅ Gọi method checkErrorUser từ HomeProvider
                                      // read.checkErrorUser(context):
                                      //   - read: Instance HomeNotifier
                                      //   - .checkErrorUser(): Method ở home_provider.dart line 119-137
                                      //   - Validate: isEmpty? > 11 chars? exists DB?
                                      //   - Show error dialog hoặc navigate to SignIn
                                      read.checkErrorUser(context);

                                      // ✅ Gọi method handleLogin từ HomeProvider
                                      // read.handleLogin(context, read.userId.text):
                                      //   - read: Instance HomeNotifier
                                      //   - .handleLogin(): Method ở home_provider.dart line 180-182
                                      //   - Save userId vào SharedPrefs
                                      //   - read.userId.text: Lấy text từ TextEditingController
                                      read.handleLogin(
                                          context, read.userId.text);
                                    },
                                  ),
                                  SizedBox(height: getHeightSize(50)),
                                  AppButton(
                                    text: '新規登録',
                                    borderRadius: 25,
                                    backgroundColor: AppColors.CL_Color_3,
                                    onPressed: () =>
                                        context.go(AppRoutePath.signUp),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  AppButton(
                                    text: '登録なしで測定',
                                    borderRadius: 25,
                                    backgroundColor: AppColors.CL_Color_4,
                                    onPressed: () {
                                      // ✅ Gọi method checkGroupIsSet từ HomeProvider
                                      // read.checkGroupIsSet(context):
                                      //   - read: Instance HomeNotifier
                                      //   - .checkGroupIsSet(): Method ở home_provider.dart line 165-178
                                      //   - Check: có setting targets chưa? có group 1,2 chưa?
                                      //   - Show error hoặc navigate to InstructTest (notLogin mode)
                                      read.checkGroupIsSet(context);

                                      // ✅ Clear userId trong SharedPrefs (guest mode)
                                      SharedPrefs.saveUserId('');
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppButton(
                            text: '練習\nモード',
                            width: getWidthSize(140),
                            height: getHeightSize(100),
                            borderRadius: 30,
                            backgroundColor: AppColors.CL_Color_11,
                            onPressed: () {
                              context.go(
                                '${AppRoutePath.instructTest}/${StartMode.test.value}',
                              );
                              SharedPrefs.saveUserId('');
                            },
                          ),
                          Container(
                            padding: const EdgeInsets.only(top: 40.0),
                            child: AppText(
                              i18n("Ver.2.0.1"),
                              style: TextStyle(
                                fontWeight: FontWeight.w200,
                                fontSize: 32 / scale,
                                color: AppColors.CL_Color_10,
                              ),
                            ),
                          ),
                          AppButton(
                            text: '設定',
                            width: getWidthSize(160),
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
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        // ✅ Conditional rendering: Hiện video overlay nếu
        // - isTopVideoEnabled == true (từ SettingProvider state)
        // - _localDismissed == false (user chưa đóng video)
        if (isTopVideoEnabled && !_localDismissed)
          TopVideoOverlay(
            onClose: () {
              // ✅ Khi user đóng video, update local state
              setState(() {
                _localDismissed = true;
              });
            },
          ),
      ],
    );
  }

  @override
  void dispose() {
    // ✅ Cleanup khi Screen bị destroy
    // Dispose AudioPlayer (local resource của Screen)
    try {
      _audioPlayer.dispose();
    } catch (_) {}

    // Reset listener flag
    _isListenerRegistered = false;
    super.dispose();

    // ⚠️ LUU Ý: KHÔNG cần dispose _userId (TextEditingController)
    // Vì _userId được quản lý bởi HomeProvider
    // HomeProvider sẽ tự dispose trong home_provider.dart line 70-73
  }
}
