"""Apply SignBright source to a generated Flutter Android project."""
import argparse
import re
import shutil
import urllib.request
from pathlib import Path

MODEL_URL = ('https://storage.googleapis.com/mediapipe-models/'
             'hand_landmarker/hand_landmarker/float16/1/hand_landmarker.task')
DEPS = {
    'androidx.camera:camera-core': '1.4.2',
    'androidx.camera:camera-camera2': '1.4.2',
    'androidx.camera:camera-lifecycle': '1.4.2',
    'androidx.camera:camera-view': '1.4.2',
    'com.google.mediapipe:tasks-vision': '0.10.26.1',
}
SOURCE = Path(__file__).resolve().parent


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('project', type=Path)
    parser.add_argument('--model', type=Path, help='Local hand_landmarker.task file')
    args = parser.parse_args()
    project = args.project.resolve()
    android = project / 'android/app'
    manifest = android / 'src/main/AndroidManifest.xml'
    gradle = android / 'build.gradle.kts'
    activities = list((android / 'src/main/kotlin').rglob('MainActivity.kt'))
    if (not (project / 'pubspec.yaml').is_file() or not manifest.is_file()
            or not gradle.is_file() or len(activities) != 1):
        parser.error('Use your Flutter project folder after flutter create --platforms=android .')
    activity = activities[0]
    existing = activity.read_text(encoding='utf-8')
    match = re.search(r'^package\s+([\w.]+)', existing, re.M)
    if not match:
        parser.error('MainActivity.kt has no package declaration.')
    if 'class MainActivity : FlutterActivity()' not in existing and 'signbright/device' not in existing:
        parser.error('Custom MainActivity found. Merge the supplied Kotlin patch manually.')
    package = match[1]
    updated_manifest = manifest.read_text(encoding='utf-8')
    if 'android.permission.CAMERA' not in updated_manifest:
        updated_manifest = updated_manifest.replace(
            '<application', '<uses-permission android:name="android.permission.CAMERA" />\n    <application', 1)
    if 'android.intent.action.TTS_SERVICE' not in updated_manifest:
        service = '<intent><action android:name="android.intent.action.TTS_SERVICE" /></intent>'
        if '<queries>' in updated_manifest:
            updated_manifest = updated_manifest.replace('<queries>', '<queries>\n        ' + service, 1)
        else:
            updated_manifest = updated_manifest.replace(
                '</manifest>', '    <queries>\n        ' + service + '\n    </queries>\n</manifest>', 1)
    if 'android.permission.INTERNET' not in updated_manifest:
        updated_manifest = updated_manifest.replace(
            '<application', '<uses-permission android:name="android.permission.INTERNET" />\n    <application', 1)
    debug = android / 'src/debug/AndroidManifest.xml'
    debug_manifest = debug.read_text(encoding='utf-8') if debug.exists() else (
        '<manifest xmlns:android="http://schemas.android.com/apk/res/android"></manifest>'
    )
    if 'android:usesCleartextTraffic' not in debug_manifest:
        debug_manifest = debug_manifest.replace(
            '</manifest>', '    <application android:usesCleartextTraffic="true" />\n</manifest>', 1)
    updated_gradle = gradle.read_text(encoding='utf-8')
    updated_gradle = re.sub(r'minSdk\s*=\s*(flutter\.minSdkVersion|\d+)',
                            lambda m: 'minSdk = ' + str(max(24, int(m[1])) if m[1].isdigit() else 24),
                            updated_gradle, count=1)
    additions = [f'    implementation("{key}:{version}")'
                 for key, version in DEPS.items() if f'"{key}:' not in updated_gradle]
    if additions:
        if re.search(r'(?m)^dependencies\s*\{', updated_gradle):
            updated_gradle = re.sub(r'(?m)^dependencies\s*\{',
                'dependencies {\n' + '\n'.join(additions), updated_gradle, count=1)
        else:
            updated_gradle += '\ndependencies {\n' + '\n'.join(additions) + '\n}\n'

    model = android / 'src/main/assets/hand_landmarker.task'
    if args.model:
        model_bytes = args.model.read_bytes()
    elif model.exists():
        model_bytes = model.read_bytes()
    else:
        print('Downloading the Google Hand Landmarker asset...', flush=True)
        with urllib.request.urlopen(MODEL_URL, timeout=60) as response:
            model_bytes = response.read()
    if len(model_bytes) < 100_000 or b'PK\x03\x04' not in model_bytes[:4096]:
        parser.error('Model asset looks incomplete or invalid.')

    backup = project.parent / (project.name + '_before_signbright_patch')
    if not backup.exists():
        backup.mkdir()
        for original in [project / 'lib', project / 'pubspec.yaml', android]:
            target = backup / original.relative_to(project)
            target.parent.mkdir(parents=True, exist_ok=True)
            if original.is_dir():
                shutil.copytree(original, target, ignore=shutil.ignore_patterns('build'))
            else:
                shutil.copy2(original, target)

    if project != SOURCE:
        for folder in ['lib', 'assets', 'web']:
            shutil.copytree(SOURCE / folder, project / folder, dirs_exist_ok=True)
        shutil.copy2(SOURCE / 'pubspec.yaml', project / 'pubspec.yaml')
    for kotlin in (SOURCE / 'android_patch/kotlin').glob('*.kt'):
        contents = kotlin.read_text(encoding='utf-8').replace(
            'package com.example.signbright_ai_ui', f'package {package}', 1)
        (activity.parent / kotlin.name).write_text(contents, encoding='utf-8')
    manifest.write_text(updated_manifest, encoding='utf-8')
    debug.parent.mkdir(parents=True, exist_ok=True)
    debug.write_text(debug_manifest, encoding='utf-8')
    gradle.write_text(updated_gradle, encoding='utf-8')
    model.parent.mkdir(parents=True, exist_ok=True)
    model.write_bytes(model_bytes)
    print(f'Installed into {project}\nOriginal source backup: {backup}')
    print('In the project terminal run flutter pub get, then flutter run on Android.')


if __name__ == '__main__':
    main()
