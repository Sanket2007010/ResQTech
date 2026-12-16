# ResQTech architecture

## Baseline audit

At bb6cec6 the public entry point combined navigation, contact input, in-memory timestamps, learning state and external links in a single widget. Two widget tests covered one alert lifecycle and one correct quiz answer. The original connected entry point used Firebase routing and separate learning, emergency and teacher screens. The Android manifest includes permissions for the older connected mode. The default dashboard does not request location or phone access.

The baseline analyzer reported 59 diagnostics. The lockfile retained removed integrations. The Pages workflow builds from the repository root and computes its base path from the repository name. Existing native hosts, asset paths, contributor attribution and deployment triggers are retained.

## Runtime boundaries

- `lib/main.dart` constructs the repository, owns the controller lifetime and chooses a rail or bottom bar. An IndexedStack preserves form, lesson and scroll state between destinations.
- `features/emergency` owns fictional names. Closing the app discards them. External navigation goes through `services/external_link.dart`.
- `features/history` defines the simulation model, repository interface, preferences adapter, controller and history view. A simulation is a drill with no delivery state.
- `features/learning` adapts the original module in `lib/data`. Answer selection and grading remain local to the widget.
- The legacy Firebase app is a separate build target. Its plugins remain in the shared dependency graph. Running the default app requires no Firebase project.

## Storage and failure behavior

```mermaid
sequenceDiagram
  participant V as Dashboard or history
  participant C as HistoryController
  participant R as LocalHistory
  V->>C: Record or delete by UUID
  C->>C: Reject concurrent writes or unreadable history
  C->>R: Save candidate list
  alt Write succeeds
    R-->>C: Complete
    C-->>V: Publish immutable list
  else Storage error
    C-->>V: Keep prior list and show error
  end
```

The logical key `resqtech.simulations.v1` holds a newest-first JSON array. Each object contains a UUID string in `id` and ISO 8601 UTC timestamp in `time`. Only the first segment of the ID is displayed. Future incompatible schemas need a migration. On malformed data or failed reads the UI allows retry and blocks changes. No automatic reset occurs. Each mutation rewrites the list. There is no cross-tab lock, encryption, guaranteed disk flush, server sync or background delivery.

## Proposed connected mode · future work

Use a separate Express service with MongoDB, REST and Socket.IO. Keep MongoDB connection details and signing keys in server environment configuration. Validate request bodies, rate-limit requests and check JWTs and resource ownership on both REST and socket subscriptions. Citizens manage their own reports. Volunteers see assigned work. Administrators coordinate assignments and resources. Enforce these boundaries on the server.

Use client-generated idempotency keys for retries. Draft and queued states stay local. Submitted requires a persisted server receipt and acknowledged requires a distinct authorized responder event. Neither state proves emergency dispatch. Do not migrate practice logs into real reports. Design separate protected storage and consent flows before accepting location or identity data.

Future Android peer transport needs physical devices for permission denial, discovery, disconnection, reconnect, duplicate forwarding, expiry and acknowledgement tests. Keep browser simulations isolated from device traffic.
