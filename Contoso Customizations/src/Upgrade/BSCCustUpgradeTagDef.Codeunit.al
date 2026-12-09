namespace BSC.Contoso.Upgrade;

using System.Upgrade;

codeunit 75004 "BSC Cust. Upgrade Tag Def."
{
    Access = Internal;

    var
        FreightSetupDefaultTagTok: Label 'BSC-5478-FreightSetupDefault-20261209', Locked = true;

    /// <summary>
    /// Returns the upgrade tag for creating the default freight setup record.
    /// </summary>
    /// <returns>The upgrade tag.</returns>
    procedure GetFreightSetupDefaultTag(): Code[250]
    begin
        exit(this.FreightSetupDefaultTagTok);
    end;

    // New companies get every registered tag, so upgrade steps don't run again for them.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Upgrade Tag", OnGetPerCompanyUpgradeTags, '', false, false)]
    local procedure RegisterPerCompanyTagsOnGetPerCompanyUpgradeTags(var PerCompanyUpgradeTags: List of [Code[250]])
    begin
        PerCompanyUpgradeTags.Add(this.GetFreightSetupDefaultTag());
    end;
}
