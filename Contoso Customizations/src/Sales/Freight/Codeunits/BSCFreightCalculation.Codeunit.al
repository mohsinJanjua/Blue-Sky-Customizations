namespace BSC.Contoso.Sales.Freight;

using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;
using Microsoft.Sales.History;

codeunit 75000 "BSC Freight Calculation"
{
    Access = Internal;

    var
        UnitsPerPalletMissingErr: Label 'Pallet freight can''t be calculated because Units per Pallet is not set. Enter it on the Freight Setup page, then post again.';
        OpenFreightSetupLbl: Label 'Open Freight Setup';

    /// <summary>
    /// Creates one freight entry for a posted sales shipment when the customer is in freight zone EU and freight is enabled.
    /// </summary>
    /// <param name="SalesShipmentNo">The number of the posted sales shipment.</param>
    procedure CreateFreightEntry(SalesShipmentNo: Code[20])
    var
        FreightSetup: Record "BSC Freight Setup";
        SalesShipmentHeader: Record "Sales Shipment Header";
        FreightEntry: Record "BSC Freight Entry";
        FreightZone: Enum "BSC Freight Zone";
        ShippedQuantity: Decimal;
    begin
        if SalesShipmentNo = '' then
            exit;

        FreightSetup.GetRecordOnce();
        if not FreightSetup.Enabled then
            exit;

        SalesShipmentHeader.SetLoadFields("Sell-to Customer No.", "Order No.", "Posting Date");
        if not SalesShipmentHeader.Get(SalesShipmentNo) then
            exit;

        FreightZone := this.GetFreightZone(SalesShipmentHeader."Sell-to Customer No.");
        // AB#5478 - freight is charged per pallet for EU customers only
        if FreightZone <> FreightZone::EU then
            exit;

        ShippedQuantity := this.GetShippedItemQuantity(SalesShipmentNo);
        if ShippedQuantity <= 0 then
            exit;

        this.CheckUnitsPerPallet(FreightSetup);

        FreightEntry.Init();
        FreightEntry.Validate("Shipment No.", SalesShipmentNo);
        FreightEntry.Validate("Order No.", SalesShipmentHeader."Order No.");
        FreightEntry.Validate("Customer No.", SalesShipmentHeader."Sell-to Customer No.");
        FreightEntry.Validate("Freight Zone", FreightZone);
        FreightEntry.Validate("Posting Date", SalesShipmentHeader."Posting Date");
        FreightEntry.Validate(Quantity, ShippedQuantity);
        FreightEntry.Validate("No. of Pallets", this.CalculateNoOfPallets(ShippedQuantity, FreightSetup."Units per Pallet"));
        FreightEntry.Validate("Rate per Pallet (LCY)", FreightSetup."Rate per Pallet (LCY)");
        FreightEntry.Validate("Amount (LCY)", FreightEntry."No. of Pallets" * FreightSetup."Rate per Pallet (LCY)");
        FreightEntry.Insert(true);
    end;

    /// <summary>
    /// Returns the number of pallets needed for a quantity. A part-filled pallet counts as a full pallet.
    /// </summary>
    /// <param name="Quantity">The quantity to put on pallets, in base units.</param>
    /// <param name="UnitsPerPallet">How many base units fit on one pallet. Must be greater than zero.</param>
    /// <returns>The number of pallets, rounded up.</returns>
    procedure CalculateNoOfPallets(Quantity: Decimal; UnitsPerPallet: Decimal): Integer
    begin
        if (Quantity <= 0) or (UnitsPerPallet <= 0) then
            exit(0);
        exit(Round(Quantity / UnitsPerPallet, 1, '>'));
    end;

    local procedure GetFreightZone(CustomerNo: Code[20]): Enum "BSC Freight Zone"
    var
        Customer: Record Customer;
    begin
        Customer.SetLoadFields("BSC Freight Zone");
        if Customer.Get(CustomerNo) then
            exit(Customer."BSC Freight Zone");
        exit(Enum::"BSC Freight Zone"::" ");
    end;

    local procedure GetShippedItemQuantity(SalesShipmentNo: Code[20]): Decimal
    var
        SalesShipmentLine: Record "Sales Shipment Line";
    begin
        SalesShipmentLine.SetRange("Document No.", SalesShipmentNo);
        SalesShipmentLine.SetRange(Type, Enum::"Sales Line Type"::Item);
        SalesShipmentLine.CalcSums("Quantity (Base)");
        exit(SalesShipmentLine."Quantity (Base)");
    end;

    local procedure CheckUnitsPerPallet(FreightSetup: Record "BSC Freight Setup")
    var
        FreightSetupErrorInfo: ErrorInfo;
    begin
        if FreightSetup."Units per Pallet" > 0 then
            exit;

        FreightSetupErrorInfo.Message(this.UnitsPerPalletMissingErr);
        FreightSetupErrorInfo.PageNo(Page::"BSC Freight Setup");
        FreightSetupErrorInfo.AddNavigationAction(this.OpenFreightSetupLbl);
        Error(FreightSetupErrorInfo);
    end;
}
