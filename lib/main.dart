import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'bridge_generated.dart/frb_generated.dart';
import 'features/notes/presentation/pages/notes_page.dart';

Future<void> main() async {
  // Đảm bảo Flutter bindings được khởi tạo trước
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo Rust bridge
  await RustLib.init();

  runApp(
    // Wrap app với ProviderScope để sử dụng Hooks Riverpod
    const ProviderScope(child: MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Rust Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const NotesPage(),
    );
  }
}
