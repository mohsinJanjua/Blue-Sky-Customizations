namespace BSC.Contoso.Integration.Carrier;

enum 76500 "BSC Carrier Staging Status"
{
    Extensible = false;
    Caption = 'Carrier Staging Status';

    value(0; Received)
    {
        Caption = 'Received';
    }
    value(1; Processed)
    {
        Caption = 'Processed';
    }
    value(2; Error)
    {
        Caption = 'Error';
    }
}
