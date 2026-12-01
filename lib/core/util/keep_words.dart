import 'package:flutter/widgets.dart';

/// Flutter는 한글을 글자(음절) 단위로도 줄바꿈해서 "확인 중"이 "확 / 인 중"처럼
/// 쪼개진다. 단어 안의 글자 사이에 Word Joiner(U+2060)를 넣어 띄어쓰기에서만
/// 줄이 바뀌게 한다. (U+2060은 화면에 보이지 않는다.)
String keepWords(String text) =>
    text.split(' ').map((word) => word.characters.join('\u2060')).join(' ');
