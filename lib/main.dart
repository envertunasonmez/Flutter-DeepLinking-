import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_with_deeplinking/link/bloc/link_bloc.dart';
import 'package:flutter_with_deeplinking/link/bloc/link_event.dart';
import 'package:flutter_with_deeplinking/link/bloc/link_state.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show Platform;

void main() {
  runApp(
    BlocProvider(
      create: (_) => LinkBloc()..add(CheckDeepLink()),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Flutter Deep Link Demo', home: const HomePage());
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  /// Trendyol uygulamasını açar, yoksa mağaza açar
  Future<void> _openTrendyolApp() async {
    if (Platform.isAndroid) {
      // Önce deep link ile açmayı dene
      final trendyolUri = Uri.parse('ty://');
      bool launched = false;

      try {
        launched = await launchUrl(
          trendyolUri,
          mode: LaunchMode.externalApplication,
        );
      } catch (e) {
        launched = false;
      }

      // Eğer açılamazsa Play Store'a yönlendir
      if (!launched) {
        try {
          // Önce market:// protokolünü dene
          final marketUri = Uri.parse('market://details?id=trendyol.com');
          launched = await launchUrl(
            marketUri,
            mode: LaunchMode.externalApplication,
          );
        } catch (e) {
          // Market protokolü çalışmazsa web URL'sini kullan
          try {
            await launchUrl(
              Uri.parse(
                'https://play.google.com/store/apps/details?id=trendyol.com',
              ),
              mode: LaunchMode.externalApplication,
            );
          } catch (e) {
            print('Play Store açılamadı: $e');
          }
        }
      }
    } else if (Platform.isIOS) {
      final iosUri = Uri.parse('ty://');
      bool launched = false;

      try {
        launched = await launchUrl(
          iosUri,
          mode: LaunchMode.externalApplication,
        );
      } catch (e) {
        launched = false;
      }

      if (!launched) {
        try {
          await launchUrl(
            Uri.parse(
              'https://apps.apple.com/tr/app/trendyol-online-al%C4%B1%C5%9Fveri%C5%9F/id524362642',
            ),
            mode: LaunchMode.externalApplication,
          );
        } catch (e) {
          print('App Store açılamadı: $e');
        }
      }
    }
  }

  /// Deeplink geldiğinde açma
  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(
        Uri.parse("https://www.trendyol.com/"),
        mode: LaunchMode.externalApplication,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Deep Link Demo')),
      body: BlocListener<LinkBloc, LinkState>(
        listener: (context, state) {
          if (state is LinkOpenUrl) _openUrl(state.url);
        },
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Deep link bekleniyor...'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _openTrendyolApp,
                child: const Text('Trendyol\'u Aç'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
