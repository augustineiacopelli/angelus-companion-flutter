/// A guided prayer: the Angelus, the Morning Offering, the Examen, and
/// whatever later versions add on the same engine. A devotion is an ordered
/// list of stations rendered one at a time by the prayer screen, followed by
/// a closing shown on the completion screen.
///
/// Devotions are const data, not widgets. Timing, audio, and the hour a
/// devotion belongs to attach to this structure rather than to screen layout.
class Devotion {
  const Devotion({
    required this.id,
    required this.name,
    required this.epigraph,
    required this.steps,
    required this.closing,
  });

  /// Stable identifier, safe to persist and to use as a notification payload.
  final String id;

  /// The devotion's own name, without an hour: "Angelus", "Examen".
  final String name;

  /// One quiet line shown on the home screen beneath the hour's title.
  final String epigraph;

  final List<PrayerStep> steps;

  final Closing closing;
}

/// A single station of a devotion. A station shows a small tracked-out
/// [label], then whichever of the following are set, in this order:
///
///  * [rubric], an instruction to the one praying, in muted italic. Rubrics
///    are the Church's own word for the red directions printed in liturgical
///    books; they are read, not prayed.
///  * [versicle] and [response], a call and its answer.
///  * [body], a block of prayer text.
class PrayerStep {
  const PrayerStep({
    required this.label,
    this.rubric,
    this.versicle,
    this.response,
    this.body,
  }) : assert(
          (versicle == null) == (response == null),
          'A versicle needs its response.',
        );

  final String label;
  final String? rubric;
  final String? versicle;
  final String? response;
  final String? body;
}

/// The words the completion screen reveals after the last station: a
/// blessing in ivory and its answer in gold.
class Closing {
  const Closing({required this.blessing, required this.response});

  final String blessing;
  final String response;
}
