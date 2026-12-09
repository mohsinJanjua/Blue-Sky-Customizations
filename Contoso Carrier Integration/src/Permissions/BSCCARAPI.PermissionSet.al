namespace BSC.Contoso.Integration.Permissions;

using BSC.Contoso.Integration.Carrier;

permissionset 76503 "BSC CAR - API"
{
    Assignable = true;
    Caption = 'Contoso Carrier - Inbound API', MaxLength = 30;
    IncludedPermissionSets = "BSC CAR - OBJ";

    // For the carrier's Microsoft Entra application: it may only post status updates into staging
    // and read them back (needed for idempotent resends). Processing runs as the job queue user.
    Permissions =
        tabledata "BSC Carrier Status Staging" = RI;
}
