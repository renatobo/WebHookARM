# WebHookARM compatibility status

## WordPress 7.2 and WebHookARM 2.3.0

Psalm 7.51.0 passed on PHP 8.6.1 with zero errors and 188 informational findings. Admin entry checks and the standalone delivery harness passed. A WordPress 7.2 queue test with HTTP intercepted verified a 1,200-second retry delay and a blocked destination change. It did not test premium profile saves or a live webhook.

ARMember premium 8.1.1 requires ARMember Lite and installs and activates it itself, so `Requires Plugins: armember-membership` is satisfied on premium sites. The October review below predates that check: its "premium activation header issue" does not apply while Lite stays active. Its other point stands: only premium fires `arm_update_profile_external`, so a Lite-only site sends nothing.

## Historical source review

Reviewed 2026-10-31; plugin **2.2.0**, local HEAD `2c4d11f7ea0a48946e19229533410fc7b169988b`.

| Target | Source assessment |
| --- | --- |
| ARMember premium 8.0 + WordPress 7.1.4 | Conditional: premium activation header issue |
| ARMember Lite 6.2 + WordPress 7.1.4 | Incompatible for automatic profile notifications |

Premium emits `arm_update_profile_external(user_id, posted_data)`; Lite 6.2 never emits it. The plugin listens only to this hook. Its Lite dependency header therefore requires the edition that cannot deliver its automatic profile events, and blocks premium-only activation. Use shared profile capture/activity hooks or explicitly support premium with an appropriate runtime dependency check.

Validation: Standalone delivery harness passed; this does not exercise upstream profile emission. PHP syntax checks passed under PHP 8.5.12. **No runtime test on WordPress 7.1.4 was performed.** Existing `Tested up to` headers remain unchanged.

Source archives: premium `armember_8.0.zip`; Lite `armember-membership_6.2.zip`. The originally supplied `armemberlite_6.2.zip` contains premium 8.0 and was not used as Lite evidence.
