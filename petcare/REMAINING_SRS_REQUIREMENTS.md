# PawfectCare SRS Audit: Remaining Work

**Audit date:** 2026-08-27  
**Scope:** Flutter/Dart source, tests, Firebase files, Android/iOS/web platform configuration, dependencies, README, and generated plugin configuration.  
**Code changes made during this audit:** P0 security hardening and P1 mandatory workflow implementation were applied after the original audit. Items still marked partial/missing below remain outstanding.

## Executive Summary

The project has a working Flutter/Firebase foundation and several implemented workflows: email/password authentication, role-based client routing, owner pet creation/editing, appointment booking, vet medical-record entry, shelter listings and adoption requests, store service publishing, a local blog, profile editing for owners, feedback submission, Firestore offline persistence, and a local notification/inbox foundation.

The SRS is not fully complete. The most important remaining work is:

1. Add and test Firestore and Storage security rules, then enforce role ownership server-side.
2. Finish appointment lifecycle workflows, availability/conflict checks, and scheduled reminders.
3. Replace local-only notifications with Firebase Cloud Messaging and notify every affected participant.
4. Complete pet health data, vaccine/allergy records, due dates, and reminder scheduling.
5. Complete adoption consistency and status/notification workflows.
6. Decide and implement the intended store scope: catalogue only or full purchasing/order flow.
7. Add contact/location/maps functionality.
8. Add production platform configuration, release signing, privacy permissions, backups, and meaningful automated tests.

## Status Legend

- **Implemented:** A user-facing workflow exists and is connected to persistence or authentication.
- **Partial:** Some parts exist, but an SRS behavior, UI action, data field, or integration is missing.
- **Missing:** No implementation was found.
- **Configuration-dependent:** Source code alone cannot prove the requirement; Firebase Console, platform files, runtime devices, or deployment setup must be verified.
- **Risk:** The current implementation may expose data, produce inconsistent data, or mislead users.

## Requirement Matrix

### 1. Authentication and Users

| SRS requirement | Status | Remaining work |
|---|---|---|
| Register with email, password, phone, and role | Partial | Registration exists, but roles are self-selected. Add an approval process or server-side role assignment for veterinarian, shelter, and store accounts. |
| Login and logout | Implemented | Add broader tests for success, invalid credentials, disabled accounts, and network failures. |
| Password recovery by email | Implemented | Test Firebase email configuration and the complete UI flow on a device. |
| Change password | Partial | Reachable change-password screen now exists for all role dashboards. Add re-authentication before sensitive changes if Firebase requires recent login. |
| Email verification | Missing | Add verification email, verification state UI, and an account gate where required. |
| Account deletion | Missing | Add authenticated account deletion and a documented policy for deleting or retaining user-owned records. |
| Role-based redirection | Implemented client-side | Client routing exists, but it is not authorization. Add Firebase custom claims or secure Firestore rules and test unauthorized access. |

### 2. Pet Profiles

| SRS requirement | Status | Remaining work |
|---|---|---|
| Add and edit pet profiles | Implemented | Add validation tests and verify behavior with offline writes. |
| Delete existing pet | Partial | `deletePet()` exists, but no owner-facing delete action was found. Add confirmation, deletion UI, and cascading/retention behavior for health and appointment records. |
| Pet photo upload | Implemented for current free-plan setup / Risk | Image picking and ImgBB upload are used. Firebase Storage is not used by the pet form, avoiding its web CORS requirement. Rotate the embedded ImgBB key and move it behind a controlled proxy before production. Add Android/iOS permission testing. |
| Name, age, breed, species, gender, photo | Implemented | Add missing validation and clear handling for unknown/optional values. |
| Detailed pet information | Partial | Add weight, allergies, vaccination state, medications, microchip/emergency information, sterilization status, and other fields needed by health workflows. |
| View health status | Partial | A medical-record list exists, but there is no calculated health status, vaccine status, next due date, or alerts. |
| Owner data isolation | Configuration-dependent / Risk | Dart queries are owner-filtered, but no Firestore rules are in the repository. Add and test rules that prevent cross-user reads and writes. |

### 3. Health Tracking

| SRS requirement | Status | Remaining work |
|---|---|---|
| View complete medical history | Partial | History is displayed per pet, but records are minimal and have no edit/delete workflow or attachment support. |
| Add vaccination records | Implemented partially | Owner health form supports vaccination type/details, notes, and next due date. Provider, severity/status, and richer field validation remain. |
| Add deworming records | Implemented partially | Owner health form supports deworming type/details, notes, and next due date. Richer field validation remains. |
| Add allergy records | Implemented partially | Owner health form supports allergy type/details and notes. Reaction/severity/treatment fields remain. |
| Add diagnosis, treatment, prescriptions | Implemented partially | Vet completion stores diagnosis and prescription. Add treatment notes, medication details, dosage, duration, and attachments. |
| Upload X-rays/test reports | Missing | Add secured Firebase Storage upload, metadata, access control, and viewing/downloading UI. |
| Link record to appointment/vet | Partial | Records have pet and vet IDs but no appointment ID. Add referential linkage and transactional validation. |
| Auto-reminders before due date | Implemented partially | Due dates schedule local reminders three days before the date. Add server-side reminders, time-zone handling, permission UX, and preferences. |

### 4. Appointments

| SRS requirement | Status | Remaining work |
|---|---|---|
| Book appointment with listed veterinarian | Implemented | Add validation for past dates, operating hours, and unavailable providers. |
| Select pet, date/time, and reason | Implemented | Add notes/medical concerns field as requested by the SRS. |
| View upcoming, past, cancelled appointments | Partial | The list exists and status labels are shown. Add explicit tabs/filters and chronological sorting. |
| Vet confirms, reschedules, or rejects | Implemented partially | Vets can confirm/reject pending appointments and complete confirmed visits. Vet rescheduling and availability management remain. |
| Owner cancels or reschedules | Implemented partially | Owners can cancel or request a new date/time. Add confirmation dialogs, status history, and stronger reschedule validation. |
| Calendar view | Missing | Add calendar-based appointment display for owners and vets. |
| Availability slots | Missing | Add vet availability, working hours, blocked dates, holidays, and slot selection. |
| Conflict detection | Implemented partially | Service checks exact veterinarian/time conflicts before saving. Add transactional/server-side slot validation and working-hours rules. |
| Appointment reminders | Implemented partially | Local scheduled reminders are available for health due dates; appointment reminders still need scheduling. |
| Push and email reminders | Implemented partially | Firebase Messaging token/foreground/background client handling exists. Add trusted server sending and email delivery. |
| Admin booking statistics | Partial | Store statistics exist, but no central admin booking-volume/statistics workflow is present. |

### 5. Veterinarian Module

| SRS requirement | Status | Remaining work |
|---|---|---|
| Dashboard with assigned pets and today's appointments | Partial | Vet appointment dashboard exists; patient identity/details and assigned-pet views are limited. |
| Filter appointments by date, owner, or pet | Missing / Partial | Add filter controls and populate owner/pet display names rather than raw IDs. |
| Access medical history | Implemented partially | Vet can complete visits and view related data, but history navigation and permissions need strengthening. |
| Add treatment and prescriptions | Partial | Add structured treatment and prescription fields. |
| Upload medical files/images | Missing | Add secured Storage workflow. |
| Mark availability | Missing | Add availability management. |
| Confirm/reschedule appointments | Missing | Add explicit actions and state transitions. |
| Vet profile update | Missing | Existing vet profile is view-only; add edit profile and change-password UI. |

### 6. Shelter and Adoption

| SRS requirement | Status | Remaining work |
|---|---|---|
| Create adoption listing | Partial | Creation exists, but listing data only contains type, photo, shelter ID, ID, and adopted flag. Add age, gender, breed, description, temperament, health status, location, and contact details. |
| Edit/remove listing | Partial | Service methods exist, but verify every action is exposed in the shelter UI and protected by rules. |
| Upload listing photo | Partial | Current form uses a URL field. Add secure image upload and validation. |
| Public adoption gallery | Implemented | Add richer details, search/filter, and clear availability state. |
| Submit adoption request | Partial | Add duplicate-request prevention, applicant details, validation, and owner request history. |
| Shelter reviews requests | Partial | Approve/reject exists, but UI displays raw IDs and lacks applicant/pet detail. |
| Track request history/status | Partial | Shelter-side list exists; owner-side status/history screen is missing. |
| Approval consistency | Missing / Serious risk | Approval must atomically mark the listing adopted, prevent competing approvals, and update all related requests. Use a transaction/server validation. |
| Response notifications | Implemented | Shelter approval/rejection now creates a notification for the applicant. |
| Success stories | Missing | No persisted creation or gallery workflow was found in the current implementation. |
| Contact, volunteer, donation forms | Implemented partially | Shared form persists inquiries, volunteer sign-ups, and donation intent. Add shelter/admin inbox handling and status tracking. |
| Shelter profile update | Missing | Existing shelter profile is view-only. |

### 7. Store

| SRS requirement | Status | Remaining work |
|---|---|---|
| Browse items by category | Partial | Existing catalogue is based on store services; category filtering exists. Add product-specific fields and richer catalog data if products are required. |
| Search/filter/sort by price, popularity, and type | Partial | Name/category filtering exists. Add description search, price sorting, popularity/interest tracking, and type filters. |
| Product details with image, description, price | Partial | Description and price exist for services; image and product detail page are missing. |
| Wishlist | Missing | Add persistent wishlist model and UI. |
| External purchase link | Missing | Add validated external links and open-link tracking if this is the chosen purchasing model. |
| Checkout/purchase/order history | Missing | The SRS says purchase/access; decide whether checkout is in scope. If yes, add cart, order, payment, inventory, delivery, and order history. |
| Store service edit/delete | Partial | Service methods exist, but confirm edit/delete actions are visible and tested. |
| Store owner profile update | Missing | Add profile editing and password change. |
| Product/service reviews | Missing | Add only if included in the project scope; not explicitly mandatory in the SRS. |

### 8. Blog and Care Tips

| SRS requirement | Status | Remaining work |
|---|---|---|
| Read curated articles | Partial | Three hard-coded local articles are available. |
| Search by title/tag | Partial | Local title/tag filtering exists; content search and backend content are missing. |
| Filter by tags | Implemented locally | Add persisted/backend tags if content becomes remote. |
| Full post/detail page | Missing | Add article detail view with full content, author, date, and image support. |
| Bookmark/favorites | Missing | The bookmark icon is decorative. Add persistent favorites and a saved-articles screen. |
| Offline reading | Partial | Hard-coded articles work offline, but there is no explicit bookmark/download/cache management. |
| Admin/vet write/edit/publish/archive | Missing | Add Firestore article model, role-protected content management, draft/published/archive states, and moderation rules. |
| External sharing | Missing | Add share action and platform testing. |

### 9. Global Notifications

| SRS requirement | Status | Remaining work |
|---|---|---|
| Local notification channel | Implemented / Configuration-dependent | `awesome_notifications` is initialized and used for immediate and scheduled reminders. Verify Android/iOS runtime behavior. |
| Notification inbox | Implemented partially | Firestore inbox is user-scoped, but read/unread state and deletion/archive are missing. |
| Runtime permission | Partial | A permission method exists but is not invoked during onboarding/startup. Request permission at an appropriate user-controlled point. |
| Appointment reminders | Missing | Health due-date reminders are scheduled locally; appointment-specific reminders still need scheduling. |
| Vaccine reminders | Missing | No due-date source or scheduled vaccine reminder. |
| Blog updates | Missing | No backend publication event or notification sender. |
| Adoption campaigns | Missing | No campaign model or sender. |
| Push notifications | Implemented partially | `firebase_messaging` token registration and foreground/background client handling now exist. Add a trusted server sender and platform credentials. |
| Notify all affected users | Implemented partially | Booking, status changes, visit completion, and adoption decisions create participant inbox notifications. Add server-delivered push/email fan-out. |
| Email reminders | Missing | Add a trusted email delivery mechanism and opt-in/preferences. |
| Read/unread state | Missing | Add `isRead`, mark-read, and unread badge behavior. |

### 10. General Features

| SRS requirement | Status | Remaining work |
|---|---|---|
| Home page summary tiles and quick actions | Partial | Owner home exists. Review all role home/dashboard completeness and remove remaining misleading placeholder labels. |
| Search/filter by pet name, breed, medical requirement, blog keyword | Partial | Blog and store filtering exist. Add global/pet/medical search and breed filtering where required. |
| Contact Us inquiry form | Implemented partially | Inquiry, volunteer, and donation forms persist requests. Add support handling and status updates. |
| Google Maps vet/shelter locations | Missing | Add maps dependency, location model, permissions/API keys, map screen, directions, and platform configuration. |
| User profile view/update | Partial | Owner name/phone editing exists; shelter/store/vet profiles remain view-only. |
| Change password | Implemented partially | Reachable screen exists for all role dashboards. Add re-authentication for recent-login requirements. |
| Feedback suggestions/bug reports | Implemented partially | Owner feedback is saved to Firestore. Add all-role access, validation, admin review/status, and response handling. |

### 11. Offline Access

| SRS requirement | Status | Remaining work |
|---|---|---|
| Pet profiles available offline | Partial / Configuration-dependent | Firestore persistence is enabled, but offline cache behavior is not explicitly tested or communicated in the UI. |
| Blogs available offline | Partial | Hard-coded articles work offline; saved/bookmarked article behavior is missing. |
| Offline writes and synchronization | Configuration-dependent | Firestore may queue writes, but there is no sync status, retry UI, conflict policy, or offline test. |
| Offline indicator and error states | Missing | Add connection/cache status and understandable retry behavior. |

### 12. Security, Reliability, and Data Protection

| Requirement | Status | Remaining work |
|---|---|---|
| Firebase authentication | Implemented | Add verification, re-authentication for sensitive actions, account deletion, and tests. |
| Role-based access control | Missing server enforcement | Add Firestore rules/custom claims; client role routing alone is not security. |
| Firestore rules | Missing from repository | Add `firestore.rules`, deploy it, and test it with the Firebase Emulator. |
| Storage rules | Missing from repository | Add `storage.rules` and secure per-user/per-role file paths. |
| Data encryption/security | Configuration-dependent | Verify Firebase rules, Storage access, App Check, and production secrets. |
| App Check | Missing / Configuration-dependent | Enable and enforce Firebase App Check where supported. |
| Backup and recovery | Missing | Configure scheduled Firebase exports/backups, retention, restoration procedure, and documentation. |
| Secret management | Risk | Rotate the hard-coded ImgBB API key and remove client-side secrets. |
| Cleartext traffic | Risk | `android:usesCleartextTraffic="true"` is enabled; remove it unless a documented HTTP dependency is unavoidable. |
| Timestamp correctness | Risk | The model fallback uses `DateTime.now()` for missing/invalid timestamps, which can create false appointment, medical, or adoption dates. Prefer explicit null/error handling. |

### 13. Platform and Delivery Readiness

| Area | Status | Remaining work |
|---|---|---|
| Android Firebase setup | Present | Verify release build and Firebase services on a real device. |
| Android notification permission | Declared | Request runtime permission and test Android 13+ behavior. |
| Android photo permissions | Partial | Review Android version-specific picker/storage permissions. |
| iOS photo permissions | Missing / Configuration-dependent | Add and verify `NSPhotoLibraryUsageDescription` in `ios/Runner/Info.plist`. |
| iOS Firebase native setup | Configuration-dependent | Verify `GoogleService-Info.plist` and native Firebase configuration. |
| Web support | Partial | Validate image picker, notifications, Firestore persistence, and external links in a browser. |
| Linux support | Missing | `firebase_options.dart` explicitly rejects Linux. Either configure Linux or document it as unsupported. |
| Application identity | Partial | Replace `com.example.petcare` with production Android/iOS identifiers. |
| Release signing | Missing | Configure a real Android release keystore and iOS signing/provisioning. |
| Privacy/legal materials | Missing | Add privacy policy, data retention/permission explanations, and store submission metadata. |
| README | Missing | Replace the starter README with setup, Firebase configuration, roles, schema, test credentials, supported platforms, and known limitations. |
| SRS deliverables | Partial / Blocked | Still need project report, diagrams, database/schema documentation, test data, installation instructions, credentials, APK, and mandatory demonstration video. |

## Testing Gaps

Only one narrow widget test currently exists for local blog rendering. Add:

- Authentication unit/widget tests, including role routing and password recovery.
- Firestore service tests with mocks or the Firebase Emulator.
- Owner pet CRUD and validation tests.
- Appointment booking, state transition, cancellation, rescheduling, and conflict tests.
- Vet medical-record and permission tests.
- Shelter listing/adoption transaction and notification tests.
- Store filtering, sorting, wishlist, and purchase-flow tests if purchasing is included.
- Blog search, filtering, bookmarking, detail, and offline tests.
- Notification permission, inbox, read/unread, scheduling, and routing tests.
- Offline cache/write/sync tests.
- Firebase Rules Emulator tests for every collection and Storage path.
- Android, iOS, and web permission/runtime smoke tests.
- Accessibility and responsive-layout checks on small and large screens.

## Priority Plan

### P0: Security and data integrity

1. Add Firestore and Storage rules with authenticated ownership and role enforcement.
2. Remove/rotate the ImgBB key and choose a secure upload architecture.
3. Fix adoption approval with an atomic transaction and prevent duplicate approvals.
4. Remove cleartext traffic and define production Firebase/App Check settings.
5. Configure backups and document recovery.

### P1: Mandatory SRS behavior

1. Complete appointment approval, cancellation, rescheduling, availability, conflict checks, and reminders.
2. Add vaccination/deworming/allergy records and due-date reminders.
3. Add FCM push delivery and participant-specific notification events.
4. Add contact/inquiry and volunteer/donation forms.
5. Add owner adoption request history and approval/rejection notifications.
6. Add change-password UI for every applicable role.

### P2: Feature completeness

1. Complete store catalogue details, sorting, wishlist, and decide whether checkout is required.
2. Add blog backend/CMS, full article pages, bookmarks, and sharing.
3. Add success stories and richer shelter listing data.
4. Add maps/location features.
5. Add all-role profile editing and feedback administration.

### P3: Delivery and quality

1. Replace default identifiers and configure release signing.
2. Complete iOS/web/Linux platform decisions and permissions.
3. Replace the starter README with project documentation.
4. Build the automated test and emulator-rule test suite.
5. Produce the required APK, test data, installation instructions, credentials, report/diagrams, and mandatory demo video.

## Important Evidence Locations

- Application entry and role routing: `lib/main.dart`
- Authentication: `lib/services/auth_service.dart`
- Firestore persistence and queries: `lib/services/firestore_service.dart`
- Data models: `lib/models/pawfectcare_models.dart`
- Notifications: `lib/services/notification_service.dart`, `lib/screens/owner/notification_screen.dart`
- Owner features: `lib/screens/owner/`
- Vet features: `lib/screens/vet/`
- Shelter features: `lib/screens/shelter/`
- Store features: `lib/screens/store/`
- Platform setup: `android/`, `ios/`, `web/`, `windows/`, `macos/`, `linux/`
- Existing test: `test/widget_test.dart`
- Project documentation: `README.md`

## Audit Conclusion

PawfectCare is a functional prototype with a credible Flutter/Firebase base, not yet a complete SRS-compliant production submission. The biggest blockers are security-rule enforcement, complete lifecycle workflows, real background/push reminders, richer domain data, maps/contact features, platform release configuration, and test/deliverable evidence.
