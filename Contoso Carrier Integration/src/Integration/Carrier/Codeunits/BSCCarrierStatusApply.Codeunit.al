namespace BSC.Contoso.Integration.Carrier;

using BSC.Contoso.Sales.Freight;

/// <summary>
/// Applies one carrier status update from staging to its freight entry. Run through Codeunit.Run so a failing update can be caught and logged.
/// </summary>
codeunit 76506 "BSC Carrier Status Apply"
{
    Access = Internal;
    TableNo = "BSC Carrier Status Staging";

    var
        FreightEntryNotFoundErr: Label 'No freight entry has carrier reference %1.', Comment = '%1 = Carrier Reference';

    trigger OnRun()
    begin
        this.ApplyStatusUpdate(Rec);
    end;

    local procedure ApplyStatusUpdate(var CarrierStatusStaging: Record "BSC Carrier Status Staging")
    var
        FreightEntry: Record "BSC Freight Entry";
    begin
        FreightEntry.SetCurrentKey("BSC Carrier Reference");
        FreightEntry.SetRange("BSC Carrier Reference", CarrierStatusStaging."Carrier Reference");
        if (CarrierStatusStaging."Carrier Reference" = '') or not FreightEntry.FindFirst() then
            Error(this.FreightEntryNotFoundErr, CarrierStatusStaging."Carrier Reference");

        // An older update arriving late must not overwrite a newer status.
        if CarrierStatusStaging."Status Date-Time" >= FreightEntry."BSC Carrier Status Date-Time" then begin
            FreightEntry.Validate("BSC Carrier Status", CarrierStatusStaging."Carrier Status");
            FreightEntry.Validate("BSC Carrier Status Date-Time", CarrierStatusStaging."Status Date-Time");
            if CarrierStatusStaging."Tracking No." <> '' then
                FreightEntry.Validate("BSC Tracking No.", CarrierStatusStaging."Tracking No.");
            FreightEntry.Modify(true);
        end;

        CarrierStatusStaging.Validate("Processing Status", CarrierStatusStaging."Processing Status"::Processed);
        CarrierStatusStaging.Validate("Freight Entry No.", FreightEntry."Entry No.");
        CarrierStatusStaging.Validate("Error Message", '');
        CarrierStatusStaging.Modify(true);
    end;
}
