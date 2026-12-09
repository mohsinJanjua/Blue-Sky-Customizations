# Contoso Customizations

Contoso's main per-tenant extension.

## Features

### Pallet-based freight (AB#5478)

When a sales shipment is posted for a customer whose **Freight Zone** is **EU**, the extension records one **freight entry** for that shipment:

- Quantity is the total base quantity of the item lines on the shipment.
- Pallets = quantity ÷ **Units per Pallet**, rounded up (a part-filled pallet is a full pallet).
- Amount = pallets × **Rate per Pallet (LCY)**.

The entry is created inside the posting transaction (subscriber to `Sales-Post.OnRunOnBeforeFinalizePosting`), so a freight error stops the shipment from being posted. Invoicing an order that was already shipped doesn't create another entry. Preview posting creates nothing.

| Object | Purpose |
| --- | --- |
| `BSC Freight Zone` (enum) | Blank, EU, Non-EU |
| `BSC Customer Ext` / `BSC Customer Card Ext` | Freight Zone on the customer (Shipping FastTab) |
| `BSC Freight Setup` (table, page) | Enabled, Units per Pallet, Rate per Pallet (LCY) |
| `BSC Freight Entry` (table), `BSC Freight Entries` (page) | One entry per posted shipment |
| `BSC Freight Calculation` | Logic |
| `BSC Freight Subscribers` | Event subscriber, no logic |

## Dependencies

None besides the Microsoft base and system apps. **Contoso Carrier Integration** depends on this app.

## Setup

1. Assign **BSC FRT - USER** to users who post sales shipments, and **BSC FRT - ADMIN** to whoever maintains freight setup.
2. Open **Freight Setup**, enter **Units per Pallet** and **Rate per Pallet (LCY)**, then turn on **Enabled**.
3. Set **Freight Zone** on each customer card (Shipping FastTab).

## Install and upgrade

- `BSC Customizations Install` creates the freight setup record (disabled).
- `BSC Customizations Upgrade` does the same for existing companies, guarded by the upgrade tag `BSC-5478-FreightSetupDefault-20261209`.

## Object IDs

75000–75999. Test app: 76000–76499.
