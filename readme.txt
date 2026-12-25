=== WebHookARM ===
Contributors: renatobonomini
Tags: armember, webhook, google sheets, apps script, make, automation, profile update
Requires at least: 7.2
Tested up to: 7.2
Requires PHP: 8.4
Stable tag: 2.3.0
License: GPLv2 or later
License URI: https://www.gnu.org/licenses/gpl-2.0.html

GitHub Plugin URI: https://github.com/renatobo/WebHookARM
GitHub Branch: main

Send ARMember profile updates to a secure JSON webhook for Google Apps Script, Make.com, or custom integrations.

== Description ==

WebHookARM is a lightweight WordPress plugin for ARMember-based sites.

When a user updates their profile, the plugin hooks into `arm_update_profile_external` and sends a JSON `POST` payload to your configured webhook URL.

Key capabilities:

* ARMember profile update trigger
* JSON webhook delivery (`application/json`)
* Timestamped HMAC-SHA256 request signatures
* Asynchronous delivery with bounded retries
* Delivery status panel and signed test delivery
* Delivery hooks for developers
* Tabbed admin settings page under **Settings > ARMember WebHook**
* Git Updater-compatible release assets published automatically from GitHub Actions

The plugin works well with:

* Google Apps Script + Google Sheets
* Make.com scenarios
* Any endpoint that accepts authenticated JSON requests

== Installation ==

1. Upload the `WebHookARM` folder to `/wp-content/plugins/`.
2. Activate the plugin in **Plugins**.
3. Go to **Settings > ARMember WebHook**.
4. Configure:
   * **Webhook URL**
   * **Secret Key**
   * **Enable webhook for profile updates** = `Yes`
5. Save settings.

== Configuration ==

= Google Apps Script + Google Sheets =

1. Open your target Google Sheet.
2. Go to **Extensions > Apps Script**.
3. Use the sample file `assets/webhookarm_appscript.gs` as your base.
4. In **Project Settings > Script properties**, add:
   * `WA_AUTH_SECRET`
   * `WA_SHEET_NAME`
5. Deploy as a **Web App**:
   * **Execute as**: Me
   * **Who has access**: Anyone
6. Copy the Web App URL into plugin settings.

= Make.com =

1. Create an HTTP/Webhook scenario.
2. Accept `POST` requests with `application/json` body.
3. Validate `X-WebhookARM-Signature` over `<delivery id>.<timestamp>.<raw request body>`.
4. Process/store payload values in your scenario.

== Request Format ==

WebHookARM sends:

* Method: `POST`
* Query params:
  * `action=profile_update`
  * `delivery=<uuid>`
  * `signature=<hmac>` (for receivers such as Apps Script that cannot read headers)
  * `timestamp=<unix timestamp>`
* Headers:
  * `Content-Type: application/json`
  * `X-WebhookARM-Delivery: <uuid>`
  * `X-WebhookARM-Signature: sha256=<hmac>`
  * `X-WebhookARM-Timestamp: <unix timestamp>`
* Body: JSON with ARMember form fields plus WordPress user data (`user_id`, `user_login`, `user_email`)

Credential-like keys are removed recursively and payloads are capped at 256 KiB before being queued. Transient failures are retried after 1, 5, and 15 minutes. Queued data expires after one day. Sites with request-driven WP-Cron disabled must invoke `wp-cron.php` from a system scheduler.

Redirects are not followed. Google Apps Script answers every POST with a redirect to the page holding its reply, so for `script.google.com` URLs the plugin fetches that reply with a separate GET request. Because Apps Script always answers 200, a reply body of `Request rejected` is treated as a permanent failure and `Retry later` as a temporary one.

== Frequently Asked Questions ==

= Does this work without ARMember? =

No. WebHookARM is triggered by ARMember's `arm_update_profile_external` event, which only ARMember premium fires, when a logged-in member saves their profile on the frontend. ARMember Lite (`armember-membership`) is required because premium runs on top of it, but Lite alone never fires the event, and the settings page warns when premium is missing. Admin edits, member imports, and bulk actions don't fire it either.

= Can I use this without Google Sheets? =

Yes. Any endpoint that accepts authenticated JSON `POST` requests can be used.

= Is the secret included in the URL? =

No. URLs contain only a short-lived signature, timestamp, action, and delivery identifier. The shared secret is used to calculate the signature and is never transmitted.

= What happens to deliveries that fail? =

Retries wait at least 1, 5, and 15 minutes. A receiver can extend these delays. Jobs without an original URL fingerprint cannot be sent. Resends require the same URL and an elapsed retry delay. Deliveries that fail permanently, for example because the receiver rejects the signature, are kept for 7 days, including their profile data. Once the receiver is fixed, click **Resend failed deliveries** on the Delivery status card; up to 50 are queued per click. They are sent again under their original delivery ids with their original payloads. A receiver that deduplicates by id skips any it already stored (the bundled Apps Script only remembers ids for 6 hours), and a resend can overwrite newer data at a receiver that updates records in place. Deactivating or deleting the plugin, or deleting the user, removes them.

= Can I send only some fields? =

Yes. List the ARMember field keys under **Send only these fields** on the Webhook tab, one per line. `user_id`, `user_login`, and `user_email` are always sent. Leave it empty to send every field except credential-like ones.

= Can I keep the secret out of the database? =

Yes. Add `define('WEBHOOKARM_SECRET', 'your-secret');` to `wp-config.php`. It overrides any saved secret.

= How do I get plugin updates from GitHub? =

Install the Git Updater plugin: https://github.com/afragen/git-updater

= Where do I report security issues? =

See `SECURITY.md` in this repository: https://github.com/renatobo/WebHookARM

== Changelog ==

= 2.3.0 =
* Requires WordPress 7.2 and PHP 8.4. Sites on older versions keep the previous release.
* Verify the original webhook destination on every attempt and resend. Honor Retry-After and retain failed jobs when scheduling fails.
* Stop queued deliveries while no secret key is saved, and keep them for resending, instead of signing them with an empty key.
* Keep expired and orphaned deliveries as failed for 7 days instead of deleting them without a record.
* Read a delivery again after taking its lock, so a row another runner just finished is not sent twice.
* Show how many kept failures cannot be resent, and hide the Resend button when none can.
* Declare WordPress 7.2 compatibility.
* Add an explicit WordPress 7.2 integration target and keep the compatibility declaration in readme.txt.

= 2.2.0 =
* Permanently failed deliveries are now kept for 7 days instead of discarded. The Delivery status card shows how many are kept, and "Resend failed deliveries" sends them again, 50 per click, under their original delivery ids once the receiver is fixed. Deactivating the plugin (on every site for a network deactivation), deleting it, or deleting the user removes them.
* New optional "Send only these fields" setting: list ARMember field keys to limit what is sent. `user_id`, `user_login`, and `user_email` are always included, and credential-like fields are still removed.
* The settings page warns when ARMember premium is not active. Only premium sends profile updates; ARMember Lite alone never does.
* The daily cleanup is also scheduled when a delivery is queued, so sites that rarely open wp-admin still clean up.
* Settings code moved into `includes/`; no behaviour change.
* New WordPress integration test in CI covering WordPress 7.0 and the latest release.

= 2.1.3 =
* Fixed the delivery totals and last failure on the Delivery status card being erased by the daily cleanup and on deactivation. The cleanup matched the totals option by its name prefix; it now only touches queued deliveries.

= 2.1.2 =
* Declared compatibility with WordPress 7.1.2. No code changes.

= 2.1.1 =
* Fixed Google Apps Script deliveries being recorded as permanent failures with HTTP 400. WordPress followed the Apps Script redirect as a GET that still carried the JSON body, which Google rejects. The plugin now sends the POST without following redirects and fetches the reply with a plain GET, so `Success`, `Retry later`, and `Request rejected` are read correctly. Rows were still being written to the sheet.

= 2.1.0 =
* Treat the Apps Script reply `Request rejected` as a failed delivery instead of a success. The updated sample script replies `Retry later` when its lock is busy or an unexpected service error occurs, so those cases are retried.
* Store the delivery queue in non-autoloaded options instead of transients, so a persistent object cache cannot evict pending deliveries. Deliveries queued by 2.0.x are still sent.
* Prevent overlapping cron runs from sending the same delivery twice.
* Follow redirects only for Google Apps Script receivers.
* Redact SSN, IBAN, API key, private key, card number, and security answer fields in addition to the existing credential fields.
* Add a delivery status panel showing the latest outcome, delivered and failed totals, and the last permanent failure, plus a "Send test delivery" button and an option to remove the saved secret.
* Add the WEBHOOKARM_SECRET constant, the bono_arm_webhook_redaction_pattern, bono_arm_webhook_request_args, bono_arm_webhook_effective_status, and bono_arm_webhook_spawn_cron filters, and the bono_arm_webhook_delivery_succeeded and bono_arm_webhook_delivery_failed actions.
* Remove queued deliveries on deactivation, clean every site on multisite uninstall, and sweep expired deliveries daily.
* Load settings screen CSS and JavaScript as enqueued assets, and avoid extra database queries on admin pages.

= 2.0.1 =
* Fixed release automation so the packaged zip is published automatically when a version tag is created.
* Read the database handle from the globals array during uninstall so cleanup runs under any include scope.
* Cleared the static analysis errors reported against the 2.0.0 tree; no change to webhook delivery behaviour.

= 2.0.0 =
* Replaced synchronous webhook calls with asynchronous WP-Cron delivery and bounded retry handling.
* Added HMAC-SHA256 request authentication over the delivery id, timestamp, and raw body without transmitting the shared secret.
* Added credential-field redaction, payload size limits, safe HTTP requests, HTTPS enforcement, and delivery identifiers.
* Hardened the bundled Apps Script receiver with replay protection, idempotency, concurrency locking, formula-injection protection, and privacy-safe diagnostics.
* Added an "Upgrade to 2.0" settings tab documenting the migration, plus a dismissible admin warning for sites upgrading from a version whose receiver configuration is no longer compatible.
* Added delivery regression tests, stronger CI packaging checks, ARMember dependency metadata, and WordPress 7.0 compatibility metadata.

= 1.3.1 =
* Maintenance patch release to keep plugin version metadata, packaging, and release files synchronized across the repository.

= 1.3.0 =
* Added translation hooks, capability checks, and clearer admin notices around incomplete or non-HTTPS webhook configuration.
* Refreshed compatibility metadata for WordPress 6.9.4 and shortened the plugin summary to satisfy the official readme validator limit.
* Hardened release documentation and security policy details for the current supported release line.

= 1.2.0 =
* Reworked the settings screen to match the tabbed WordPress admin UI used in the eventon-apify plugin.
* Added Git Updater release asset metadata and a Plugins screen Settings shortcut.
* Switched release packaging to an automated GitHub Actions flow that tags, builds, and publishes versioned zip releases.
* Reduced debug logging detail so request payloads are not written to logs.

= 1.1.0 =
* Added enable/disable gate for profile update webhook registration.
* Improved settings flow and documentation.
* Updated readme content and compatibility metadata.

= 1.0.0 =
* Initial public release.

== Upgrade Notice ==

= 2.3.0 =
Declares WordPress 7.2 compatibility. Deliveries still queued by an earlier version are discarded on their first run, and failures kept by 2.2.0 can no longer be resent, because neither records its destination. Update when nothing is pending. Requires WordPress 7.2 and PHP 8.4.

= 2.2.0 =
Failed deliveries can now be resent after fixing the receiver, and you can limit which fields are sent. No receiver changes needed.

= 2.1.3 =
The Delivery status totals and last failure no longer reset every day.

= 2.1.2 =
Compatibility metadata only: tested up to WordPress 7.1.2. No behaviour changes.

= 2.1.1 =
Recommended for Google Apps Script users. Fixes deliveries being shown as failed with HTTP 400 even though the row was written, and lets `Retry later` replies take effect. No receiver changes needed.

= 2.1.0 =
Existing receivers keep working. Apps Script users should redeploy the updated sample so a busy lock is retried rather than dropped. Custom receivers that redirect must now answer the configured URL directly. More field names are redacted; check your receiver if it relied on any of them.

= 2.0.1 =
Maintenance release. Safe to apply directly; receivers already configured for 2.0.0 need no changes.

= 2.0.0 =
Major delivery and authentication upgrade. Receivers built for 1.x must be updated before deliveries will be accepted: validate the HMAC signature over the delivery id, timestamp, and raw body, because the shared secret is no longer included in request URLs. Sites upgrading from an earlier version get an admin warning linking to the step-by-step guide on the plugin's "Upgrade to 2.0" tab.

= 1.3.1 =
Maintenance patch release with synchronized version metadata and packaging.

= 1.3.0 =
Recommended update for improved admin hardening, clearer webhook safety guidance, and WordPress 6.9.4 compatibility metadata.

= 1.2.0 =
Recommended update for the new settings UI, Git Updater compatibility, and automated GitHub releases.
