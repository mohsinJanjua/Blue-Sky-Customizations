namespace BSC.Contoso.Integration.Upgrade;

using BSC.Contoso.Integration.Install;
using System.Upgrade;

codeunit 76509 "BSC Carrier Upgrade"
{
    Subtype = Upgrade;
    Access = Internal;

    trigger OnUpgradePerCompany()
    begin
        this.ApplyCarrierDefaults();
    end;

    local procedure ApplyCarrierDefaults()
    var
        CarrierDefaults: Codeunit "BSC Carrier Defaults";
        UpgradeTag: Codeunit "Upgrade Tag";
        UpgradeTagDef: Codeunit "BSC Carrier Upgrade Tag Def.";
    begin
        if UpgradeTag.HasUpgradeTag(UpgradeTagDef.GetCarrierDefaultsTag()) then
            exit;
        CarrierDefaults.Apply();
        UpgradeTag.SetUpgradeTag(UpgradeTagDef.GetCarrierDefaultsTag());
    end;
}
