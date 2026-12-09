namespace BSC.Contoso.Integration.Permissions;

using BSC.Contoso.Integration.Carrier;
using BSC.Contoso.Integration.Install;
using BSC.Contoso.Integration.Logging;
using BSC.Contoso.Integration.Upgrade;

permissionset 76500 "BSC CAR - OBJ"
{
    Assignable = false;
    Caption = 'Contoso Carrier - Objects', MaxLength = 30;

    Permissions =
        table "BSC Carrier Setup" = X,
        table "BSC Carrier Status Staging" = X,
        table "BSC Integration Log Entry" = X,
        page "BSC Carrier Setup" = X,
        page "BSC Carrier API Key Dialog" = X,
        page "BSC Carrier Status API" = X,
        page "BSC Carrier Status Staging" = X,
        page "BSC Integration Log Entries" = X,
        codeunit "BSC Carrier Http" = X,
        codeunit "BSC Carrier Booking Json" = X,
        codeunit "BSC Carrier Job Queue Mgt." = X,
        codeunit "BSC Carrier Booking" = X,
        codeunit "BSC Carrier Status Process" = X,
        codeunit "BSC Carrier Status Apply" = X,
        codeunit "BSC Integration Log Mgt." = X,
        codeunit "BSC Carrier Install" = X,
        codeunit "BSC Carrier Upgrade" = X,
        codeunit "BSC Carrier Upgrade Tag Def." = X,
        codeunit "BSC Carrier Status Intake" = X,
        codeunit "BSC Carrier Defaults" = X;
}
