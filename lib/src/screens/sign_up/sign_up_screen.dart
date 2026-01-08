// Project: Sport Vision

import 'package:audioplayers/audioplayers.dart';
import 'package:sport_vision/src/screens/sign_up/sign_up_provider.dart';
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

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpState();
}

class _SignUpState extends ConsumerState<SignUpScreen> {
  final _provider = SignUpNotifier.provider;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    ref.read(_provider.notifier).init();
  }

  @override
  Widget build(BuildContext context) {
    final provider = ref.read(_provider.notifier);
    return AppLayout(
        isLoggedIn: false,
        child: LayoutBuilder(builder: (context, constraints) {
          final scale = MediaQuery.of(context).devicePixelRatio > 1.3 ? 1.3 : MediaQuery.of(context).devicePixelRatio;
          return Column(
            children: [
              const Spacer(),
              Expanded(
                flex: 4,
                child: Column(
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
                                      readOnly: true,
                                      onTap: () async {
                                        await _audioPlayer.stop();
                                        await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
                                        provider.showCustomBoard(
                                            context, 1, provider.userId);
                                      })),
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
                                      fontWeight: FontWeight.w700,
                                      fontSize: 24 / scale),
                                ),
                              ),
                              Expanded(
                                flex: 4,
                                child: AppTextField(
                                  controller: provider.dateController,
                                  textAlign: TextAlign.center,
                                  maxLength: 10,
                                  readOnly: true,
                                  onTap: () async {
                                    await _audioPlayer.stop();
                                    await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
                                    provider.showCustomBoard(
                                        context, 2, provider.dateController);
                                  },
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () async {
                                    await _audioPlayer.stop();
                                    await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
                                    provider.selectDate(context);
                                  },
                                  child: Image.asset(
                                    'assets/icons/calendar.png',
                                    height: 42 / scale,
                                    width: 42 / scale,
                                  ),
                                ),
                              )
                            ])),
                        const Spacer(
                          flex: 2,
                        ),
                      ],
                    )),
                  ],
                ),
              ),
              const Spacer(
                flex: 1,
              ),
              Expanded(
                flex: 5,
                child: Column(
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
                                      provider.showCustomBoard(context, 3,
                                          provider.rightSpherePower);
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
                                        provider.showCustomBoard(context, 3,
                                            provider.rightCylinderPower);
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
                                      provider.showCustomBoard(
                                          context, 4, provider.rightShaft);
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
                                      provider.showCustomBoard(context, 3,
                                          provider.rightContactLensPower);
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
                                      provider.showCustomBoard(
                                          context, 3, provider.leftSpherePower);
                                    }
                                ),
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
                                        provider.showCustomBoard(
                                            context, 3, provider.leftCylinderPower);
                                      }
                                  ),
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
                                      provider.showCustomBoard(
                                          context, 4, provider.leftShaft);
                                    }
                                ),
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
                                      provider.showCustomBoard(context, 3,
                                          provider.leftContactLensPower);
                                    }
                                ),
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
                ),
              ),
              const Spacer(),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppButton(
                          text: i18n(Lang.SIGN_UP_SAVE_REGISTRATION_DETAILS),
                          backgroundColor: AppColors.CL_Color_2,
                          width: getWidthSize(360),
                          borderRadius: 30,
                          onPressed: () async {
                            provider.createUser(context);
                          },
                        ),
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
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          AppButton(
                            text: i18n(Lang.SIGN_UP_BACK_TOP_PAGE),
                            width: getWidthSize(320),
                            backgroundColor: AppColors.CL_Color_5,
                            height: getHeightSize(60),
                            borderRadius: 20,
                            onPressed: () {
                              provider.checkBackHome(context);
                            },
                          )
                        ]
                    )
                ),
              ),
            ],
          );
        }));
  }
}
