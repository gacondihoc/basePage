import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/widgets/app_text_field.dart';

class CustomBoard extends StatefulWidget {
  final Function(String)? onOkPressed;
  final int? type;

  const CustomBoard({Key? key, this.onOkPressed, this.type}) : super(key: key);

  @override
  CustomBoardState createState() => CustomBoardState();
}

class CustomBoardState extends State<CustomBoard> {
  bool _isCapsLock = false;
  String _keyInput = '';
  final TextEditingController _controller = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> _toggleCapsLock() async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
    setState(() {
      _isCapsLock = !_isCapsLock;
    });
  }

  Future<void> _onKeyPressed(String key) async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
    if ((_keyInput.length >= 11 && widget.type == 1) ||
        (_keyInput.length >= 10 && widget.type == 2)) {
      return;
    }

    if (RegExp(r'^[a-zA-Z]$').hasMatch(key)) {
      key = _isCapsLock ? key.toUpperCase() : key.toLowerCase();
    }

    String newValue = _keyInput + key;

    if (widget.type == 1) {
      if (!RegExp(r'^[a-zA-Z0-9]$').hasMatch(key)) {
        return;
      }
    } else if (widget.type == 2) {
      if (!RegExp(r'^[0-9/]$').hasMatch(key)) {
        return;
      }
    } else if (widget.type == 3) {
      if (!RegExp(r'^[-+]?[0-9]*\.?[0-9]{0,2}$').hasMatch(newValue)) {
        return;
      }

      if (newValue.startsWith('0') &&
          newValue.length > 1 &&
          !newValue.startsWith('0.')) {
        return;
      }

      if (newValue.startsWith('+0') &&
          newValue.length > 2 &&
          !newValue.startsWith('+0.')) {
        return;
      }

      if (newValue.startsWith('-0') &&
          newValue.length > 2 &&
          !newValue.startsWith('-0.')) {
        return;
      }

      try {
        final num = double.parse(newValue);
        if (num > 99.99 || num < -99.99) {
          return;
        }
      } catch (e) {
        if (newValue != '-' && newValue != '' && newValue != '+') {
          return;
        }
      }
    } else if (widget.type == 4) {
      if (!RegExp(r'^\d+$').hasMatch(newValue)) {
        return;
      }

      if (newValue.startsWith('0') &&
          newValue.contains('.') &&
          newValue.length > 1) {
        return;
      }

      if (double.tryParse(newValue) != null) {
        final doubleValue = double.parse(newValue);
        if (doubleValue < 0 || doubleValue > 180) {
          return;
        }
      }

      if (newValue.startsWith('180') && newValue.length > 3) {
        return;
      }

      if (newValue.startsWith('0') &&
          !newValue.contains('.') &&
          newValue.length > 1) {
        return;
      }
    }

    setState(() {
      _keyInput = newValue;
      _controller.text = _keyInput;
    });
  }

  Future<void> _onBackspacePressed() async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
    if (_keyInput.isNotEmpty) {
      setState(() {
        _keyInput = _keyInput.substring(0, _keyInput.length - 1);
        _controller.text = _keyInput;
      });
    }
  }

  Future<void> _onOkPressed() async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
    if (widget.onOkPressed != null) {
      widget.onOkPressed!(_keyInput);
    }
  }

  Widget _buildKeyButton(
      String label, VoidCallback onPressed, double size, int type) {
    return Builder(builder: (ctx) {
      final scale = MediaQuery.of(ctx).devicePixelRatio > 1.3 ? 1.3 : MediaQuery.of(ctx).devicePixelRatio;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            fixedSize: Size(size / scale, 60 / scale),
            backgroundColor: type == 1 || type == 2
                ? AppColors.CL_Color_3
                : AppColors.CL_Color_12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: onPressed,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 20 / scale,
              color: AppColors.CL_Color_11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSpecialButton(String label, VoidCallback onPressed,
      {double width = 100, IconData? icon}) {
    return Builder(builder: (ctx)
    {
      final scale = MediaQuery.of(ctx).devicePixelRatio > 1.3 ? 1.3 : MediaQuery.of(ctx).devicePixelRatio;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            minimumSize: Size(width / scale, 60 / scale),
            backgroundColor: label == 'CapsLock'
                ? (_isCapsLock ? AppColors.CL_Color_5 : AppColors.CL_Color_2)
                : label == 'OK'
                ? AppColors.CL_Color_4
                : AppColors.CL_Color_6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: onPressed,
          child: icon != null
              ? Icon(
            icon,
            size: 28 / scale,
            color: AppColors.CL_Color_11,
          )
              : Text(
            label,
            style: TextStyle(
              fontSize: 18 / scale,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    });
  }

  Widget _buildAlphabetRow(List<String> letters) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: letters
          .map((letter) =>
              _buildKeyButton(letter, () => _onKeyPressed(letter), 80, 1))
          .toList(),
    );
  }

  Widget _buildNumberRow() {
    List<String> numbers = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: numbers
          .map((n) => _buildKeyButton(n, () => _onKeyPressed(n), 80, 2))
          .toList(),
    );
  }

  Widget _buildOperatorRow() {
    List<String> operators = ['-', '+', '.', '/'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: operators
          .map((op) => _buildKeyButton(op, () => _onKeyPressed(op), 120, 3))
          .toList(),
    );
  }

  Widget _buildSpecialRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSpecialButton('CapsLock', _toggleCapsLock),
        _buildSpecialButton('⌫', _onBackspacePressed),
        _buildSpecialButton('OK', _onOkPressed),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: AppColors.CL_Color_2,
            spreadRadius: 2,
            blurRadius: 5,
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: getWidthSize(500),
              child: AppTextField(
                textAlign: TextAlign.center,
                readOnly: true,
                controller: _controller,
                enabledBorderSide: AppColors.CL_Color_6,
              ),
            ),
            _buildOperatorRow(),
            _buildNumberRow(),
            _buildAlphabetRow(_isCapsLock
                ? ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P']
                : ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p']),
            _buildAlphabetRow(_isCapsLock
                ? ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L']
                : ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l']),
            _buildAlphabetRow(_isCapsLock
                ? ['Z', 'X', 'C', 'V', 'B', 'N', 'M']
                : ['z', 'x', 'c', 'v', 'b', 'n', 'm']),
            const SizedBox(height: 10),
            _buildSpecialRow(),
          ],
        ),
      ),
    );
  }
}

void showCustomBoard(BuildContext context, TextEditingController key) {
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
              onOkPressed: (value) {
                key.text = value;
                Navigator.pop(ctx);
              },
            ),
          ),
        ),
      );
    },
  );
}
