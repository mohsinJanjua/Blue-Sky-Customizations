namespace BSC.Contoso.Permissions;

using BSC.Contoso.Sales.Freight;

permissionset 75001 "BSC FRT - USER"
{
    Assignable = true;
    Caption = 'Contoso Freight - User', MaxLength = 30;
    IncludedPermissionSets = "BSC FRT - OBJ";

    // Posting a shipment inserts a freight entry on the user's behalf; entries are never edited.
    Permissions =
        tabledata "BSC Freight Setup" = R,
        tabledata "BSC Freight Entry" = RI;
}
