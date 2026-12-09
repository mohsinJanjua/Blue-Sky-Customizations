namespace BSC.Contoso.Integration.Carrier;

page 76503 "BSC Carrier Status Staging"
{
    PageType = List;
    Caption = 'Carrier Status Updates';
    SourceTable = "BSC Carrier Status Staging";
    ApplicationArea = All;
    UsageCategory = Lists;
    AdditionalSearchTerms = 'carrier staging, tracking updates';
    InsertAllowed = false;
    ModifyAllowed = false;
    SourceTableView = sorting("Entry No.") order(descending);

    layout
    {
        area(Content)
        {
            repeater(Updates)
            {
                field("Entry No."; Rec."Entry No.")
                {
                }
                field("External ID"; Rec."External ID")
                {
                }
                field("Carrier Reference"; Rec."Carrier Reference")
                {
                }
                field("Tracking No."; Rec."Tracking No.")
                {
                }
                field("Carrier Status"; Rec."Carrier Status")
                {
                }
                field("Status Date-Time"; Rec."Status Date-Time")
                {
                }
                field("Processing Status"; Rec."Processing Status")
                {
                    StyleExpr = this.ProcessingStatusStyle;
                }
                field("Error Message"; Rec."Error Message")
                {
                }
                field("Freight Entry No."; Rec."Freight Entry No.")
                {
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ProcessNow)
            {
                Caption = 'Process Now';
                ToolTip = 'Apply all received updates to their freight entries now, instead of waiting for the job queue.';
                Image = Start;

                trigger OnAction()
                var
                    CarrierStatusProcess: Codeunit "BSC Carrier Status Process";
                begin
                    CarrierStatusProcess.ProcessReceivedUpdates();
                    CurrPage.Update(false);
                end;
            }
            action(Retry)
            {
                Caption = 'Retry';
                ToolTip = 'Set the selected failed updates back to Received, so they are processed again.';
                Image = Refresh;

                trigger OnAction()
                var
                    CarrierStatusStaging: Record "BSC Carrier Status Staging";
                begin
                    CurrPage.SetSelectionFilter(CarrierStatusStaging);
                    CarrierStatusStaging.SetRange("Processing Status", CarrierStatusStaging."Processing Status"::Error);
                    CarrierStatusStaging.ModifyAll("Error Message", '', true);
                    CarrierStatusStaging.ModifyAll("Processing Status", CarrierStatusStaging."Processing Status"::Received, true);
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';

                actionref(ProcessNow_Promoted; ProcessNow)
                {
                }
                actionref(Retry_Promoted; Retry)
                {
                }
            }
        }
    }

    var
        ProcessingStatusStyle: Text;

    trigger OnAfterGetRecord()
    begin
        case Rec."Processing Status" of
            Rec."Processing Status"::Processed:
                this.ProcessingStatusStyle := Format(PageStyle::Favorable);
            Rec."Processing Status"::Error:
                this.ProcessingStatusStyle := Format(PageStyle::Unfavorable);
            else
                this.ProcessingStatusStyle := Format(PageStyle::Standard);
        end;
    end;
}
