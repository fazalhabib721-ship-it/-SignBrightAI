# SignBrightAI — Flutter + Supabase + local ML
## Windows setup
1. Install Flutter SDK, Android Studio, Android SDK and Python 3 (only for the one-time Android patch and optional training). Run `flutter doctor`.
2. Create a Supabase project. Enable anonymous sign-ins in Authentication settings. Run `supabase/schema.sql` in SQL Editor. Copy the project URL and public anon/publishable key; never use a service-role key.
3. Open `SignBright_AI_Android_Studio` in a terminal. Run `SETUP_ANDROID.cmd` (PowerShell: ` .\SETUP_ANDROID.cmd`). This generates Android platform files and downloads the MediaPipe hand landmarker asset. Internet required. If download fails, supply a valid asset with `SETUP_ANDROID.cmd --model PATH`.
4. Run `flutter test` to check the local model fixture.
5. Connect Android phone with USB debugging, or start emulator. Run:
```
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_KEY
```
6. Tap Run recorded model demo on Home. Expected Hello. This performs actual local arithmetic on a held-out recording, not a canned prediction. It does not save history.
7. Live camera is deliberately gated until the original dataset's coordinate convention, handedness and sampling rate are verified. Compare known recordings against the native MediaPipe output. Then append `--dart-define=PSL_HAND_ORDER=left-right` or `right-left` to the run command as appropriate. The experimental capture collects 60 consecutive analyzed frames, with zeros for missing hands. It rejects confidence below 0.8 (provisional threshold). Test all signs with multiple people before claiming live accuracy.
8. Check Supabase Table Editor for recognition_history after successful live recognition. Test history isolation with two separate anonymous accounts. Check English/Urdu speech on a device with appropriate TTS voices.
## Training (optional)
In PakSign, install requirements.txt, open model_comparison.ipynb and run its cells. Existing notebook and results are retained from the uploaded project. Run `python export_mobile.py` after retraining to regenerate Flutter assets and parity report. Export supports the selected StandardScaler + Logistic Regression pipeline only; other winners require a new exporter.
## Verification
Python reproduction of mobile arithmetic matched all 459 held-out model labels. See PakSign/results/mobile_parity.json. Flutter/Dart SDK and live Supabase are unavailable in the build environment, so Android compilation, Dart test, camera and database integration are not verified. The application currently requires Supabase initialization at launch; local inference itself does not use a network service. No Python server is required.

## Updated reproducible ML workflow
Run from PakSign with Python 3.11 and requirements installed:
```
python train.py
python evaluate.py
python export_model.py
python -m unittest -v test_model
```
The notebook calls the same scripts and was executed. `prepare_data.py ORIGINAL_ARCHIVE.zip` is optional and regenerates the split; the cleaned dataset is included. `predict.py recording.npy` accepts a 60x126 recording. `preprocessing.py` and `feature_extraction.py` are shared. Logistic Regression is the supported mobile model even if a future experiment favors another algorithm.
## Supabase integration smoke test
Run the updated schema even if you previously configured Supabase. Launch Flutter with public credentials. Tap **Run demo and save to Supabase** on Home; expect Hello and a recorded_demo row in recognition_history. Open History and refresh; the source should be labeled Recorded demo. This is a real local inference on a recording, not a live camera test. Test a second account separately for RLS. No server is needed.
## Current test report
Six Python tests passed: split isolation, invalid input, all 25 class inputs, exported arithmetic parity, SQLite database contract, SQL vocabulary consistency. The SQLite test is not a Supabase security test. All 459 held-out labels agree with the Python model; 97.82% accuracy. See results/current_tests.txt and selected_metrics.json. Flutter SDK, Android device and live Supabase were unavailable; Dart compilation, live database and camera remain unverified. Camera gate is intentionally retained. Do not claim complete end-to-end verification.
