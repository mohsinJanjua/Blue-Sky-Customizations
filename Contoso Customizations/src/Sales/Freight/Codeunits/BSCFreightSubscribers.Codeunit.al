namespace BSC.Contoso.Sales.Freight;

using Microsoft.Finance.GeneralLedger.Posting;
using Microsoft.Sales.Document;
using Microsoft.Sales.History;
using Microsoft.Sales.Posting;

codeunit 75001 "BSC Freight Subscribers"
{
    Access = Internal;

    // OnRunOnBeforeFinalizePosting is raised after the shipment lines are posted and before Sales-Post commits.
    // Subscribing here keeps the freight entry in the posting transaction: if freight fails, the shipment is
    // rolled back too. OnAfterPostSalesDoc was not used because it is raised after the commit.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", OnRunOnBeforeFinalizePosting, '', false, false)]
    local procedure CreateFreightEntryOnRunOnBeforeFinalizePosting(var SalesHeader: Record "Sales Header"; var SalesShipmentHeader: Record "Sales Shipment Header"; var SalesInvoiceHeader: Record "Sales Invoice Header"; var SalesCrMemoHeader: Record "Sales Cr.Memo Header"; var ReturnReceiptHeader: Record "Return Receipt Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; CommitIsSuppressed: Boolean; GenJnlLineExtDocNo: Code[35]; var EverythingInvoiced: Boolean; GenJnlLineDocNo: Code[20]; SrcCode: Code[10]; PreviewMode: Boolean)
    var
        FreightCalculation: Codeunit "BSC Freight Calculation";
    begin
        if PreviewMode or not SalesHeader.Ship then
            exit;
        FreightCalculation.CreateFreightEntry(SalesShipmentHeader."No.");
    end;
}
