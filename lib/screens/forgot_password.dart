// This file is kept for backward compatibility.
// The app no longer uses a login flow — contacts are stored locally.
import 'package:flutter/material.dart';

class forgot_password extends StatelessWidget {
  const forgot_password({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Not used in this version')),
    );
  }
}
