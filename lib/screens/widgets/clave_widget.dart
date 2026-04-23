import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

final class ClaveWidget extends StatelessWidget {
  const ClaveWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final Uri url = Uri.parse('https://www.clave.pe');
        if (!await launchUrl(url)) {
          throw Exception('Could not launch URL');
        }
      },
      child: const Text(
        'by clave.pe',
        style: TextStyle(
          color: Colors.blue,
          // Removemos decoration: TextDecoration.underline,
          fontSize: 12,
        ),
      ),
    );
  }
}