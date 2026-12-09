namespace BSC.Contoso.Integration.Install;

using BSC.Contoso.Integration.Carrier;
using BSC.Contoso.Integration.Logging;
using System.DataAdministration;

/// <summary>
/// Default data shared by install and upgrade: the carrier setup record and retention registration for the integration log.
/// </summary>
codeunit 76512 "BSC Carrier Defaults"
{
    Access = Internal;

    /// <summary>
    /// Creates the carrier setup record (disabled) and allows the integration log in retention policies.
    /// </summary>
    procedure Apply()
    var
        CarrierSetup: Record "BSC Carrier Setup";
        RetenPolAllowedTables: Codeunit "Reten. Pol. Allowed Tables";
    begin
        CarrierSetup.InsertIfNotExists();
        // Lets an admin set up a retention policy so the standard retention job deletes old log entries.
        RetenPolAllowedTables.AddAllowedTable(Database::"BSC Integration Log Entry");
    end;
}
