namespace BSC.Contoso.Test.Integration.Carrier;

using System.RestClient;

/// <summary>
/// Mock carrier: returns queued responses in order and counts requests. No request leaves Business Central.
/// </summary>
codeunit 77501 "BSC Carrier Http Mock" implements "Http Client Handler"
{
    var
        ResponseStatusCodes: List of [Integer];
        ResponseBodies: List of [Text];
        RequestCount: Integer;
        LastRequestUri: Text;
        JsonContentTypeTok: Label 'application/json', Locked = true;

    /// <summary>
    /// Queues the response for the next request.
    /// </summary>
    /// <param name="StatusCode">The HTTP status code to return.</param>
    /// <param name="Body">The response body to return.</param>
    procedure AddResponse(StatusCode: Integer; Body: Text)
    begin
        this.ResponseStatusCodes.Add(StatusCode);
        this.ResponseBodies.Add(Body);
    end;

    /// <summary>
    /// Returns how many requests were sent.
    /// </summary>
    /// <returns>The number of requests.</returns>
    procedure GetRequestCount(): Integer
    begin
        exit(this.RequestCount);
    end;

    /// <summary>
    /// Returns the address of the last request.
    /// </summary>
    /// <returns>The request URI.</returns>
    procedure GetLastRequestUri(): Text
    begin
        exit(this.LastRequestUri);
    end;

    procedure Send(CurrHttpClientInstance: HttpClient; HttpRequestMessage: Codeunit "Http Request Message"; var HttpResponseMessage: Codeunit "Http Response Message") Success: Boolean
    var
        HttpContent: Codeunit "Http Content";
        StatusCode: Integer;
    begin
        this.RequestCount += 1;
        this.LastRequestUri := HttpRequestMessage.GetRequestUri();
        // Fails the test if the code sends more requests than responses were queued.
        StatusCode := this.ResponseStatusCodes.Get(this.RequestCount);
        HttpResponseMessage.SetHttpStatusCode(StatusCode);
        HttpResponseMessage.SetIsSuccessStatusCode(StatusCode in [200 .. 299]);
        HttpResponseMessage.SetContent(HttpContent.Create(this.ResponseBodies.Get(this.RequestCount), this.JsonContentTypeTok));
        exit(true);
    end;
}
