namespace BSC.Contoso.Integration.Carrier;

using BSC.Contoso.Integration.Logging;
using BSC.Contoso.Sales.Freight;

pageextension 76500 "BSC Freight Entries Ext" extends "BSC Freight Entries"
{
    layout
    {
        addlast(Entries)
        {
            field("BSC Carrier Reference"; Rec."BSC Carrier Reference")
            {
                ApplicationArea = All;
            }
            field("BSC Tracking No."; Rec."BSC Tracking No.")
            {
                ApplicationArea = All;
            }
            field("BSC Carrier Status"; Rec."BSC Carrier Status")
            {
                ApplicationArea = All;
            }
            field("BSC Carrier Status Date-Time"; Rec."BSC Carrier Status Date-Time")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        addfirst(Processing)
        {
            action(BSCBookWithCarrier)
            {
                ApplicationArea = All;
                Caption = 'Book with Carrier';
                ToolTip = 'Send the selected freight entry to the carrier and store the booking reference and tracking number.';
                Image = SendTo;

                trigger OnAction()
                var
                    CarrierBooking: Codeunit "BSC Carrier Booking";
                begin
                    if CarrierBooking.BookFreightEntry(Rec) then begin
                        Message(this.BookedMsg, Rec."BSC Carrier Reference");
                        exit;
                    end;
                    // Keep the integration log entries written during the failed call; the error below would roll them back.
                    Commit();
                    Error(this.BookingFailedErr, Rec."Entry No.");
                end;
            }
        }
        addlast(Navigation)
        {
            action(BSCIntegrationLog)
            {
                ApplicationArea = All;
                Caption = 'Integration Log';
                ToolTip = 'View every call made to the carrier.';
                Image = Log;
                RunObject = page "BSC Integration Log Entries";
            }
        }
        addfirst(Category_Process)
        {
            actionref(BSCBookWithCarrier_Promoted; BSCBookWithCarrier)
            {
            }
        }
    }

    var
        BookedMsg: Label 'The carrier booked the freight under reference %1.', Comment = '%1 = Carrier Reference';
        BookingFailedErr: Label 'The carrier didn''t accept the booking for freight entry %1. Open the integration log to see the carrier''s answer, then try again.', Comment = '%1 = Entry No.';
}
