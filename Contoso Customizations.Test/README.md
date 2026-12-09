# Contoso Customizations.Test

Automated tests for **Contoso Customizations**, in Microsoft's ATDD format.

- `BSC Freight Tests`: freight on posted shipments (EU vs Non-EU, pallet rounding, no second entry on invoicing, disabled setup, missing pallet size).
- Isolation per test codeunit comes from the test runner (AL-Go uses codeunit 130450 "Test Runner - Isol. Codeunit"); `TestPermissions = Restrictive`. Tests post as a user with the standard sales-posting sets plus **BSC FRT - USER**.
- Test data is created in each test with the Microsoft test libraries; nothing depends on demo data.

Depends on: Contoso Customizations, Library Assert, Application Test Library, Tests-TestLibraries.
