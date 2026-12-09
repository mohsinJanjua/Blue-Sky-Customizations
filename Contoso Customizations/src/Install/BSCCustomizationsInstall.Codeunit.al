namespace BSC.Contoso.Install;

using BSC.Contoso.Sales.Freight;
using BSC.Contoso.Upgrade;
using System.Upgrade;

codeunit 75002 "BSC Customizations Install"
{
    Subtype = Install;
    Access = Internal;

    trigger OnInstallAppPerCompany()
    var
        FreightSetup: Record "BSC Freight Setup";
        UpgradeTag: Codeunit "Upgrade Tag";
        UpgradeTagDef: Codeunit "BSC Cust. Upgrade Tag Def.";
    begin
        // Freight starts disabled; a consultant enters pallet size and rate before enabling it.
        FreightSetup.InsertIfNotExists();
        if not UpgradeTag.HasUpgradeTag(UpgradeTagDef.GetFreightSetupDefaultTag()) then
            UpgradeTag.SetUpgradeTag(UpgradeTagDef.GetFreightSetupDefaultTag());
    end;
}
