namespace BSC.Contoso.Integration.Carrier;

/// <summary>
/// Inbound API for carrier status updates: POST /api/bsc/contoso/v1.0/companies({id})/carrierStatusUpdates.
/// Updates only land in staging; the job queue applies them, so the carrier is never blocked by our processing.
/// </summary>
page 76502 "BSC Carrier Status API"
{
    PageType = API;
    APIPublisher = 'bsc';
    APIGroup = 'contoso';
    APIVersion = 'v1.0';
    EntityName = 'carrierStatusUpdate';
    EntitySetName = 'carrierStatusUpdates';
    EntityCaption = 'Carrier Status Update';
    EntitySetCaption = 'Carrier Status Updates';
    SourceTable = "BSC Carrier Status Staging";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(externalId; Rec."External ID")
                {
                    Caption = 'External Id';
                }
                field(carrierReference; Rec."Carrier Reference")
                {
                    Caption = 'Carrier Reference';
                }
                field(trackingNumber; Rec."Tracking No.")
                {
                    Caption = 'Tracking Number';
                }
                field(carrierStatus; Rec."Carrier Status")
                {
                    Caption = 'Carrier Status';
                }
                field(statusDateTime; Rec."Status Date-Time")
                {
                    Caption = 'Status Date-Time';
                }
                field(processingStatus; Rec."Processing Status")
                {
                    Caption = 'Processing Status';
                    Editable = false;
                }
                field(lastModifiedDateTime; Rec.SystemModifiedAt)
                {
                    Caption = 'Last Modified Date-Time';
                    Editable = false;
                }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        CarrierStatusIntake: Codeunit "BSC Carrier Status Intake";
    begin
        // A resent update (same External ID) returns the existing row instead of creating a duplicate.
        exit(CarrierStatusIntake.PrepareInsert(Rec));
    end;
}
