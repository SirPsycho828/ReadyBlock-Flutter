import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/locale_provider.dart';

class ImAliveScreen extends StatelessWidget {
  const ImAliveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    return Scaffold(
      body: Center(child: Text(locale.t('imAlive.comingSoon'))),
    );
  }
}
