import 'package:advisor_app/consttants.dart';
import 'package:flutter/material.dart';

class TwoSideRoundedButton extends StatelessWidget {
  final String text;
  final double radius; // 'radious' yerine 'radius' düzeltildi
  final VoidCallback press; // 'Function' yerine 'VoidCallback' kullanıldı

  const TwoSideRoundedButton({
    super.key, // En modern ve doğru Key kullanımı
    required this.text, // 'text' parametresi artık zorunlu
    this.radius = 29, // 'radius' parametresinin varsayılan değeri var
    required this.press, // 'press' parametresi artık zorunlu ve doğru tipte
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: press,
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: kBlackColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(radius),
            bottomRight: Radius.circular(radius),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
