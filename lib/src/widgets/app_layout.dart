// Project: Sport Vision
import 'package:sport_vision/src/services/local/shared_prefs.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/utils/supporting_files/i18n.dart';
import 'package:sport_vision/src/utils/supporting_files/lang.dart';
import 'package:sport_vision/src/widgets/app_button.dart';
import 'package:sport_vision/src/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

class AppLayout extends ConsumerStatefulWidget {
  const AppLayout({
    required this.child,
    this.title = '',
    this.isLoggedIn = true,
    this.isClose = false,
    this.onLogout,
    this.isLogo = true,
    super.key,
  });

  final String title;
  final Widget child;
  final bool isLoggedIn;
  final bool isClose;
  final VoidCallback? onLogout;
  final bool isLogo;

  @override
  ConsumerState<AppLayout> createState() => _AppLayoutState();
}

class _AppLayoutState extends ConsumerState<AppLayout> {
  String? _userId = '';

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final userId = await SharedPrefs.getUserId();
    setState(() {
      _userId = userId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: widget.key,
      body: SafeArea(
        child: _body(context),
      ),
    );
  }

  Widget _body(BuildContext context) {
    return Container(
      color: AppColors.CL_FFFFFF,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Appbar
              Container(
                color: AppColors.CL_EA6088,
                height: getHeightSize(85),
                padding: EdgeInsets.symmetric(horizontal: getSize(10)),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (widget.isLoggedIn)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AbsorbPointer(
                              absorbing: true,
                              child: AppButton(
                                text: i18n(Lang.COMMON_LOGGED_IN),
                                backgroundColor: AppColors.CL_Color_1,
                                height: getHeightSize(60),
                                borderRadius: 100,
                                sound: false,
                                textColor: AppColors.CL_000000,
                              ),
                            ),
                            const SizedBox(width: 16),
                            AppText(
                              'ID: ${_userId ?? ''}',
                              style: AppTheme.txtTheme.titleMedium?.copyWith(
                                color: AppColors.CL_FFFFFF,
                                fontWeight: FontWeight.bold,
                                fontSize: getSize(24)
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (widget.title.isNotEmpty)
                      Center(
                        child: AppText(
                          widget.title,
                          style: AppTheme.txtTheme.titleMedium?.copyWith(
                            color: AppColors.CL_FFFFFF,
                          ),
                          letterSpacing: 5,
                        ),
                      ),

                    if (widget.isLoggedIn)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppButton(
                              text: i18n(Lang.COMMON_LOGOUT),
                              backgroundColor: AppColors.CL_FFFFFF,
                              textColor: AppColors.CL_000000,
                              height: getHeightSize(60),
                              borderRadius: 100,
                              onPressed: widget.onLogout,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  SizedBox(
                    width: getWidthSize(56),
                    child: widget.isClose
                        ? IconButton(
                      icon: const Icon(Icons.close),
                      iconSize: getSize(36),
                      onPressed: () => windowManager.close(),
                    )
                        : null,
                  ),
                  const Spacer(),
                  if (widget.isLogo)
                    Image.asset(
                      'assets/icons/logo.png',
                      height: getHeightSize(60),
                      fit: BoxFit.cover,
                    ),
                  const Spacer(),
                  SizedBox(width: getWidthSize(56)),
                ],
              ),
              //body
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  alignment: Alignment.topLeft,
                  child: widget.child,
                ),
              ),
            ],
          );
        })
    );
  }
}
