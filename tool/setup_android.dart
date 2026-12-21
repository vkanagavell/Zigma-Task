// Run ONCE after `flutter create`:   dart run tool/setup_android.dart
//
// 1. adds the INTERNET permission (a release APK has none by default)
// 2. allows http:// (your XAMPP server has no https)
// 3. sets minSdk to 23 (needed by flutter_secure_storage)
import 'dart:io';

void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml');
  if (!manifest.existsSync()) {
    stderr.writeln('android/ folder not found. Run `flutter create .` first.');
    exit(1);
  }

  var xml = manifest.readAsStringSync();

  if (!xml.contains('android.permission.INTERNET')) {
    final open = RegExp(r'<manifest[^>]*>').firstMatch(xml);
    if (open != null) {
      xml = xml.replaceRange(
        open.end,
        open.end,
        '\n    <uses-permission android:name="android.permission.INTERNET"/>',
      );
    }
  }

  if (!xml.contains('usesCleartextTraffic')) {
    xml = xml.replaceFirst(
      '<application',
      '<application\n        android:usesCleartextTraffic="true"',
    );
  }
  manifest.writeAsStringSync(xml);
  stdout.writeln('AndroidManifest.xml: INTERNET + cleartext traffic OK');

  for (final name in ['build.gradle.kts', 'build.gradle']) {
    final f = File('android/app/$name');
    if (!f.existsSync()) continue;
    var g = f.readAsStringSync();
    final before = g;
    g = g.replaceAll(
      RegExp(r'minSdk\s*=\s*flutter\.minSdkVersion'),
      'minSdk = 23',
    );
    g = g.replaceAll(
      RegExp(r'minSdkVersion\s+flutter\.minSdkVersion'),
      'minSdkVersion 23',
    );
    g = g.replaceAll(
      RegExp(r'minSdkVersion\s*=\s*flutter\.minSdkVersion'),
      'minSdkVersion = 23',
    );
    if (g != before) {
      f.writeAsStringSync(g);
      stdout.writeln('$name: minSdk set to 23');
    } else {
      stdout.writeln('$name: minSdk unchanged (check it is 23 or higher)');
    }
  }
}
