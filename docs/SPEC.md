# SPEC.md — Niscala mobile app

> **Audience:** coding agents working in this repository.
> **Scope:** the Flutter Android app only. The backend lives in a separate repository (`andinaufal120/niscala-api`) and owns all business rules and the API contract.
> **Status:** self-contained, together with `docs/ACCESSIBILITY.md`. Everything an agent needs to know about required app behaviour is in these two files. Do not look for requirements elsewhere.

Traceability IDs (`FR-xx`, `NFR-xx`, `UC-xx`, `TBD-x`, `U-x`) are stable keys shared with the project's requirements baseline (v1.1, 16-10-2026), the backend repository and Jira. Use them in commit messages and PR descriptions, never in source code or test names.

Blocks between `<!-- shared:begin -->` and `<!-- shared:end -->` are identical in the backend repository's `docs/SPEC.md`. Change them in both repositories together (see `CLAUDE.md`, "Shared sections").

---

## 1. Product

*Shared with niscala-api.*

<!-- shared:begin -->
Niscala ("Kelola Kost Tanpa Ribet") helps boarding-house (kos) owners and managers handle properties, rooms, tenants, rent payments and maintenance complaints in one Android app.

- Rent is paid **outside** the app (cash or bank transfer). The app records, verifies and tracks payment status. It never moves rent money.
- Two AI features set the product apart. Both are available only when the property owner has an active paid subscription (plan Basic or Pro):
    1. classification of maintenance complaints (category, urgency, suggested action);
    2. a natural-language summary of each tenant's payment pattern.
- Owners choose a plan: Gratis (1 property, 15 rooms, no AI), Basic (3 properties, unlimited rooms, AI) or Pro (unlimited properties, everything in Basic). Subscriptions are bought and renewed through Google Play Billing in the app; the backend verifies the purchase with Google.
- An AI failure never blocks saving data.
- Out of scope for v1.0: in-app rent payment, OAuth providers other than Google, iOS and web apps.
<!-- shared:end -->

## 2. Boundary of this repository

| The app does                                            | The backend does (not this repo)                                    |
|---------------------------------------------------------|---------------------------------------------------------------------|
| Render screens, forms, lists and states                 | Store data, enforce permissions                                     |
| Validate input before sending (format, required fields) | Re-validate everything; it is the authority                         |
| Show results the API returns                            | Compute billing dates, due dates, payment-pattern facts, risk flags |
| Show subscription-gated content as the API reports it   | Decide subscription gating (FR-25, NFR-15)                          |
| Show AI results or their pending/unavailable state      | Call Gemini, retries, fallback (FR-28)                              |
| Pick files, share links, display QR codes               | Generate bills (FR-31), invitations, notifications                  |

**Invariant:** the app never re-implements a backend rule. If a screen needs a value the API does not provide, that is a contract gap. Raise it in Plan mode; do not compute it locally.

## 3. Glossary

*Shared with niscala-api.*

<!-- shared:begin -->
Markdown docs use the format *Original term (English term)*. Code uses the English **code name** only.

| Term                                                | Code name                 | Meaning                                                                            |
|-----------------------------------------------------|---------------------------|------------------------------------------------------------------------------------|
| Niscala                                             | —                         | This product.                                                                      |
| Properti (Property)                                 | `Property`                | One kos location with rooms, owned by one Owner.                                   |
| Kamar (Room)                                        | `Room`                    | A rentable unit in a property. Occupancy is Terisi or Kosong.                      |
| Masa sewa (Lease)                                   | `Lease`                   | A tenant's occupancy of a room: start date, end date, rent, billing cycle, grace period. |
| Penyewa (Tenant)                                    | `Tenant`                  | A property's record of a person who rents a room; the person joins through an invitation link. One account may hold records at several properties, each with its own phone, occupation, emergency contacts and lease; the name and sign-in belong to the account.                        |
| Pemilik Kost (Owner)                                | `Owner`                   | User who owns one or more properties and holds the subscription.                   |
| Pengelola Kost (Manager)                            | `Manager`                 | Optional user assigned by an Owner to specific properties.                         |
| Admin (Admin)                                       | `Admin`                   | Internal user who manages all user accounts.                                       |
| Akun pengguna (User account)                        | `UserAccount`             | Any user's login identity: name, email, role and status. Admins manage all of them. |
| Manajemen kost (Management)                         | `management` (role group) | Owner and Manager together.                                                        |
| Rekening bank (Bank account)                        | `BankAccount`             | Optional per-property account for rent transfers: bank name, account number, account holder name. |
| Tarif dasar (Base rate)                             | `baseRate`                | A room's monthly price. Only pre-fills the rent of a new monthly lease.            |
| Tarif sewa (Rent)                                   | `rent`                    | The amount of one bill of a lease, per billing cycle. A change applies from the next bill onward. |
| Ukuran kamar (Room dimensions)                      | `lengthM`, `widthM`       | Optional, in metres. Area is length × width, for display only, never stored.       |
| Fasilitas (Facilities)                              | `facilities`              | Free-form tags on a room, normalized on save.                                      |
| Undangan (Invitation)                               | `Invitation`              | Lets a Tenant or Manager activate an account.                                      |
| Laporan keluhan (Complaint)                         | `Complaint`               | Free-text maintenance report from a Tenant.                                        |
| Klasifikasi AI (AI classification)                  | `ComplaintClassification` | Category, urgency and suggested action for a complaint, set by AI or by management (UC-36). |
| Tingkat urgensi menurut penyewa (Tenant-reported urgency) | `tenantUrgency` | Optional urgency entered by the author, separate from management and AI triage. |
| Catatan penanganan (Handling note)                  | `handlingNote`            | Note visible to the Tenant. Required when management resolves directly or reopens a complaint.                 |
| Tagihan sewa (Rent bill)                            | `RentBill`                | Rent owed for one billing period. Generated by the backend (FR-31).                |
| Pembayaran (Payment)                                | `Payment`                 | The payment record attached to a rent bill.                                        |
| Permintaan cicilan (Installment request)            | `InstallmentRequest`      | A Tenant's proposal to split a rent bill into scheduled payments.                  |
| Cicilan (Installment)                               | `Installment`             | An agreed amount and due date within the schedule for a rent bill.                 |
| Pembayaran cicilan (Installment payment)             | `InstallmentPayment`      | One off-platform transfer or cash payment credited toward an approved schedule.   |
| Siklus penagihan (Billing cycle)                    | `BillingCycle`            | Weekly, monthly, 3, 6 or 12 months. Default: monthly from the lease start date.    |
| Masa tenggang (Grace period)                        | `gracePeriodDays`         | Days after the bill date before a payment is late. Default: 0.                     |
| Jatuh tempo (Due date)                              | `dueDate`                 | Bill date + grace period. Computed by the backend.                                 |
| Ringkasan pola pembayaran (Payment-pattern summary) | `PaymentPatternSummary`   | AI-written sentence built from rule-computed payment facts.                        |
| Langganan (Subscription)                            | `Subscription`            | The Owner's paid plan that unlocks AI features and raises the property limit.     |
| Paket (Subscription plan)                           | `SubscriptionPlan`        | Gratis (`free`), Basic (`basic`) or Pro (`pro`): property and room limits, AI availability and prices. |
| Pesanan langganan (Subscription order)              | `SubscriptionOrder`       | One attempt to buy a paid plan through Google Play; tracks the purchase until it succeeds, fails or expires. |
| Sesi (Session)                                      | `Session`                 | One logged-in device of a user.                                                    |
| Notifikasi (Notification)                           | `Notification`            | In-app message about an event: bill, payment, complaint or account. Kept even when its push is off. |
| Pengaturan notifikasi (Notification settings)       | `NotificationSettings`    | Per-user push on/off switch per notification category.                             |
| Soft delete (Soft delete)                           | —                         | Marked inactive; history is kept.                                                  |
<!-- shared:end -->

UI copy is in **Indonesian**. Menu and button names in this spec are given as *Indonesian (English)*. The English is for understanding only and must not appear in the UI.

## 4. Roles and permissions

*Shared with niscala-api.*

<!-- shared:begin -->
`✓` allowed · `A` only on properties assigned to the Manager · `—` not allowed

| Capability                                                   | Tenant | Owner | Manager | Admin |
|--------------------------------------------------------------|:------:|:-----:|:-------:|:-----:|
| View own room, lease, payments, complaints                   |   ✓   |   —   |    —    |   —   |
| Submit complaint, upload transfer receipt                    |   ✓   |   —   |    —    |   —   |
| Edit or withdraw own new complaint                            |   ✓   |    —    |   —   |
| Add / edit / delete property                                 |   —    |  ✓   |    —    |   —   |
| View property                                                |   —    |  ✓   |    A    |   —   |
| Add / view / edit / delete room                              |   —    |  ✓   |    A    |   —   |
| Add / view / edit / delete tenant                            |   —    |  ✓   |    A    |   —   |
| Verify/reject receipts, record cash, change payment status   |   —    |  ✓   |    A    |   —   |
| Submit, replace or withdraw an installment request for own bill | ✓ | — | — | — |
| View installment requests and payment records               | Own | ✓ | A | — |
| Approve or decline installment requests                     | — | ✓ | A, unless restricted by the Owner | — |
| Change a Manager's installment review permission              | — | ✓ | — | — |
| Verify or reject installment receipts, record cash, void installment payments | — | ✓ | A | — |
| Occupancy dashboard, filter complaints, advance, resolve or reopen complaints, classify complaints manually |   —    |  ✓   |    A    |   —   |
| Payment status of all tenants, payment-pattern view          |   —    |  ✓   |    A    |   —   |
| Add / view / edit / delete managers                          |   —    |  ✓   |    —    |   —   |
| Choose and pay for a subscription                            |   —    |  ✓   |    —    |   —   |
| View / edit / delete any user account                        |   —    |   —   |    —    |  ✓   |
| View / end own sessions, change own password                 |   ✓   |  ✓   |    ✓    |  ✓   |
| Delete own account                                           |   ✓   |  ✓   |    ✓    |  —   |
| View own notifications, change own notification settings     |   ✓   |  ✓   |    ✓    |   —   |

Each role sees only the menus it is allowed to use. The backend enforces permissions; the app hides what a role cannot do.
<!-- shared:end -->

## 5. Status vocabularies

Show statuses with the same label, colour and icon on every screen.

*Shared with niscala-api.*

<!-- shared:begin -->
| Entity                           | Statuses — Indonesian label (English, `codeName`)                                                                                                                                                                     |
|----------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Room occupancy                   | Terisi (Occupied, `occupied`) · Kosong (Vacant, `vacant`)                                                                                                                                                             |
| Payment                          | Belum Bayar (Unpaid, `unpaid`) · Menunggu Verifikasi (Awaiting verification, `awaitingVerification`) · Lunas (Paid, `paid`) · Ditolak (Rejected, `rejected`)                                                          |
| Installment request              | Menunggu Keputusan (Pending, `pending`) · Disetujui (Approved, `approved`) · Ditolak (Declined, `declined`) · Ditarik (Withdrawn, `withdrawn`) · Ditutup (Closed, `closed`) |
| Installment payment              | Menunggu Verifikasi (Awaiting verification, `awaitingVerification`) · Tercatat (Recorded, `recorded`) · Ditolak (Rejected, `rejected`) · Dibatalkan (Voided, `voided`) |
| Payment method                   | Transfer (Bank transfer, `transfer`) · Tunai (Cash, `cash`)                                                                                                                                                           |
| Login method                     | Google (Google, `google`) · Kata sandi (Password, `password`)                                                                                                                                                         |
| Billing cycle                    | Mingguan (Weekly, `weekly`) · Bulanan (Monthly, `monthly`) · 3 Bulan (Quarterly, `quarterly`) · 6 Bulan (Semiannual, `semiannual`) · 12 Bulan (Annual, `annual`) |
| Complaint                        | Baru (New, `new_`) · Diproses (In progress, `inProgress`) · Selesai (Done, `done`) · Ditarik (Withdrawn, `withdrawnAt`) |
| Complaint classification         | Sedang Diklasifikasi (Classifying, `classifying`) · Menunggu Klasifikasi (Awaiting classification, `awaitingClassification`) · Belum Diklasifikasi (Not classified, `notClassified`) |
| Complaint urgency                | Rendah (Low, `low`) · Sedang (Medium, `medium`) · Tinggi (High, `high`) |
| Tenant account                   | Belum Diaktifkan (Not activated, `notActivated`) · Aktif (Active, `active`)                                                                                                                                           |
| Manager account                  | Belum Diaktifkan (Not activated, `notActivated`) · Aktif (Active, `active`)                                                                                                                                           |
| User account (Admin view)        | Aktif (Active, `active`) · Nonaktif (Suspended, `inactive`) · Dihapus (Deleted, `deleted`)                                                                                                                            |
| Subscription order / transaction | Menunggu Pembayaran (Awaiting payment, `awaitingPayment`) · Berhasil (Succeeded, `succeeded`) · Gagal (Failed, `failed`) · Kedaluwarsa (Expired, `expired`)                                                           |
| Subscription                     | Gratis (Free, `free`) · Aktif (Active, `active`) |
| Subscription plan                | Gratis (Free, `free`) · Basic (Basic, `basic`) · Pro (Pro, `pro`) |
| Subscription billing period      | Bulanan (Monthly, `monthly`) · Tahunan (Yearly, `yearly`) |

Management can move a complaint from *Baru (New)* to *Diproses (In progress)*, then to *Selesai (Done)*. Direct resolution from *Baru (New)* and reopening from *Selesai (Done)* to *Diproses (In progress)* require a handling note. A Tenant can withdraw their own *Baru (New)* complaint. *Ditarik (Withdrawn)* is terminal and is carried by `withdrawnAt` alongside the existing `done` wire status.

Classification state is separate from status. *Sedang Diklasifikasi* = the complaint is saved and the AI is still working on it; it ends as a classification or as *Menunggu Klasifikasi*. *Menunggu Klasifikasi* = AI was attempted and failed or timed out. *Belum Diklasifikasi* = the Owner had no active subscription when the complaint was saved, so AI was skipped. A classified complaint has neither.

Order status maps to Google Play like this: the order starts as *Menunggu Pembayaran*; a verified purchase in state purchased makes it *Berhasil*; a purchase Google reports as pending (for example pay at a convenience store) keeps it *Menunggu Pembayaran*; a purchase Google reports as failed or canceled makes it *Gagal*; an order whose purchase never completes within its time limit becomes *Kedaluwarsa*. Subscription *Gratis* means no paid period is running; *Aktif* means a paid period is running.

A *Nonaktif* account is suspended: it cannot log in and can be reactivated. A *Dihapus* account is soft-deleted, hidden from the default account list, and can never be reactivated. *Dihapus* is shown, never set, through the edit endpoint.

`new_` is only the Dart identifier, because `new` is reserved in Dart. The wire value is `"new"`.
<!-- shared:end -->

## 6. Cross-cutting UI rules

These apply to every use case below. Use cases do not repeat them.

1. **Expired session** → go to the login screen.
2. **Validation errors** state the cause next to the field (for example "Nomor telepon tidak valid"), never a generic message. The text is Indonesian, mapped from the error code the API returns; the API's English message is never shown. An unknown code shows a generic Indonesian message (for example "Terjadi kesalahan. Coba lagi."); this is the only case where a generic message is allowed.
3. **Destructive actions** (delete property, room, tenant, manager, account) always ask for confirmation. Cancelling returns to the previous detail screen with nothing changed.
4. **Conflict** ("already changed by another user", `RESOURCE_VERSION_CONFLICT`) → show a message and reload the current detail or list. An edit of a property, room, tenant, manager or user account sends the `version` it read as the `If-Match` header (`"<version>"`); the backend rejects the edit with that code when the record has changed since.
5. **Server or network failure** → show an error message. Nothing is saved, and the user can retry.
6. **Empty lists** show an explanatory empty state, not a blank screen.
7. **Subscription-gated content** (AI classification, payment-pattern summary) is replaced by a note that it needs an active subscription. The rest of the screen still works.
8. **AI unavailable** never blocks a flow. Show the pending or unavailable state and continue.
9. **Accessibility:** WCAG 2.2 Level A (NFR-14), plus the project rules in `docs/ACCESSIBILITY.md`, which defines how both apply and how they are verified.
10. **Transport:** HTTPS only (NFR-08).
11. **AI output** always shows a short disclaimer.
12. **Lists:** filter chips sit in the page body, not the header. Default filters are given per use case.
13. **Money** is shown as "Rp800.000", with no space between "Rp" and the number.
14. **Dates** are shown as day, abbreviated Indonesian month and year, for example "18 Okt 2026".
15. **Server unreachable:** the app checks the server at launch and each time it returns from the background. If the check fails, a banner stays at the top of every screen until a later check succeeds. It says either that there is no internet connection or that the service is unavailable, and has a *Coba lagi* button. The rest of the app still works.

## 6a. Navigation

Bottom navigation:
- Management: *Beranda*, *Keluhan*, *Pembayaran*, *Properti*, *Akun*.
- Tenant: *Beranda*, *Keluhan*, *Pembayaran*, *Akun*.
- Admin: no bottom navigation; *Akun Pengguna (User accounts)* (UC-33) is the home screen, with *Keluar (Log out)* in its header.

Tenant *Beranda*: a greeting with the tenant's name and, for each active lease, its property and room; the first bill of *Tagihan aktif* (UC-04) with amount, due date, days overdue when the API reports them, and the UC-05 upload action or the pay-cash note; a link to *Riwayat*; the latest complaint with its status and handling note, and *Ajukan Keluhan* (UC-02) for a tenant with at least one active lease. Without an active lease it shows the UC-01 message to contact management.

*Akun (Account)*, for every role: profile; security (Google and local password, active devices (UC-37), change password (UC-38)); help; notifications; log out. Every role except Admin also has *Kebijakan Privasi (Privacy policy)*, which opens `https://niscala.andinaufal.com/privacy/` in the browser, and *Hapus Akun (Delete account)* (UC-39). In addition:
- Owner: *Langganan (Subscription)*.
- Manager: their assigned properties, read-only.
- Tenant: room and lease details of each active lease (UC-01). *Bantuan (Help)* opens an email draft to `hello@niscala.andinaufal.com`.

## 7. Account access

*Shared with niscala-api.*

<!-- shared:begin -->
Login and sign-up are preconditions, not use cases. All use cases assume a valid session. The account identifier is **email**.

- **Owner** signs up and logs in with Google or a local password (FR-20).
- **Tenant** activates through an invitation link shared by management. During activation the tenant completes whatever data management left empty, including email and at least 2 emergency contacts if management gave none, then chooses Google or a local password (FR-01). A person who already has a Tenant account can accept the link with that account, so one account may rent in several places.
- **Manager** activates through an invitation link shared by the Owner, enters their own email, and chooses Google or a local password; a person who already has a Manager account can accept the link with that account (FR-26).
- **Indonesian mobile numbers:** Tenant and Manager phone numbers and emergency-contact phone numbers accept `08`, `628` or `+628` followed by 8 to 11 digits after removing spaces and dashes. The API stores and returns digits starting with `08`.
- **Profile menu (FR-30):** a Google-only user can add a local password. A password user can link Google, but only after logging in with the password. The app never links accounts automatically by matching email.
- **Local password rules (NFR-11, NIST SP 800-63B Rev. 3, AAL1).** These apply only to accounts with a local password:
    - minimum 8 characters, and at least 64 accepted;
    - no composition rules and no forced periodic change;
    - a show-password toggle while typing;
    - the backend rejects common passwords (a local list), a single repeated character or an ascending/descending run, and passwords containing "niscala" or the user's email local part or name (when ≥ 4 characters). It also rate-limits failed logins. The app's strength meter is a hint only. The app shows these errors in Indonesian, mapped from the error code the API returns.
- **Sessions (FR-33, NFR-18):**
    - a user may be logged in on several devices at once;
    - a user can list their sessions and end the session of one other device or of all other devices (UC-37);
    - after a password change, the user is offered to log out all other devices (UC-38);
    - a session ends after 90 days without use, and at most 1 year after the last authentication regardless of activity; refreshing restarts the 90 days but never the 1 year (longer than the 30-day reauthentication that NIST SP 800-63B Rev. 3, AAL1 recommends, so that tenants who open the app only around due dates are not logged out between visits);
    - a session ended by the user or by Admin stops working within 15 minutes at most.
<!-- shared:end -->

**Android onboarding.** On the first ordinary signed-out launch per installation, the app opens *Selamat Datang (Welcome)*. The three slides advance manually. *Lewati (Skip)* and the final *Masuk (Sign in)* open the role picker. The final *Daftar (Register)* shortcut opens Owner registration. All three actions complete welcome for that installation. Later ordinary signed-out launches open the role picker. Session restoration, expired-session sign-in, account deletion confirmation, and Android App Links keep their existing destinations. The picker offers *Pemilik Kost (Owner)*, *Pengelola Kost (Manager)*, and *Penyewa (Tenant)*. It opens the existing sign-in form and uses the selected role in the heading. Direct sign-in uses the generic heading. The authenticated account role returned by the API determines routing and permissions.

**Links.** Invitation, password-reset and email-change links are https links on the backend host. The app opens them through Android App Links: an intent filter for that host with the paths `/invitations/*`, `/password-reset` and `/email-change`, verified through the backend's `/.well-known/assetlinks.json`. Without the app, the link shows a page that points to Google Play, and the user opens the link again after installing. Opening a link routes it by the session. Signed out: an invitation opens activation, a reset link opens the reset screen and an email-change link opens the confirmation, each with the link's token and no paste step. When a different invitation link arrives while activation is open, the app checks the new link and discards the previous invitation's unfinished form. An earlier preview cannot replace the new one. Opening the same link again keeps the current form. Signed in as a Tenant or Manager, an invitation opens *Terima Undangan* for that role. In every other signed-in case (an Owner or Admin with an invitation, any user with a reset or email-change link) the app stays on the user's home screen. The flows below, where the user pastes the link, remain for links opened elsewhere.

The login screen also offers *Aktifkan dengan tautan undangan (Activate with invitation link)*: the user pastes the link, the app takes its last path segment as the token and shows the invitation preview before activation with a local password or Google. When Google sign-in reports an unregistered account, the error offers *Gunakan tautan undangan (Use invitation link)* to open activation. Other sign-in errors keep their existing actions. If the invitation requires emergency contacts, the activation form shows the required fields and the 2 to 4 contact guidance before the Google action. A local-password account confirms its email with a 6-digit code before using other features. Likewise, a signed-in Manager or Tenant accepts an invitation for their role with their existing account from *Akun → Terima Undangan (Accept invitation)*: they paste the link, the app shows who invited them, the property (and room, for a Tenant) and the account that will accept, or the reason the link cannot be accepted, and they confirm. A Tenant whose record has fewer than 2 emergency contacts enters 2 to 4 before confirming. Both activation and invitation acceptance start with two required contact entries and only allow removal while more than two are present. Accepting a Manager invitation adds the properties of that Owner and keeps those from other Owners; accepting a Tenant invitation adds that lease to the account.

On the activation and signed-in invitation entry screens, *Pindai kode QR (Scan QR code)* opens the camera only on request. A scanned result must be an HTTPS invitation link on the configured API host or an explicitly configured legacy host, with the exact path `/invitations/{token}`, the standard HTTPS port and no credentials, query or fragment. A valid scan opens the same preview as manual entry, including the backend’s status and role checks. A scan does not activate an account or accept an invitation by itself. Cancelling, denying camera access or scanning an unsupported code leaves the manual field and *Tempel tautan (Paste link)* available. Paste reads the clipboard only on request and fills the existing field for confirmation with *Lanjut (Continue)*. The manual and paste paths retain support for existing links and raw tokens.

The login screen also offers *Lupa kata sandi? (Forgot password)*: the user enters their email, the app requests a reset link and shows the same confirmation whether or not the email is registered. *Atur ulang dengan tautan (Reset with link)* takes a pasted reset link, reads its `token` query parameter, shows the account email from the preview and sets a new password under the same rules and strength meter as UC-38. A completed reset ends every session, so the user logs in again.

## 8. Use cases

Format: actor · entry point · flow · outcomes. Menu names are *Indonesian (English)*.

### 8.1 Tenant (Penyewa)

**UC-01 View room and lease** (FR-02) · Tenant · *Akun (Account)*
Shows every active lease in the order the API returns them: room number, property address, lease start and end dates, rent, room dimensions and facilities. If there is none → message to contact management.

**UC-02 Submit maintenance complaint** (FR-03, FR-04, FR-25, FR-28) · Tenant with an active lease · *Keluhan (Complaints)* tab → complaint list → new complaint
Free-text description and optional tenant-reported urgency → submit → confirmation. With one active lease the room is shown; with several the tenant picks the room (required). The form shows the description character count. An empty, too-short or too-long description gets a field error (10 to 2000 characters after trimming). After saving, the complaint is *Baru* and its classification state is one of: classified, *Sedang Diklasifikasi* (the AI has not finished yet), *Menunggu Klasifikasi*, or *Belum Diklasifikasi*. The app shows the confirmation as soon as the save succeeds; it does not wait for the AI.
The form states the upload limit before photo selection. Optionally one photo from the camera or gallery: JPG or PNG, at most 5 MB; camera photos are re-encoded to JPEG before upload. It is uploaded after the complaint is saved. If the upload fails the complaint stays saved and the tenant can retry. While the complaint is *Baru* its author can edit the description and urgency, withdraw it after confirmation, or add or replace the photo from the detail. Editing retains the photo and history.

**UC-03 View complaint status and history** (FR-05) · Tenant · *Keluhan (Complaints)* tab
List of own complaints, opening on the *Aktif (Active)* filter (*Baru* and *Diproses*). Each shows its status and marks complaints still *Sedang Diklasifikasi*, *Menunggu Klasifikasi* or *Belum Diklasifikasi*. Detail shows the tenant-reported urgency separately from management classification, last edit time, actual status history and handling notes, and a protected photo thumbnail when attached, with a labelled action that remains available if the thumbnail fails. A withdrawn complaint is labelled *Ditarik* and remains under *Selesai*. With more than one active lease each complaint shows its property and room. Empty state if none.

**UC-04 View rent payment history and status** (FR-06) · Tenant with an active lease · *Pembayaran (Payments)* tab
List of bills/payments with status (§5), period, amount and due date. Filters: *Tagihan aktif (Active bill)*, the default, and *Riwayat (History)*. *Tagihan aktif* lists the bills that are *Belum Bayar*, *Menunggu Verifikasi* or *Ditolak*, including overdue bills from earlier periods, which show how many days overdue they are; *Riwayat* lists the *Lunas* bills. A rejected payment shows the reason management entered. With more than one active lease each bill shows its property and room. The upload action appears only on a bill the API marks as uploadable (UC-05).

**UC-05 Upload transfer receipt** (FR-07) · Tenant · from a bill that is *Belum Bayar* or *Ditolak*, on *Pembayaran* or *Beranda* → *Unggah Bukti (Upload receipt)*
The screen shows the property's bank account and the amount to transfer. Pick an image from the gallery or the camera → submit. Images only: JPG or PNG, at most 5 MB; anything else gets a field error. Camera photos are re-encoded to JPEG before upload, because many Android cameras save HEIC. On success the status becomes *Menunggu Verifikasi*.
If a bill still needs payment and the property has no bank account, hide transfer and upload actions and tell the tenant to pay cash to management. If an open upload becomes unavailable because the bill’s status changes, show the refreshed bill status and any applicable Indonesian error message.
The upload action is shown only when the API marks the bill as uploadable. This includes overdue bills from earlier periods: whether a bill belongs to the current period does not affect the action. A file of the wrong type or over the size limit, and a bill that is no longer uploadable, show their own Indonesian message mapped from the error code.

**UC-40 Request rent installments** (NKMA-131) · *Pembayaran (Payments)* → bill detail. Show the remaining bill amount, and let the Tenant enter due dates and amounts for a proposal. Render the request status and revision history from the API. A pending request offers replacement or withdrawal. If eligible after withdrawal or decline, the Tenant can submit again. Keep the ordinary full-payment action available while a request is pending.
Choose each due date using a labeled Indonesian calendar. An existing proposal opens with its saved dates, and canceling the calendar leaves the selected date unchanged. If the API refuses the proposal, keep the dates and amounts in the dialog and show the reason in Indonesian.

**UC-06 View notifications** (FR-08) · Tenant, Owner, Manager · *Akun → Notifikasi (Account → Notifications)*
In-app list, newest first, unread ones marked, with the unread count and *Tandai semua dibaca (Mark all read)*. The API decides which notification types each role receives. Opening one marks it read and shows the facts it carries (period, amount, status and reason; complaint and handling note; tenant, room, property), with a path to the related bill or complaint. Complaint notifications retain the facts recorded at the event; the related complaint opens its current detail. For a Tenant, *Lihat tagihan (View bill)* opens the detail of the bill named in the notification and fetches its current data. Empty state if none.
*Pengaturan Notifikasi (Notification settings)*: one push switch per category the API returns for the role; the new-complaint category also has a scope (all urgencies or high urgency only). Settings control push only; every notification still appears in the list.

### 8.2 Management (Pemilik Kost and Pengelola Kost)

Managers see only their assigned properties. The selected property becomes the **active management context** for the property-scoped menus.

**UC-07 Verify or reject receipt** (FR-08, FR-09) · *Pembayaran → Menunggu Verifikasi (Payments → Awaiting verification)*
List of payments awaiting verification → detail with tenant, room, period, amount and receipt image (with a reload option if the image fails to load).
- *Verifikasi (Verify)* → *Lunas*.
- *Tolak (Reject)* → a rejection reason is required → *Ditolak*, and the tenant can upload again.
  The tenant is notified. If the notification fails, the status change still stands.

**UC-08 Record cash payment** (FR-08, FR-10) · *Pembayaran → Catat Pembayaran Tunai (Payments → Record cash)*
Pick a tenant with an unpaid bill (*Belum Bayar* or *Ditolak*) → pick the period → enter the date received → confirm the cash was received → *Lunas*, method *Tunai*. An invalid date gets a field error. Only management can start this flow.

**UC-09 Change payment status manually** (FR-08, FR-11) · *Pembayaran → [payment] → Ubah Status (Change status)*
Choose *Belum Bayar*, *Lunas* or *Ditolak* and enter a **required** reason. Choosing the current status or leaving the reason empty gets a field error. Choosing *Lunas* also asks for the payment method and the date received (not after today).

**UC-41 Review installment requests and record installment payments** (NKMA-131) · *Pembayaran (Payments)*. Management can open pending proposals and compare the requested dates and amounts with the original bill. The pending queue shows the tenant name, room number and property name when the API provides them. Show decision actions only when the API permits them, and refresh the proposal after a version conflict. For an approved plan, both roles see the schedule, balance, and individual payments. Tenant bill lists and Tenant and management bill details distinguish the original bill amount and due date from the API-provided remaining amount and next installment due date; a missing next date is not inferred. The Tenant can upload more than one transfer receipt with a separate amount. Management can review each image, verify or reject payments, record cash, or void a recorded payment with a reason. Use server-provided totals and status. Do not offer legacy full-bill payment actions on bills with an approved plan.
Use a labeled Indonesian calendar for the date a cash installment payment was received. Canceling the calendar keeps the selected date. If the API refuses the payment, keep the date and amount in the dialog and show the reason in Indonesian. Transfer receipt amounts and selected photos, and rejection or cancellation reasons, also remain in their dialogs after a failed request with an actionable Indonesian error.

**UC-10 Add property** (FR-12, FR-21) · **Owner only** · *Properti → Tambah Properti (Properties → Add)*
Fields: name and address, both required. The Owner may search for an Indonesian address and select an attributed Geoapify/OpenStreetMap match; the API revalidates the selection. Manual entry remains available and is unverified. If search or verification fails, keep the draft and offer manual saving. An optional bank account (bank name, account number, account holder name). The name must be unique within the Owner's account (the error comes from the API). When both API values are available, the property list and add form show the Owner's count and the current plan's limit, or that the plan is unlimited. At the limit, provide *Lihat Langganan (View subscription)*. The add flow remains available when usage is unknown, and the API checks every save. If it rejects a save with `PROPERTY_LIMIT_REACHED`, keep the draft, show the Indonesian message, and offer *Lihat Langganan (View subscription)*.

**UC-11 View properties** (FR-12, FR-21) · *Properti (Properties)*
List with room count and assigned managers. Selecting one shows its detail (name, address and verification state, bank account if set, room count, assigned Manager) and sets it as the active context. A Manager can view but not edit or delete. A Manager with access to exactly one property skips the list and opens its detail directly; an Owner always sees the list, because *Tambah Properti* starts there.

**UC-12 Edit property** (FR-12) · **Owner only** · *Properti → [property] → Ubah Properti (Edit)*
Form pre-filled with name, address and bank account. Keeping an existing address preserves its API verification; replacing it with manual text clears verification. Changing the bank account needs a recent re-authentication: on `REAUTHENTICATION_REQUIRED` the app asks for the password, re-authenticates and retries the save. Properties with `editable` false show no edit action.

**UC-13 Delete property** (FR-12) · **Owner only** · *Properti → [property] → Hapus Properti (Delete)*
Rejected if the property has an active lease. On success the property's rooms and manager assignments are removed too.

**UC-14 Add room** (FR-12) · *[property] → Kamar → Tambah Kamar (Rooms → Add)*
Fields:
- room number: required, unique within the property;
- base rate: required, per month, greater than 0;
- length and width in metres: optional, each 0 < x ≤ 20 with at most 2 decimals, a comma decimal accepted ("3,5"); both or neither, otherwise a field error;
- facilities: free-form tags, at most 30 characters per tag and 15 tags per room, with suggestions from the API (tags the same Owner has used before). The API normalizes tags on save. Saving also adds a valid facility still typed in the input; an invalid one stays in the input with a field error and blocks saving.

Adding past the plan's room limit is rejected (`ROOM_LIMIT_REACHED`). Rooms with `editable` false (UC-15 to UC-17) show no edit action.

**UC-15 View rooms** (FR-12) · *[property] → Kamar (Rooms)*
List with number, base rate and occupancy; default filter *Semua (All)*. Detail adds dimensions with the area (length × width, computed for display only), facilities, plus the tenant, lease dates and that lease's rent if occupied.

**UC-16 Edit room** (FR-12) · *[room] → Ubah Kamar (Edit)* · same fields and rules as UC-14. Tell the user that changing the base rate does not change the rent of existing leases.

**UC-17 Delete room** (FR-12) · *[room] → Hapus Kamar (Delete)* · rejected if the room has an active lease.

**UC-18 Add tenant** (FR-13) · *[property] → Penyewa → Tambah Penyewa (Tenants → Add)*
Required fields: room (vacant rooms only), name, phone number. Optional fields: occupation, emergency contacts (2 to 4, or none for the tenant to complete during activation), lease dates, billing cycle (§3, default monthly), grace period (default 0), rent (per billing cycle; pre-filled with the room's base rate for a monthly lease, editable; required for other cycles).
Phone number: an Indonesian mobile number (`08`, `628` or `+628` followed by 8 to 11 digits, spaces and dashes ignored). The same format applies to emergency contacts. Exactly 1 emergency contact is a field error. Email is not entered here.
On save, the room becomes *Terisi* and an **invitation link** is shown. The link can be shared via WhatsApp or shown as a QR code. While the QR screen is open the screen is at full brightness, and it returns to its previous brightness when the screen closes or the app goes to the background. If link creation fails, the tenant is still saved, and the link can be regenerated in UC-20. The API issues the first current-period bill when an eligible lease is saved with a start date of today or earlier. For a future start, the API issues the first bill automatically on or after the start date. The form explains first and later bill issuance.

**UC-19 View tenants** (FR-13) · *[property] → Penyewa (Tenants)*
List with room, lease and account status. Detail shows personal data, room, lease and activation status. Label the future billing period boundary returned by the API *Periode tagihan berikutnya (Next billing period)*.

**UC-20 Edit tenant** (FR-13) · *[tenant] → Ubah Data Penyewa (Edit)*
Editable: name (only while the tenant is not *Aktif*; afterwards it belongs to the tenant's account), phone, occupation, emergency contacts, lease dates, rent, billing cycle, grace period. The lease end date must not be before the start date. Tell the user that a rent or billing-cycle change applies **from the next bill onward**. Saving an eligible lease with no issued bills follows UC-18. Existing issued bills and their history stay as issued.
Alternative: *Buat Ulang Tautan Undangan (Regenerate invitation link)* for an unused or expired invitation. It creates a new link, invalidates the old one and shows the new one for sharing. If regeneration fails, the old link stays valid.

**UC-21 Delete tenant** (FR-13) · *[tenant] → Hapus Penyewa (Delete)*
Soft delete of this tenant record: the lease ends and the room becomes *Kosong*. Account access is revoked only when it was the account's last tenancy. Payment and complaint history is kept.

**UC-22 Occupancy dashboard** (FR-14) · *Beranda (Home)*
Per property: occupied count, vacant count, occupancy percentage and each room's status. With several properties, show a summary of all of them first, then per-property detail. All figures come from the API. A Manager sees the same view, limited to the assigned properties.

**UC-23 Complaint list with AI classification** (FR-15, FR-25) · *Keluhan (Complaints)*
Complaints across accessible properties, sorted by visible triage urgency, then time. The default scope is *Semua properti (All properties)* and the default status filter is *Aktif (Active)*, which shows *Baru* and *Diproses* complaints that have not been withdrawn. *Semua (All)* includes completed and withdrawn complaints. Property and visible triage urgency filters are sent to the API. Status is filtered on the scoped results without reloading. Shows category, urgency and suggested action when available. Unclassified complaints show their classification state instead. Without an active subscription, hide AI classification results and show the subscription note; manual classifications (UC-36) are still shown. When AI classification is withheld or was skipped on a complaint that has not been withdrawn, its detail explains that manual classification remains available. Owners can open *Lihat Langganan (View subscription)* from that detail.
Detail order: status first, then the AI classification, then the tenant's message with tenant name, room and timestamp, and a protected photo thumbnail when one is attached, with a labelled fallback if loading fails.

**UC-24 Change complaint status** (FR-16) · *[complaint] → Ubah Status (Change status)*
Offers the next status, direct resolution from *Baru*, and reopening from *Selesai* to *Diproses*. Direct resolution and reopening require a reason visible to the tenant. Withdrawn complaints cannot be changed.

**UC-36 Classify complaint manually** (FR-32) · from the complaint detail
Set category and urgency on a complaint that is *Menunggu Klasifikasi* or *Belum Diklasifikasi*, or correct an AI classification. The category list comes from the API: *Listrik (Electricity)*, *Air (Water)*, *Bangunan (Building)*, *Perabot (Furniture)*, *Kebersihan (Cleanliness)*, *Keamanan (Security)*, *Internet (Internet)*, *AC/Pendingin (Air conditioning)* and *Lainnya (Other)*, in that order. Available without an active subscription; it is not an AI feature. A later AI result never overwrites the manual values. Submitting the current values changes nothing. A withdrawn complaint cannot be classified again.

**UC-25 Payment status of all tenants** (FR-17) · *Pembayaran (Payments)*
Open on *Tagihan aktif (Active bills)* across all accessible properties, optionally narrowed to one property. Show bills that are *Belum Bayar*, *Menunggu Verifikasi* or *Ditolak*, including overdue bills from earlier periods. Show the property, tenant, room, amount, due date and status. Selecting a bill opens its detail. *Pada tanggal (On a date)* keeps the property and date lookup (default date: today) for each tenant’s bill whose period contains that date, or a note when no bill covers that date. This view defaults to *Belum lunas (Unpaid)* and can show all tenants. Selecting a tenant there opens their payment history. The payment actions menu opens verification, cash recording, payment risk and installment requests. When the current scope is all properties, ask for a property before opening a property-scoped action. After a successful tenant add or edit, refresh the payment views, the tenant’s bill list, and the bills eligible for cash payment.

**UC-26 Payment-pattern summary** (FR-18, FR-19, FR-25, FR-28) · *Pembayaran → Risiko Pembayaran (Payments → Payment risk)*
Every tenant is listed with:
- rule-computed facts (for example average days paid relative to the due date, and late frequency);
- an at-risk flag;
- the stored AI summary, or "belum tersedia" (not yet available).
  Without an active subscription, show facts and flags only, plus the subscription note. Opening this screen never triggers AI generation; summaries are regenerated by the backend when a payment status changes.

### 8.3 Owner only (Pemilik Kost)

**UC-27 Add manager** (FR-22) · *Properti → [property] → Pengelola → Tambah Pengelola (Managers → Add)*
Fields: name (the Manager's full name), optional nickname (this Owner's own name for the Manager), phone number (WhatsApp, the same rule as UC-18) and at least one property of the Owner, no property twice. Email is not entered here; the Manager types their own during activation (§7). On save the Manager is *Belum Diaktifkan* and an **invitation link** is shown, to share by copying, WhatsApp or QR code as in UC-18. The app shows the nickname when set, otherwise the name. A property that is unknown or not the Owner's is a field error on that property.

**UC-28 View managers** (FR-22) · *Properti → [property] → Pengelola (Managers)*
List with nickname or name, phone, email (once set), assigned properties and account status, limited to the property the screen was opened from. Detail adds, while the Manager is not *Aktif*, the invitation: when it expires, and its link to share again while it is unused and not expired. The empty state includes the *Tambah Pengelola* button.

**UC-29 Edit manager** (FR-22) · *[manager] → Ubah (Edit)*
Change name, nickname, phone or assigned properties, with at least one property. Access to properties that were removed is revoked. The name can be changed only while the Manager is *Belum Diaktifkan*; for an *Aktif* Manager the name is shown but not editable. Alternative: *Buat Ulang Tautan Undangan (Regenerate invitation link)* for a Manager who is not yet *Aktif*; it creates a new link, invalidates the old one and shows the new one for sharing.

At each assigned property, the Owner can view and change a Manager's installment decision permission. The app reads the current setting from the API. Restricting decisions leaves the Manager's ability to view installment requests and handle approved installment payments in place.

**UC-30 Delete manager** (FR-22) · *[manager] → Hapus (Delete)*
Asks for confirmation. Revokes this Owner's property assignments for the Manager. A Manager who also works for another Owner keeps that access; otherwise their sessions end. The Manager's action history is kept.

**UC-31 Choose subscription plan** (FR-23, FR-25) · Owner only · *Akun → Langganan (Account → Subscription)*
Shows the current subscription: plan, status (*Gratis* or *Aktif*), the billing period, end date and whether it renews automatically while *Aktif*, the number of properties in use and the current plan's API allowance (or that it is unlimited), a scheduled downgrade with its date, and an open order *Menunggu Pembayaran*. Below it are the plans from the API (name, price for the chosen period, property and room limits, whether AI features are included), with a *Bulanan*/*Tahunan* filter; the current plan is marked and the plans below it are collapsed. Prices and limits come from the API, so they can change without an app release. For a paid annual plan with a price, show the annual total and the average monthly equivalent from that total, rounded to the nearest rupiah when needed. Explain payment is annual. For a missing period price, show that it is unavailable and omit the purchase action for that period.
- **Upgrade or first purchase:** *Pilih (plan)* on a higher plan opens an order summary (plan and period, property limit, total). Confirming creates an order *Menunggu Pembayaran*, which UC-32 pays. A plan that is not higher than the current one is refused (`SUBSCRIPTION_NOT_AN_UPGRADE`).
- **Downgrade:** offered only while the subscription is *Aktif*, as *Turunkan ke (plan)* on a lower plan. It takes effect when the paid period ends, and until then the current plan stays fully active. After expanding the lower plans, explain the effective date and view-only consequence before the Owner chooses one. The Owner confirms which properties stay editable (exactly the target plan's property limit, or all of them when there are fewer) and, for Gratis, which rooms of the kept property stay editable (exactly the room limit, or all of them when there are fewer). Everything not kept becomes view-only. The confirmation can be replaced by confirming again, or cancelled with *Batalkan penurunan paket*. The API checks the choice (`KEPT_PROPERTIES_INVALID`, `KEPT_ROOMS_INVALID`, `SUBSCRIPTION_NOT_A_DOWNGRADE`). The renewal itself is changed or cancelled in Google Play.

**UC-32 Pay for subscription** (FR-24, FR-25, FR-27) · Owner only · from the order summary (*Lanjut ke Google Play*) or from an open order → *Bayar (Pay)*
Payment runs in the Google Play purchase sheet, started for the order's product and base plan with the order's obfuscated account id. When Google Play reports a purchase, the app sends its purchase token to the API and shows the order status the API returns:
- *Berhasil* → the subscription is active, with confirmation;
- still *Menunggu Pembayaran* (for example Google reports the purchase as pending) → the user is told to complete the payment and can check again; the same token is sent again;
- *Gagal* or *Kedaluwarsa* → offer to pay again with a new order for the same plan and period.
A purchase the user cancels in the Google Play sheet changes nothing: the order stays *Menunggu Pembayaran* and can be paid with *Bayar* until it expires. A purchase Google reports again while the *Langganan* screen is open, for a product with an open order, is verified without another tap. If Google Play is unavailable on the device, or the API cannot reach Google Play (`GOOGLE_PLAY_UNREACHABLE`), the app shows an error and the user can try again; nothing is saved.

### 8.4 Admin

**UC-33 View user accounts** (FR-29) · *Akun Pengguna (User accounts)*
List with name, email, role and status. Search by email, filter by role, open a detail view; a Tenant account's detail lists each active lease. Shows "not found" when the search or filter matches nothing.

**UC-34 Edit user account** (FR-29) · *[account] → Ubah (Edit)*
Change name, email (must be unique) and status (*Aktif*/*Nonaktif*). Deactivating an account ends its sessions. A new email stays pending until the link sent to it is confirmed; the detail shows the pending email and when its link expires. The link is confirmed by opening it, or by pasting it into *Konfirmasi Email Baru (Confirm new email)* on the login screen.

**UC-35 Delete user account** (FR-29) · *[account] → Hapus (Delete)*
Soft delete that ends sessions. Rejected, with the reason shown, if the account is an Owner with a property that has an active lease.

### 8.5 All roles

**UC-37 Manage active sessions** (FR-33, NFR-18) · *Akun → Keamanan → Perangkat Aktif (Account → Security → Active devices)*
List of the user's sessions with device name, platform, login method and last activity; the current device is marked. End the session of one other device, or of all other devices, after confirmation. The current device logs out through the normal logout.

**UC-38 Change password** (FR-33, NFR-11) · *Akun → Keamanan → Ubah Kata Sandi (Account → Security → Change password)*
Fields: current password, new password with a strength meter, confirm new password. One show-password toggle applies to all three. The strength meter is a hint only; the API decides. After a successful change, if the user has other sessions, offer to log out all other devices (*log out others* / *stay logged in*); with no other sessions, skip the prompt.

**UC-39 Delete own account** (Google Play account deletion) · Tenant, Owner, Manager · *Akun → Hapus Akun (Account → Delete account)*
Explains that deletion is permanent: profile, email and sign-in methods are erased, every device is signed out, and records of bills, receipts and complaints stay with the property without naming the person. An Owner is also told that their property data is deleted for good 90 days later. The user types *HAPUS* to enable the action; this is the confirmation of §6 rule 3. Refused, with the reason shown, for an Owner whose property has an active lease (`OWNER_HAS_ACTIVE_LEASE`), a Tenant with an active lease (`TENANT_HAS_ACTIVE_LEASE`) and an Owner whose Google Play subscription still renews (`SUBSCRIPTION_AUTO_RENEWING`). On `REAUTHENTICATION_REQUIRED` the app asks for the password (or Google), re-authenticates and retries once. On success the app is signed out on this device, without a logout call, and the login screen confirms the deletion. Admin has no such action.

## 9. API contract

The backend repository (`andinaufal120/niscala-api`) owns the contract. Its OpenAPI document is the source; the app consumes a **Dart client generated from it** and committed to this repo. Regenerate the client to pick up contract changes, and never hand-edit generated code.

Conventions, as the backend defines them:

- Field names are the glossary code names (§3) in camelCase.
- Enum values are the §5 code names, except *Baru*, whose value is `new`.
- Dates are `YYYY-MM-DD`; timestamps are ISO 8601 in UTC with `Z`.
- Money is an integer number of rupiah.
- IDs are UUID strings.
- A list response is an object with an `items` array.
- An edit is a `PUT` of the full resource.
- Authentication is an HTTP bearer scheme (`bearerAuth`, a JWT access token). The app refreshes the token once when the API answers `ACCESS_TOKEN_INVALID`, and goes to the login screen when the refresh fails.
- Errors are `{code, field, message}` (§6 rule 2).

Endpoints: see the backend's OpenAPI document. The app keeps its copy in `api/openapi.json` and regenerates the Dart client with `tool/generate_api_client.sh`.

`GET /health` needs no authentication and answers 200 when the service and its database are reachable, 503 otherwise. The app reads only the status (§6 rule 15).

### Rent installments

Generate the Android client from the paired backend OpenAPI revision. Register installment capability when requesting installment-aware notifications and when registering the push token. Existing ordinary bill flows and notification settings still work without installment capability. Use the API's installment amounts, dates, and capabilities in payment views, payment history, the management queue, and the Manager permission control.

### Push message

*Shared with niscala-api.*

<!-- shared:begin -->
A push is a Firebase Cloud Messaging message to the device's FCM registration token (Android only), sent for a notification (UC-06) after the event that caused it is saved.

- It has high priority and carries Android localization keys instead of text: `notification_<type>_title` and `notification_<type>_body`, where `<type>` is the notification type codeName (`notification_receiptUploaded_title`). The Android system shows the Indonesian text from the app's string resources, also when the app is not running. The API sends no title or body text.
- Its data has two string entries: `notificationId` (the UUID of the notification in `GET /notifications`) and `type` (the notification type codeName). The app opens the notification with them.
- The app MUST provide a title and a body string for every notification type, including the types the API does not create yet.
<!-- shared:end -->

## 10. Undecided — do not implement by assumption

When work touches one of these items, stop and raise it in Plan mode. Items that also affect the backend are listed in its `docs/SPEC.md` §10 with the same ID.

| ID    | Item                                                                                                                             | Affects             |
|-------|----------------------------------------------------------------------------------------------------------------------------------|---------------------|
| TBD-2 | Minimum Android version (minSdk). Tracked in NKMA-24.                                                                            | Build config        |

## 11. Changelog

| Date       | Change                                                                                                          | Decided in |
|------------|-----------------------------------------------------------------------------------------------------------------|------------|
| 13-12-2026 | Tenant and Manager phone fields and emergency contacts accept Indonesian numbers starting with `+628`; stored numbers remain canonical `08` format. | NKMA-8 |
| 12-10-2026 | Initial version, derived from requirements baseline v1.1 (11-10-2026).                                          | NKMA-14    |
| 13-10-2026 | Traceability IDs kept out of source and test names; TBD-2 marked open (NKMA-24); `/health` shape points to U-1. | NKMA-14    |
| 13-10-2026 | Accessibility requirements live in `docs/ACCESSIBILITY.md`; §6 rule 9 points to it.                             | NKMA-14    |
| 15-10-2026 | Backend repository named; §1, §3, §4, §5 and §7 blocks shared with it; U-9 and U-10 added.                      | NKMA-14    |
| 15-10-2026 | U-9 partly decided: API messages are English with error codes; the app maps codes to Indonesian.                | NKMA-14    |
| 16-10-2026 | SRS v1.1 revision: Owner-only property writes and per-property bank account; room base rate, dimensions, facilities; rent per lease; complaint status split from classification state, one-step flow, urgency values, handling note, manual classification (UC-36); receipt JPG/PNG up to 5 MB; sessions (UC-37, UC-38); password blocklist; navigation and *Akun*, list defaults, AI disclaimer, money format. U-2 decided; U-10 narrowed; U-16, U-21, U-22 added. | NKMA-96 |
| 17-10-2026 | U-21 decided: rent is per billing cycle; base rate pre-fills monthly leases only. Billing cycle values added to §5. Activation requires 2 to 4 emergency contacts (§7). UC-18 and UC-20 name occupation and emergency contacts. | NKMA-8 |
| 17-10-2026 | Backend decided invitation expiry (U-13) and token format (U-14); neither row is in this file. U-4 extended to password-reset links. No shared block changed. | NKMA-15 |
| 17-10-2026 | Login method values (Google, Kata sandi) added to the §5 shared block. | NKMA-15 |
| 17-10-2026 | Manager account statuses in §5 reduced to *Belum Diaktifkan* and *Aktif*; §7 Manager bullet now says the Owner shares the invitation link, the Manager enters their own email, and an existing Manager account can accept it. | NKMA-7 |
| 17-10-2026 | `Notification` and `NotificationSettings` added to the §3 shared glossary; §4 shared table moves viewing own notifications out of the Tenant-only row and adds a row for viewing own notifications and changing own notification settings (Tenant, Owner, Manager). U-12 decided in the backend (row not in this file). | NKMA-63 |
| 17-10-2026 | `UserAccount` added to the §3 shared glossary. §5 user account statuses now Aktif, Nonaktif (suspended, reversible) and Dihapus (soft-deleted, never reactivated), with a paragraph explaining them. | NKMA-18 |
| 17-10-2026 | Subscription plans Gratis, Basic and Pro with Google Play Billing: §1 bullets updated; `SubscriptionPlan` and `SubscriptionOrder` added to §3 and `Subscription` reworded; §5 adds Subscription, Subscription plan and Subscription billing period vocabularies and the Google Play order status mapping. TBD-3 rewritten; U-11 decided in the backend (row not in this file). | NKMA-17 |
| 18-10-2026 | Session lifetime relaxed: a session ends after 90 days without use or 1 year after the last authentication, instead of a fixed 30 days, so that users are not forced to log in about once a month. | NKMA-15 |
| 18-10-2026 | New complaint classification state *Sedang Diklasifikasi* (`classifying`) in the §5 shared block: the backend saves a complaint first and classifies it afterwards (decided in niscala-api, which also decided U-8 for complaint classification). The app's own use-case text (UC-02, UC-03) still has to be reworded when the screens are built. | NKMA-64 |
| 18-10-2026 | UC-02 minimum length decided (10 characters); plan-limit, re-authentication and `editable` rules added to UC-10, UC-12, UC-14 to UC-17; UC-18 phone, emergency contact and rent rules; §9 conventions replace the `/health` table; U-3 and U-10 removed, U-9 narrowed. Synced with the backend contract. | NKMA-16, NKMA-7, NKMA-8, NKMA-19 |
| 18-10-2026 | U-5 decided: dates are shown as day, abbreviated Indonesian month and year (§6 rule 14). | NKMA-8 |
| 18-10-2026 | Interim invitation activation: the user pastes the invitation link into the login screen, until U-4 is decided (§7). | NKMA-15 |
| 18-10-2026 | UC-11 single-property shortcut applies to a Manager only, so an Owner on a plan with one property can still add a property after upgrading. | NKMA-37 |
| 18-10-2026 | UC-02 and UC-03 list the new classification state *Sedang Diklasifikasi*, completing the sync of niscala-app#16. | NKMA-64 |
| 23-10-2026 | UC-04 defines *Tagihan aktif* (unpaid, awaiting verification or rejected, including overdue bills) and *Riwayat* (paid); UC-05 shows the upload action only for bills the API marks as uploadable and names the file and bill-state errors. | NKMA-57, NKMA-58 |
| 23-10-2026 | UC-05 no longer limits receipt upload to the current period; the upload action follows the API's uploadable flag alone, so overdue bills from earlier periods can be uploaded. | NKMA-57, NKMA-58 |
| 24-10-2026 | Tenant *Beranda* content defined in §6a: greeting, first active bill with its upload or pay-cash action, link to *Riwayat*, latest complaint, and the no-lease message. | NKMA-98 |
| 27-10-2026 | Interim acceptance of a Manager invitation with an existing account: the signed-in Manager pastes the link in *Akun*, until U-4 is decided (§7). | NKMA-102 |
| 27-10-2026 | U-22 decided: a Manager sees the same dashboard as an Owner, limited to the assigned properties. | NKMA-45 |
| 27-10-2026 | UC-27 to UC-30 rewritten to match the backend: a Manager is added with name, optional nickname, phone and properties and shown an invitation link (no email is sent); the name is editable only before activation; deleting revokes this Owner's assignments. | NKMA-46 |
| 02-11-2026 | Push message format added to §9 (shared with the backend): high priority, localization keys `notification_<type>_title` and `_body`, and data `notificationId` and `type`; the app provides a title and a body string for every notification type. | NKMA-106 |
| 02-11-2026 | UC-02 description limited to 2000 characters after trimming, matching the backend.                              | NKMA-105   |
| 02-11-2026 | UC-25 picks a date, not a period, because billing periods are per tenant.                                       | NKMA-62    |
| 02-11-2026 | UC-09 *Lunas* asks for method and date received, as the API requires.                                          | NKMA-61    |
| 02-11-2026 | UC-06 covers Tenant, Owner and Manager, every notification type the API sends, and notification settings.       | NKMA-104   |
| 03-11-2026 | Interim password reset by pasted link, until U-4 is decided (§7).                                              | NKMA-103   |
| 03-11-2026 | Admin navigation defined (§6a).                                                                                | NKMA-81    |
| 03-11-2026 | UC-34 pending email change and interim confirmation by pasted link.                                            | NKMA-82    |
| 07-11-2026 | §6 rule 15: the app checks the server at launch and on resume and shows a banner when it is unreachable. U-1 decided in the backend: `/health` answers 200 or 503; §9 updated and the row removed from §10. | NKMA-22    |
| 09-11-2026 | One Tenant account may rent in several places (shared Tenant glossary row and Tenant activation rule).         | NKMA-108   |
| 09-11-2026 | Tenant screens list every active lease; the complaint form picks the room; a Tenant accepts an invitation with an existing account from *Akun*; tenant name editable only before activation; deleting a tenant ends account access only with the last tenancy; Admin detail lists tenancies. | NKMA-108 |
| 09-11-2026 | Optional complaint photo: UC-02 adds it with retry, UC-03 and UC-23 show it. | NKMA-107 |
| 11-11-2026 | U-16 decided: the complaint categories are *Listrik*, *Air*, *Bangunan*, *Perabot*, *Kebersihan*, *Keamanan*, *Internet* and *Lainnya*, as served by the API. Removed from §10. | NKMA-114 |
| 12-11-2026 | U-9 decided: the backend lists every error code in its `docs/SPEC.md` §6 and declares the error statuses and codes of each operation in the OpenAPI document. Removed from §10. | NKMA-116 |
| 12-11-2026 | UI rule 4 (conflict): edits send the `version` they read as `If-Match`, and a stale one answers `RESOURCE_VERSION_CONFLICT`. | NKMA-117 |
| 12-11-2026 | U-4 decided: links are https links on the backend host that open the app through Android App Links; the backend serves the asset links file and a page that points to Google Play. The paste flows stay until the app handles the links. Removed from §10. | NKMA-118 |
| 18-11-2026 | Permission table (shared): every role except Admin can delete their own account. The screen is not part of this change. | NKMA-121 |
| 23-11-2026 | UC-39 delete own account added and *Hapus Akun* listed under *Akun* (§6a); the screen follows the permission table row of 18-11-2026. | NKMA-121 |
| 23-11-2026 | Links open in the app: an invitation, reset or email-change link is routed by the session to the existing screens with its token (§7); the paste flows remain for links opened elsewhere. | NKMA-118 |
| 23-11-2026 | UC-31 rewritten for the built screens: current subscription, plans with a period filter, upgrade through an order summary, and a scheduled downgrade with the properties and rooms to keep. UC-32 (payment) follows separately. | NKMA-77 |
| 23-11-2026 | UC-32 rewritten for Google Play Billing: the purchase sheet, verification of the purchase token by the API and the order outcomes; TBD-3 removed because the backend decided it. | NKMA-78 |
| 23-11-2026 | The invitation QR screen raises the screen brightness while it is open (UC-18, also used by UC-27). | — |
| 23-11-2026 | *Akun* has *Kebijakan Privasi*, which opens the policy published at https://niscala.andinaufal.com/privacy/ in the browser (§6a). | — |
| 05-12-2026 | UC-05 limits cash guidance to bills that still need payment and have no bank account, and shows the refreshed bill status if upload becomes unavailable. | NKMA-129 |
| 05-12-2026 | UC-06 specifies that the Tenant notification action opens the current detail for the named bill. | NKMA-130 |
| 05-12-2026 | Tenant *Akun* offers *Bantuan (Help)* through the support email address (§6a). | NKMA-126 |
| 10-12-2026 | Added Tenant installment requests, management review and per-property permissions, a schedule and payment history, and installment notification handling. | NKMA-131 |
| 13-12-2026 | UC-14 saves a valid pending facility and blocks an invalid pending facility with a field error; UC-16 follows the same rules. | NKMA-41, NKMA-43 |
| 13-12-2026 | UC-40 and UC-41 use a calendar for installment proposal and cash receipt dates and keep the draft visible when the API refuses it. | NKMA-131 |
| 13-12-2026 | Activation follows a newly opened invitation link and discards the previous invitation form. | NKMA-118 |
| 13-12-2026 | UC-18 and UC-20 explain immediate first-bill issuance for eligible leases. UC-19 labels the next billing period and UC-25 refreshes management payment views after a save. | NKMA-115 |
| 13-12-2026 | §7 adds a direct invitation action after unregistered Google sign-in and shows and retains required invitation contacts before activation. | NKMA-32 |
| 13-12-2026 | UC-31 shows used and allowed property counts, the average monthly cost of annual pricing, and the view-only consequence before choosing a lower plan. | NKMA-77 |
| 13-12-2026 | Activation and signed-in invitation entry support explicit QR scanning and clipboard paste, with the same preview and manual fallback. | NKMA-118 |
| 13-12-2026 | Property addresses support optional attributed search, API verification and manual fallback. | NKMA-7 |
| 13-12-2026 | UC-41 preserves transfer and correction drafts when installment actions fail. | NKMA-131 |
| 13-12-2026 | UC-40 and UC-41 distinguish the original bill from the API-provided installment balance and next due date. | NKMA-131 |
| 13-12-2026 | UC-10 explains known property quota before entry, links to subscription when needed, and preserves the API check on save. | NKMA-7 |
| 13-12-2026 | Complaint editing, withdrawal, tenant urgency, scoped filters and management transitions use the API workflow; the form shows character and upload limits and detail shows protected photo thumbnails. | NKMA-16 |
| 13-12-2026 | UC-41: show API-provided tenant, room and property context in the pending installment queue. | NKMA-131 |
| 16-12-2026 | Added Android welcome, its per-installation completion rule, and a role picker that supplies the sign-in heading. | NKMA-132 |
| 17-12-2026 | UC-23 defaults to active complaints across accessible properties. UC-25 defaults to active bills across accessible properties, moves the date lookup to its own view, and groups payment actions. | NKMA-133 |
