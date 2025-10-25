# Flutter Deep Linking Demo 🚀

Flutter ile deep linking (derin bağlantı) ve external app launching (harici uygulama açma) örneği. Bu proje, uygulamanızın dışarıdan gelen linkleri yakalamasını ve diğer uygulamaları (örn: Trendyol) açmasını gösterir.

## 🎯 Özellikler

- ✅ Deep link ile uygulama açma (Cold Start)
- ✅ Uygulama açıkken link yakalama (Hot Start)
- ✅ Harici uygulama açma (Trendyol örneği)
- ✅ Uygulama yüklü değilse App Store/Play Store'a yönlendirme
- ✅ BLoC pattern ile state management
- ✅ iOS ve Android cross-platform desteği

## 📦 Kullanılan Paketler
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_bloc: ^8.1.3
  url_launcher: ^6.2.1
  app_links: ^3.5.0
  android_intent_plus: ^4.0.3
```

## 🔧 Kurulum

### 1. Projeyi klonlayın
```bash
git clone <repo-url>
cd flutter_with_deeplinking
```

### 2. Bağımlılıkları yükleyin
```bash
flutter pub get
```

### 3. Platform yapılandırması

#### Android Yapılandırması

**AndroidManifest.xml** dosyasını düzenleyin (`android/app/src/main/AndroidManifest.xml`):
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    
    <!-- Queries - Android 11+ için gerekli -->
    <queries>
        <!-- Trendyol uygulaması -->
        <package android:name="trendyol.com" />
        
        <!-- Deep link scheme -->
        <intent>
            <action android:name="android.intent.action.VIEW" />
            <data android:scheme="ty" />
        </intent>
        
        <!-- Play Store -->
        <intent>
            <action android:name="android.intent.action.VIEW" />
            <data android:scheme="market" />
        </intent>
    </queries>

    <application>
        <activity
            android:name=".MainActivity"
            android:launchMode="singleTop">
            
            <!-- Deep Link Intent Filter -->
            <intent-filter android:autoVerify="true">
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                
                <!-- Kendi deep link scheme'iniz -->
                <data
                    android:scheme="myapp"
                    android:host="demo" />
            </intent-filter>
            
            <!-- Universal Link (App Links) -->
            <intent-filter android:autoVerify="true">
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                
                <data
                    android:scheme="https"
                    android:host="yourdomain.com"
                    android:pathPrefix="/app" />
            </intent-filter>
        </activity>
    </application>
</manifest>
```

#### iOS Yapılandırması

**Info.plist** dosyasını düzenleyin (`ios/Runner/Info.plist`):
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLName</key>
        <string>com.yourcompany.app</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>myapp</string>
        </array>
    </dict>
</array>

<!-- Universal Links için -->
<key>com.apple.developer.associated-domains</key>
<array>
    <string>applinks:yourdomain.com</string>
</array>

<!-- External app queries için -->
<key>LSApplicationQueriesSchemes</key>
<array>
    <string>ty</string>
    <string>itms-apps</string>
</array>
```

## 🏗️ Proje Yapısı
```
lib/
├── main.dart                 # Ana uygulama dosyası
└── link/
    └── bloc/
        ├── link_bloc.dart    # BLoC logic
        ├── link_event.dart   # Events
        └── link_state.dart   # States
```

## 💡 Kullanım

### Deep Link Örnekleri

Uygulamanızı test etmek için:

**Android ADB ile:**
```bash
adb shell am start -W -a android.intent.action.VIEW -d "myapp://demo/page1"
```

**iOS Simulator ile:**
```bash
xcrun simctl openurl booted "myapp://demo/page1"
```

**Web'den link:**
```html
<a href="myapp://demo/page1">Uygulamayı Aç</a>
```

### Harici Uygulama Açma

Kod içinde `_openTrendyolApp()` fonksiyonu örnek olarak Trendyol uygulamasını açar:
```dart
// Buton ile kullanım
ElevatedButton(
  onPressed: _openTrendyolApp,
  child: const Text('Trendyol\'u Aç'),
)
```

**Nasıl çalışır?**
1. Önce `ty://` deep link ile Trendyol'u açmaya çalışır
2. Uygulama yüklü değilse Play Store/App Store'a yönlendirir

## 🔍 BLoC Pattern Akışı
```
┌─────────────┐
│   UI Event  │ (Uygulama açılır)
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ CheckDeepLink│ (Event)
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  LinkBloc   │ (Deep link'i kontrol eder)
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ LinkOpenUrl │ (State - URL ile)
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  UI Listener│ (_openUrl fonksiyonu çalışır)
└─────────────┘
```

## 🧪 Test Senaryoları

### 1. Cold Start (Uygulama Kapalı)
- Link tıkla → Uygulama açılır → Link işlenir

### 2. Hot Start (Uygulama Açık)
- Link tıkla → Uygulama foreground'a gelir → Link işlenir

### 3. External App Launch
- Buton tıkla → Trendyol açılır veya Store'a gider

## ⚙️ Yapılandırma

Kendi uygulamanıza göre özelleştirmek için:

1. **Deep Link Scheme'ini değiştirin:**
   - `myapp://` yerine kendi scheme'inizi kullanın
   - AndroidManifest.xml ve Info.plist'te güncelleyin

2. **Farklı bir uygulamayı açın:**
```dart
Future<void> _openCustomApp() async {
  final appUri = Uri.parse('custom-scheme://');
  final storeUri = Uri.parse('market://details?id=com.example.app');
  
  bool launched = false;
  try {
    launched = await launchUrl(appUri, mode: LaunchMode.externalApplication);
  } catch (e) {
    launched = false;
  }
  
  if (!launched) {
    await launchUrl(storeUri, mode: LaunchMode.externalApplication);
  }
}
```

## 🐛 Yaygın Sorunlar

### "Item not found" hatası
- **Çözüm:** Doğru paket adını kullandığınızdan emin olun
- Play Store'da uygulamayı açın ve URL'deki `id=` parametresini kontrol edin

### Deep link çalışmıyor
- **Android:** `queries` tag'ini AndroidManifest.xml'e ekleyin
- **iOS:** `LSApplicationQueriesSchemes` dizisine scheme ekleyin

### External app açılmıyor
- `url_launcher` iznini `Info.plist` (iOS) ve `AndroidManifest.xml` (Android) dosyalarına ekleyin

## 📚 Kaynaklar

- [Flutter Deep Linking](https://docs.flutter.dev/ui/navigation/deep-linking)
- [url_launcher package](https://pub.dev/packages/url_launcher)
- [app_links package](https://pub.dev/packages/app_links)
- [flutter_bloc package](https://pub.dev/packages/flutter_bloc)

## 📝 Lisans

MIT License

## 🤝 Katkıda Bulunma

Pull request'ler memnuniyetle karşılanır. Büyük değişiklikler için önce bir issue açarak ne değiştirmek istediğinizi tartışın.

---

**Not:** Bu proje eğitim amaçlıdır. Production ortamında kullanmadan önce güvenlik ve hata yönetimi iyileştirmeleri yapın.