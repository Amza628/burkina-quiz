import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/database_helper.dart';

class LangueNotifier extends StateNotifier<String> {
  LangueNotifier() : super('fr') {
    _chargerLangue();
  }

  Future<void> _chargerLangue() async {
    final val = await DatabaseHelper.instance.getSetting('langue');
    state = val ?? 'fr';
  }

  Future<void> changerLangue(String langue) async {
    await DatabaseHelper.instance.setSetting('langue', langue);
    state = langue;
  }
}

final langueProvider = StateNotifierProvider<LangueNotifier, String>(
  (ref) => LangueNotifier(),
);
