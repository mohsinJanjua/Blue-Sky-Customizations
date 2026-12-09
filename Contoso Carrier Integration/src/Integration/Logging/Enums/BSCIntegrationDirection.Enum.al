namespace BSC.Contoso.Integration.Logging;

enum 76501 "BSC Integration Direction"
{
    Extensible = false;
    Caption = 'Integration Direction';

    value(0; Outbound)
    {
        Caption = 'Outbound';
    }
    value(1; Inbound)
    {
        Caption = 'Inbound';
    }
}
