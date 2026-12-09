namespace BSC.Contoso.Sales.Freight;

using Microsoft.Foundation.Navigate;
using Microsoft.Sales.Customer;
using Microsoft.Sales.History;

page 75001 "BSC Freight Entries"
{
    PageType = List;
    Caption = 'Freight Entries';
    SourceTable = "BSC Freight Entry";
    ApplicationArea = All;
    UsageCategory = History;
    AdditionalSearchTerms = 'pallet freight, shipment freight';
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    SourceTableView = sorting("Entry No.") order(descending);

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Entry No."; Rec."Entry No.")
                {
                }
                field("Posting Date"; Rec."Posting Date")
                {
                }
                field("Shipment No."; Rec."Shipment No.")
                {
                }
                field("Order No."; Rec."Order No.")
                {
                }
                field("Customer No."; Rec."Customer No.")
                {
                }
                field("Freight Zone"; Rec."Freight Zone")
                {
                }
                field(Quantity; Rec.Quantity)
                {
                }
                field("No. of Pallets"; Rec."No. of Pallets")
                {
                }
                field("Rate per Pallet (LCY)"; Rec."Rate per Pallet (LCY)")
                {
                }
                field("Amount (LCY)"; Rec."Amount (LCY)")
                {
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(FindEntries)
            {
                Caption = 'Find Entries';
                ToolTip = 'Find all entries and documents that exist for the shipment on the selected freight entry.';
                Image = Navigate;

                trigger OnAction()
                var
                    Navigate: Page Navigate;
                begin
                    Navigate.SetDoc(Rec."Posting Date", Rec."Shipment No.");
                    Navigate.Run();
                end;
            }
        }
        area(Navigation)
        {
            action(PostedShipment)
            {
                Caption = 'Posted Shipment';
                ToolTip = 'Open the posted sales shipment that the freight was charged for.';
                Image = Shipment;
                RunObject = page "Posted Sales Shipment";
                RunPageLink = "No." = field("Shipment No.");
            }
            action(CustomerCard)
            {
                Caption = 'Customer';
                ToolTip = 'Open the card of the customer that the goods were shipped to.';
                Image = Customer;
                RunObject = page "Customer Card";
                RunPageLink = "No." = field("Customer No.");
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';

                actionref(FindEntries_Promoted; FindEntries)
                {
                }
            }
            group(Category_Navigate)
            {
                Caption = 'Navigate';

                actionref(PostedShipment_Promoted; PostedShipment)
                {
                }
                actionref(CustomerCard_Promoted; CustomerCard)
                {
                }
            }
        }
    }
}
