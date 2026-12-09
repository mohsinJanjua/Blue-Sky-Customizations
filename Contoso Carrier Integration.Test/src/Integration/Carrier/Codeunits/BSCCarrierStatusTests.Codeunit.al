namespace BSC.Contoso.Test.Integration.Carrier;

using BSC.Contoso.Integration.Carrier;
using BSC.Contoso.Sales.Freight;
using System.TestLibraries.Utilities;

codeunit 77502 "BSC Carrier Status Tests"
{
    Subtype = Test;
    TestIsolation = Codeunit;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        Any: Codeunit Any;
        LibraryLowerPermissions: Codeunit "Library - Lower Permissions";
        InTransitTok: Label 'InTransit', Locked = true;
        DeliveredTok: Label 'Delivered', Locked = true;

    [Test]
    procedure ProcessingStatusUpdateUpdatesFreightEntry()
    var
        FreightEntry: Record "BSC Freight Entry";
        CarrierStatusStaging: Record "BSC Carrier Status Staging";
        CarrierStatusProcess: Codeunit "BSC Carrier Status Process";
        CarrierReference: Text[50];
    begin
        // [FEATURE] [Carrier] [Status]
        // [SCENARIO] A received status update is applied to the freight entry with the same carrier reference
        // [GIVEN] Carrier integration enabled and a booked freight entry
        this.EnableCarrier();
        CarrierReference := this.CreateBookedFreightEntry(FreightEntry);
        // [GIVEN] A received status update Delivered for that booking
        this.ReceiveStatusUpdate(CarrierStatusStaging, CarrierReference, this.DeliveredTok);

        // [WHEN] The job queue processes received updates
        LibraryLowerPermissions.SetO365Basic();
        LibraryLowerPermissions.AddPermissionSet('BSC CAR - USER');
        CarrierStatusProcess.ProcessReceivedUpdates();

        // [THEN] The freight entry shows status Delivered and the tracking number, and the update is Processed
        FreightEntry.Find();
        Assert.AreEqual(this.DeliveredTok, FreightEntry."BSC Carrier Status", 'Carrier Status on the freight entry');
        Assert.AreEqual(CarrierStatusStaging."Tracking No.", FreightEntry."BSC Tracking No.", 'Tracking No. on the freight entry');
        CarrierStatusStaging.Find();
        Assert.AreEqual(CarrierStatusStaging."Processing Status"::Processed, CarrierStatusStaging."Processing Status", 'Processing Status');
        Assert.AreEqual(FreightEntry."Entry No.", CarrierStatusStaging."Freight Entry No.", 'Freight Entry No. on the update');
    end;

    [Test]
    procedure ResentStatusUpdateIsNotDuplicated()
    var
        CarrierStatusStaging: Record "BSC Carrier Status Staging";
        ResentStaging: Record "BSC Carrier Status Staging";
        CarrierStatusIntake: Codeunit "BSC Carrier Status Intake";
    begin
        // [FEATURE] [Carrier] [Status] [Idempotency]
        // [SCENARIO] The carrier resends an update with the same External ID; only one staging row exists
        // [GIVEN] A received status update
        this.ReceiveStatusUpdate(CarrierStatusStaging, 'CR-RESEND', this.InTransitTok);

        // [WHEN] The same update arrives again through the API
        LibraryLowerPermissions.SetO365Basic();
        LibraryLowerPermissions.AddPermissionSet('BSC CAR - API');
        ResentStaging.Init();
        ResentStaging."External ID" := CarrierStatusStaging."External ID";
        ResentStaging."Carrier Reference" := CarrierStatusStaging."Carrier Reference";

        // [THEN] Nothing new is inserted, and the existing row is returned
        Assert.IsFalse(CarrierStatusIntake.PrepareInsert(ResentStaging), 'A resent update must not be inserted');
        Assert.AreEqual(CarrierStatusStaging."Entry No.", ResentStaging."Entry No.", 'The existing row is returned');
        CarrierStatusStaging.Reset();
        CarrierStatusStaging.SetRange("External ID", ResentStaging."External ID");
        Assert.RecordCount(CarrierStatusStaging, 1);
    end;

    [Test]
    procedure FailingStatusUpdateDoesNotBlockOthers()
    var
        FreightEntry: Record "BSC Freight Entry";
        GoodStaging: Record "BSC Carrier Status Staging";
        BadStaging: Record "BSC Carrier Status Staging";
        CarrierStatusProcess: Codeunit "BSC Carrier Status Process";
        CarrierReference: Text[50];
    begin
        // [FEATURE] [Carrier] [Status]
        // [SCENARIO] An update for an unknown booking is marked Error, and the other updates are still applied
        // [GIVEN] Carrier integration enabled and a booked freight entry
        this.EnableCarrier();
        CarrierReference := this.CreateBookedFreightEntry(FreightEntry);
        // [GIVEN] An update for an unknown carrier reference, received before a valid update
        this.ReceiveStatusUpdate(BadStaging, 'CR-UNKNOWN', this.InTransitTok);
        this.ReceiveStatusUpdate(GoodStaging, CarrierReference, this.InTransitTok);

        // [WHEN] The job queue processes received updates
        LibraryLowerPermissions.SetO365Basic();
        LibraryLowerPermissions.AddPermissionSet('BSC CAR - USER');
        CarrierStatusProcess.ProcessReceivedUpdates();

        // [THEN] The unknown update is Error with a reason, and the valid update is Processed
        BadStaging.Find();
        Assert.AreEqual(BadStaging."Processing Status"::Error, BadStaging."Processing Status", 'Status of the unknown update');
        Assert.AreNotEqual('', BadStaging."Error Message", 'Error Message of the unknown update');
        GoodStaging.Find();
        Assert.AreEqual(GoodStaging."Processing Status"::Processed, GoodStaging."Processing Status", 'Status of the valid update');
    end;

    local procedure EnableCarrier()
    var
        CarrierSetup: Record "BSC Carrier Setup";
    begin
        CarrierSetup.InsertIfNotExists();
        CarrierSetup.Get();
        CarrierSetup.Validate(Enabled, true);
        CarrierSetup.Modify(true);
    end;

    local procedure CreateBookedFreightEntry(var FreightEntry: Record "BSC Freight Entry") CarrierReference: Text[50]
    begin
        CarrierReference := CopyStr(Any.AlphanumericText(20), 1, MaxStrLen(CarrierReference));
        FreightEntry.Init();
        FreightEntry."Shipment No." := 'SHIP-TEST-2';
        FreightEntry."Customer No." := 'CUST-TEST-2';
        FreightEntry."Freight Zone" := FreightEntry."Freight Zone"::EU;
        FreightEntry."Posting Date" := WorkDate();
        FreightEntry."No. of Pallets" := 1;
        FreightEntry."BSC Carrier Reference" := CarrierReference;
        FreightEntry.Insert(true);
    end;

    local procedure ReceiveStatusUpdate(var CarrierStatusStaging: Record "BSC Carrier Status Staging"; CarrierReference: Text[50]; CarrierStatus: Text[30])
    var
        CarrierStatusIntake: Codeunit "BSC Carrier Status Intake";
    begin
        CarrierStatusStaging.Init();
        CarrierStatusStaging."External ID" := CopyStr(Any.AlphanumericText(30), 1, MaxStrLen(CarrierStatusStaging."External ID"));
        CarrierStatusStaging."Carrier Reference" := CarrierReference;
        CarrierStatusStaging."Tracking No." := CopyStr(Any.AlphanumericText(20), 1, MaxStrLen(CarrierStatusStaging."Tracking No."));
        CarrierStatusStaging."Carrier Status" := CarrierStatus;
        CarrierStatusStaging."Status Date-Time" := CurrentDateTime();
        if CarrierStatusIntake.PrepareInsert(CarrierStatusStaging) then
            CarrierStatusStaging.Insert(true);
    end;
}
