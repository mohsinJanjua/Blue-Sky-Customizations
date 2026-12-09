namespace BSC.Contoso.Integration.Carrier;

using BSC.Contoso.Integration.Logging;

page 76500 "BSC Carrier Setup"
{
    PageType = Card;
    Caption = 'Carrier Setup';
    SourceTable = "BSC Carrier Setup";
    ApplicationArea = All;
    UsageCategory = Administration;
    AdditionalSearchTerms = 'carrier integration, freight booking, Contoso carrier';
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field(Enabled; Rec.Enabled)
                {
                }
                field("Base URL"; Rec."Base URL")
                {
                    Importance = Promoted;
                }
                field(ApiKeyStored; this.ApiKeyStored)
                {
                    Caption = 'API Key Stored';
                    ToolTip = 'Specifies whether an API key for the carrier is stored. Use the Set API Key action to enter or replace it.';
                    Editable = false;
                }
            }
            group(Retries)
            {
                Caption = 'Retries';

                field("Max. Retries"; Rec."Max. Retries")
                {
                }
                field("Retry Delay (ms)"; Rec."Retry Delay (ms)")
                {
                    Importance = Additional;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetApiKey)
            {
                Caption = 'Set API Key';
                ToolTip = 'Enter or replace the carrier API key. The key is stored encrypted and is never shown again.';
                Image = EncryptionKeys;

                trigger OnAction()
                var
                    CarrierApiKeyDialog: Page "BSC Carrier API Key Dialog";
                begin
                    if CarrierApiKeyDialog.RunModal() <> Action::OK then
                        exit;
                    Rec.SetApiKey(CarrierApiKeyDialog.GetApiKey());
                    this.ApiKeyStored := Rec.HasApiKey();
                end;
            }
            action(CreateJobQueueEntry)
            {
                Caption = 'Create Job Queue Entry';
                ToolTip = 'Create a recurring job queue entry that processes received carrier status updates every 5 minutes.';
                Image = Job;

                trigger OnAction()
                var
                    CarrierJobQueueMgt: Codeunit "BSC Carrier Job Queue Mgt.";
                begin
                    CarrierJobQueueMgt.CreateStatusProcessJobQueueEntry();
                end;
            }
        }
        area(Navigation)
        {
            action(StatusStaging)
            {
                Caption = 'Carrier Status Updates';
                ToolTip = 'View status updates received from the carrier and whether they were processed.';
                Image = Status;
                RunObject = page "BSC Carrier Status Staging";
            }
            action(IntegrationLog)
            {
                Caption = 'Integration Log';
                ToolTip = 'View every call made to the carrier, with masked request and response bodies.';
                Image = Log;
                RunObject = page "BSC Integration Log Entries";
            }
            action(JobQueueEntries)
            {
                Caption = 'Job Queue Entries';
                ToolTip = 'View the job queue entry that processes carrier status updates.';
                Image = JobListSetup;

                trigger OnAction()
                var
                    CarrierJobQueueMgt: Codeunit "BSC Carrier Job Queue Mgt.";
                begin
                    CarrierJobQueueMgt.ShowStatusProcessJobQueueEntries();
                end;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';

                actionref(SetApiKey_Promoted; SetApiKey)
                {
                }
                actionref(CreateJobQueueEntry_Promoted; CreateJobQueueEntry)
                {
                }
            }
            group(Category_Navigate)
            {
                Caption = 'Navigate';

                actionref(StatusStaging_Promoted; StatusStaging)
                {
                }
                actionref(IntegrationLog_Promoted; IntegrationLog)
                {
                }
            }
        }
    }

    var
        ApiKeyStored: Boolean;

    trigger OnOpenPage()
    begin
        Rec.InsertIfNotExists();
        this.ApiKeyStored := Rec.HasApiKey();
    end;
}
