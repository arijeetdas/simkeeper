# SIMKeeper database schema

SQLite via [Drift](https://drift.simonbinder.eu/) (`lib/core/database/`). Schema version **4**.
Every table uses a text UUID primary key, so backups from different phones merge without renumbering.

Conventions:

* **Dates** (recharge, expiry, due dates) are stored as `YYYY-MM-DD` text (`LocalDate`), never as instants. Validity is a calendar concept, so storing it time-zone-free avoids off-by-one errors when the device zone or DST changes. Text dates also sort correctly.
* **Timestamps** (`created_at`, `updated_at`, `occurred_at`) are Drift `DateTime` (Unix seconds).
* **Money** is stored as integer **minor units** (paise/cents) plus an ISO currency code. Amounts in different currencies are never added together or converted.
* **Enums** are stored by name (`textEnum`). New values may be added, but existing names must never be renamed.
* `PRAGMA foreign_keys = ON` is set on every open.

## Tables

### owners — people who own or pay for connections
| column | type | notes |
|---|---|---|
| id | text PK | |
| name | text | 1–80 chars |
| relationship | enum `Relationship` | self, father, mother, brother, sister, spouse, child, friend, relative, other |
| custom_relationship | text? | shown instead of `relationship` when set; never stored for Self |
| photo_path | text? | path **relative** to the app documents dir (`owner_photos/…`) |
| contact_number, country_iso, notes | text? | contact number is national digits only |
| color_value | int? | ARGB accent |
| is_primary | bool | true exactly for the Self person |
| created_at, updated_at | datetime | |

Rules (`RelationshipRules`, enforced by `OwnerRepository.save`/`delete`, `OwnerRuleException` otherwise):
* Exactly one **Self**: the app's user, created in onboarding. Self is the primary owner, can't be given another relationship and can't be deleted.
* **Father, Mother and Spouse** can each be used by one person.
* A custom relationship can't be a name or common synonym of another single-entry relationship ("Dad", "Papa", "Mummy", "Wife", "me"…). Restating the chosen one ("Papa" for Father) is allowed.

### devices — phones, tablets, routers, hotspots
| column | type | notes |
|---|---|---|
| id | text PK | |
| name | text | |
| manufacturer | text | |
| model, os_version, description, notes | text? | |
| platform | enum `DevicePlatform` | android, apple, other (selects Android vs Apple artwork) |
| device_type | enum `DeviceType` | smartphone, tablet, router, hotspot, dongle, other |
| sim_slot_count | int | CHECK 0–8; the app offers 0–3. **How many SIMs the device uses at once**, physical or eSIM (Dual SIM standby) |
| created_at, updated_at | datetime | |

### providers — operators and ISPs
| column | type | notes |
|---|---|---|
| id | text PK | bundled IDs like `in_jio`; custom ones are `custom_<uuid>` |
| name, country_iso | text | |
| logo_asset | text? | bundled SVG badge path |
| custom_logo_path | text? | the user's own logo image, relative to the documents dir (`provider_logos/…`). Added in schema 2 |
| brand_color | int? | |
| service_kinds | text | comma-separated `ConnectionKind` names (the provider category) |
| is_archived | bool | hidden from pickers, kept on existing connections |
| is_custom | bool | user-defined |

Bundled rows are **upserted in place** on every launch (`AppDatabase.seedProviders`), so catalogue updates ship with app updates while custom rows, archive flags and custom logos are kept. An upsert is required: `INSERT OR REPLACE` deletes the row first, and with foreign keys on, that cleared `connections.provider_id` on every launch (fixed and covered by a restart test).

### connections — one telecom service
| column | type | notes |
|---|---|---|
| id | text PK | |
| kind | enum `ConnectionKind` | mobileSim, broadband, fixedWireless, dataConnection, other |
| service_model | enum `ServiceModel` | prepaid (recharge validity) or billing (bills and payments) |
| label, description, notes, portability_notes | text? | |
| owner_id | FK owners, **SET NULL** | who it is registered to (required by the form) |
| payer_id | FK owners, **SET NULL** | who pays; null means the owner pays |
| device_id | FK devices, **SET NULL** | phone holding the SIM, or the router for broadband |
| provider_id | FK providers, **SET NULL** | |
| country_iso | text(2) | |
| service_status | enum `ServiceStatus` | active, suspended, deactivated, pendingActivation, unknown. **Set by the user, never derived.** |
| category | enum | personal, work, banking, secondary, emergency |
| is_important | bool | **one per owner** among active connections (`ConnectionRepository`, `ImportantNumberException`) |
| is_favourite | bool | |
| color_value | int? | |
| exclude_from_expenses | bool | left out of shared totals; records are kept |
| is_archived, archived_at | bool, datetime? | soft delete |
| reminders_enabled | bool | |
| repeat_after_days | int | CHECK 0–14; daily nudges after expiry or a missed due date |
| created_at, updated_at | datetime | |

Indexes: owner_id, payer_id, device_id, provider_id, kind.

Important numbers: saving a second important number for the same person throws unless the caller asks to replace the current one (the form asks the user). Moving an important number to someone who already has one, or restoring one from a backup, drops the flag instead.

### sim_details (1:1 with connections, CASCADE)
`connection_id` (PK, FK), `phone_number` (**UNIQUE**, E.164), `calling_code`, `sim_slot` (sim1, sim2, sim3, esim, unassigned), `sim_form` (nano, micro, standard, esim, other), `usage` (voiceData, voiceOnly, dataOnly, iot, other), `iccid_suffix?`, `registration_date?`, `is_verified` (false when saved as an *unverified* number).

Slots (`DeviceSlots`, checked by `ConnectionRepository` → `SimSlotException`): a SIM in a device takes one numbered slot (`sim1…simN`) whether it is physical or eSIM; `sim_form` says which. `esim` and `unassigned` are kept for SIMs without a slot number (older records, or SIMs not in a device) and still use up one of the device's slots. Routers and dongles don't take eSIMs.

### line_details (1:1, CASCADE) — broadband and fixed wireless
`connection_id`, `technology` (fiber, cable, dsl, fixedWireless, fiveGHome, other), `account_number?`, `registered_mobile?`, `service_address?`, `plan_name?`, `download_speed?`, `upload_speed?`, `data_allowance?`, `unlimited_data`, `router_details?`, `installation_date?`.
Wi-Fi passwords are deliberately not stored.

### billing_plans (1:1, CASCADE) — expected recurring bill
`connection_id`, `amount` (minor units, an *estimate*), `currency`, `cycle` (monthly, bimonthly, quarterly, halfYearly, yearly, customDays), `cycle_days?`, `next_due_date`, `bill_lead_days` (bill generation = due date minus this), `renewal_date?` (end of a fixed term), `auto_pay`.

### recharges — prepaid recharges (financial, **RESTRICT**)
| column | type | notes |
|---|---|---|
| id, connection_id | text | |
| payer_id | FK owners, SET NULL | |
| amount, currency | int, text | |
| recharge_date | date | |
| validity_kind | enum | days, months, manualDate, unlimited, noExpiry |
| validity_value | int? | |
| expiry_date | date? | **last valid day, inclusive** |
| expiry_overridden | bool | the expiry was set by hand (manual date, operator date, or an expiry entered that the validity doesn't land on exactly) |
| expiry_minutes | int? | exact time on the expiry date, minutes after midnight. Added in schema 3 |
| is_unlimited | bool | |
| plan_type | enum `RechargePlanType` | combo, voiceOnly, dataOnly, topUp. Added in schema 2 |
| auto_renew | bool | the same plan starts again when this one ends. Added in schema 3 |
| plan_name, plan_description, data_allowance, calling_benefits, sms_benefits, transaction_ref, notes | text? | |
| source | enum `RecordSource` | manual, sms, backup, autoRenew |
| created_at, updated_at | datetime | |

Indexes: connection_id, expiry_date, recharge_date.

**Validity** (`coverage()` in `expiry_calculator.dart`): the most recent recharge that has started defines the current validity (ties broken by when it was recorded); recharges dated in the future queue on after it.

**Auto-renew** (`RechargeRepository.applyAutoRenewals`, run when the app opens or resumes): for each active connection whose latest recharge has `auto_renew` and ended before today, the same plan is added from the day after it ended (same amount, validity, benefits, payer and expiry time; `source = autoRenew`), repeating until a period covers today.

### plan_presets — saved plans (added in schema 4)
`id`, `name`, `service_model` (prepaid or billing), `provider_id?` (FK providers, SET NULL; null = any operator), `base_price` (minor units, before tax), `currency`, `add_gst` (bool), `gst_percent` (18), `plan_type`, `validity_kind` + `validity_value?` (prepaid), `billing_cycle` (postpaid), `data_allowance?`, `calling_benefits?`, `sms_benefits?`, `description?`, timestamps.
Price paid = base + GST when `add_gst` (`PlanPricing`). The recharge form fills amount, validity, plan type, name and benefits from a prepaid preset (never the dates); the bill form fills the amount from a postpaid one. GST defaults on for postpaid and off for prepaid presets.

### bills — bills for billed connections (financial, **RESTRICT**)
`id`, `connection_id`, `amount`, `currency`, `period_start?`, `period_end?`, `bill_date?`, `due_date`, `is_waived`, `notes?`, `source`, timestamps.
Only *waived* is stored. Paid, partially paid, pending and overdue are **derived** from payments and the due date (`billState()` in `lib/features/payments/domain/billing_schedule.dart`).

### payments — money paid or refunded (financial, **RESTRICT**)
`id`, `connection_id`, `bill_id?` (FK bills, RESTRICT), `payer_id?` (SET NULL), `kind` (payment, refund), `amount` (> 0; `kind` gives the sign), `currency`, `payment_date`, `method?`, `reference?`, `notes?`, `source`, timestamps.
Several payments against one bill make up partial payments.

### reminders — per-connection offsets (CASCADE)
`id`, `connection_id`, `days_before` (0–365, 0 = on the day), `notification_time` (minutes after local midnight), `enabled`. UNIQUE(connection_id, days_before).
The same offsets apply to every deadline of the connection: recharge expiry, bill due dates and plan renewal.

### custom_reminders (CASCADE when linked to a connection)
`id`, `connection_id?`, `title`, `notes?`, `date`, `notification_time`, `repeat` (none, monthly, yearly), `enabled`, `created_at`.

### timeline_events — append-only history
`id`, `connection_id?` (**SET NULL**), `type` (enum `TimelineEventType`, about 25 values), `title`, `detail?`, `previous_value?`, `new_value?`, `amount?`, `currency?`, `related_id?`, `connection_snapshot` (e.g. "Jio · +91 ••••••3210" at the time), `occurred_at`.
Because of the snapshot, history stays readable after a connection is deleted.

### attachments — local document vault (**RESTRICT**)
`id`, `connection_id`, `target_type` (connection, recharge, bill, payment), `target_id`, `display_name` (renamable), `original_file_name`, `relative_path`, `mime_type?`, `size_bytes`, `created_at`.

### sms_imports — what was imported
`id`, `message_hash` (**UNIQUE**, SHA-256 of normalised text), `message_content?` (kept **only while pending**, cleared once confirmed or discarded), parsed amount, date, validity and expiry, `matched_provider?`, `matched_connection_id?`, `recharge_id?`, `confirmation_status` (pending, confirmed, rejected, duplicate), `created_at`.

## Delete policy

| Action | Effect |
|---|---|
| Delete an owner | Not allowed for Self. Otherwise the user chooses: move their connections to another person, or leave them without an owner. Each move is logged. The owner row is then deleted; payer references on recharges and payments become null. |
| Delete a device | The user chooses: move its connections to another device (each SIM keeps its slot if free there, else takes the next free one; SIMs that don't fit are left unassigned), or leave them unassigned. Logged. |
| "Remove" a connection | **Archive** (soft delete). Everything is kept and can be restored. |
| Permanently delete a connection | Only for archived connections, after explicit confirmation. Attachments, payments, bills and recharges are deleted **explicitly** in one transaction; `RESTRICT` FKs stop any accidental cascade. Timeline events are kept as snapshots, plus a "Connection deleted" event. |
| Delete a bill | Its payments are kept and become unlinked, so recorded spending doesn't vanish. |
| Erase all data (Settings) | Deletes every record and stored file (attachments, photos, custom logos); bundled providers stay with flags and logos reset. |

## What counts as spending

Implemented in `lib/features/analytics/domain/expense_ledger.dart`:

* Every **recharge** counts once, on its recharge date. A recharge *is* the expenditure record, so no payment row is created and nothing is counted twice. Auto-renewed recharges count like any other.
* Every **payment** counts on its payment date; **refunds subtract** on their date.
* **Bills are obligations, not spending.** A bill counts only as it is paid. Partial payments count as paid so far, and **waived** bills count as nothing.
* Connections marked **exclude from expenses** are left out of shared summaries (still shown on their own screen).
* Totals are kept **per currency** and never converted.
* **Estimated recurring cost** is a separate figure, rounded to whole currency units:
  * month-based recharges: price ÷ months (₹848 for 1 month → ₹848);
  * day-based recharges: price × 30.44 ÷ days (₹299 every 28 days → ₹325, because it is bought about 13 times a year);
  * bills: plan amount ÷ cycle over the same average month.
  Each connection carries a short explanation (`estimateBasis`), shown on its screen and in the breakdown behind the Home estimate.

## Migrations

`AppDatabase.migration`: `onCreate` creates all tables; `onUpgrade` runs ordered, versioned steps; `beforeOpen` enables foreign keys and re-seeds providers.

| Version | Step |
|---|---|
| 1 → 2 | add `providers.custom_logo_path` and `recharges.plan_type`; make exactly one owner Self + primary (the primary owner, else the first Self; other Self entries become Other) |
| 2 → 3 | add `recharges.auto_renew` and `recharges.expiry_minutes` |
| 3 → 4 | create `plan_presets` |

Bump `schemaVersion` with every schema change and add a step. Backups are `.simk` files (older `.json` backups are not accepted). They carry their own `schemaVersion` (currently 4) and include plan presets. Older backups get defaults for newer columns on restore (`BackupService._columnDefaults`), and a backup from a newer schema is refused with a clear message.

When a backup is **merged**, its Self, Father, Mother and Spouse are matched to the people already on the phone instead of being duplicated, and an important number that would be a person's second one is restored without the flag.
