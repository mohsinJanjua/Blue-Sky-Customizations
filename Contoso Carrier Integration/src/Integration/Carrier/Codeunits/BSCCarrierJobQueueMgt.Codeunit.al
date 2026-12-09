namespace BSC.Contoso.Integration.Carrier;

using System.Threading;

codeunit 76503 "BSC Carrier Job Queue Mgt."
{
    Access = Internal;

    var
        JobQueueEntryCreatedMsg: Label 'A job queue entry now processes carrier status updates every %1 minutes.', Comment = '%1 = Number of minutes between runs';
        JobQueueEntryExistsMsg: Label 'A job queue entry for carrier status updates already exists.';

    /// <summary>
    /// Creates the recurring job queue entry that processes carrier status updates, unless one exists.
    /// </summary>
    procedure CreateStatusProcessJobQueueEntry()
    var
        JobQueueEntry: Record "Job Queue Entry";
        EmptyRecordId: RecordId;
        MinutesBetweenRuns: Integer;
    begin
        this.FilterStatusProcessJobQueueEntries(JobQueueEntry);
        if not JobQueueEntry.IsEmpty() then begin
            if GuiAllowed() then
                Message(this.JobQueueEntryExistsMsg);
            exit;
        end;

        MinutesBetweenRuns := 5;
        JobQueueEntry.ScheduleRecurrentJobQueueEntryWithFrequency(
            JobQueueEntry."Object Type to Run"::Codeunit, Codeunit::"BSC Carrier Status Process", EmptyRecordId, MinutesBetweenRuns);
        if GuiAllowed() then
            Message(this.JobQueueEntryCreatedMsg, MinutesBetweenRuns);
    end;

    /// <summary>
    /// Opens the job queue entries that process carrier status updates.
    /// </summary>
    procedure ShowStatusProcessJobQueueEntries()
    var
        JobQueueEntry: Record "Job Queue Entry";
    begin
        this.FilterStatusProcessJobQueueEntries(JobQueueEntry);
        Page.Run(Page::"Job Queue Entries", JobQueueEntry);
    end;

    local procedure FilterStatusProcessJobQueueEntries(var JobQueueEntry: Record "Job Queue Entry")
    begin
        JobQueueEntry.SetRange("Object Type to Run", JobQueueEntry."Object Type to Run"::Codeunit);
        JobQueueEntry.SetRange("Object ID to Run", Codeunit::"BSC Carrier Status Process");
    end;
}
