namespace BSC.Contoso.Integration.Permissions;

using BSC.Contoso.Integration.Carrier;
using BSC.Contoso.Integration.Logging;

permissionset 76502 "BSC CAR - ADMIN"
{
    Assignable = true;
    Caption = 'Contoso Carrier - Admin';
    IncludedPermissionSets = "BSC CAR - USER";

    Permissions =
        tabledata "BSC Carrier Setup" = RIMD,
        tabledata "BSC Carrier Status Staging" = RIMD,
        tabledata "BSC Integration Log Entry" = RD;
}
