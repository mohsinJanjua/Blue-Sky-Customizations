namespace BSC.Contoso.Integration.Carrier;

using BSC.Contoso.Sales.Freight;

tableextension 76500 "BSC Freight Entry Ext" extends "BSC Freight Entry"
{
    fields
    {
        field(76500; "BSC Carrier Reference"; Text[50])
        {
            Caption = 'Carrier Reference';
            ToolTip = 'Specifies the carrier''s booking reference for this freight.';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(76510; "BSC Tracking No."; Text[50])
        {
            Caption = 'Tracking No.';
            ToolTip = 'Specifies the carrier''s tracking number.';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(76520; "BSC Carrier Status"; Text[30])
        {
            Caption = 'Carrier Status';
            ToolTip = 'Specifies the latest shipment status reported by the carrier.';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(76530; "BSC Carrier Status Date-Time"; DateTime)
        {
            Caption = 'Carrier Status Date-Time';
            ToolTip = 'Specifies when the carrier recorded the latest status.';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    keys
    {
        // Carrier status updates find their freight entry by booking reference.
        key(BSCCarrierReference; "BSC Carrier Reference")
        {
        }
    }
}
