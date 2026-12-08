import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data.dart';
import 'ui.dart';
import 'auth.dart';

void main() => runApp(const Root());

class Root extends StatelessWidget {
  const Root({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: st,
      builder: (c, _) {
        ThemeData th(Brightness b) {
          final base = ThemeData(useMaterial3: true, brightness: b, colorSchemeSeed: maroon);
          return base.copyWith(scaffoldBackgroundColor: b == Brightness.dark ? const Color(0xFF171011) : Colors.white);
        }

        return MaterialApp(
          title: 'Vetri Tamil Nadu',
          debugShowCheckedModeBanner: false,
          theme: th(Brightness.light),
          darkTheme: th(Brightness.dark),
          themeMode: st.dark ? ThemeMode.dark : ThemeMode.light,
          builder: (c, w) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: st.dark ? Brightness.light : Brightness.dark,
                  statusBarBrightness: st.dark ? Brightness.dark : Brightness.light,
                  systemNavigationBarColor: Colors.transparent,
                  systemNavigationBarIconBrightness: st.dark ? Brightness.light : Brightness.dark),
              child: MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(st.scale)), child: w!)),
          home: const LoginScreen(),
        );
      });
}
