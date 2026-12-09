namespace BSC.Contoso.Sales.Freight;

using Microsoft.Sales.Customer;

pageextension 75000 "BSC Customer Card Ext" extends "Customer Card"
{
    layout
    {
        addlast(Shipping)
        {
            field("BSC Freight Zone"; Rec."BSC Freight Zone")
            {
                ApplicationArea = All;
                Importance = Additional;
            }
        }
    }
}
