// Project: Sport Vision

import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/screens/sign_in/sign_in_provider.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/utils/supporting_files/i18n.dart';
import 'package:sport_vision/src/utils/supporting_files/lang.dart';
import 'package:sport_vision/src/widgets/app_button.dart';
import 'package:sport_vision/src/widgets/app_layout.dart';
import 'package:sport_vision/src/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/widgets/app_text_field.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInState();
}

class _SignInState extends ConsumerState<SignInScreen> {
  final _provider = SignInNotifier.provider;

  @override
  void initState() {
    super.initState();
    ref.read(_provider.notifier).init();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final extra = GoRouterState.of(context).extra;
      if (extra is Map<String, dynamic>) {
        final userId = extra['userId'];
        ref.read(_provider.notifier).initUser(userId);
        ref.read(_provider.notifier).restartStage();
      } else {
        ref.read(_provider.notifier).initUser(extra as String);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = ref.read(_provider.notifier);
    final watch = ref.watch(_provider);
    return AppLayout(
      title: !watch.isAccept && !watch.isStart && !watch.isLogout
          ? i18n(Lang.SCREEN_TITLE_MY_PAGE)
          : '',
      isLoggedIn: watch.isLogin,
      onLogout: () {
        provider.handleLogout();
      },
      child: LayoutBuilder(builder: (context, constraints) {
        return Column(
          children: !watch.isLogout
              ? !watch.isStart
                  ? [
                      const Spacer(),
                      Expanded(
                        flex: 4,
                        child: _buildAppInformationUser(context),
                      ),
                      const Spacer(
                        flex: 1,
                      ),
                      Expanded(
                        flex: 5,
                        child: _buildAppInformationEyes(context),
                      ),
                      const Spacer(),
                      Expanded(
                        flex: 3,
                        child: _buildAppLogin(context),
                      ),
                      const Spacer(
                        flex: 2,
                      ),
                    ]
                  : !watch.isAccept
                      ? [
                          const Spacer(),
                          Expanded(flex: 4, child: _buildAppSignUp(context)),
                          const Spacer(),
                          Expanded(child: _buildAppBackMyPage(context))
                        ]
                      : [
                          const Spacer(),
                          Expanded(
                              flex: 4,
                              child: _buildAppWearContactLenses(context, 1)),
                          Expanded(child: _buildAppComfirm(context, 1)),
                          const Spacer(),
                          Expanded(child: _buildAppBackMyPage(context))
                        ]
              : !watch.isCfLogout
                  ? [
                      const Spacer(),
                      Expanded(
                          flex: 4,
                          child: _buildAppWearContactLenses(context, 2)),
                      Expanded(child: _buildAppComfirm(context, 2)),
                      const Spacer(),
                      Expanded(child: _buildAppBackMyPage(context))
                    ]
                  : [
                      const Spacer(),
                      Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Spacer(),
                                  Expanded(
                                    flex: 2,
                                    child: Container(
                                        alignment: Alignment.center,
                                        child: AppText(
                                          i18n("ログアウトされました。"),
                                          style: AppTheme.txtTheme.titleLarge,
                                          textAlign: TextAlign.center,
                                        )),
                                  ),
                                  const Spacer()
                                ],
                              ),
                            ],
                          )),
                      _buildAppComfirmLogout(context),
                      const Spacer(
                        flex: 2,
                      ),
                    ],
        );
      }),
    );
  }

  Widget _buildAppInformationUser(BuildContext context) {
    final provider = ref.read(_provider.notifier);
    final watch = ref.watch(_provider);
    return LayoutBuilder(builder: (context, constraints) {
      final scale = MediaQuery.of(context).devicePixelRatio > 1.3 ? 1.3 : MediaQuery.of(context).devicePixelRatio;
      return Column(
        children: [
          Expanded(
              child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(
                flex: 2,
              ),
              Expanded(
                  flex: 3,
                  child: Row(children: [
                    Expanded(
                        flex: 2,
                        child: AppText(
                          i18n(Lang.MY_PAGE_ID),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 24 / scale,
                          ),
                        )),
                    Expanded(
                        flex: 4,
                        child: AppTextField(
                            controller: provider.userId,
                            textAlign: TextAlign.center,
                            maxLength: 11,
                            readOnly: true)),
                    const Spacer()
                  ])),
              const Spacer(
                flex: 2,
              )
            ],
          )),
          Expanded(
              child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(
                flex: 2,
              ),
              Expanded(
                  flex: 3,
                  child: Row(children: [
                    Expanded(
                      flex: 2,
                      child: AppText(
                        i18n(Lang.MY_PAGE_BIRTH_DATE),
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 24 / scale),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: AppTextField(
                        controller: provider.dateController,
                        textAlign: TextAlign.center,
                        maxLength: 10,
                        readOnly: true,
                        onTap: () {
                          watch.isLogin && !watch.isSave
                              ? provider.showCustomBoard(
                                  context, 2, provider.dateController)
                              : '';
                        },
                      ),
                    ),
                    Expanded(
                      child: watch.isLogin && !watch.isSave
                          ? InkWell(
                              onTap: () {
                                provider.selectDate(context);
                              },
                              child: Image.asset(
                                'assets/icons/calendar.png',
                                height: 42 / scale,
                                width: 42 / scale,
                              ),
                            )
                          : const SizedBox(),
                    )
                  ])),
              const Spacer(
                flex: 2,
              ),
            ],
          )),
        ],
      );
    });
  }

  Widget _buildAppInformationEyes(BuildContext context) {
    final provider = ref.read(_provider.notifier);
    final watch = ref.watch(_provider);
    return LayoutBuilder(builder: (context, constraints) {
      final scale = MediaQuery.of(context).devicePixelRatio > 1.3 ? 1.3 : MediaQuery.of(context).devicePixelRatio;
      return Column(
        children: [
        Expanded(
            child: Row(
          children: [
            const Spacer(
              flex: 6,
            ),
            Expanded(
              flex: 3,
              child: Container(
                alignment: Alignment.center,
                child: AppText(
                  i18n(Lang.SIGN_UP_SPHERE_POWER),
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 20 / scale),
                ),
              ),
            ),
            Expanded(
                flex: 3,
                child: Container(
                  alignment: Alignment.center,
                  child: AppText(
                    i18n(Lang.SIGN_UP_CYLINDER_POWER),
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 20 / scale),
                  ),
                )),
            Expanded(
                flex: 3,
                child: Container(
                  alignment: Alignment.center,
                  child: AppText(
                    i18n(Lang.SIGN_UP_SHAFT),
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 20 / scale),
                  ),
                )),
            Expanded(
                flex: 6,
                child: Container(
                  alignment: Alignment.center,
                  child: AppText(
                    i18n(Lang.SIGN_UP_CONTACT_LENS_POWER),
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 20 / scale),
                  ),
                )),
            const Spacer(
              flex: 3,
            )
          ],
        )),
        Expanded(
          child: Row(
            children: [
              const Spacer(
                flex: 4,
              ),
              Expanded(
                flex: 2,
                child: AppText(
                  i18n(Lang.SIGN_UP_RIGHT_EYE),
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 24 / scale),
                ),
              ),
              Expanded(
                flex: 3,
                child: Row(children: [
                  const Spacer(),
                  Expanded(
                    flex: 3,
                    child: AppTextField(
                        controller: provider.rightSpherePower,
                        textAlign: TextAlign.center,
                        readOnly: true,
                        onTap: () {
                          watch.isLogin && !watch.isSave
                              ? provider.showCustomBoard(
                                  context, 3, provider.rightSpherePower)
                              : '';
                        }),
                  ),
                  const Spacer(),
                ]),
              ),
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    const Spacer(),
                    Expanded(
                      flex: 3,
                      child: AppTextField(
                          controller: provider.rightCylinderPower,
                          textAlign: TextAlign.center,
                          readOnly: true,
                          onTap: () {
                            watch.isLogin && !watch.isSave
                                ? provider.showCustomBoard(
                                    context, 3, provider.rightCylinderPower)
                                : '';
                          }),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Row(children: [
                  const Spacer(),
                  Expanded(
                    flex: 3,
                    child: AppTextField(
                        controller: provider.rightShaft,
                        textAlign: TextAlign.center,
                        readOnly: true,
                        onTap: () {
                          watch.isLogin && !watch.isSave
                              ? provider.showCustomBoard(
                                  context, 4, provider.rightShaft)
                              : '';
                        }),
                  ),
                  const Spacer(),
                ]),
              ),
              Expanded(
                flex: 6,
                child: Row(children: [
                  const Spacer(),
                  Expanded(
                    child: AppTextField(
                        controller: provider.rightContactLensPower,
                        textAlign: TextAlign.center,
                        readOnly: true,
                        onTap: () {
                          watch.isLogin && !watch.isSave
                              ? provider.showCustomBoard(
                                  context, 3, provider.rightContactLensPower)
                              : '';
                        }),
                  ),
                  const Spacer(),
                ]),
              ),
              const Spacer(
                flex: 3,
              )
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              const Spacer(
                flex: 4,
              ),
              Expanded(
                flex: 2,
                child: AppText(
                  i18n(Lang.SIGN_UP_LEFT_EYE),
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 24 / scale),
                ),
              ),
              Expanded(
                flex: 3,
                child: Row(children: [
                  const Spacer(),
                  Expanded(
                    flex: 3,
                    child: AppTextField(
                        controller: provider.leftSpherePower,
                        textAlign: TextAlign.center,
                        readOnly: true,
                        onTap: () {
                          watch.isLogin && !watch.isSave
                              ? provider.showCustomBoard(
                                  context, 3, provider.leftSpherePower)
                              : '';
                        }),
                  ),
                  const Spacer(),
                ]),
              ),
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    const Spacer(),
                    Expanded(
                      flex: 3,
                      child: AppTextField(
                          controller: provider.leftCylinderPower,
                          textAlign: TextAlign.center,
                          readOnly: true,
                          onTap: () {
                            watch.isLogin && !watch.isSave
                                ? provider.showCustomBoard(
                                    context, 3, provider.leftCylinderPower)
                                : '';
                          }),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Row(children: [
                  const Spacer(),
                  Expanded(
                    flex: 3,
                    child: AppTextField(
                        controller: provider.leftShaft,
                        textAlign: TextAlign.center,
                        readOnly: true,
                        onTap: () {
                          watch.isLogin && !watch.isSave
                              ? provider.showCustomBoard(
                                  context, 4, provider.leftShaft)
                              : '';
                        }),
                  ),
                  const Spacer(),
                ]),
              ),
              Expanded(
                flex: 6,
                child: Row(children: [
                  const Spacer(),
                  Expanded(
                    child: AppTextField(
                        controller: provider.leftContactLensPower,
                        textAlign: TextAlign.center,
                        readOnly: true,
                        onTap: () {
                          watch.isLogin && !watch.isSave
                              ? provider.showCustomBoard(
                                  context, 3, provider.leftContactLensPower)
                              : '';
                        }),
                  ),
                  const Spacer(),
                ]),
              ),
              const Spacer(
                flex: 3,
              )
            ],
          ),
        ),
      ],
      );
    });
  }

  Widget _buildAppLogin(BuildContext context) {
    final provider = ref.read(_provider.notifier);
    final watch = ref.watch(_provider);
    return Column(
      mainAxisAlignment: !watch.isSave
          ? MainAxisAlignment.center
          : MainAxisAlignment.spaceEvenly,
      children: [
        !watch.isSave
            ? Row(
                children: [
                  const Spacer(
                    flex: 2,
                  ),
                  Expanded(
                    child: AppButton(
                      text: i18n(Lang.SIGN_UP_SAVE_REGISTRATION_DETAILS),
                      backgroundColor: AppColors.CL_Color_2,
                      borderRadius: 30,
                      onPressed: () async {
                        provider.editUser(context);
                      },
                    ),
                  ),
                  const Spacer(
                    flex: 2,
                  ),
                ],
              )
            : Row(
                children: [
                  const Spacer(
                    flex: 4,
                  ),
                  Expanded(
                      flex: 3,
                      child: AppButton(
                          text: i18n(Lang.SIGN_UP_CHANGE_REGISTRATION_DETAILS),
                          width: getWidthSize(260),
                          backgroundColor: AppColors.CL_FFFFFF,
                          height: getHeightSize(80),
                          borderRadius: 30,
                          borderColor: AppColors.CL_Color_4,
                          textColor: AppColors.CL_000000,
                          onPressed: () => {
                                setState(() {
                                  watch.isSave = false;
                                })
                              })),
                  const Spacer(),
                  Expanded(
                    flex: 3,
                    child: AppButton(
                      text: i18n(Lang.SIGN_UP_START),
                      width: getWidthSize(260),
                      backgroundColor: AppColors.CL_Color_4,
                      height: getHeightSize(80),
                      borderRadius: 30,
                      onPressed: () {
                        provider.checkGroupIsSet(context);
                      },
                    ),
                  ),
                  const Spacer(),
                  Expanded(
                    flex: 3,
                    child: AppButton(
                      text: i18n("過去結果表示"),
                      width: getWidthSize(260),
                      backgroundColor: AppColors.CL_Color_9,
                      height: getHeightSize(80),
                      borderColor: AppColors.CL_Color_6,
                      borderRadius: 30,
                      textColor: AppColors.CL_000000,
                      sound: false,
                      onPressed: () {
                        provider.checkTestEyes(context);
                      },
                    ),
                  ),
                  const Spacer(
                    flex: 4,
                  ),
                ],
              )
      ],
    );
  }

  Widget _buildAppSignUp(BuildContext context) {
    final provider = ref.read(_provider.notifier);
    final watch = ref.watch(_provider);
    return Column(
      children: [
        Expanded(
            child: Row(
          children: [
            const Spacer(),
            Expanded(
                flex: 2,
                child: Container(
                  alignment: Alignment.center,
                  child: AppText(
                    i18n(Lang.SIGN_UP_CORRECTION),
                    style: AppTheme.txtTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                )),
            const Spacer(),
          ],
        )),
        const Spacer(
          flex: 3,
        ),
        Expanded(
            child: Row(
          children: [
            const Spacer(
              flex: 3,
            ),
            Expanded(
              flex: 2,
              child: AppButton(
                text: i18n(Lang.SIGN_UP_NAKED_EYE),
                backgroundColor: AppColors.CL_FFFFFF,
                borderColor: AppColors.CL_Color_4,
                borderRadius: 30,
                textColor: AppColors.CL_000000,
                onPressed: () => {
                  provider.saveEyaCondition(0),
                  setState(() {
                    watch.typeEyes = 0;
                    watch.isAccept = true;
                  })
                },
              ),
            ),
            const Spacer(),
            Expanded(
              flex: 2,
              child: AppButton(
                  text: i18n(Lang.SIGN_UP_CONTACT_LENSES),
                  backgroundColor: AppColors.CL_Color_4,
                  borderRadius: 30,
                  onPressed: () => {
                        provider.saveEyaCondition(1),
                        setState(() {
                          watch.typeEyes = 1;
                          watch.isAccept = true;
                        })
                      }),
            ),
            const Spacer(
              flex: 3,
            ),
          ],
        )),
      ],
    );
  }

  Widget _buildAppWearContactLenses(BuildContext context, int type) {
    final watch = ref.watch(_provider);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppText(
              type == 1
                  ? watch.typeEyes == 0
                      ? i18n("裸眼で\nよろしいですか？")
                      : i18n("コンタクトレンズで\nよろしいですか？")
                  : i18n("ログアウトしますか？\n"),
              style: AppTheme.txtTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAppComfirm(BuildContext context, int type) {
    final provider = ref.read(_provider.notifier);
    final watch = ref.watch(_provider);
    return Column(
      children: [
        Row(
          children: [
            const Spacer(
              flex: 3,
            ),
            Expanded(
              flex: 2,
              child: AppButton(
                text: i18n(Lang.SIGN_UP_OK),
                backgroundColor: AppColors.CL_Color_3,
                borderRadius: 30,
                textColor: AppColors.CL_000000,
                sound: type == 2 ? true : false,
                onPressed: () {
                  provider.startTest(type, context);
                },
              ),
            ),
            const Spacer(),
            Expanded(
              flex: 2,
              child: AppButton(
                  text: type == 2 ? i18n("キャンセル") : i18n(Lang.SIGN_UP_NO),
                  backgroundColor: AppColors.CL_FFFFFF,
                  borderRadius: 30,
                  borderColor: AppColors.CL_000000,
                  textColor: AppColors.CL_000000,
                  onPressed: () => {
                        type == 1
                            ? setState(() {
                                watch.isAccept = false;
                              })
                            : setState(() {
                                watch.isLogout = false;
                              })
                      }),
            ),
            const Spacer(
              flex: 3,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAppBackMyPage(BuildContext context) {
    final provider = ref.read(_provider.notifier);
    return Align(
        alignment: Alignment.bottomCenter,
        child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
          AppButton(
            text: i18n(Lang.SIGN_UP_BACK_MY_PAGE),
            width: getWidthSize(300),
            backgroundColor: AppColors.CL_Color_6,
            height: getHeightSize(60),
            borderRadius: 20,
            textColor: AppColors.CL_000000,
            onPressed: () {
              provider.clearState();
            },
          )
        ]));
  }

  Widget _buildAppComfirmLogout(BuildContext context) {
    final provider = ref.read(_provider.notifier);
    return Column(
      children: [
        Row(
          children: [
            const Spacer(
              flex: 2,
            ),
            Expanded(
              child: AppButton(
                text: i18n("トップページへ戻る"),
                width: getWidthSize(300),
                backgroundColor: AppColors.CL_Color_5,
                height: getHeightSize(80),
                borderRadius: 30,
                onPressed: () {
                  context.go(AppRoutePath.home);
                  provider.clearState();
                },
              ),
            ),
            const Spacer(
              flex: 2,
            ),
          ],
        ),
      ],
    );
  }
}
