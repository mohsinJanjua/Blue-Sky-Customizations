namespace BSC.Contoso.Sales.Freight;

using Microsoft.Sales.Customer;
using Microsoft.Sales.History;

table 75001 "BSC Freight Entry"
{
    // Public because Contoso Carrier Integration extends and updates freight entries.
    Access = Public;
    Caption = 'Freight Entry';
    DataClassification = CustomerContent;
    DrillDownPageId = "BSC Freight Entries";
    LookupPageId = "BSC Freight Entries";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            ToolTip = 'Specifies the number of the freight entry.';
            AutoIncrement = true;
            Editable = false;
        }
        field(10; "Shipment No."; Code[20])
        {
            Caption = 'Shipment No.';
            ToolTip = 'Specifies the posted sales shipment that the freight is charged for.';
            TableRelation = "Sales Shipment Header";
            Editable = false;
        }
        field(20; "Order No."; Code[20])
        {
            Caption = 'Order No.';
            ToolTip = 'Specifies the sales order that the shipment was posted from.';
            Editable = false;
        }
        field(30; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            ToolTip = 'Specifies the customer that the goods were shipped to.';
            TableRelation = Customer;
            Editable = false;
        }
        field(40; "Freight Zone"; Enum "BSC Freight Zone")
        {
            Caption = 'Freight Zone';
            ToolTip = 'Specifies the customer''s freight zone when the shipment was posted.';
            Editable = false;
        }
        field(50; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
            ToolTip = 'Specifies the posting date of the shipment.';
            Editable = false;
        }
        field(60; Quantity; Decimal)
        {
            Caption = 'Quantity';
            ToolTip = 'Specifies the total item quantity shipped.';
            DecimalPlaces = 0 : 5;
            Editable = false;
        }
        field(70; "No. of Pallets"; Integer)
        {
            Caption = 'No. of Pallets';
            ToolTip = 'Specifies how many pallets are charged, with part-filled pallets counted as full pallets.';
            Editable = false;
        }
        field(80; "Rate per Pallet (LCY)"; Decimal)
        {
            Caption = 'Rate per Pallet (LCY)';
            ToolTip = 'Specifies the rate per pallet that was used, in local currency.';
            AutoFormatType = 1;
            Editable = false;
        }
        field(90; "Amount (LCY)"; Decimal)
        {
            Caption = 'Amount (LCY)';
            ToolTip = 'Specifies the freight amount, in local currency.';
            AutoFormatType = 1;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        // Filters freight entries per customer and period on the list page.
        key(CustomerDate; "Customer No.", "Posting Date")
        {
        }
        // Looks up the entry for a shipment, for example when the carrier reports a status.
        key(Shipment; "Shipment No.")
        {
        }
    }
}
