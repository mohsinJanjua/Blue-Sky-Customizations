namespace BSC.Contoso.Integration.Install;

using BSC.Contoso.Integration.Upgrade;
using System.Upgrade;

codeunit 76508 "BSC Carrier Install"
{
    Subtype = Install;
    Access = Internal;

    trigger OnInstallAppPerCompany()
    var
        CarrierDefaults: Codeunit "BSC Carrier Defaults";
        UpgradeTag: Codeunit "Upgrade Tag";
        UpgradeTagDef: Codeunit "BSC Carrier Upgrade Tag Def.";
    begin
        CarrierDefaults.Apply();
        if not UpgradeTag.HasUpgradeTag(UpgradeTagDef.GetCarrierDefaultsTag()) then
            UpgradeTag.SetUpgradeTag(UpgradeTagDef.GetCarrierDefaultsTag());
    end;
}
