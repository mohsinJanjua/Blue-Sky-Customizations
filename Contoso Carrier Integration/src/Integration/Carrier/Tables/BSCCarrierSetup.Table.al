namespace BSC.Contoso.Integration.Carrier;

table 76500 "BSC Carrier Setup"
{
    Access = Internal;
    Caption = 'Carrier Setup';
    DataClassification = CustomerContent;
    DrillDownPageId = "BSC Carrier Setup";
    LookupPageId = "BSC Carrier Setup";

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
            ToolTip = 'Specifies whether freight entries can be booked with the carrier and carrier status updates are processed.';
        }
        field(20; "Base URL"; Text[250])
        {
            Caption = 'Base URL';
            ToolTip = 'Specifies the base address of the carrier API, for example https://api.carrier.example/v1. Calls are only sent to this address.';
            ExtendedDatatype = URL;

            trigger OnValidate()
            begin
                this."Base URL" := CopyStr(this."Base URL".TrimEnd('/'), 1, MaxStrLen(this."Base URL"));
            end;
        }
        field(30; "Max. Retries"; Integer)
        {
            Caption = 'Max. Retries';
            ToolTip = 'Specifies how many times a call is retried when the carrier answers with HTTP 429 or a 5xx error.';
            MinValue = 0;
            MaxValue = 10;
            InitValue = 3;
        }
        field(40; "Retry Delay (ms)"; Integer)
        {
            Caption = 'Retry Delay (ms)';
            ToolTip = 'Specifies the wait before the first retry, in milliseconds. The wait doubles with each further retry.';
            MinValue = 0;
            MaxValue = 60000;
            InitValue = 1000;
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
        ApiKeyStorageKeyTok: Label 'BSC-Carrier-ApiKey', Locked = true;

    /// <summary>
    /// Reads the setup record once per instance. When no setup exists, the record holds the defaults, so the integration stays disabled.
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

    /// <summary>
    /// Stores the carrier API key in isolated storage, scoped to this app.
    /// </summary>
    /// <param name="ApiKey">The API key.</param>
    procedure SetApiKey(ApiKey: SecretText)
    begin
        IsolatedStorage.Set(this.ApiKeyStorageKeyTok, ApiKey, DataScope::Module);
    end;

    /// <summary>
    /// Returns the carrier API key from isolated storage.
    /// </summary>
    /// <returns>The API key, or an empty secret when none is stored.</returns>
    procedure GetApiKey() ApiKey: SecretText
    begin
        if IsolatedStorage.Get(this.ApiKeyStorageKeyTok, DataScope::Module, ApiKey) then
            exit(ApiKey);
    end;

    /// <summary>
    /// Returns whether an API key is stored.
    /// </summary>
    /// <returns>True when an API key is stored.</returns>
    procedure HasApiKey(): Boolean
    begin
        exit(IsolatedStorage.Contains(this.ApiKeyStorageKeyTok, DataScope::Module));
    end;
}
