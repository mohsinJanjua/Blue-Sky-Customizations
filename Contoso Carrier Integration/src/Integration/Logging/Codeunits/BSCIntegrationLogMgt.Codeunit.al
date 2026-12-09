namespace BSC.Contoso.Integration.Logging;

codeunit 76507 "BSC Integration Log Mgt."
{
    Access = Internal;

    var
        MaskedValueTok: Label '***', Locked = true;

    /// <summary>
    /// Inserts a log entry. Sensitive values in the request and response bodies are masked first.
    /// </summary>
    /// <param name="IntegrationLogEntry">The entry to insert, with everything except the bodies filled in.</param>
    /// <param name="RequestBody">The request body.</param>
    /// <param name="ResponseBody">The response body.</param>
    procedure InsertLogEntry(var IntegrationLogEntry: Record "BSC Integration Log Entry"; RequestBody: Text; ResponseBody: Text)
    begin
        IntegrationLogEntry."Entry No." := 0;
        IntegrationLogEntry.SetRequestText(this.MaskSensitiveValues(RequestBody));
        IntegrationLogEntry.SetResponseText(this.MaskSensitiveValues(ResponseBody));
        IntegrationLogEntry.Insert(true);
    end;

    /// <summary>
    /// Replaces the values of JSON properties whose names suggest a secret (key, token, secret, password) with ***.
    /// Text that is not a JSON object is returned unchanged.
    /// </summary>
    /// <param name="Body">The body to mask.</param>
    /// <returns>The masked body.</returns>
    procedure MaskSensitiveValues(Body: Text) MaskedBody: Text
    var
        BodyJson: JsonObject;
    begin
        if Body = '' then
            exit('');
        if not BodyJson.ReadFrom(Body) then
            exit(Body);
        this.MaskObject(BodyJson);
        BodyJson.WriteTo(MaskedBody);
    end;

    local procedure MaskObject(var JsonObj: JsonObject)
    var
        PropertyToken: JsonToken;
        ChildObject: JsonObject;
        PropertyName: Text;
    begin
        foreach PropertyName in JsonObj.Keys() do begin
            JsonObj.Get(PropertyName, PropertyToken);
            if this.IsSensitiveName(PropertyName) then
                JsonObj.Replace(PropertyName, this.MaskedValueTok)
            else
                if PropertyToken.IsObject() then begin
                    ChildObject := PropertyToken.AsObject();
                    this.MaskObject(ChildObject);
                end;
        end;
    end;

    local procedure IsSensitiveName(PropertyName: Text): Boolean
    var
        LowerName: Text;
    begin
        LowerName := PropertyName.ToLower();
        exit(LowerName.Contains('key') or LowerName.Contains('token') or LowerName.Contains('secret') or LowerName.Contains('password'));
    end;
}
