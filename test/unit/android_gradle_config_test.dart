import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android app enables desugaring required by local notifications', () {
    final gradleFile = File('android/app/build.gradle.kts');
    final contents = gradleFile.readAsStringSync();

    expect(contents, contains('isCoreLibraryDesugaringEnabled = true'));
    expect(
      contents,
      contains('coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:'),
    );
  });
}
