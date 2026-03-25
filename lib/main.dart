import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialiser sqflite_common_ffi pour Linux et Windows desktop
  if (!kIsWeb && (Platform.isLinux || Platform.isWindows)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(
    const ProviderScope(
      child: BurkinaQuizApp(),
    ),
  );
}
