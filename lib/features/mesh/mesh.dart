enum Delivery { queued, relaying, received, acknowledged, expired }

class MeshLab {
  static const nodes = ['Sender', 'Relay A', 'Relay B', 'Camp'];
  static const edges = [(0, 1), (0, 2), (1, 2), (1, 3), (2, 3)];
  static const ttl = 6;
  final links = {(0, 1), (0, 2), (1, 2)};
  final copies = <int>{};
  final receipts = <int>{};
  final log = <String>[];
  int sequence = 0, tick = 0, duplicates = 0;
  Delivery? get status {
    if (sequence == 0) return null;
    if (receipts.contains(0)) return Delivery.acknowledged;
    if (tick >= ttl) return Delivery.expired;
    if (copies.contains(3)) return Delivery.received;
    return copies.length > 1 ? Delivery.relaying : Delivery.queued;
  }

  bool get active => sequence > 0 && tick < ttl && !receipts.contains(0);

  void send() {
    if (active) return;
    sequence++;
    tick = duplicates = 0;
    copies
      ..clear()
      ..add(0);
    receipts.clear();
    log
      ..clear()
      ..add('Packet #$sequence queued at sender.');
  }

  void step() {
    if (!active) return;
    tick++;
    final before = log.length;
    // Freeze both frontiers so a packet moves at most one edge per tick.
    _forward(receipts, 'ACK');
    if (!copies.contains(3)) {
      _forward(copies, 'Packet');
      if (copies.contains(3)) {
        receipts.add(3);
        log.add('T$tick · Camp generated a receipt.');
      }
    }
    if (receipts.contains(0)) {
      log.add('T$tick · Receipt returned to sender.');
    } else if (tick == ttl) {
      log.add('T$tick · Timeout. No confirmation reached the sender.');
      copies.clear();
      receipts.clear();
    } else if (before == log.length) {
      log.add('T$tick · Waiting for a link.');
    }
  }

  void _forward(Set<int> holders, String kind) {
    final start = holders.toSet();
    for (final (a, b) in edges) {
      if (!links.contains((a, b)) || start.contains(a) == start.contains(b)) {
        continue;
      }
      final (from, to) = start.contains(a) ? (a, b) : (b, a);
      if (holders.add(to)) {
        log.add('T$tick · $kind  ${nodes[from]} → ${nodes[to]}');
      } else {
        duplicates++;
        log.add('T$tick · Duplicate $kind ignored at ${nodes[to]}.');
      }
    }
  }
}
