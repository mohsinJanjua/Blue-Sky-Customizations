namespace BSC.Contoso.Upgrade;

using BSC.Contoso.Sales.Freight;
using System.Upgrade;

codeunit 75003 "BSC Customizations Upgrade"
{
    Subtype = Upgrade;
    Access = Internal;

    trigger OnUpgradePerCompany()
    begin
        this.CreateFreightSetupDefault();
    end;

    local procedure CreateFreightSetupDefault()
    var
        FreightSetup: Record "BSC Freight Setup";
        UpgradeTag: Codeunit "Upgrade Tag";
        UpgradeTagDef: Codeunit "BSC Cust. Upgrade Tag Def.";
    begin
        if UpgradeTag.HasUpgradeTag(UpgradeTagDef.GetFreightSetupDefaultTag()) then
            exit;
        FreightSetup.InsertIfNotExists();
        UpgradeTag.SetUpgradeTag(UpgradeTagDef.GetFreightSetupDefaultTag());
    end;
}
