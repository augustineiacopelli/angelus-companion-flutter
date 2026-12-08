import 'devotion.dart';

// The texts of every devotion in the app. Traditional English throughout
// (thee and thou, Thy grace), matching the forms most Catholics learned and
// the ones printed in older manuals of prayer.

const String _hailMary =
    'Hail Mary, full of grace, the Lord is with thee; blessed art thou among '
    'women, and blessed is the fruit of thy womb, Jesus.\n\n'
    'Holy Mary, Mother of God, pray for us sinners, now and at the hour of our '
    'death. Amen.';

const String _angelusCollect =
    'Pour forth, we beseech Thee, O Lord, Thy grace into our hearts; that we, '
    'to whom the Incarnation of Christ, Thy Son, was made known by the message '
    'of an angel, may by His Passion and Cross be brought to the glory of His '
    'Resurrection. Through the same Christ our Lord. Amen.';

const Closing _angelusClosing = Closing(
  blessing: 'May the divine assistance remain always with us.',
  response: 'And may the souls of the faithful departed, through the mercy of '
      'God, rest in peace. Amen.',
);

const Devotion angelus = Devotion(
  id: 'angelus',
  name: 'Angelus',
  epigraph: 'The Angel of the Lord declared unto Mary.',
  closing: _angelusClosing,
  steps: <PrayerStep>[
    PrayerStep(
      label: 'THE ANNUNCIATION',
      versicle: 'The Angel of the Lord declared unto Mary,',
      response: 'And she conceived of the Holy Spirit.',
    ),
    PrayerStep(label: 'HAIL MARY', body: _hailMary),
    PrayerStep(
      label: 'THE HANDMAID',
      versicle: 'Behold the handmaid of the Lord,',
      response: 'Be it done unto me according to thy word.',
    ),
    PrayerStep(label: 'HAIL MARY', body: _hailMary),
    PrayerStep(
      label: 'THE WORD MADE FLESH',
      versicle: 'And the Word was made Flesh,',
      response: 'And dwelt among us.',
    ),
    PrayerStep(label: 'HAIL MARY', body: _hailMary),
    PrayerStep(
      label: 'PRAY FOR US',
      versicle: 'Pray for us, O holy Mother of God,',
      response: 'That we may be made worthy of the promises of Christ.',
    ),
    PrayerStep(label: 'LET US PRAY', body: _angelusCollect),
  ],
);
