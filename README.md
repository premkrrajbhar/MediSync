# MediSync

MediSync is an Android Flutter app for manually organizing medication instructions from a prescription. It does not prescribe medication or infer missing instructions.

## Run on an Android device

1. Open this folder in VS Code or Android Studio.
2. Connect an Android phone with USB debugging enabled, or start an Android emulator.
3. From this folder, run:

   ```powershell
   flutter pub get
   flutter run
   ```

## Current features

- Add, edit, and remove medicine entries.
- Enter dose, reminder times, start date, optional duration, and notes from the prescription.
- View the day’s schedule and mark each dose Taken, Skipped, or Not confirmed.
- Save medicines and dose records locally on the device.
- Review profile and medication safety guidance.

The app starts with an empty medicine list. It does not contain sample or prefilled medication data.

## Not included yet

Prescription file selection, OCR, AI extraction, Firebase sync, authentication, and scheduled Android notifications are not implemented. Reminder times are shown in the app but do not trigger notifications yet.
