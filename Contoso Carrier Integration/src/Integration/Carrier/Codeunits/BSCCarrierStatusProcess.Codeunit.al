namespace BSC.Contoso.Integration.Carrier;

using System.Threading;

/// <summary>
/// Job queue codeunit: applies received carrier status updates from staging to freight entries.
/// </summary>
codeunit 76505 "BSC Carrier Status Process"
{
    Access = Internal;
    TableNo = "Job Queue Entry";

    trigger OnRun()
    begin
        this.ProcessReceivedUpdates();
    end;

    /// <summary>
    /// Applies every staging row with status Received. A row that fails is marked Error with the reason, and the others still run.
    /// </summary>
    procedure ProcessReceivedUpdates()
    var
        CarrierSetup: Record "BSC Carrier Setup";
        EntryNo: Integer;
    begin
        CarrierSetup.GetRecordOnce();
        if not CarrierSetup.Enabled then
            exit;

        foreach EntryNo in this.GetReceivedEntryNos() do
            this.ProcessEntry(EntryNo);
    end;

    local procedure GetReceivedEntryNos() EntryNos: List of [Integer]
    var
        CarrierStatusStaging: Record "BSC Carrier Status Staging";
    begin
        CarrierStatusStaging.SetCurrentKey("Processing Status");
        CarrierStatusStaging.SetRange("Processing Status", CarrierStatusStaging."Processing Status"::Received);
        CarrierStatusStaging.SetLoadFields("Entry No.");
        if CarrierStatusStaging.FindSet() then
            repeat
                EntryNos.Add(CarrierStatusStaging."Entry No.");
            until CarrierStatusStaging.Next() = 0;
    end;

    local procedure ProcessEntry(EntryNo: Integer)
    var
        CarrierStatusStaging: Record "BSC Carrier Status Staging";
    begin
        // Each update is committed on its own: Codeunit.Run needs a clean transaction to catch errors,
        // and one bad update must not roll back the updates processed before it.
        Commit();
        CarrierStatusStaging.Get(EntryNo);
        ClearLastError();
        if Codeunit.Run(Codeunit::"BSC Carrier Status Apply", CarrierStatusStaging) then
            exit;

        CarrierStatusStaging.Get(EntryNo);
        CarrierStatusStaging.Validate("Processing Status", CarrierStatusStaging."Processing Status"::Error);
        CarrierStatusStaging.Validate("Error Message", CopyStr(GetLastErrorText(), 1, MaxStrLen(CarrierStatusStaging."Error Message")));
        CarrierStatusStaging.Modify(true);
    end;
}
