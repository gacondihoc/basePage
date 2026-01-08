import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class TopVideoOverlay extends StatefulWidget {
  final VoidCallback onClose;

  const TopVideoOverlay({
    super.key,
    required this.onClose,
  });

  @override
  State<TopVideoOverlay> createState() => _TopVideoOverlayState();
}

class _TopVideoOverlayState extends State<TopVideoOverlay> {
  late final VideoPlayerController videoController;

  bool isInitialized = false;
  bool hasError = false;
  bool _isClosing = false; // guard để tránh đóng nhiều lần

  @override
  void initState() {
    super.initState();

    videoController = VideoPlayerController.asset('assets/video/WSKT9507.mp4');

    // Delay initialization to ensure the first frame is rendered and the UI stays responsive
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAndPlayVideo();
    });
  }

  Future<void> _initializeAndPlayVideo() async {
    try {
      // ✅ timeout để tránh treo màn hình
      await videoController.initialize().timeout(const Duration(seconds: 3));

      await videoController.setLooping(true);
      await videoController
          .setVolume(0.0); // video yêu cầu không tiếng thì để 0.0
      await videoController.play();

      if (!mounted) return;
      setState(() {
        isInitialized = true;
      });
    } catch (error) {
      // Nếu lỗi / timeout -> hiển thị fallback UI để người dùng tự đóng, và log để debug
      hasError = true;
      // ignore: avoid_print
      print('TopVideoOverlay: initialize error: $error');

      if (mounted) setState(() {});

      // Nếu user không bấm, tự động đóng sau 6 giây để tránh khóa UI lâu
      Future.delayed(const Duration(seconds: 6), () {
        if (mounted && !_isClosing) _handleClose();
      });
    }
  }

  Future<void> _handleClose() async {
    if (_isClosing) return;
    _isClosing = true;

    // Cố gắng tạm dừng video trước khi đóng để tránh trạng thái bất ổn
    try {
      if (videoController.value.isPlaying) {
        await videoController.pause();
      }
    } catch (_) {}

    if (mounted) widget.onClose();
  }

  @override
  void dispose() {
    // Ghi cờ để tránh hành động đóng lặp
    _isClosing = true;
    try {
      videoController.dispose();
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        children: [
          // Dark background that ignores pointers so underlying UI remains usable
          IgnorePointer(
            ignoring: true,
            child: Container(color: Colors.black.withOpacity(0.35)),
          ),

          // Center area (video or spinner). Also does not block pointer events.
          Center(
            child: isInitialized
                ? AspectRatio(
                    aspectRatio: videoController.value.aspectRatio,
                    child: VideoPlayer(videoController),
                  )
                : (hasError
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline,
                              color: Colors.white, size: 48),
                          const SizedBox(height: 12),
                          const Text('Không thể phát video',
                              style: TextStyle(color: Colors.white)),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _handleClose,
                            child: const Text('Đóng'),
                          )
                        ],
                      )
                    : const CircularProgressIndicator()),
          ),

          // Close button — ensure it receives pointers
          Positioned(
            top: 16,
            left: 16,
            child: IgnorePointer(
              ignoring: false,
              child: Material(
                color: Colors.white.withOpacity(0.9),
                shape: const CircleBorder(),
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _handleClose,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
