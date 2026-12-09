namespace BSC.Contoso.Test.Integration.Carrier;

using BSC.Contoso.Integration.Carrier;
using BSC.Contoso.Integration.Logging;
using BSC.Contoso.Sales.Freight;
using System.TestLibraries.Utilities;

codeunit 77500 "BSC Carrier Booking Tests"
{
    Subtype = Test;
    TestIsolation = Codeunit;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        LibraryLowerPermissions: Codeunit "Library - Lower Permissions";
        BaseUrlTok: Label 'https://carrier.test/v1', Locked = true;
        ApiKeyTok: Label 'BSC-TEST-KEY-123', Locked = true;

    [Test]
    procedure BookingFreightEntryStoresCarrierReference()
    var
        FreightEntry: Record "BSC Freight Entry";
        IntegrationLogEntry: Record "BSC Integration Log Entry";
        CarrierHttpMock: Codeunit "BSC Carrier Http Mock";
        CarrierBooking: Codeunit "BSC Carrier Booking";
    begin
        // [FEATURE] [Carrier] [Booking]
        // [SCENARIO] A booking the carrier accepts stores the booking reference and tracking number, and is logged
        // [GIVEN] Carrier integration enabled and a freight entry
        this.SetupCarrier(3);
        this.CreateFreightEntry(FreightEntry);
        // [GIVEN] The carrier accepts the booking
        CarrierHttpMock.AddResponse(201, NavApp.GetResourceAsText('BookingResponse.json'));
        CarrierBooking.SetHttpClientHandler(CarrierHttpMock);

        // [WHEN] The freight entry is booked
        LibraryLowerPermissions.SetO365Basic();
        LibraryLowerPermissions.AddPermissionSet('BSC CAR - USER');
        Assert.IsTrue(CarrierBooking.BookFreightEntry(FreightEntry), 'Booking should succeed');

        // [THEN] The freight entry has the carrier's reference and tracking number
        FreightEntry.Find();
        Assert.AreEqual('CR-1001', FreightEntry."BSC Carrier Reference", 'Carrier Reference');
        Assert.AreEqual('TRK-0001', FreightEntry."BSC Tracking No.", 'Tracking No.');
        // [THEN] One request went to the booking endpoint below the Base URL, and one successful call is logged
        Assert.AreEqual(1, CarrierHttpMock.GetRequestCount(), 'Number of requests');
        Assert.AreEqual(this.BaseUrlTok + '/shipments', CarrierHttpMock.GetLastRequestUri(), 'Request URI');
        IntegrationLogEntry.SetRange(Success, true);
        Assert.RecordCount(IntegrationLogEntry, 1);
    end;

    [Test]
    procedure BookingIsRetriedAfterServiceUnavailable()
    var
        FreightEntry: Record "BSC Freight Entry";
        IntegrationLogEntry: Record "BSC Integration Log Entry";
        CarrierHttpMock: Codeunit "BSC Carrier Http Mock";
        CarrierBooking: Codeunit "BSC Carrier Booking";
    begin
        // [FEATURE] [Carrier] [Retry]
        // [SCENARIO] A temporary 503 from the carrier is retried, and both attempts share one correlation ID in the log
        // [GIVEN] Carrier integration enabled with up to 3 retries, and a freight entry
        this.SetupCarrier(3);
        this.CreateFreightEntry(FreightEntry);
        // [GIVEN] The carrier answers 503 first and accepts the booking on the second attempt
        CarrierHttpMock.AddResponse(503, NavApp.GetResourceAsText('ServiceUnavailable.json'));
        CarrierHttpMock.AddResponse(201, NavApp.GetResourceAsText('BookingResponse.json'));
        CarrierBooking.SetHttpClientHandler(CarrierHttpMock);

        // [WHEN] The freight entry is booked
        LibraryLowerPermissions.SetO365Basic();
        LibraryLowerPermissions.AddPermissionSet('BSC CAR - USER');
        Assert.IsTrue(CarrierBooking.BookFreightEntry(FreightEntry), 'Booking should succeed after a retry');

        // [THEN] Two requests were sent and two attempts are logged, the second with retry count 1
        Assert.AreEqual(2, CarrierHttpMock.GetRequestCount(), 'Number of requests');
        Assert.RecordCount(IntegrationLogEntry, 2);
        IntegrationLogEntry.FindLast();
        Assert.AreEqual(1, IntegrationLogEntry."Retry Count", 'Retry Count of the last attempt');
        Assert.IsTrue(IntegrationLogEntry.Success, 'Last attempt succeeded');
        IntegrationLogEntry.SetRange("Correlation ID", IntegrationLogEntry."Correlation ID");
        Assert.RecordCount(IntegrationLogEntry, 2);
    end;

    [Test]
    procedure BadRequestIsNotRetried()
    var
        FreightEntry: Record "BSC Freight Entry";
        IntegrationLogEntry: Record "BSC Integration Log Entry";
        CarrierHttpMock: Codeunit "BSC Carrier Http Mock";
        CarrierBooking: Codeunit "BSC Carrier Booking";
    begin
        // [FEATURE] [Carrier] [Retry]
        // [SCENARIO] A 400 from the carrier fails at once, because retrying won't change the answer
        // [GIVEN] Carrier integration enabled with up to 3 retries, and a freight entry
        this.SetupCarrier(3);
        this.CreateFreightEntry(FreightEntry);
        // [GIVEN] The carrier rejects the booking with 400
        CarrierHttpMock.AddResponse(400, NavApp.GetResourceAsText('BadRequest.json'));
        CarrierBooking.SetHttpClientHandler(CarrierHttpMock);

        // [WHEN] The freight entry is booked
        LibraryLowerPermissions.SetO365Basic();
        LibraryLowerPermissions.AddPermissionSet('BSC CAR - USER');

        // [THEN] Booking fails after one request, the failure is logged, and the freight entry has no reference
        Assert.IsFalse(CarrierBooking.BookFreightEntry(FreightEntry), 'Booking should fail');
        Assert.AreEqual(1, CarrierHttpMock.GetRequestCount(), 'Number of requests');
        IntegrationLogEntry.SetRange(Success, false);
        IntegrationLogEntry.SetRange("HTTP Status Code", 400);
        Assert.RecordCount(IntegrationLogEntry, 1);
        FreightEntry.Find();
        Assert.AreEqual('', FreightEntry."BSC Carrier Reference", 'Carrier Reference');
    end;

    [Test]
    procedure ApiKeyIsNeverWrittenToTheLog()
    var
        CarrierSetup: Record "BSC Carrier Setup";
        FreightEntry: Record "BSC Freight Entry";
        IntegrationLogEntry: Record "BSC Integration Log Entry";
        CarrierHttpMock: Codeunit "BSC Carrier Http Mock";
        CarrierBooking: Codeunit "BSC Carrier Booking";
    begin
        // [FEATURE] [Carrier] [Security]
        // [SCENARIO] The API key is sent as a header and never stored in the log, even when the carrier echoes it back
        // [GIVEN] Carrier integration enabled with an API key, and a freight entry
        this.SetupCarrier(0);
        CarrierSetup.SetApiKey(SecretStrSubstNo(this.ApiKeyTok));
        this.CreateFreightEntry(FreightEntry);
        // [GIVEN] The carrier's response contains the API key
        CarrierHttpMock.AddResponse(201, NavApp.GetResourceAsText('BookingResponseWithApiKey.json'));
        CarrierBooking.SetHttpClientHandler(CarrierHttpMock);

        // [WHEN] The freight entry is booked
        LibraryLowerPermissions.SetO365Basic();
        LibraryLowerPermissions.AddPermissionSet('BSC CAR - USER');
        Assert.IsTrue(CarrierBooking.BookFreightEntry(FreightEntry), 'Booking should succeed');

        // [THEN] Neither the logged request nor the logged response contains the API key
        IntegrationLogEntry.FindFirst();
        Assert.IsFalse(IntegrationLogEntry.GetRequestText().Contains(this.ApiKeyTok), 'Logged request contains the API key');
        Assert.IsFalse(IntegrationLogEntry.GetResponseText().Contains(this.ApiKeyTok), 'Logged response contains the API key');
    end;

    local procedure SetupCarrier(MaxRetries: Integer)
    var
        CarrierSetup: Record "BSC Carrier Setup";
    begin
        CarrierSetup.InsertIfNotExists();
        CarrierSetup.Get();
        CarrierSetup.Validate(Enabled, true);
        CarrierSetup.Validate("Base URL", this.BaseUrlTok);
        CarrierSetup.Validate("Max. Retries", MaxRetries);
        // No waiting between retries in tests.
        CarrierSetup.Validate("Retry Delay (ms)", 0);
        CarrierSetup.Modify(true);
    end;

    local procedure CreateFreightEntry(var FreightEntry: Record "BSC Freight Entry")
    begin
        FreightEntry.Init();
        FreightEntry."Shipment No." := 'SHIP-TEST-1';
        FreightEntry."Order No." := 'SO-TEST-1';
        FreightEntry."Customer No." := 'CUST-TEST-1';
        FreightEntry."Freight Zone" := FreightEntry."Freight Zone"::EU;
        FreightEntry."Posting Date" := WorkDate();
        FreightEntry.Quantity := 25;
        FreightEntry."No. of Pallets" := 3;
        FreightEntry.Insert(true);
    end;
}
