namespace BSC.Contoso.Permissions;

using BSC.Contoso.Sales.Freight;

permissionset 75002 "BSC FRT - ADMIN"
{
    Assignable = true;
    Caption = 'Contoso Freight - Admin', MaxLength = 30;
    IncludedPermissionSets = "BSC FRT - USER";

    Permissions =
        tabledata "BSC Freight Setup" = RIMD;
}
