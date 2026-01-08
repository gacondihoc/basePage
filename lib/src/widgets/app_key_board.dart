import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/widgets/app_button.dart';

class CustomVirtualKeyboard extends StatefulWidget {
  final Function(BuildContext, String, bool)? saveResultGuest;
  final String? score;
  final int? rankToday;
  final String? rankAll;

  const CustomVirtualKeyboard({
    Key? key,
    this.saveResultGuest,
    this.score,
    this.rankToday,
    this.rankAll
  }) : super(key: key);

  @override
  CustomVirtualKeyboardState createState() => CustomVirtualKeyboardState();
}

class CustomVirtualKeyboardState extends State<CustomVirtualKeyboard> {
  bool isHiragana = true;
  String score = "12";
  TextEditingController nameController = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();

  void _addCharacter(String char) {
    if (nameController.text.length < 10) {
      setState(() {
        nameController.text = nameController.text + char;
        nameController.selection = TextSelection.fromPosition(
          TextPosition(offset: nameController.text.length),
        );
      });
    }
  }

  Future<void> _deleteLastCharacter() async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
    if (nameController.text.isNotEmpty) {
      setState(() {
        nameController.text =
            nameController.text.substring(0, nameController.text.length - 1);
        nameController.selection = TextSelection.fromPosition(
          TextPosition(offset: nameController.text.length),
        );
      });
    }
  }

  void _toggleKeyboardType(bool toHiragana) {
    setState(() {
      isHiragana = toHiragana;
    });
  }

  @override
  Widget build(BuildContext context) {
    return
      LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.of(context).devicePixelRatio > 1.3 ? 1.3 : MediaQuery.of(context).devicePixelRatio;
          return Center(
            child: SizedBox(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 7,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.CL_Color_2,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(90),
                        ),
                        border: Border.all(
                          color: AppColors.CL_Color_6,
                          width: 4,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Expanded(
                            flex: 4,
                            child: Text(
                              "結果",
                              style: TextStyle(fontSize: 36 / scale, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              "${widget.score.toString()} 秒",
                              style: TextStyle(fontSize: 36 / scale, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                          // const SizedBox(height: 20),
                          Expanded(
                              child: Row(
                                children: [
                                  const Spacer(),
                                  Expanded(
                                    flex: 8,
                                    child: Container(
                                      height: getHeightSize(6),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 4,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Spacer()
                                ],
                              )
                          ),
                          Expanded(
                            flex: 6,
                            child: widget.rankToday! <= 5 ?  Text(
                              "本日のベスト５に入りました！",
                              style: TextStyle(fontSize: 28 / scale, fontWeight: FontWeight.bold, color: Colors.white),
                            ) : const SizedBox(),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              "名前を登録（10文字まで）",
                              style: TextStyle(fontSize: 18 / scale, color: Colors.white),
                            ),
                          ),
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Spacer(),
                                    Expanded(
                                      flex: 7,
                                      child:  Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: TextField(
                                          maxLength: 10,
                                          style: TextStyle(fontSize: 30 / scale),
                                          controller: nameController,
                                          readOnly: true,
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            counterText: "",
                                          ),
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                  ],
                                )
                              ],
                            ),
                          ),
                          const Spacer(),
                          Expanded(
                            flex: 3,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                const Spacer(),
                                Expanded(
                                  flex: 6,
                                  child: AppButton(
                                    text: 'とうろくする',
                                    backgroundColor: AppColors.CL_Color_4,
                                    textColor: Colors.white,
                                    fontSize: 24 / scale,
                                    borderColor: AppColors.CL_FFFFFF,
                                    borderRadius: 30,
                                    onPressed: () {
                                      widget.saveResultGuest!(context, nameController.text, false);
                                    },
                                  ),
                                ),
                                const Spacer(),
                                Expanded(
                                  flex: 6,
                                  child: AppButton(
                                    text: 'とうろくしない',
                                    backgroundColor: AppColors.CL_Color_6,
                                    textColor: Colors.white,
                                    fontSize: 24 / scale,
                                    borderColor: AppColors.CL_FFFFFF,
                                    borderRadius: 30,
                                    onPressed: () {
                                      widget.saveResultGuest!(context, nameController.text, true);
                                    },
                                  ),
                                ),
                                const Spacer(),
                              ],
                            ),
                          ),
                          const Spacer(
                            flex: 3,
                          )
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Expanded(
                    flex: 8,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: ElevatedButton(
                                onPressed: () async {
                                  await _audioPlayer.stop();
                                  await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
                                  _toggleKeyboardType(false);
                                },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: isHiragana
                                        ? AppColors.CL_Color_4
                                        : AppColors.CL_Color_2,
                                    elevation: isHiragana ? 2 : 8,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5.0),
                                      side: const BorderSide(
                                        color: AppColors.CL_Color_6,
                                        width: 2.0,
                                      ),
                                    )),
                                child: const Text('カタカナ', style: TextStyle(color: Colors.white)),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ElevatedButton(
                                onPressed: () async {
                                  await _audioPlayer.stop();
                                  await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
                                  _toggleKeyboardType(true);
                                },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: isHiragana
                                        ? AppColors.CL_Color_2
                                        : AppColors.CL_Color_4,
                                    elevation: isHiragana ? 8 : 2,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5.0),
                                      side: const BorderSide(
                                        color: AppColors.CL_Color_6,
                                        width: 2.0,
                                      ),
                                    )),
                                child: const Text('ひらがな', style: TextStyle(color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                        Expanded(
                          child: Center(
                            child: _buildJapaneseKeyboard(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
  }

  Future<void> _toggleHalfFullSize() async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));

    if (nameController.text.isEmpty) return;

    Map<String, String> fullToHalf = {
      'あ': 'ぁ', 'い': 'ぃ', 'う': 'ぅ', 'お': 'ぉ', 'え': 'ぇ',
      'わ': 'ゎ', 'つ': 'っ', 'や': 'ゃ', 'ゆ': 'ゅ', 'よ': 'ょ',
      'ア': 'ァ', 'イ': 'ィ', 'ウ': 'ゥ', 'オ': 'ォ', 'エ': 'ェ',
      'ワ': 'ヮ', 'ツ': 'ッ', 'ヤ': 'ャ', 'ユ': 'ュ', 'ヨ': 'ョ',
      'カ': 'ヵ', 'ケ': 'ヶ', 'へ': 'ㇸ', 'シ': 'ㇱ',
    };

    Map<String, String> halfToFull = {};
    fullToHalf.forEach((k, v) => halfToFull[v] = k);

    String lastChar = nameController.text.substring(nameController.text.length - 1);

    String newChar = lastChar;

    if (fullToHalf.containsKey(lastChar)) {
      newChar = fullToHalf[lastChar]!;
    } else {
      if (nameController.text.length >= 2) {
        String lastTwoChars = nameController.text.substring(nameController.text.length - 2);
        if (halfToFull.containsKey(lastTwoChars)) {
          setState(() {
            nameController.text = nameController.text.substring(0, nameController.text.length - 2) + halfToFull[lastTwoChars]!;
          });
          return;
        }
      }

      if (halfToFull.containsKey(lastChar)) {
        newChar = halfToFull[lastChar]!;
      }
    }

    if (newChar != lastChar) {
      setState(() {
        nameController.text = nameController.text.substring(0, nameController.text.length - 1) + newChar;
      });
    }
  }

  Future<void> _addMarch() async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
    if (nameController.text.isEmpty) return;

    Map<String, String> marMap = {
      'は': 'ぱ', 'ひ': 'ぴ', 'ふ': 'ぷ', 'へ': 'ぺ', 'ほ': 'ぽ',
      'ハ': 'パ', 'ヒ': 'ピ', 'フ': 'プ', 'ヘ': 'ペ', 'ホ': 'ポ',
      'ﾊ': 'ﾊﾟ', 'ﾋ': 'ﾋﾟ', 'ﾌ': 'ﾌﾟ', 'ﾍ': 'ﾍﾟ', 'ﾎ': 'ﾎﾟ',
      'ㇸ': 'ㇸ゜', 'ヵ': 'ヵ゜', 'ヶ': 'ヶ゜',

      'ぱ': 'は', 'ぴ': 'ひ', 'ぷ': 'ふ', 'ぺ': 'へ', 'ぽ': 'ほ',
      'パ': 'ハ', 'ピ': 'ヒ', 'プ': 'フ', 'ペ': 'ヘ', 'ポ': 'ホ',
      'ﾊﾟ': 'ﾊ', 'ﾋﾟ': 'ﾋ', 'ﾌﾟ': 'ﾌ', 'ﾍﾟ': 'ﾍ', 'ﾎﾟ': 'ﾎ',
      'ㇸ゜': 'ㇸ', 'ヵ゜' : 'ヵ', 'ヶ゜': 'ヶ'
    };

    String lastChar = nameController.text.substring(nameController.text.length - 1);

    if (marMap.containsKey(lastChar)) {
      setState(() {
        nameController.text = nameController.text.substring(0, nameController.text.length - 1) + marMap[lastChar]!;
      });
    }
  }

  Future<void> _addTenChar() async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
    if (nameController.text.isEmpty) return;

    Map<String, String> tenchMap = {
      'か': 'が', 'き': 'ぎ', 'く': 'ぐ', 'け': 'げ', 'こ': 'ご',
      'さ': 'ざ', 'し': 'じ', 'す': 'ず', 'せ': 'ぜ', 'そ': 'ぞ',
      'た': 'だ', 'ち': 'ぢ', 'つ': 'づ', 'て': 'で', 'と': 'ど',
      'は': 'ば', 'ひ': 'び', 'ふ': 'ぶ', 'へ': 'べ', 'ほ': 'ぼ',
      'ウ': 'ヴ', 'う': 'ゔ', 'ぅ': 'ゔ', 'ヵ': 'ヵ゛', 'ヶ': 'ヶ゛',
      'ㇱ': 'ㇱ゛',

      'カ': 'ガ', 'キ': 'ギ', 'ク': 'グ', 'ケ': 'ゲ', 'コ': 'ゴ',
      'サ': 'ザ', 'シ': 'ジ', 'ス': 'ズ', 'セ': 'ゼ', 'ソ': 'ゾ',
      'タ': 'ダ', 'チ': 'ヂ', 'ツ': 'ヅ', 'テ': 'デ', 'ト': 'ド',
      'ハ': 'バ', 'ヒ': 'ビ', 'フ': 'ブ', 'ヘ': 'ベ', 'ホ': 'ボ',

      'ｶ': 'ｶﾞ', 'ｷ': 'ｷﾞ', 'ｸ': 'ｸﾞ', 'ｹ': 'ｹﾞ', 'ｺ': 'ｺﾞ',
      'ｻ': 'ｻﾞ', 'ｼ': 'ｼﾞ', 'ｽ': 'ｽﾞ', 'ｾ': 'ｾﾞ', 'ｿ': 'ｿﾞ',
      'ﾀ': 'ﾀﾞ', 'ﾁ': 'ﾁﾞ', 'ﾂ': 'ﾂﾞ', 'ﾃ': 'ﾃﾞ', 'ﾄ': 'ﾄﾞ',
      'ﾊ': 'ﾊﾞ', 'ﾋ': 'ﾋﾞ', 'ﾌ': 'ﾌﾞ', 'ﾍ': 'ﾍﾞ', 'ﾎ': 'ﾎﾞ',

      'が': 'か', 'ぎ': 'き', 'ぐ': 'く', 'げ': 'け', 'ご': 'こ',
      'ざ': 'さ', 'じ': 'し', 'ず': 'す', 'ぜ': 'せ', 'ぞ': 'そ',
      'だ': 'た', 'ぢ': 'ち', 'づ': 'つ', 'で': 'て', 'ど': 'と',
      'ば': 'は', 'び': 'ひ', 'ぶ': 'ふ', 'べ': 'へ', 'ぼ': 'ほ',
      'ヴ': 'ウ', 'ゔ': 'う', 'ヵ゛': 'ヵ', 'ヶ゛': 'ヶ',
      'ㇱ゛': 'ㇱ',

      'ガ': 'カ', 'ギ': 'キ', 'グ': 'ク', 'ゲ': 'ケ', 'ゴ': 'コ',
      'ザ': 'サ', 'ジ': 'シ', 'ズ': 'ス', 'ゼ': 'セ', 'ゾ': 'ソ',
      'ダ': 'タ', 'ヂ': 'チ', 'ヅ': 'ツ', 'デ': 'テ', 'ド': 'ト',
      'バ': 'ハ', 'ビ': 'ヒ', 'ブ': 'フ', 'ベ': 'ヘ', 'ボ': 'ホ',

      'ｶﾞ': 'ｶ', 'ｷﾞ': 'ｷ', 'ｸﾞ': 'ｸ', 'ｹﾞ': 'ｹ', 'ｺﾞ': 'ｺ',
      'ｻﾞ': 'ｻ', 'ｼﾞ': 'ｼ', 'ｽﾞ': 'ｽ', 'ｾﾞ': 'ｾ', 'ｿﾞ': 'ｿ',
      'ﾀﾞ': 'ﾀ', 'ﾁﾞ': 'ﾁ', 'ﾂﾞ': 'ﾂ', 'ﾃﾞ': 'ﾃ', 'ﾄﾞ': 'ﾄ',
      'ﾊﾞ': 'ﾊ', 'ﾋﾞ': 'ﾋ', 'ﾌﾞ': 'ﾌ', 'ﾍﾞ': 'ﾍ', 'ﾎﾞ': 'ﾎ',
    };

    String lastChar = nameController.text.substring(nameController.text.length - 1);

    if (tenchMap.containsKey(lastChar)) {
      setState(() {
        nameController.text = nameController.text.substring(0, nameController.text.length - 1) + tenchMap[lastChar]!;
      });
    }
  }

  Widget _buildJapaneseKeyboard() {
    List<List<String>> hiraganaKeys = [
      ['わ', 'ら', 'や', 'ま', 'は', 'な', 'た', 'さ', 'か', 'あ'],
      ['を', 'り', 'ゆ', 'み', 'ひ', 'に', 'ち', 'し', 'き', 'い'],
      ['ん', 'る', 'よ', 'む', 'ふ', 'ぬ', 'つ', 'す', 'く', 'う'],
      ['ー', 'れ', '、', 'め', 'へ', 'ね', 'て', 'せ', 'け', 'え'],
      ['?', 'ろ', '。', 'も', 'ほ', 'の', 'と', 'そ', 'こ', 'お'],
      ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'],
    ];

    List<List<String>> katakanaKeys = [
      ['ワ', 'ラ', 'ヤ', 'マ', 'ハ', 'ナ', 'タ', 'サ', 'カ', 'ア'],
      ['ヲ', 'リ', 'ユ', 'ミ', 'ヒ', 'ニ', 'チ', 'シ', 'キ', 'イ'],
      ['ン', 'ル', 'ヨ', 'ム', 'フ', 'ヌ', 'ツ', 'ス', 'ク', 'ウ'],
      ['ー', 'レ', '、', 'メ', 'へ', 'ネ', 'テ', 'セ', 'ケ', 'エ'],
      ['?', 'ロ', '。', 'モ', 'ホ', 'ノ', 'ト', 'ソ', 'コ', 'オ'],
      ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'],
    ];

    List<List<String>> currentKeys = isHiragana ? hiraganaKeys : katakanaKeys;

    return LayoutBuilder(builder: (context, constraints) {
      final scale = MediaQuery.of(context).devicePixelRatio > 1.3 ? 1.3 : MediaQuery.of(context).devicePixelRatio;
      return Column(
        children: [
          Expanded(
            flex: 7,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 10,
                childAspectRatio: 1.5,
                crossAxisSpacing: 5,
                mainAxisSpacing: 5,
              ),
              itemCount: 60,
              itemBuilder: (context, index) {
                int row = index ~/ 10;
                int col = index % 10;

                if (row < currentKeys.length && col < currentKeys[row].length) {
                  return _buildKeyboardKey(currentKeys[row][col]);
                } else {
                  return const SizedBox.shrink();
                }
              },
            ),
          ),
          Expanded(
            child: Row(
                children: [
                  InkWell(
                    onTap: _deleteLastCharacter,
                    child: Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        color: AppColors.CL_Color_2,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: AppColors.CL_Color_6,
                          width: 2.0,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'けす',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20 / scale,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),

                  InkWell(
                    onTap: _toggleHalfFullSize,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.CL_Color_2,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: AppColors.CL_Color_6, width: 2),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/icons/full_half_size.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  InkWell(
                    onTap: _addMarch,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.CL_Color_2,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: AppColors.CL_Color_6, width: 2),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/icons/maru.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  InkWell(
                    onTap: _addTenChar,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.CL_Color_2,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: AppColors.CL_Color_6, width: 2),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/icons/tenten.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
            )
          )
        ],
      );
    });
  }

  Widget _buildKeyboardKey(String character) {
    return LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.of(context).devicePixelRatio > 1.3 ? 1.3 : MediaQuery.of(context).devicePixelRatio;
          return InkWell(
            onTap: () async {
              await _audioPlayer.stop();
              await _audioPlayer.play(AssetSource('sounds/clickkeyboard.mp3'));
              _addCharacter(character);
            },
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.CL_Color_3,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: AppColors.CL_Color_6,
                  width: 2.0,
                ),
              ),
              child: Center(
                child: Text(
                  character,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20 / scale,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }
    );
  }
}
