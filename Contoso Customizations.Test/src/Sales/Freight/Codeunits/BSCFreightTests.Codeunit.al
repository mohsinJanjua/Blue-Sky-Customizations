namespace BSC.Contoso.Test.Sales.Freight;

using BSC.Contoso.Sales.Freight;
using Microsoft.Inventory.Item;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;
using System.TestLibraries.Utilities;

codeunit 76000 "BSC Freight Tests"
{
    Subtype = Test;
    TestIsolation = Codeunit;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        LibraryInventory: Codeunit "Library - Inventory";
        LibraryLowerPermissions: Codeunit "Library - Lower Permissions";
        LibrarySales: Codeunit "Library - Sales";
        UnitsPerPalletMissingTxt: Label 'Units per Pallet is not set', Locked = true;

    [Test]
    procedure PostingShipmentForEUCustomerCreatesFreightEntry()
    var
        SalesHeader: Record "Sales Header";
        FreightEntry: Record "BSC Freight Entry";
        ShipmentNo: Code[20];
    begin
        // [FEATURE] [Freight]
        // [SCENARIO] Posting a shipment for an EU customer creates one freight entry, charged per started pallet
        // [GIVEN] Freight enabled with 10 units per pallet at 40 per pallet
        this.SetupFreight(true, 10, 40);
        // [GIVEN] A sales order for 25 units for a customer in freight zone EU
        this.CreateSalesOrder(SalesHeader, Enum::"BSC Freight Zone"::EU, 25);

        // [WHEN] The order is shipped by a user with the freight user permission set
        this.LowerPermissionsToSalesPosting();
        ShipmentNo := LibrarySales.PostSalesDocument(SalesHeader, true, false);

        // [THEN] One freight entry exists for the shipment, with 3 pallets and an amount of 120
        FreightEntry.SetRange("Shipment No.", ShipmentNo);
        Assert.RecordCount(FreightEntry, 1);
        FreightEntry.FindFirst();
        Assert.AreEqual(SalesHeader."No.", FreightEntry."Order No.", 'Order No. on the freight entry');
        Assert.AreEqual(3, FreightEntry."No. of Pallets", 'No. of Pallets on the freight entry');
        Assert.AreEqual(120, FreightEntry."Amount (LCY)", 'Amount (LCY) on the freight entry');
    end;

    [Test]
    procedure PalletCountRoundsUpForPartFilledPallet()
    var
        FreightCalculation: Codeunit "BSC Freight Calculation";
    begin
        // [FEATURE] [Freight]
        // [SCENARIO] A part-filled pallet is charged as a full pallet, and an exact fit is not rounded up
        // [GIVEN] 10 units fit on a pallet
        // [WHEN] Pallets are calculated for 25 and for 20 units
        // [THEN] 25 units need 3 pallets and 20 units need 2
        Assert.AreEqual(3, FreightCalculation.CalculateNoOfPallets(25, 10), 'Pallets for 25 units');
        Assert.AreEqual(2, FreightCalculation.CalculateNoOfPallets(20, 10), 'Pallets for 20 units');
    end;

    [Test]
    procedure PostingShipmentForNonEUCustomerCreatesNoFreightEntry()
    var
        SalesHeader: Record "Sales Header";
        FreightEntry: Record "BSC Freight Entry";
        ShipmentNo: Code[20];
    begin
        // [FEATURE] [Freight]
        // [SCENARIO] No freight is charged for customers outside freight zone EU
        // [GIVEN] Freight enabled
        this.SetupFreight(true, 10, 40);
        // [GIVEN] A sales order for a customer in freight zone Non-EU
        this.CreateSalesOrder(SalesHeader, Enum::"BSC Freight Zone"::"Non-EU", 25);

        // [WHEN] The order is shipped
        this.LowerPermissionsToSalesPosting();
        ShipmentNo := LibrarySales.PostSalesDocument(SalesHeader, true, false);

        // [THEN] No freight entry exists for the shipment
        FreightEntry.SetRange("Shipment No.", ShipmentNo);
        Assert.RecordIsEmpty(FreightEntry);
    end;

    [Test]
    procedure InvoicingShippedOrderCreatesNoSecondFreightEntry()
    var
        SalesHeader: Record "Sales Header";
        FreightEntry: Record "BSC Freight Entry";
    begin
        // [FEATURE] [Freight]
        // [SCENARIO] Freight is charged once per shipment, not again when the order is invoiced
        // [GIVEN] Freight enabled and a shipped sales order for an EU customer
        this.SetupFreight(true, 10, 40);
        this.CreateSalesOrder(SalesHeader, Enum::"BSC Freight Zone"::EU, 25);
        this.LowerPermissionsToSalesPosting();
        LibrarySales.PostSalesDocument(SalesHeader, true, false);

        // [WHEN] The order is invoiced
        SalesHeader.Find();
        LibrarySales.PostSalesDocument(SalesHeader, false, true);

        // [THEN] The order still has exactly one freight entry
        FreightEntry.SetRange("Order No.", SalesHeader."No.");
        Assert.RecordCount(FreightEntry, 1);
    end;

    [Test]
    procedure PostingShipmentWithFreightDisabledCreatesNoFreightEntry()
    var
        SalesHeader: Record "Sales Header";
        FreightEntry: Record "BSC Freight Entry";
        ShipmentNo: Code[20];
    begin
        // [FEATURE] [Freight]
        // [SCENARIO] No freight is charged while freight is disabled in setup
        // [GIVEN] Freight disabled, and a sales order for an EU customer
        this.SetupFreight(false, 10, 40);
        this.CreateSalesOrder(SalesHeader, Enum::"BSC Freight Zone"::EU, 25);

        // [WHEN] The order is shipped
        this.LowerPermissionsToSalesPosting();
        ShipmentNo := LibrarySales.PostSalesDocument(SalesHeader, true, false);

        // [THEN] No freight entry exists for the shipment
        FreightEntry.SetRange("Shipment No.", ShipmentNo);
        Assert.RecordIsEmpty(FreightEntry);
    end;

    [Test]
    procedure MissingUnitsPerPalletStopsShipmentPosting()
    var
        SalesHeader: Record "Sales Header";
        FreightEntry: Record "BSC Freight Entry";
    begin
        // [FEATURE] [Freight]
        // [SCENARIO] Shipping to an EU customer without a pallet size fails with an actionable error, and nothing is posted
        // [GIVEN] Freight enabled but Units per Pallet is 0
        this.SetupFreight(true, 0, 40);
        // [GIVEN] A sales order for an EU customer
        this.CreateSalesOrder(SalesHeader, Enum::"BSC Freight Zone"::EU, 25);

        // [WHEN] The order is shipped
        this.LowerPermissionsToSalesPosting();
        asserterror LibrarySales.PostSalesDocument(SalesHeader, true, false);

        // [THEN] Posting fails with the Units per Pallet error, and no freight entry was created
        Assert.ExpectedError(this.UnitsPerPalletMissingTxt);
        FreightEntry.SetRange("Order No.", SalesHeader."No.");
        Assert.RecordIsEmpty(FreightEntry);
    end;

    local procedure SetupFreight(IsEnabled: Boolean; UnitsPerPallet: Decimal; RatePerPallet: Decimal)
    var
        FreightSetup: Record "BSC Freight Setup";
    begin
        FreightSetup.InsertIfNotExists();
        FreightSetup.Get();
        FreightSetup.Validate(Enabled, IsEnabled);
        FreightSetup.Validate("Units per Pallet", UnitsPerPallet);
        FreightSetup.Validate("Rate per Pallet (LCY)", RatePerPallet);
        FreightSetup.Modify(true);
    end;

    local procedure CreateSalesOrder(var SalesHeader: Record "Sales Header"; FreightZone: Enum "BSC Freight Zone"; Quantity: Decimal)
    var
        Customer: Record Customer;
        Item: Record Item;
        SalesLine: Record "Sales Line";
    begin
        LibrarySales.CreateCustomer(Customer);
        Customer.Validate("BSC Freight Zone", FreightZone);
        Customer.Modify(true);
        LibraryInventory.CreateItem(Item);
        LibrarySales.CreateSalesHeader(SalesHeader, SalesHeader."Document Type"::Order, Customer."No.");
        LibrarySales.CreateSalesLine(SalesLine, SalesHeader, SalesLine.Type::Item, Item."No.", Quantity);
    end;

    local procedure LowerPermissionsToSalesPosting()
    begin
        LibraryLowerPermissions.SetSalesDocsPost();
        LibraryLowerPermissions.AddPermissionSet('BSC FRT - USER');
    end;
}
