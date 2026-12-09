namespace BSC.Contoso.Sales.Freight;

enum 75000 "BSC Freight Zone"
{
    Extensible = false;
    Caption = 'Freight Zone';

    value(0; " ")
    {
        Caption = ' ', Locked = true;
    }
    value(1; EU)
    {
        Caption = 'EU';
    }
    value(2; "Non-EU")
    {
        Caption = 'Non-EU';
    }
}
