# Settings & Preferences — Flutter Implementation Spec (Mobile)

> [!IMPORTANT]
> **MANDATORY STITCH DIRECTIVE — read before building anything**
> - **Stitch project:** `projects/7683803046778881024` (*alum store web*)
> - **Screen A (company / admin):** `cabbce1c9efa43e29b52017e89d57cfd` — "AlBar ERP Mobile - Settings & Preferences"
> - **Screen B (personal / terminal):** `3e526d0647fe435dbe41c627b28f2d8f` — same title, different content
> - **Get all visual design from Stitch.** That covers colors, spacing, radii, borders, shadows, typography, icons, chip and badge styles, toggle style, and card layout. Download both screens (HTML + screenshot) with the Stitch MCP `get_screen` / `download_file` tools, then copy them exactly. **Never invent your own styling.** If something in this spec has no Stitch design, build it from the closest existing Stitch component (named in this spec). Do not create a new look.
> - **This document has no code.** It describes behavior, structure, and data only.

---

## 1. Purpose

This page replaces the current basic ListTile settings screen ([settings_screen.dart](file:///Users/kanaan/Desktop/alum-mobile/albar_mobile/lib/features/settings/settings_screen.dart)) with a full Settings & Preferences hub. It has five category tabs:

| Tab (pill) | Icon (Stitch) | Content source | Visible to |
|---|---|---|---|
| **Company** | `domain` | Screen A: Corporate Identity, Plant & Dispatch Location, Localization & Precision, Tenant & Compliance | admin, super_admin only |
| **Account** | `manage_accounts` | Screen B: Profile card + editable profile fields + "4. System & Localization" + Log Out | everyone |
| **Security & 2FA** | `security` | Screen B: "3. Security & Access" + Change Password block | everyone |
| **Alerts** | `notifications_active` | Screen B: "2. Notifications & Shift Alerts" | everyone |
| **Machinery** | `precision_manufacturing` | Screen B: "1. Facility & Operational Node" | everyone |

- The route stays `/settings`, and its child route `/settings/create-tenant` stays too ([app_router.dart](file:///Users/kanaan/Desktop/alum-mobile/albar_mobile/lib/core/router/app_router.dart#L250-L259)). The "Settings" item in the More menu stays as it is.
- The bottom navigation bar comes from the existing app shell. **Do not** rebuild the nav bars shown in Stitch (Screen A shows Dashboard/Inventory/Orders/Settings; Screen B shows Operations/Inventory/Orders/Alerts/More). Those are only context.

## 2. User roles & access

- **Admin check:** the user's raw role string is `admin` or `super_admin`. These are the same roles the backend allows on `/api/tenant`.
  - ⚠️ **Known gap:** the `UserRole` enum in `lib/data/models/user.dart` only has `admin, manager, operation, preparer, reviewer`. The auth parser falls back to `operation` for any role it doesn't know, so a real `super_admin` currently loses admin rights. The agent must add a `superAdmin` value (mapped from `super_admin`) or keep the raw role string. Then expose one "can manage tenant" check.
- **Non-admins:** the Company pill is **not rendered at all** (it is not shown disabled). The default tab is **Account**.
- **Admins:** the default tab is **Company**.
- If an admin call returns **403** (for example, the role changed on the server), hide the Company tab, switch to Account, and show the permission-denied toast (§9).

## 3. Screen anatomy

### 3.1 Header (all tabs) — from Screen A
1. A back arrow (`arrow_back`) with the title **"Settings & Preferences"**. Use `AlbarAppBar` or `AlbarPageLayout`, styled to match Screen A.
2. Plant chip **"PLANT 04"**. Its value comes from the existing `plantProvider` (short code of the active plant).
3. Sync status chip **"● Saved 10:42 AM"** with the caption **"WORKSPACE SYNC"** and the `cloud_done` icon. The chip has three states:
   - **Saved HH:MM**: the time of the last successful save (on this device or the server).
   - **Unsaved changes**: shown while the form is dirty. Use the Stitch warning tone.
   - **Saving…**: shown while a request is in progress.
4. A horizontal, scrollable row of **category pills** (§1). The selected pill uses the Stitch active style. Pills scroll horizontally and do not wrap. The order flips in RTL.

### 3.2 Company tab (admin only) — Screen A

**Card: Corporate Identity** (`badge` icon, tag **"ENTITY-01"**)
| Field | Control | Sample value | Storage | Notes |
|---|---|---|---|---|
| Company logo | Square tile with an `upload` button | — | Device (mock) | `image_picker` from gallery. Show a preview. Max 2 MB, PNG or JPG only. |
| Legal Entity | Text field, bold value + subtitle | "AlBar Systems Aluminium Industries LLC" / "Extrusion, Anodizing & Structural Profiles" | **Server: tenant `name`** for the title. Device for the subtitle. | Only the title maps to `PUT /api/tenant`. |
| VAT / Tax Registration (ZATCA compliant) | **Read-only** field, `receipt_long` icon, `content_copy` button, **"Verified"** badge (`check_circle`) | `300123456700003` | Device (mock) | Read-only in Stitch, so keep it read-only. Tapping copy puts the value on the clipboard and shows a toast. |
| Invoicing Electronic Mail | Email field, `mail` icon | `billing@albar-systems.com` | Device (mock) | Validated (§5) |
| HQ Switchboard & Dispatch Line | Phone field, `call` icon | `+966 11 488 2900` | Device (mock) | Validated (§5) |

**Card: Plant & Dispatch Location** (`warehouse` icon, badge **"GEO-FENCE ACTIVE"**)
- Coordinates row: `fmd_good` icon, **"24.5829° N, 46.8920° E"**. Read-only. Tap to copy.
- **Dispatch Physical Address** (`local_shipping` icon): a three-line multiline field: "Plot 598-112, 2nd Industrial City" / "Sector 4, Gate B, Southern Industrial Highway" / "Riyadh (11564), Kingdom of Saudi Arabia". Saved on the device.
- **Weighbridge scale automated calibration**: a toggle. Saved on the device.

**Card: Localization & Precision** (`tune` icon, badge **"ISO 9001:2015"**)
- **Base Operational Currency**: a selector showing the "﷼" glyph and **"SAR (﷼) - Saudi Riyal"**, with the helper text "Primary GL & Billets Ledger" and a `lock` icon. It opens a bottom sheet with 12 options: SAR, USD, EUR, AED, ILS, JOD, KWD, EGP, QAR, BHD, OMR, GBP. Saved **on the device only**, which matches the web app.
- **Manufacturing Server Timezone**: `schedule` icon, **"Asia/Riyadh (UTC+3)"**, plus a **live clock** "14:42:08" that ticks every second in the selected timezone. Saved on the device. The selector is a searchable bottom sheet listing IANA zones.
- **Billet Mass Precision Format**: caption **"METRIC TON CALIBRATION"** and a segmented control with three options: **0.00 | 0.000 kg | 0.0000**. The default is the middle one. Helper text: "Applied to alloy log cutting tickets, scrap return manifests, and extrusion press charge runs." Saved on the device.

**Card: Tenant & Compliance** (`format_image_left` icon, badge **"TLS 1.3"**)
- Tenant row with the `dns` icon: **"ALBAR-PROD-8942 · ME-SOUTH-1"**. Show the real tenant `slug` (upper-cased) from `GET /api/tenant`. The region suffix is a device mock. Tap to copy.
- Status line: "ZATCA Stage-2 Phase V Cryptographic Token Valid" (mock, read-only).
- Two stat tiles: **DATA RESIDENCY** "Kingdom (KSA Local)" and **BACKUP FREQUENCY** "Continuous RPO". Both are read-only mocks.
- If the tenant's `isActive` is false, show the Stitch error badge "Inactive" on this card.

### 3.3 Account tab — Screen B
**Profile card**
- Avatar with initials, name **"Eng. Tariq Al-Hassan"**, role badge **"SUPERVISOR"**, subtitle "Lead Shift Supervisor · Plant 04 Riyadh Industrial", **"ID: RUH-ENG-08"**, and the chip **"Auth Level 4"** (`shield`).
- Real data: name, email, and role come from `authProvider`. The ID is the user ID, shortened if long. The auth level is derived from the role (admin/super_admin = 4, manager = 3, everyone else = 2). The derived level is for display only.

**Editable profile fields** (no Stitch design exists for these; use the Screen A Corporate Identity field style)
- **Full name**: text field. Saved to the server with `PUT /api/profile { name }`.
- **Email**: read-only (the backend doesn't allow changing it).

**Section "4. System & Localization"** (`desktop_mac` icon)
- **Language & Standard** (`language`): subtitle "Metric Units (MT, bar, °C, mm)", value chip **"EN (US)"**. Tapping it opens a sheet with English / العربية / עברית. See §4.6.
- **Shopfloor Contrast Mode** (`contrast`): subtitle "Dynamic ambient sensor matched", value chip **"AUTO"**. Cycles through AUTO → LIGHT → HIGH CONTRAST. Saved on the device. This replaces the old "dark mode" switch.
- **Application Kernel** (`info`): "Industrial Core Distribution", **"v2.4.1 · Build #9401"**. Read the real version and build number from the platform. Read-only.

**Log Out button**: outline/destructive style from Screen B, `logout` icon, label **"Log Out Shift (RUH-ENG-08)"** using the real user ID. Footer caption: "Encrypted telemetry handshake · Plant 04 Riyadh Gateway".

### 3.4 Security & 2FA tab — Screen B "3. Security & Access"
Header badge: **"Compliance Validated"** (`verified_user`).
| Row | Icon | Subtitle | Trailing | Storage |
|---|---|---|---|---|
| Hardware Biometrics | `fingerprint` | "Face ID / Touch Sensor unlocked" | Toggle + **"Enabled"** chip | Device (secure storage). See §4.7. |
| Two-Factor Authentication | `pin` | "TOTP Authenticator token bound" | **"Active"** chip | Device mock. Tapping shows an info sheet saying "Managed by administrator". |
| Active Sessions | `devices` | "This Mobile · Shopfloor Tablet 03" | **"2 Nodes"** + `chevron_right` | Device mock. Opens a read-only list sheet. |

**Change Password block** (no Stitch design; use the Screen A field style and the Screen A primary button)
- Fields: Current password, New password, Confirm new password. Each has a show/hide eye toggle.
- It has its own **"Update password"** button and is **not** part of the sticky save bar. On success, clear the fields and show a success toast.

### 3.5 Alerts tab — Screen B "2. Notifications & Shift Alerts"
The header badge shows **"N Active"**. N is the number of toggles that are on (Stitch shows 3).
| Toggle | Icon | Subtitle | Default |
|---|---|---|---|
| Critical Plant Alarm Push | `fmd_bad` | "Bypass OS Focus Mode for Grade 1 Line Stoppages" | on |
| Audio Haptic Tone for Stock Breach | `volume_up` | "880Hz alert burst on billet & flux supply dip" | on |
| Scheduled Maintenance Reminders | `build_circle` | "Prompt 45 min prior to hydraulic purge sequence" | on |

All three are saved on the device (mock).

### 3.6 Machinery tab — Screen B "1. Facility & Operational Node"
Header badge: **"Synced"**.
- **Primary Plant Node**: a dropdown with these options: "Riyadh Extrusion Plant 04 (Line A-F)", "Riyadh Smelting Facility 02", "Jeddah Coastal Logistics Hub 01", "Dammam Heavy Foundry 09". Changing it updates `plantProvider`, so the header "PLANT 04" chip updates too, and saves to the device.
- **Telemetry Sync Frequency**: "Real-Time (2s bidirectional socket)" with the mono value **"2000 ms"**. The selector options are Real-Time 2000 ms, 10 s, 60 s, and Manual. Saved on the device.
- **Offline Storage Buffer**: "14.2 MB cached · 642 telemetry records" (mock values), plus the **Force Sync** button (`sync` icon). See §4.8.

### 3.7 Sticky action bar (all tabs except while only the password form is edited) — Screen A
- **Discard** (secondary) and **Save Changes** (primary, `save` icon). Screen B's "Save Configuration" button is **replaced** by this bar. Do not show both.
- The bar is pinned above the shell's bottom nav and stays above the keyboard.
- It is visible only when the form is dirty. It slides in and out using the Stitch motion style, or a 200 ms ease if Stitch defines none.

---

## 4. Interaction behavior

### 4.1 Dirty tracking
- Take a snapshot of the saved values for every editable field (server and device) when the page loads.
- The form is dirty when any current value differs from the snapshot. Going back to the original value clears the dirty state for that field.
- The dirty state is shared by all tabs. Switching tabs does **not** lose edits.
- Excluded from dirty tracking: the password fields, language (applies instantly, §4.6), biometrics (applies instantly after authentication, §4.7), and Force Sync.

### 4.2 Save Changes
1. Validate every field that changed (§5). If any fail, switch to the first tab with an error, scroll to the field, show the inline error, and stop.
2. Show the saving state: the button shows a spinner, both buttons are disabled, and the header chip shows "Saving…".
3. Send only the server calls that are needed:
   - `PUT /api/tenant` if the Legal Entity title changed (admin only).
   - `PUT /api/profile` if the full name changed.
4. Write all changed device values through the local settings repository.
5. **All succeed:** take a new snapshot, update the header to "Saved HH:MM", refresh `authProvider` with the returned user (and the cached tenant name), and show the success toast. Its text is Screen B's "Plant configuration synced successfully", localized as "Settings saved successfully".
6. **Partial failure:** keep the values that saved. Leave the failed fields dirty and show an error toast that names the failed group (for example "Company name not saved").

### 4.3 Discard
- Tapping Discard opens `GlobalConfirmationBottomSheet` with the title "Discard changes?", the body "Your unsaved changes will be lost.", and the buttons Discard / Keep editing. Confirming restores the snapshot.
- **Leaving with unsaved changes** (back arrow, system back, or another nav tab) shows the same sheet. Use a pop guard on the route.

### 4.4 Copy to clipboard
- Applies to VAT number, coordinates, and tenant ID. Tapping copies the value, plays a light haptic, and shows the toast "Copied".

### 4.5 Live clock
- Ticks once per second in the selected timezone, in `HH:mm:ss` format with JetBrains Mono digits.
- The timer pauses when the app is in the background or the Company tab is not visible, and it is cancelled on dispose.

### 4.6 Language switch (instant)
- Selecting a language right away calls the existing `localeProvider` "set locale" action. The whole app rebuilds, and Arabic or Hebrew flips the layout to **RTL**.
- Then call `PUT /api/profile { preferredLanguage }` with `en`, `ar`, or `he`. Put this call where `locale_provider.dart` already has a placeholder comment for it.
- If the call fails, **keep** the local locale and show a toast saying the language couldn't be synced. It will retry on the next save.

### 4.7 Biometrics toggle (`local_auth`)
- Use the existing `biometricServiceProvider` (`lib/core/auth/biometric_service.dart`).
- If the device can't authenticate, the toggle is disabled with the subtitle "Not available on this device".
- **Turning it on:** call authenticate with a localized reason. On success, save "enabled" in secure storage and show the "Enabled" chip. On failure or cancel, the toggle snaps back to off.
- **Turning it off:** ask for confirmation, then save "disabled". The login screen must read the same storage key.

### 4.8 Force Sync
- Tapping it spins the `sync` icon and disables the button. It runs a mock sync for 1–2 s, then shows the "Synced" badge, sets the buffer to "0 MB cached · 0 telemetry records", updates the header time, and shows a success toast.
- If the device is offline, show the offline error toast and leave the buffer unchanged.

### 4.9 Logo upload
- Tapping upload opens `image_picker` (gallery). Files over 2 MB, or that aren't PNG/JPG, are rejected with a toast.
- A valid file shows a preview right away and makes the form dirty. A long-press on the preview offers "Remove logo".

### 4.10 Log out
- Opens `GlobalConfirmationBottomSheet` with "Log out of this shift?". If the form is dirty, the body adds a warning that unsaved changes will be lost.
- Confirming calls the existing `authProvider` logout, and the router redirects to login.

---

## 5. Validation rules
| Field | Rule | Error message (localize) |
|---|---|---|
| Legal Entity (tenant name) | Required after trimming, 2–120 characters | "Company name is required" (this matches the backend's 400 message) |
| Full name | Required after trimming, 2–80 characters | "Name is required" |
| Invoicing email | Standard email format | "Enter a valid email" |
| HQ phone | Digits, spaces, `+ - ( )` only, 7–20 digits, optional leading `+` | "Enter a valid phone number" |
| Dispatch address | Max 300 characters | "Address is too long" |
| Current password | Required | "Current password is required" |
| New password | Required, **at least 8 characters**, different from the current one | "Password must be at least 8 characters" |
| Confirm password | Must match the new password | "Passwords do not match" |
| Logo | PNG/JPG, ≤ 2 MB | "Logo must be PNG or JPG under 2 MB" |

- Validate on blur and on save. After a field has shown an error, it re-validates on every change.
- The backend does **not** enforce the 8-character minimum. This check is client-side only.

---

## 6. State management (Riverpod 3)

Suggested providers (described in words, not code):
- **Settings form controller**: a Notifier that holds the full draft, the saved snapshot, the dirty flag, a per-field error map, the save status (idle / saving / success / error), and the last-saved time. Actions: update field, save, discard, reset.
- **Tenant provider** (async, admin only): loads `GET /api/tenant`. Never runs for non-admins.
- **Local settings repository** (behind an interface, mock implementation): reads and writes every device-only value in **`flutter_secure_storage`** (already a dependency; don't add `shared_preferences` without approval). Use one key prefix, for example `settings.`.
- **Profile/tenant API service**: uses the shared dio `api_client`.
- **Existing providers to reuse:** `authProvider`, `localeProvider`, `plantProvider`, `biometricServiceProvider`.
- **Selected tab:** a small piece of local state. The initial tab depends on the role.

**Server vs. device data split**
| Server | Device (mock repository) |
|---|---|
| Tenant name (title), tenant slug / isActive (read) | Logo, legal subtitle, VAT, invoicing email, HQ phone |
| Profile name, preferredLanguage | Address, geo-fence coordinates, weighbridge toggle |
| Password change | Currency, timezone, mass precision |
| | Residency/backup/ZATCA mock text, 2FA/session mocks |
| | Alert toggles, plant node, sync frequency, buffer stats |
| | Biometrics enabled, contrast mode, locale (cached) |

Moving a field to the server later should only require a new repository implementation. The UI should not change.

---

## 7. API mapping (real endpoints only)
Base path: `/api`. Every request sends the bearer token through the existing dio client. Error bodies look like `{ "error": "<message>" }`.

| Action | Method & path | Request | Success response | Roles |
|---|---|---|---|---|
| Load tenant | `GET /api/tenant` | — | `{ tenant: { id, name, slug, isActive } }` | admin, super_admin |
| Save company name | `PUT /api/tenant` | `{ name }` (trimmed) | `{ tenant: {…} }` | admin, super_admin |
| Save profile / language | `PUT /api/profile` | `{ name?, preferredLanguage? }` (`en`/`ar`/`he`) | `{ user: { id, name, email, role, preferredLanguage } }` | any |
| Change password | `PUT /api/profile/password` | `{ currentPassword, newPassword }` (confirm is checked on the client only) | `{ message: "Password updated successfully" }` | any |

**Do not** call any endpoint for VAT, address, geo-fence, timezone, precision, alerts, sessions, 2FA, or machinery. None of these exist yet.

**Error handling**
| Status | Meaning | UI behavior |
|---|---|---|
| 400 | Validation error (for example "Company name is required", "Incorrect current password", "Current and new password are required") | "Incorrect current password" appears inline under Current password. Other messages appear inline on the matching field, or as a toast if no field matches. |
| 401 | Session expired | Follow the existing auth flow: log out and redirect to login with "Session expired. Please sign in again." |
| 403 | Not allowed | Hide the Company tab, switch to Account, and show the permission-denied toast. |
| 404 | Tenant not found | Company tab shows an error state with Retry. |
| 422 | Not sent by these routes today. Handle it like 400 so the code is ready for the future. | Same as 400 |
| 500 / unknown | Server error | Error toast "Something went wrong. Try again." Fields stay dirty. |
| Offline / timeout | No connection | Device values **still save**. Server fields stay dirty, and the toast says "Offline — company/profile changes will be sent when you're back online." Save Changes stays available for a retry. |

---

## 8. File / widget breakdown (words only)
Follow the layout of `features/roles/{models,presentation,presentation/widgets}`:

- **features/settings/models/**
  - A settings draft model: an immutable value object with every editable field and an equality check, used for dirty tracking.
  - A currency option list (12 entries: code, symbol, English name).
  - Mock constants for the Stitch sample values (plants, sessions, buffer stats, residency text).
- **features/settings/data/**
  - The local settings repository interface plus a secure-storage mock implementation.
  - A settings API service for the tenant and profile endpoints.
- **features/settings/presentation/**
  - The settings screen, which replaces the current `settings_screen.dart` and keeps the class name `SettingsScreen` so the router doesn't change.
  - The settings form controller and the tenant provider.
- **features/settings/presentation/widgets/**
  - Header sync chip, category pill bar, section card (the shared Stitch card shell with icon, title, and badge), labeled field row, copyable value row, toggle row, segmented precision control, live clock text, logo upload tile, currency / timezone / language picker sheets, profile card, change-password block, sticky save bar, settings skeleton.
  - One widget per tab: company, account, security, alerts, machinery.
- `create_tenant_screen.dart` is not touched.
- Add the missing Stitch tokens (Precision Slate) to `core/theme/app_colors.dart` and `app_typography.dart` only. Don't hard-code colors inside widgets.

---

## 9. States
| State | Behavior |
|---|---|
| **Loading** | A skeleton that matches the Stitch card shapes (header, pills, two or three cards with shimmering bars). Device values load almost instantly; only the Company tab waits for `GET /api/tenant`. |
| **Error (tenant load)** | Inside the Company tab: an error card with a message and **Retry**. The other tabs still work. |
| **Saving** | The save button shows a spinner, inputs are disabled, and the header shows "Saving…". |
| **Success** | The success toast with a `check_circle` icon, styled like Screen B, auto-dismisses after 3 s. The header shows "Saved HH:MM". |
| **Permission denied** | The Company tab is hidden. The toast says "You don't have permission to manage company settings." |
| **Empty values** | Device fields with no saved value show their Stitch sample value as **placeholder/hint** text, not as a real value. |

---

## 10. Localization & RTL (en / ar / he)
- Every visible string goes into `app_en.arb`, `app_ar.arb`, and `app_he.arb`, with Arabic and Hebrew translations. That includes section titles, badges, helper text, errors, and toasts. Prefix the keys `settings…`.
  - Note: `app_en.arb` already defines `"settings"` twice (lines 41 and 177). Remove the duplicate while you're in there.
- In RTL, use directional padding and alignment everywhere. The pill row, chevrons (`chevron_right` flips), back arrow, and toggle positions all mirror. The live clock, coordinates, VAT, phone, tenant ID, version, and "2000 ms" stay **LTR** inside RTL text (wrap them as LTR spans).
- Numbers keep Western digits. Format the currency name per locale, but the code (SAR) stays as is.
- JetBrains Mono is used only for Latin labels and values. Arabic and Hebrew labels fall back to the Geist / system font chain from `app_typography`.

## 11. Accessibility, haptics, touch targets
- Every interactive element has a touch target of at least **44 × 44 px**, including pills, chips, copy buttons, toggles, and segmented options.
- Every icon-only button has a semantic label (copy, upload, back, eye toggle). Toggles announce their label and on/off state. The segmented control announces the selected option.
- Haptics: a light impact for copy, toggles, and pill changes. Medium for a successful save. Error-vibration for a validation failure on save.
- Text scaling up to 1.3× must not clip. Card rows wrap their trailing chips under the label when needed.
- Status must never be shown by color alone. Badges always include text or an icon.

## 12. Acceptance criteria & widget-test checklist

**Acceptance criteria**
- [ ] The layout, colors, typography, and components match Stitch screens A and B (compare side by side with the screenshots).
- [ ] Admins see five pills and land on Company. Non-admins see four pills (no Company) and land on Account. `super_admin` is treated as admin.
- [ ] Only the four real endpoints are called. No request goes out for fields stored on the device.
- [ ] Editing any field shows the sticky bar. Discard asks for confirmation and restores the values. Back navigation with unsaved changes asks for confirmation.
- [ ] Save sends `PUT /api/tenant` and/or `PUT /api/profile` only for the fields that changed, saves device values, and updates the header time and the toast.
- [ ] A language change applies immediately, flips RTL for ar/he, stays after an app restart, and syncs `preferredLanguage`.
- [ ] Biometrics can only be turned on after a successful `local_auth` prompt.
- [ ] Password change enforces the 8-character minimum and matching confirm, and shows "Incorrect current password" inline.
- [ ] The live clock ticks and stops when the page is disposed. Copy buttons copy and show a toast.
- [ ] 401, 403, 404, 500, and offline each behave as described in §7.
- [ ] Touch targets are at least 44 px. All strings exist in en/ar/he.

**Widget tests** (follow the existing style in `test/`, with mocked providers and a mocked dio client)
- [ ] Renders the skeleton, then content after the tenant loads.
- [ ] Non-admin: the Company pill is absent and Account is selected.
- [ ] Admin: the Company pill is present and selected. Corporate Identity shows the tenant name.
- [ ] Editing the Legal Entity shows the save bar. Discard plus confirm restores the value and hides the bar.
- [ ] Save with an empty tenant name shows the inline error and makes no API call.
- [ ] Save with a valid name calls `PUT /api/tenant` once with the trimmed name and shows the success toast.
- [ ] Changing only a device field (for example precision 0.0000) makes no API call and saves through the repository.
- [ ] Password: a mismatched confirm shows an error. A 400 "Incorrect current password" shows inline. Success clears the fields.
- [ ] Language → Arabic sets the text direction to RTL and calls `PUT /api/profile` with `preferredLanguage: ar`.
- [ ] Biometrics: a failed authentication leaves the toggle off. A successful one turns it on.
- [ ] A 403 on tenant load hides the Company tab.
- [ ] Offline save: device values are saved, server fields stay dirty, and the offline toast appears.
- [ ] The Alerts badge count updates as toggles change ("3 Active" → "2 Active").
- [ ] Log out confirmation calls the auth logout.
