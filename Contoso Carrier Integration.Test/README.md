# Contoso Carrier Integration.Test

Automated tests for **Contoso Carrier Integration**, in Microsoft's ATDD format. **No test calls a live endpoint.**

- `BSC Carrier Http Mock` implements the System App `Http Client Handler` interface. It returns queued responses in order and counts requests.
- Recorded carrier payloads live in `TestData/` and are read with `NavApp.GetResourceAsText`.
- `BSC Carrier Booking Tests`: successful booking, retry after 503, no retry on 400, API key never written to the log.
- `BSC Carrier Status Tests`: applying an update, idempotent resend, one failing update doesn't block the others.
- Isolation per test codeunit comes from the test runner (AL-Go uses codeunit 130450 "Test Runner - Isol. Codeunit"); `TestPermissions = Restrictive`. Tests run with O365 Basic plus **BSC CAR - USER** (or **BSC CAR - API** for the inbound API).

Depends on: Contoso Carrier Integration, Contoso Customizations, Library Assert, Any, Tests-TestLibraries.
