import 'package:flutter/material.dart';
import 'package:artifix_app/screens/guest/guest_home_screen.dart';
import 'package:artifix_app/screens/handyman/handyman_home_screen.dart';

class HomeToggleScreen extends StatefulWidget {
  const HomeToggleScreen({super.key});

  @override
  State<HomeToggleScreen> createState() => _HomeToggleScreenState();
}

class _HomeToggleScreenState extends State<HomeToggleScreen> {
  bool isHandyman = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isHandyman ? 'Hantverkarevy' : 'Gästsida'),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => isHandyman = !isHandyman);
            },
            child: Text(
              isHandyman ? 'Visa gäst' : 'Visa hantverkare',
              style: const TextStyle(color: Colors.white),
            ),
          )
        ],
      ),
      body: isHandyman ? const HandymanHomeScreen() : const GuestHomeScreen(),
    );
  }
}
