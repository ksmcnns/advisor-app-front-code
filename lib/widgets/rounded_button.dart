import 'package:flutter/material.dart';

class RoundedButton extends StatelessWidget {
  final String text;
  final VoidCallback press; // 'Function' yerine 'VoidCallback' kullanıldı
  final double verticalPadding;
  final double horizontalPadding;
  final double fontSize;

  const RoundedButton({ // 'const' anahtar kelimesi eklendi
    super.key, // En modern ve doğru Key kullanımı
    required this.text, // 'text' parametresi artık zorunlu
    required this.press, // 'press' parametresi artık zorunlu ve doğru tipte
    this.verticalPadding = 16,
    this.horizontalPadding = 30,
    this.fontSize = 16,

  });


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: press,
      child: Container(
        width: double.infinity,
        alignment: Alignment.center,
        margin: EdgeInsets.symmetric(vertical: 16),
        padding:
        EdgeInsets.symmetric(vertical: verticalPadding, horizontal: horizontalPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              offset: Offset(0, 15),
              blurRadius: 30,
              color: Color(0xFF666666).withOpacity(.11),
            ),
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
