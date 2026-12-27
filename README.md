# MediSync [![Version](https://img.shields.io/badge/version-v1.0.0-lightgreen.svg)](./CHANGELOG.md)

MediSync is an Android medication management and reminder application developed using Flutter and Dart. It helps users manually organize medication instructions from their prescriptions, manage daily medication schedules, and track dose statuses through a simple and user-friendly interface.

## Features

- **Medication Management** – Add, edit, and remove medicine entries manually using prescription instructions.
- **Medication Scheduling** – Enter dosage, reminder times, start dates, optional duration, and additional notes.
- **Local Notifications** – Receive scheduled medication reminders directly on your Android device.
- **Daily Medication Schedule** – View scheduled medicines and their respective reminder times.
- **Dose Tracking** – Mark medication doses as Taken, Skipped, or Not confirmed.
- **Local Data Storage** – Store medication information and dose records directly on the device.
- **Offline Functionality** – Access medication records without requiring an internet connection.

The application starts with an empty medication list. Users can manually add their own medication instructions.

## Technologies Used

- **Flutter** – Framework for developing the Android application.
- **Dart** – Programming language used for application development.
- **Flutter Local Notifications** – Handles scheduled local medication reminders.
- **Timezone** – Manages timezone-aware medication reminder scheduling.
- **Local Storage** – Stores medication and dose records on the device.
- **Android SDK** – Tools and libraries for Android application development.

## How to Use

- **Step 1: Install the Application** – Download and install the MediSync APK on your Android device.
- **Step 2: Open the Application** – Launch MediSync from your device.
- **Step 3: Add Medication** – Manually enter medication details according to your prescription.
- **Step 4: Set Reminders** – Configure medication times, start dates, and optional duration.
- **Step 5: Allow Notifications** – Grant notification and required alarm permissions to receive scheduled reminders.
- **Step 6: Track Medication** – View your daily schedule and update the status of each dose.

## How to Run Locally

**Step 1: Clone the repository**

```bash
git clone https://github.com/premkrrajbhar/MediSync
```

**Step 2: Navigate to the project folder**

```bash
cd MediSync
```

**Step 3: Install Flutter dependencies**

```bash
flutter pub get
```

**Step 4: Connect an Android device**

Enable USB debugging on your Android device and connect it to your computer, or start an Android emulator.

**Step 5: Run the application**

```bash
flutter run
```

## Important Notes

- MediSync currently supports Android devices.
- Medication information is stored locally on the device.
- Scheduled reminders depend on notification permissions and Android alarm restrictions.
- The application does not replace professional medical advice or prescription instructions.
- Always verify medication names, dosages, and schedules against the original prescription.
- Keep your device data backed up appropriately. Uninstalling the application or clearing its data may remove locally stored records.

## Contributing

Contributions are welcome! If you have suggestions, improvements, or find any issues, feel free to open an issue or submit a pull request.

## License

This project is open-source software. Please refer to the [LICENSE](LICENSE) file for information about the permissions and conditions for using, modifying, and distributing the source code.

## Contact

For questions, suggestions, or feedback, feel free to reach out:

- **Email:** [premkumarrajbhar22@gmail.com](mailto:premkumarrajbhar22@gmail.com)
- **GitHub:** [premkrrajbhar](https://github.com/premkrrajbhar)