import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreditsAppBar extends StatefulWidget implements PreferredSizeWidget {
  const CreditsAppBar({super.key});
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<CreditsAppBar> createState() => _CreditsAppBarState();
}

class _CreditsAppBarState extends State<CreditsAppBar> {
  int? _lastMinutes;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return AppBar(title: const Text('Kredit: –'));

    final doc = FirebaseFirestore.instance.doc('users/$uid/credits/default');

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: doc.snapshots(),
      builder: (context, snap) {
        final minutes = (snap.data?.data()?['minutes'] as num?)?.toInt() ?? 0;

        if (_lastMinutes != null && minutes > _lastMinutes!) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Tack för ditt köp! +${minutes - _lastMinutes!} min (totalt $minutes)')),
          );
        }
        _lastMinutes = minutes;

        return AppBar(title: Text('Kredit: ${minutes}m'));
      },
    );
  }
}


