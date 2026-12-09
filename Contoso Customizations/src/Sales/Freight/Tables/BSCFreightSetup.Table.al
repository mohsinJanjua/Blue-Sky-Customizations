namespace BSC.Contoso.Sales.Freight;

table 75000 "BSC Freight Setup"
{
    Access = Internal;
    Caption = 'Freight Setup';
    DataClassification = CustomerContent;
    DrillDownPageId = "BSC Freight Setup";
    LookupPageId = "BSC Freight Setup";

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            ToolTip = 'Specifies the primary key of the singleton setup record.';
            AllowInCustomizations = Never;
        }
        field(10; Enabled; Boolean)
        {
            Caption = 'Enabled';
            ToolTip = 'Specifies whether a freight entry is created when a shipment is posted for a customer in freight zone EU.';
        }
        field(20; "Units per Pallet"; Decimal)
        {
            Caption = 'Units per Pallet';
            ToolTip = 'Specifies how many item units fit on one pallet. Part-filled pallets are charged as full pallets.';
            DecimalPlaces = 0 : 5;
            MinValue = 0;
        }
        field(30; "Rate per Pallet (LCY)"; Decimal)
        {
            Caption = 'Rate per Pallet (LCY)';
            ToolTip = 'Specifies the freight charged for each pallet, in local currency.';
            AutoFormatType = 1;
            MinValue = 0;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    var
        RecordHasBeenRead: Boolean;

    /// <summary>
    /// Reads the setup record once per instance. When no setup exists, the record holds the defaults, so freight stays disabled.
    /// </summary>
    procedure GetRecordOnce()
    begin
        if this.RecordHasBeenRead then
            exit;
        if not this.Get() then
            this.Init();
        this.RecordHasBeenRead := true;
    end;

    /// <summary>
    /// Creates the setup record when it does not exist yet. Used by install and upgrade code.
    /// </summary>
    procedure InsertIfNotExists()
    begin
        this.Reset();
        if this.Get() then
            exit;
        this.Init();
        this.Insert(true);
    end;
}
