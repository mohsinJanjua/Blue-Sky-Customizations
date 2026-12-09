# Contoso Carrier Integration

Connects Contoso's freight entries to the carrier: outbound bookings and inbound shipment status updates. Depends on **Contoso Customizations**.

## How it works

**Outbound: booking.** On **Freight Entries**, **Book with Carrier** sends the entry to `POST {Base URL}/shipments`. The carrier's `bookingReference` and `trackingNo` are stored on the freight entry.

- HTTP goes through `BSC Carrier Http`, a small wrapper on the System App **Rest Client**. Calls only go to the **Base URL** in Carrier Setup.
- HTTP 429 and 5xx answers are retried up to **Max. Retries** times. The wait starts at **Retry Delay (ms)** and doubles each time. Other errors aren't retried.
- The API key is stored with `SecretText` in IsolatedStorage (module scope) and sent as the `x-api-key` header.

**Inbound: status updates.** The carrier posts to the API page:

```
POST /api/bsc/contoso/v1.0/companies({companyId})/carrierStatusUpdates
{ "externalId": "...", "carrierReference": "CR-1001", "trackingNumber": "TRK-0001",
  "carrierStatus": "Delivered", "statusDateTime": "2026-12-09T10:00:00Z" }
```

- Updates land in **Carrier Status Updates** (staging) only. A resend with the same `externalId` returns the existing row and doesn't create a duplicate.
- The job queue codeunit `BSC Carrier Status Process` applies received updates to freight entries. Each update runs on its own, so one bad update is marked **Error** with a reason and the others still go through. Use **Retry** to reprocess failed updates.
- An update older than the freight entry's current status doesn't overwrite it.

**Integration log.** Every outbound attempt is written to **Integration Log Entries**: method, URL, status code, retry count, a correlation ID shared by all attempts of one call, and the request and response bodies. JSON properties whose names contain key, token, secret or password are masked. Request headers (including the API key) are never logged.

## Setup

1. Assign **BSC CAR - USER** to users who book freight, **BSC CAR - ADMIN** to whoever maintains the setup, and **BSC CAR - API** to the carrier's Microsoft Entra application (it can only post and read status updates).
2. Open **Carrier Setup**: enter **Base URL**, choose **Set API Key**, then turn on **Enabled**.
3. Choose **Create Job Queue Entry** to process status updates every 5 minutes.
4. Allow outgoing HTTP requests for this extension in **Extension Management** (*Allow HttpClient Requests*).
5. **Retention:** the install code allows **BSC Integration Log Entry** in retention policies. Open **Retention Policies**, add a policy for that table (for example 3 months) and enable it. The standard retention policy job queue entry then deletes old log entries.

## Demo deviation

BSC's rule is to send HTTP through the shared **Integration Management** extension. That extension isn't available in this demo repo, so `BSC Carrier Http` uses Rest Client directly. Whether BSC keeps its shared extensions or builds new library apps is still open (A1.2).

## Object IDs

76500–77499. Test app: 77500–78000.
