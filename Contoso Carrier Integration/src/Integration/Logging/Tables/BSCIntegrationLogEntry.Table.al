namespace BSC.Contoso.Integration.Logging;

table 76502 "BSC Integration Log Entry"
{
    Access = Internal;
    Caption = 'Integration Log Entry';
    DataClassification = SystemMetadata;
    DrillDownPageId = "BSC Integration Log Entries";
    LookupPageId = "BSC Integration Log Entries";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            ToolTip = 'Specifies the number of the log entry.';
            AutoIncrement = true;
        }
        field(10; Direction; Enum "BSC Integration Direction")
        {
            Caption = 'Direction';
            ToolTip = 'Specifies whether the call was sent by Business Central or received from the carrier.';
        }
        field(20; Method; Text[10])
        {
            Caption = 'Method';
            ToolTip = 'Specifies the HTTP method of the call.';
        }
        field(30; URL; Text[250])
        {
            Caption = 'URL';
            ToolTip = 'Specifies the address that was called.';
        }
        field(40; "HTTP Status Code"; Integer)
        {
            Caption = 'HTTP Status Code';
            ToolTip = 'Specifies the HTTP status code of the response. 0 means no response was received.';
        }
        field(50; Success; Boolean)
        {
            Caption = 'Success';
            ToolTip = 'Specifies whether the call succeeded.';
        }
        field(60; "Retry Count"; Integer)
        {
            Caption = 'Retry Count';
            ToolTip = 'Specifies how many retries were needed before this result.';
        }
        field(70; "Correlation ID"; Guid)
        {
            Caption = 'Correlation ID';
            ToolTip = 'Specifies an ID shared by all attempts of the same call, for tracing in telemetry and with the carrier.';
        }
        field(80; "Error Message"; Text[250])
        {
            Caption = 'Error Message';
            ToolTip = 'Specifies the error, if the call failed.';
        }
        field(90; Request; Blob)
        {
            Caption = 'Request';
            ToolTip = 'Specifies the request body, with sensitive values masked.';
        }
        field(100; Response; Blob)
        {
            Caption = 'Response';
            ToolTip = 'Specifies the response body, with sensitive values masked.';
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        // Finds all attempts of one call.
        key(Correlation; "Correlation ID")
        {
        }
    }

    /// <summary>
    /// Returns the stored request body.
    /// </summary>
    /// <returns>The request body.</returns>
    procedure GetRequestText() Content: Text
    var
        InStr: InStream;
    begin
        this.CalcFields(Request);
        this.Request.CreateInStream(InStr, TextEncoding::UTF8);
        InStr.Read(Content);
    end;

    /// <summary>
    /// Returns the stored response body.
    /// </summary>
    /// <returns>The response body.</returns>
    procedure GetResponseText() Content: Text
    var
        InStr: InStream;
    begin
        this.CalcFields(Response);
        this.Response.CreateInStream(InStr, TextEncoding::UTF8);
        InStr.Read(Content);
    end;

    /// <summary>
    /// Stores a request body. Mask sensitive values before calling.
    /// </summary>
    /// <param name="NewRequest">The request body.</param>
    procedure SetRequestText(NewRequest: Text)
    var
        OutStr: OutStream;
    begin
        this.Request.CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(NewRequest);
    end;

    /// <summary>
    /// Stores a response body. Mask sensitive values before calling.
    /// </summary>
    /// <param name="NewResponse">The response body.</param>
    procedure SetResponseText(NewResponse: Text)
    var
        OutStr: OutStream;
    begin
        this.Response.CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(NewResponse);
    end;
}
