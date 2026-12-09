namespace BSC.Contoso.Integration.Carrier;

using BSC.Contoso.Sales.Freight;

codeunit 76502 "BSC Carrier Booking Json"
{
    Access = Internal;

    var
        ShipmentNoTok: Label 'shipmentNo', Locked = true;
        OrderNoTok: Label 'orderNo', Locked = true;
        CustomerNoTok: Label 'customerNo', Locked = true;
        PostingDateTok: Label 'postingDate', Locked = true;
        PalletsTok: Label 'pallets', Locked = true;
        QuantityTok: Label 'quantity', Locked = true;
        BookingReferenceTok: Label 'bookingReference', Locked = true;
        TrackingNoTok: Label 'trackingNo', Locked = true;

    /// <summary>
    /// Builds the carrier's booking request for a freight entry. Only IDs are sent, no names or addresses.
    /// </summary>
    /// <param name="FreightEntry">The freight entry to book.</param>
    /// <returns>The request body.</returns>
    procedure BuildBookingRequest(FreightEntry: Record "BSC Freight Entry") RequestJson: JsonObject
    begin
        RequestJson.Add(this.ShipmentNoTok, FreightEntry."Shipment No.");
        RequestJson.Add(this.OrderNoTok, FreightEntry."Order No.");
        RequestJson.Add(this.CustomerNoTok, FreightEntry."Customer No.");
        RequestJson.Add(this.PostingDateTok, FreightEntry."Posting Date");
        RequestJson.Add(this.PalletsTok, FreightEntry."No. of Pallets");
        RequestJson.Add(this.QuantityTok, FreightEntry.Quantity);
    end;

    /// <summary>
    /// Reads the booking reference and tracking number from the carrier's booking response.
    /// </summary>
    /// <param name="ResponseText">The response body.</param>
    /// <param name="BookingReference">Returns the carrier's booking reference.</param>
    /// <param name="TrackingNo">Returns the tracking number, or empty when the carrier didn't send one.</param>
    /// <returns>True when the response is JSON and contains a booking reference.</returns>
    procedure ReadBookingResponse(ResponseText: Text; var BookingReference: Text[50]; var TrackingNo: Text[50]): Boolean
    var
        ResponseJson: JsonObject;
        ValueToken: JsonToken;
    begin
        Clear(BookingReference);
        Clear(TrackingNo);
        if not ResponseJson.ReadFrom(ResponseText) then
            exit(false);
        if not ResponseJson.Get(this.BookingReferenceTok, ValueToken) then
            exit(false);
        if not ValueToken.IsValue() then
            exit(false);
        BookingReference := CopyStr(ValueToken.AsValue().AsText(), 1, MaxStrLen(BookingReference));
        if ResponseJson.Get(this.TrackingNoTok, ValueToken) then
            if ValueToken.IsValue() then
                TrackingNo := CopyStr(ValueToken.AsValue().AsText(), 1, MaxStrLen(TrackingNo));
        exit(BookingReference <> '');
    end;
}
