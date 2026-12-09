namespace BSC.Contoso.Permissions;

using BSC.Contoso.Install;
using BSC.Contoso.Sales.Freight;
using BSC.Contoso.Upgrade;

permissionset 75000 "BSC FRT - OBJ"
{
    Assignable = false;
    Caption = 'Contoso Freight - Objects', MaxLength = 30;

    Permissions =
        table "BSC Freight Setup" = X,
        table "BSC Freight Entry" = X,
        page "BSC Freight Setup" = X,
        page "BSC Freight Entries" = X,
        codeunit "BSC Freight Calculation" = X,
        codeunit "BSC Freight Subscribers" = X,
        codeunit "BSC Customizations Install" = X,
        codeunit "BSC Customizations Upgrade" = X,
        codeunit "BSC Cust. Upgrade Tag Def." = X;
}
