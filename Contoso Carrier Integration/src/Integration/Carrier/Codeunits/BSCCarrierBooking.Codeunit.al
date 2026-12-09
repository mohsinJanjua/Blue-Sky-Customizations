namespace BSC.Contoso.Integration.Carrier;

using BSC.Contoso.Sales.Freight;
using System.RestClient;

codeunit 76504 "BSC Carrier Booking"
{
    Access = Internal;

    var
        CarrierHttp: Codeunit "BSC Carrier Http";
        BookingsPathTok: Label '/shipments', Locked = true;
        AlreadyBookedErr: Label 'Freight entry %1 is already booked with the carrier under reference %2.', Comment = '%1 = Entry No., %2 = Carrier Reference';
        InvalidResponseErr: Label 'The carrier accepted the booking for freight entry %1 but didn''t return a booking reference. Check the integration log.', Comment = '%1 = Entry No.';

    /// <summary>
    /// Replaces the HTTP handler. Tests use this to mock the carrier.
    /// </summary>
    /// <param name="NewHttpClientHandler">The handler to send requests through.</param>
    procedure SetHttpClientHandler(NewHttpClientHandler: Interface "Http Client Handler")
    begin
        this.CarrierHttp.SetHttpClientHandler(NewHttpClientHandler);
    end;

    /// <summary>
    /// Books a freight entry with the carrier and stores the booking reference and tracking number on it.
    /// </summary>
    /// <param name="FreightEntry">The freight entry to book.</param>
    /// <returns>True when the carrier accepted the booking. When false, the integration log has the details.</returns>
    procedure BookFreightEntry(var FreightEntry: Record "BSC Freight Entry"): Boolean
    var
        CarrierBookingJson: Codeunit "BSC Carrier Booking Json";
        ResponseText: Text;
        BookingReference: Text[50];
        TrackingNo: Text[50];
    begin
        if FreightEntry."BSC Carrier Reference" <> '' then
            Error(this.AlreadyBookedErr, FreightEntry."Entry No.", FreightEntry."BSC Carrier Reference");

        if not this.CarrierHttp.SendJson(Enum::"Http Method"::POST, this.BookingsPathTok, CarrierBookingJson.BuildBookingRequest(FreightEntry), ResponseText) then
            exit(false);

        if not CarrierBookingJson.ReadBookingResponse(ResponseText, BookingReference, TrackingNo) then
            Error(this.InvalidResponseErr, FreightEntry."Entry No.");

        FreightEntry.Validate("BSC Carrier Reference", BookingReference);
        FreightEntry.Validate("BSC Tracking No.", TrackingNo);
        FreightEntry.Modify(true);
        exit(true);
    end;
}
