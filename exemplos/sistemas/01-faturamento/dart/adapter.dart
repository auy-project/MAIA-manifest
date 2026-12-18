import 'contract.dart';

final class Adapter {
  final String clock = fixedClock;
  final List<Event> _events = <Event>[];

  String newId() => fixedId;

  void publish(Event event) => _events.add(event);

  List<Event> recorded() => List<Event>.unmodifiable(_events);
}
