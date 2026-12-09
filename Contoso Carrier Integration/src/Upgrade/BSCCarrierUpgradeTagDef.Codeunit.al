namespace BSC.Contoso.Integration.Upgrade;

using System.Upgrade;

codeunit 76510 "BSC Carrier Upgrade Tag Def."
{
    Access = Internal;

    var
        CarrierDefaultsTagTok: Label 'BSC-5478-CarrierSetupAndLogRetention-20261209', Locked = true;

    /// <summary>
    /// Returns the upgrade tag for creating the carrier setup and registering the integration log for retention.
    /// </summary>
    /// <returns>The upgrade tag.</returns>
    procedure GetCarrierDefaultsTag(): Code[250]
    begin
        exit(this.CarrierDefaultsTagTok);
    end;

    // New companies get every registered tag, so upgrade steps don't run again for them.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Upgrade Tag", OnGetPerCompanyUpgradeTags, '', false, false)]
    local procedure RegisterPerCompanyTagsOnGetPerCompanyUpgradeTags(var PerCompanyUpgradeTags: List of [Code[250]])
    begin
        PerCompanyUpgradeTags.Add(this.GetCarrierDefaultsTag());
    end;
}
