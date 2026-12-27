# MediSync AI extraction endpoint contract

The Flutter app does not contain an AI provider key. Configure an HTTPS endpoint with:

```powershell
flutter run --dart-define=MEDISYNC_AI_ENDPOINT=https://your-domain.example/v1/prescription-extract
```

The endpoint receives `POST application/json`:

```json
{
  "schema_version": 1,
  "prescription_text": "Text extracted from the user's document",
  "instructions": "Extract only facts explicitly supported by the supplied prescription text. Do not infer or prescribe. Return null for missing fields and flag uncertainty."
}
```

Return `200 application/json` with this shape:

```json
{
  "medicines": [
    {
      "name": "Medicine name or null",
      "strength": "As written or null",
      "dosage": "As written or null",
      "times": ["08:00"],
      "duration_days": null,
      "food_instructions": null,
      "special_instructions": null,
      "source_quote": "Short supporting text from the source",
      "uncertain_fields": ["dosage"],
      "confidence": 0.0
    }
  ],
  "warnings": []
}
```

The backend must keep provider credentials server-side, validate request and response sizes, avoid storing or logging prescription text, rate-limit requests, and return only source-supported details. No user account is required by the client contract. Before connecting a public endpoint, add abuse controls that do not depend on account login.

The client uses AI output as an unverified suggestion. A user must compare every medicine and instruction with the original document before the schedule is activated.
