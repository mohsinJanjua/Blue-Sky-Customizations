namespace BSC.Contoso.Integration.Carrier;

using BSC.Contoso.Integration.Logging;
using System.RestClient;

/// <summary>
/// Wrapper around the System App Rest Client for calls to the carrier API.
/// Demo deviation (AB#5478): BSC's shared Integration Management extension isn't available in this repo,
/// so this wrapper uses Rest Client directly. See the PR description.
/// </summary>
codeunit 76501 "BSC Carrier Http"
{
    Access = Internal;

    var
        RestClient: Codeunit "Rest Client";
        DefaultHttpClientHandler: Codeunit "Http Client Handler";
        CustomHttpClientHandler: Interface "Http Client Handler";
        HasCustomHandler: Boolean;
        IsInitialized: Boolean;
        ApiKeyHeaderTok: Label 'x-api-key', Locked = true;
        JsonContentTypeTok: Label 'application/json', Locked = true;

    /// <summary>
    /// Replaces the HTTP handler. Tests use this to mock the carrier; production code never calls it.
    /// </summary>
    /// <param name="NewHttpClientHandler">The handler to send requests through.</param>
    procedure SetHttpClientHandler(NewHttpClientHandler: Interface "Http Client Handler")
    begin
        this.CustomHttpClientHandler := NewHttpClientHandler;
        this.HasCustomHandler := true;
        this.IsInitialized := false;
    end;

    /// <summary>
    /// Sends a JSON request to the carrier, retrying on HTTP 429 and 5xx with exponential backoff. Every attempt is logged.
    /// </summary>
    /// <param name="Method">The HTTP method.</param>
    /// <param name="Path">The path below the Base URL in Carrier Setup, starting with /.</param>
    /// <param name="RequestJson">The request body.</param>
    /// <param name="ResponseText">Returns the response body of the last attempt.</param>
    /// <returns>True when the carrier answered with a success status code.</returns>
    procedure SendJson(Method: Enum "Http Method"; Path: Text; RequestJson: JsonObject; var ResponseText: Text): Boolean
    var
        CarrierSetup: Record "BSC Carrier Setup";
        LogTemplate: Record "BSC Integration Log Entry";
        HttpContent: Codeunit "Http Content";
        HttpResponseMessage: Codeunit "Http Response Message";
        RequestText: Text;
        Url: Text;
        Attempt: Integer;
        RetryDelay: Integer;
    begin
        CarrierSetup.GetRecordOnce();
        CarrierSetup.TestField(Enabled);
        CarrierSetup.TestField("Base URL");
        this.Initialize(CarrierSetup);

        // Calls only go to the Base URL in Carrier Setup; the path is fixed by the caller.
        Url := CarrierSetup."Base URL" + Path;
        RequestJson.WriteTo(RequestText);
        this.InitLogTemplate(LogTemplate, Method, Url);
        RetryDelay := CarrierSetup."Retry Delay (ms)";
        Attempt := 0;

        repeat
            if Attempt > 0 then begin
                Sleep(RetryDelay);
                RetryDelay := RetryDelay * 2;
            end;
            HttpResponseMessage := this.RestClient.Send(Method, Url, HttpContent.Create(RequestText, this.JsonContentTypeTok));
            ResponseText := this.GetResponseText(HttpResponseMessage);
            this.LogAttempt(LogTemplate, HttpResponseMessage, Attempt, RequestText, ResponseText);
            Attempt += 1;
        until (not this.IsRetryable(HttpResponseMessage.GetHttpStatusCode())) or (Attempt > CarrierSetup."Max. Retries");

        exit(HttpResponseMessage.GetIsSuccessStatusCode());
    end;

    local procedure Initialize(CarrierSetup: Record "BSC Carrier Setup")
    begin
        if this.IsInitialized then
            exit;
        // Always pass a handler: the System App default in production, a mock in tests.
        if not this.HasCustomHandler then
            this.CustomHttpClientHandler := this.DefaultHttpClientHandler;
        this.RestClient.Initialize(this.CustomHttpClientHandler);
        if CarrierSetup.HasApiKey() then
            this.RestClient.SetDefaultRequestHeader(this.ApiKeyHeaderTok, CarrierSetup.GetApiKey());
        this.IsInitialized := true;
    end;

    local procedure IsRetryable(StatusCode: Integer): Boolean
    begin
        // HTTP 429 Too Many Requests and 5xx server errors are temporary; anything else won't improve on retry.
        exit(StatusCode in [429, 500 .. 599]);
    end;

    local procedure GetResponseText(var HttpResponseMessage: Codeunit "Http Response Message"): Text
    begin
        if HttpResponseMessage.GetHttpStatusCode() = 0 then
            exit('');
        exit(HttpResponseMessage.GetContent().AsText());
    end;

    local procedure InitLogTemplate(var LogTemplate: Record "BSC Integration Log Entry"; Method: Enum "Http Method"; Url: Text)
    begin
        LogTemplate.Init();
        LogTemplate.Validate(Direction, LogTemplate.Direction::Outbound);
        LogTemplate.Validate(Method, CopyStr(Format(Method), 1, MaxStrLen(LogTemplate.Method)));
        LogTemplate.Validate(URL, CopyStr(Url, 1, MaxStrLen(LogTemplate.URL)));
        // Shared by every attempt of this call.
        LogTemplate.Validate("Correlation ID", CreateGuid());
    end;

    local procedure LogAttempt(LogTemplate: Record "BSC Integration Log Entry"; var HttpResponseMessage: Codeunit "Http Response Message"; Attempt: Integer; RequestText: Text; ResponseText: Text)
    var
        IntegrationLogEntry: Record "BSC Integration Log Entry";
        IntegrationLogMgt: Codeunit "BSC Integration Log Mgt.";
    begin
        IntegrationLogEntry := LogTemplate;
        IntegrationLogEntry.Validate("HTTP Status Code", HttpResponseMessage.GetHttpStatusCode());
        IntegrationLogEntry.Validate(Success, HttpResponseMessage.GetIsSuccessStatusCode());
        IntegrationLogEntry.Validate("Retry Count", Attempt);
        if not IntegrationLogEntry.Success then
            IntegrationLogEntry.Validate("Error Message", CopyStr(HttpResponseMessage.GetException().Message(), 1, MaxStrLen(IntegrationLogEntry."Error Message")));
        IntegrationLogMgt.InsertLogEntry(IntegrationLogEntry, RequestText, ResponseText);
    end;
}
