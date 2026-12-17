# ResQTech project demonstration

## 1. Inspect a real data snapshot

Open Radar and select Fetch USGS data. Read the generation time in UTC. Compare the M4+ and M5+ totals, restrict the window to 24 hours and search for a place from the event list. Tap a matching marker to compare depth and coordinates with the source. A zero count applies only to this filtered catalog.

Disable network access with the app still open and refresh. The previous snapshot should remain visible with a refresh warning. After reconnecting, reload the app and open Radar again. The cached data should appear before any manual fetch. A first launch offline may lack web assets.

## 2. Allocate scarce resources

Open Relief planner and load the example. The three camps request 60, 50 and 40 bottles. With 120 available, allocations are 48, 40 and 32. Change stock to 121. The extra bottle goes to North because its fractional remainder is largest. Check the surplus for medical kits. Save, reopen and export the plan.

The platform share or download interface handles CSV. If unavailable, copy the selectable text. Each row repeats total supply stock for context. Sum the allocated column per supply, never the repeated stock column. Loading an example replaces unsaved edits. This exercise models quantities only. It cannot determine operational priorities.

## 3. Demonstrate an intermittent network

Start a packet and advance one step. Both relays now hold copies. Enable both relay-to-camp links and advance again. The camp accepts one copy and rejects the duplicate. Two more steps carry a receipt back. Repeat, disconnecting both camp links just after receipt generation. At step six the sender times out even though the camp saw the packet.

The simulator processes one packet at a time. Its steps have no wall-clock duration. It does not emulate signal strength, battery drain, radio interference or actual Bluetooth and Wi-Fi hardware.

## 4. Reproduce the tests

Run the following at the repository root. Network calls in the test suite use synthetic fixtures so results do not depend on current seismic activity.

```sh
flutter pub get
flutter analyze
flutter test --concurrency=1
flutter build web --release --base-href /ResQTech/
```
