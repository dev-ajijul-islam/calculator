import 'package:flutter/material.dart';

class MyButton extends StatelessWidget {
  final String? text;
  final Color? color;
  final Color? bgColor;
  final Icon? icon;
  final VoidCallback onclick;


  const MyButton({
    super.key,
    this.text,
    required this.onclick,
    this.icon,
    this.color,
    this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor ?? (isDarkTheme ? Colors.grey.shade800 : Colors.grey.shade200),
        elevation: 0,
      ),
      onPressed: onclick,
      child:
      icon ??
          Text(text!, style: TextStyle(fontSize: text!.length > 1 ? 20 : 30, color: color ?? (isDarkTheme ? Colors.white : Colors.black87))),
    );
  }
}