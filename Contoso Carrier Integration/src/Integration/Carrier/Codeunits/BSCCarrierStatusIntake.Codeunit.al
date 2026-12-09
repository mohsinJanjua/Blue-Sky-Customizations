namespace BSC.Contoso.Integration.Carrier;

codeunit 76511 "BSC Carrier Status Intake"
{
    Access = Internal;

    /// <summary>
    /// Prepares an incoming carrier status update for insert into staging. Inbound calls are idempotent by External ID:
    /// when the update was already received, the existing row is returned and nothing is inserted.
    /// </summary>
    /// <param name="CarrierStatusStaging">The incoming update. Replaced by the existing row when it is a resend.</param>
    /// <returns>True when the update is new and should be inserted.</returns>
    procedure PrepareInsert(var CarrierStatusStaging: Record "BSC Carrier Status Staging"): Boolean
    var
        ExistingStaging: Record "BSC Carrier Status Staging";
    begin
        CarrierStatusStaging.TestField("External ID");
        ExistingStaging.SetCurrentKey("External ID");
        ExistingStaging.SetRange("External ID", CarrierStatusStaging."External ID");
        if ExistingStaging.FindFirst() then begin
            CarrierStatusStaging := ExistingStaging;
            exit(false);
        end;

        CarrierStatusStaging.Validate("Processing Status", CarrierStatusStaging."Processing Status"::Received);
        CarrierStatusStaging.Validate("Error Message", '');
        CarrierStatusStaging.Validate("Freight Entry No.", 0);
        exit(true);
    end;
}
