namespace BSC.Contoso.Integration.Permissions;

using BSC.Contoso.Integration.Carrier;
using BSC.Contoso.Integration.Logging;
using BSC.Contoso.Permissions;
using BSC.Contoso.Sales.Freight;

permissionset 76501 "BSC CAR - USER"
{
    Assignable = true;
    Caption = 'Contoso Carrier - User', MaxLength = 30;
    IncludedPermissionSets = "BSC CAR - OBJ", "BSC FRT - USER";

    // Booking stores the carrier reference on the freight entry and writes the integration log.
    // Processing status updates (Process Now) changes staging rows and freight entries.
    Permissions =
        tabledata "BSC Carrier Setup" = R,
        tabledata "BSC Carrier Status Staging" = RM,
        tabledata "BSC Integration Log Entry" = RI,
        tabledata "BSC Freight Entry" = RM;
}
