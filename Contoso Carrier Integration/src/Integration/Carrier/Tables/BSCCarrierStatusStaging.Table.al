namespace BSC.Contoso.Integration.Carrier;

table 76501 "BSC Carrier Status Staging"
{
    Access = Internal;
    Caption = 'Carrier Status Staging';
    DataClassification = CustomerContent;
    DrillDownPageId = "BSC Carrier Status Staging";
    LookupPageId = "BSC Carrier Status Staging";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            ToolTip = 'Specifies the number of the staging entry.';
            AutoIncrement = true;
            Editable = false;
        }
        field(10; "External ID"; Text[50])
        {
            Caption = 'External ID';
            ToolTip = 'Specifies the carrier''s unique ID for this status update. A resent update with the same ID is ignored.';
            NotBlank = true;
        }
        field(20; "Carrier Reference"; Text[50])
        {
            Caption = 'Carrier Reference';
            ToolTip = 'Specifies the carrier''s booking reference that the update belongs to.';
        }
        field(30; "Tracking No."; Text[50])
        {
            Caption = 'Tracking No.';
            ToolTip = 'Specifies the carrier''s tracking number.';
        }
        field(40; "Carrier Status"; Text[30])
        {
            Caption = 'Carrier Status';
            ToolTip = 'Specifies the shipment status reported by the carrier, for example InTransit or Delivered.';
        }
        field(50; "Status Date-Time"; DateTime)
        {
            Caption = 'Status Date-Time';
            ToolTip = 'Specifies when the carrier recorded the status.';
        }
        field(60; "Processing Status"; Enum "BSC Carrier Staging Status")
        {
            Caption = 'Processing Status';
            ToolTip = 'Specifies whether the update is waiting to be processed, was applied to the freight entry, or failed.';
            Editable = false;
        }
        field(70; "Error Message"; Text[250])
        {
            Caption = 'Error Message';
            ToolTip = 'Specifies why processing the update failed.';
            Editable = false;
        }
        field(80; "Freight Entry No."; Integer)
        {
            Caption = 'Freight Entry No.';
            ToolTip = 'Specifies the freight entry that the update was applied to.';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        // Idempotency: one row per carrier update.
        key(ExternalID; "External ID")
        {
            Unique = true;
        }
        // The job queue reads only rows waiting to be processed.
        key(ProcessingStatus; "Processing Status")
        {
        }
    }
}
