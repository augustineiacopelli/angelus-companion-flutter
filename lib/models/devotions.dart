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
  eastertideForm: reginaCaeli,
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

/// The Regina Caeli, prayed in place of the Angelus from Easter Sunday
/// through Pentecost. Traditional English, with the collect as given in the
/// older manuals of prayer.
const Devotion reginaCaeli = Devotion(
  id: 'regina_caeli',
  name: 'Regina Caeli',
  epigraph: 'Queen of Heaven, rejoice, alleluia.',
  closing: _angelusClosing,
  steps: <PrayerStep>[
    PrayerStep(
      label: 'QUEEN OF HEAVEN',
      versicle: 'Queen of Heaven, rejoice, alleluia.',
      response: 'For He whom thou didst merit to bear, alleluia.',
    ),
    PrayerStep(
      label: 'HE IS RISEN',
      versicle: 'Has risen, as He said, alleluia.',
      response: 'Pray for us to God, alleluia.',
    ),
    PrayerStep(
      label: 'REJOICE',
      versicle: 'Rejoice and be glad, O Virgin Mary, alleluia.',
      response: 'For the Lord has truly risen, alleluia.',
    ),
    PrayerStep(
      label: 'LET US PRAY',
      body: 'O God, who didst vouchsafe to give joy to the world through the '
          'resurrection of Thy Son, our Lord Jesus Christ, grant, we beseech '
          'Thee, that through His Mother, the Virgin Mary, we may obtain the '
          'joys of everlasting life. Through the same Christ our Lord. Amen.',
    ),
  ],
);

const String _signOfTheCross =
    'In the name of the Father, and of the Son, and of the Holy Spirit. Amen.';

const String _gloryBe =
    'Glory be to the Father, and to the Son, and to the Holy Spirit.\n\n'
    'As it was in the beginning, is now, and ever shall be, world without '
    'end. Amen.';

const String _ourFather =
    'Our Father, who art in heaven, hallowed be Thy name; Thy kingdom come; '
    'Thy will be done on earth as it is in heaven.\n\n'
    'Give us this day our daily bread; and forgive us our trespasses as we '
    'forgive those who trespass against us; and lead us not into temptation, '
    'but deliver us from evil. Amen.';

/// The Morning Offering in the traditional form of the Apostleship of
/// Prayer, framed by the opening versicle of the Hours and the Glory Be.
const Devotion morningOffering = Devotion(
  id: 'morning_offering',
  name: 'Morning Offering',
  epigraph: 'O God, come to my assistance.',
  closing: Closing(
    blessing: 'Let us bless the Lord.',
    response: 'Thanks be to God.',
  ),
  steps: <PrayerStep>[
    PrayerStep(
      label: 'THE SIGN OF THE CROSS',
      rubric: 'Before the day begins.',
      body: _signOfTheCross,
    ),
    PrayerStep(
      label: 'TO BEGIN',
      versicle: 'O God, come to my assistance;',
      response: 'O Lord, make haste to help me.',
    ),
    PrayerStep(
      label: 'THE OFFERING',
      body: 'O Jesus, through the Immaculate Heart of Mary, I offer Thee my '
          'prayers, works, joys and sufferings of this day, for all the '
          'intentions of Thy Sacred Heart, in union with the Holy Sacrifice '
          'of the Mass throughout the world, in reparation for my sins, for '
          'the intentions of all our associates, and in particular for the '
          'intention of the Holy Father this month. Amen.',
    ),
    PrayerStep(label: 'GLORY BE', body: _gloryBe),
  ],
);

/// The Examen of St. Ignatius, the daily examination of the day kept at
/// night. The reflective stations are guidance in the app's own words
/// rather than a fixed text; the prayers between them are traditional.
/// Nothing the one praying recalls is recorded anywhere.
const Devotion examen = Devotion(
  id: 'examen',
  name: 'Examen',
  epigraph: 'Be still, and see that I am God.',
  closing: Closing(
    blessing: 'May the almighty Lord grant us a quiet night and a perfect '
        'end.',
    response: 'Amen.',
  ),
  steps: <PrayerStep>[
    PrayerStep(label: 'THE SIGN OF THE CROSS', body: _signOfTheCross),
    PrayerStep(
      label: 'PRESENCE',
      rubric: 'Be still for a moment.',
      body: 'Recall that you are in the presence of God, who has been with '
          'you through every hour of this day.',
    ),
    PrayerStep(
      label: 'THANKSGIVING',
      rubric: 'Take as long as you need.',
      body: 'Give thanks for the gifts of today, the great and the small. '
          'Name them, one by one.',
    ),
    PrayerStep(
      label: 'LIGHT',
      rubric: 'Ask to see the day as God sees it.',
      versicle: 'Come, Holy Spirit, fill the hearts of Thy faithful,',
      response: 'And kindle in them the fire of Thy love.',
    ),
    PrayerStep(
      label: 'THE DAY',
      rubric: 'Take as long as you need.',
      body: 'Go back through the day, from waking until now. Notice where '
          'you were drawn toward God, and where you turned away.',
    ),
    PrayerStep(
      label: 'SORROW',
      rubric: 'Ask pardon for what was wanting.',
      body: 'O my God, I am heartily sorry for having offended Thee, and I '
          'detest all my sins because of Thy just punishments, but most of '
          'all because they offend Thee, my God, who art all good and '
          'deserving of all my love. I firmly resolve, with the help of Thy '
          'grace, to sin no more and to avoid the near occasion of sin. Amen.',
    ),
    PrayerStep(
      label: 'TOMORROW',
      body: 'Look toward tomorrow. Ask for the grace you will need, and '
          'resolve one thing, simply.',
    ),
    PrayerStep(label: 'OUR FATHER', body: _ourFather),
  ],
);
