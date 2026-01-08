// Project: Sport Vision

import 'dart:async';

import 'package:sport_vision/src/screens/start/start_provider.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/utils/constants.dart';
import 'package:audioplayers/audioplayers.dart';

class StartScreen extends ConsumerStatefulWidget {
  const StartScreen({
    required this.mode,
    Key? key,
  }) : super(key: key);

  final StartMode mode;

  @override
  ConsumerState<StartScreen> createState() => _StartState();
}

class _StartState extends ConsumerState<StartScreen> {
  final _provider = StartNotifier.provider;
  int countdownValue = 3;
  final AudioPlayer _audioPlayer = AudioPlayer();
  StreamSubscription<Duration>? _positionSubscription;

  @override
  void initState() {
    super.initState();
    ref.read(_provider.notifier).init(widget.mode);
    _audioPlayer.setVolume(1.0);
    _initAudioAndStartCountdown();
  }

  Future<void> _initAudioAndStartCountdown() async {
    await _audioPlayer.setSource(AssetSource('sounds/countdown.mp3'));
    _positionSubscription = _audioPlayer.onPositionChanged.listen((Duration position) {
      double secondsElapsed = position.inMilliseconds / 1000.0;
      int newCountdown = (3 - secondsElapsed).ceil();
      if (newCountdown < 0) newCountdown = 0;
      if (newCountdown != countdownValue) {
        setState(() {
          countdownValue = newCountdown;
        });
      }
      if (newCountdown == 0) {
        _positionSubscription?.cancel();
        final read = ref.read(_provider.notifier);
        read.startTimer();
      }
    });
    await _audioPlayer.resume();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _audioPlayer.stop();
    super.dispose();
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
    Size screenSize = MediaQuery.of(context).size;
    double screenHeight = screenSize.height;
    double screenWidth = screenSize.width;
    double paddingBotTop = (screenHeight - (((screenWidth - 120) / 49) * 25)) / 2;
    final watch = ref.watch(_provider);
    final read = ref.read(_provider.notifier);

    if (countdownValue == 0) {
      read.startTimer();
    }

    return LayoutBuilder(builder: (context, constraints)
    {
      final scale = MediaQuery
          .of(context)
          .devicePixelRatio;
      return Stack(
        children: [
          if (countdownValue > 0)
            Container(
              color: AppColors.CL_808080,
              width: double.infinity,
              height: double.infinity,
              child: Padding(
                padding: EdgeInsets.only(left: 60,
                    right: 60,
                    top: paddingBotTop,
                    bottom: paddingBotTop),
                child: Column(
                  children: [
                    Expanded(
                      child: _buildBody(context, scale),
                    ),
                  ],
                ),
              ),
            ),
          if (countdownValue == 0)
            Container(
              color: AppColors.CL_808080,
              width: double.infinity,
              height: double.infinity,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 60,
                  right: 60,
                  top: paddingBotTop,
                  bottom: paddingBotTop,
                ),
                child: watch.listTarget.length > watch.currentIndex
                    ? _buildBodyGridView(context, scale) : const SizedBox(),
              ),

            ),
          _buildCloseButton(context),
        ],
      );
    });
  }

  Widget _buildBody(BuildContext context, scale) {
    return Scaffold(
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 150 / scale,
              height: 150 / scale,
              child: TweenAnimationBuilder(
                key: ValueKey(countdownValue),
                tween: Tween(begin: 1.0, end: 0.0),
                duration: const Duration(seconds: 1),
                builder: (context, value, child) {
                  return CircularProgressIndicator(
                      value: value,
                      strokeWidth: 15 / scale,
                      valueColor: AlwaysStoppedAnimation(Colors.blue[300]),
                      backgroundColor: Colors.white,
                  );
                },
              ),
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$countdownValue',
                  style: TextStyle(
                    fontSize: 80 / scale,
                    fontWeight: FontWeight.bold,
                    foreground: Paint()
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 12
                      ..color = Colors.grey[300]!,
                    height: -0.2,
                  ),
                ),
                Text(
                  '$countdownValue',
                  style: TextStyle(
                    fontSize: 80 / scale,
                    fontWeight: FontWeight.bold,
                    foreground: Paint()
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 10
                      ..color = Colors.white,
                    height: -0.2,
                  ),
                ),
                Text(
                  '$countdownValue',
                  style: TextStyle(
                    fontSize: 80 / scale,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                    height: -0.2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    final read = ref.read(_provider.notifier);
    return Positioned(
      top: 10,
      left: 10,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () {
            _audioPlayer.stop();
            read.handleClose(context);
          },
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.close,
              color: Colors.red,
              size: 25,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBodyGridView(BuildContext context, scale) {
    final read = ref.read(_provider.notifier);
    final watch = ref.watch(_provider);
    final position = watch.listTarget[watch.currentIndex!].position;
    final img = watch.settingSquare ? 'assets/icons/square_target.png' : 'assets/icons/round_target.png';
    double radius = watch.settingSquare ? 8 / scale : 20;
    double contrast = watch.listTarget[watch.currentIndex!].contrast / 100;
    return Focus(
      canRequestFocus: false,
      child: Container(
        color: Colors.white,
        child: RepaintBoundary(
          child: GridView.builder(
            shrinkWrap: true,
            clipBehavior: Clip.hardEdge,
            padding: const EdgeInsets.all(0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 49,
              crossAxisSpacing: 0,
              mainAxisSpacing: 0,
            ),
            itemCount: 49 * 25,
            itemBuilder: (context, index) {
              if (index == position) {
                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onPanDown: (_) async {
                      await _audioPlayer.stop();
                      await _audioPlayer.play(AssetSource('sounds/targetclicked.wav'));
                      if (watch.listTarget.length - 1 == watch.currentIndex) {
                        Future.delayed(const Duration(milliseconds: 300), () {
                          read.handleClickTarget(context);
                        });
                      } else {
                        read.handleClickTarget(context);
                      }
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(radius),
                      child: Opacity(
                        opacity:contrast,
                        child: Image.asset(
                          img,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                );
              } else {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    read.touchCount();
                  },
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: Colors.transparent,
                  ),
                );
              }
            },
          ),
        ),
      )
    );
  }
}
