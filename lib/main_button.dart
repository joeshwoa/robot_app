import 'package:flutter/material.dart';

class MainAppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  const MainAppButton({super.key, required this.text, this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: Material(
        color: const Color(0xFF2C2948),
        borderRadius: BorderRadius.circular(32),
        elevation: 9,
        shadowColor: const Color(0x23000000),
        child: InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: loading ? null : onPressed,
          child: Center(
            child: loading
                ? const SizedBox(width:36,height:36)
                : Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
                fontSize: 21,
              ),
            ),
          ),
        ),
      ),
    );
  }
}