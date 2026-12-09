namespace BSC.Contoso.Sales.Freight;

using Microsoft.Sales.Customer;

tableextension 75000 "BSC Customer Ext" extends Customer
{
    fields
    {
        field(75000; "BSC Freight Zone"; Enum "BSC Freight Zone")
        {
            Caption = 'Freight Zone';
            ToolTip = 'Specifies the customer''s freight zone. Pallet freight is charged on posted shipments for customers in zone EU.';
            DataClassification = CustomerContent;
        }
    }
}
