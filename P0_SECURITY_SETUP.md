# P0 Security and Data Integrity Setup

This document records the deployment steps and limitations for the P0 work in `REMAINING_SRS_REQUIREMENTS.md`.

## Implemented in the repository

- `firestore.rules` defines authenticated ownership checks for users, pets, appointments, adoption requests, notifications, feedback, shelter listings, medical records, and store services.
- `storage.rules` restricts future Firebase Storage pet photo uploads to the owning user and validates image type and size. The current pet form uses ImgBB. Medical files are limited to authenticated veterinarians for writes and owners/veterinarians for reads.
- `firebase.json` points Firebase CLI at both rule files.
- Pet photos use ImgBB for the free Firebase plan and local web development, so Firebase Storage upload CORS is not involved in this flow. The ImgBB key remains a client-side secret risk and must be rotated or moved behind a proxy before production release.
- Adoption approval runs in a Firestore transaction. It verifies that the request and listing are still pending/available, approves one request, marks the listing adopted, and rejects remaining pending requests.
- Android cleartext traffic is disabled in `android/app/src/main/AndroidManifest.xml`.

## Required Firebase deployment

Run these commands from the Flutter project root after installing and authenticating the Firebase CLI:

```text
firebase login
firebase use pawfetcare
firebase deploy --only firestore:rules,storage
```

Before deployment, test the rules with the Firebase Emulator Suite. The repository currently has no emulator test suite, so deployment should not be treated as proof of correctness until the tests below exist.

## Required role provisioning

The rules use Firebase Auth custom claims:

- `role: "petOwner"`
- `role: "veterinarian"`
- `role: "petShelter"`
- `role: "petStore"`
- `admin: true` for administrators

Only `petOwner` profiles may be created directly by the client. Privileged roles must be assigned by a trusted administrator or backend process. Do not let a client choose its own privileged custom claim.

After a claim is assigned, the user must sign out and sign in again, or refresh the ID token, before the updated claim is available to Firestore rules.

## App Check

App Check cannot be fully enabled from this repository alone. Configure it in the Firebase Console:

1. Register the Android app with Play Integrity (or the development provider while testing).
2. Register the iOS app with DeviceCheck or App Attest.
3. Register web separately with reCAPTCHA Enterprise if web deployment is supported.
4. Run the app in metrics/monitoring mode first.
5. Confirm legitimate traffic, then enforce App Check for Firestore, Storage, and other supported services.
6. Keep debug tokens out of release builds.

The enforcement setting must be enabled only after the app has been updated to initialize App Check with the correct platform provider and the Firebase project has been verified on real devices.

## Backups and recovery

Backups are also Firebase project configuration, not a Dart-only setting. Configure:

1. A Google Cloud Storage bucket in the same or an approved region.
2. Scheduled Firestore exports for all application collections.
3. Bucket retention and lifecycle policies appropriate for health and adoption records.
4. Restricted IAM access for export and restore jobs.
5. A documented restore test and recovery owner.
6. Monitoring/alerts for failed scheduled exports.

Do not store credentials or service-account JSON files in this repository. Record the export schedule, retention period, region, and last successful restore test in the project delivery documentation.

## Remaining P0 validation

- Add Firebase Emulator tests for every Firestore collection and Storage path.
- Verify privileged users receive custom claims before testing shelter, vet, and store writes.
- Test an owner cannot read or modify another owner's pet, appointment, feedback, or notification.
- Test a non-shelter cannot create or modify shelter listings.
- Test two simultaneous adoption approvals result in only one approved request and one adopted listing.
- Test pet image upload rejects non-images and files over the configured size limit.
- Verify App Check and backups in Firebase Console and record the results.