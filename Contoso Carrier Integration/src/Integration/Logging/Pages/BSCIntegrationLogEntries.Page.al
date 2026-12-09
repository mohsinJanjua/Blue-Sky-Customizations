namespace BSC.Contoso.Integration.Logging;

page 76504 "BSC Integration Log Entries"
{
    PageType = List;
    Caption = 'Integration Log Entries';
    SourceTable = "BSC Integration Log Entry";
    ApplicationArea = All;
    UsageCategory = History;
    AdditionalSearchTerms = 'carrier log, API log, integration errors';
    Editable = false;
    SourceTableView = sorting("Entry No.") order(descending);

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Entry No."; Rec."Entry No.")
                {
                }
                field(SystemCreatedAt; Rec.SystemCreatedAt)
                {
                    Caption = 'Created At';
                    ToolTip = 'Specifies when the call was made.';
                }
                field(Direction; Rec.Direction)
                {
                }
                field(Method; Rec.Method)
                {
                }
                field(URL; Rec.URL)
                {
                }
                field("HTTP Status Code"; Rec."HTTP Status Code")
                {
                }
                field(Success; Rec.Success)
                {
                }
                field("Retry Count"; Rec."Retry Count")
                {
                }
                field("Error Message"; Rec."Error Message")
                {
                }
                field("Correlation ID"; Rec."Correlation ID")
                {
                    Visible = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowRequest)
            {
                Caption = 'Show Request';
                ToolTip = 'Show the masked request body of the selected call.';
                Image = ViewDetails;

                trigger OnAction()
                begin
                    Message(this.BodyMsg, Rec.GetRequestText());
                end;
            }
            action(ShowResponse)
            {
                Caption = 'Show Response';
                ToolTip = 'Show the masked response body of the selected call.';
                Image = ViewDetails;

                trigger OnAction()
                begin
                    Message(this.BodyMsg, Rec.GetResponseText());
                end;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';

                actionref(ShowRequest_Promoted; ShowRequest)
                {
                }
                actionref(ShowResponse_Promoted; ShowResponse)
                {
                }
            }
        }
    }

    var
        BodyMsg: Label '%1', Locked = true, Comment = '%1 = Masked request or response body';
}
