import 'package:wayfern/domain/models/listing.dart';

/// Made-up hotels and activities for the demo.
final sampleListings = <Listing>[
  ..._packages,
  ..._transport,
  ..._at(
    'phuket',
    hotels: [
      ('Andaman Cove Resort', 120, 4.7, 'Pool villas a short walk from sand.'),
      ('Old Town House', 55, 4.4, 'Small guesthouse in a restored shophouse.'),
    ],
    activities: [
      ('Island hopping by boat', 45, 4.8, 'A full day with snorkel stops.'),
      ('Night market food tour', 25, 4.6, 'Taste your way through the stalls.'),
    ],
  ),
  ..._at(
    'bali',
    hotels: [
      ('Terrace View Villas', 95, 4.8, 'Wake up above the rice fields.'),
      ('Surf Lane Hostel', 28, 4.3, 'Friendly rooms near the beach.'),
    ],
    activities: [
      ('Sunrise volcano hike', 50, 4.7, 'Start in the dark, breakfast on top.'),
      ('Cooking class', 30, 4.9, 'Shop at the market, then cook lunch.'),
    ],
  ),
  ..._at(
    'eiffel',
    hotels: [
      ('Hotel Rive Claire', 190, 4.5, 'Some rooms look out at the tower.'),
      ('Marais Studio Rooms', 110, 4.3, 'Compact and central.'),
    ],
    activities: [
      ('Evening river cruise', 22, 4.6, 'One hour on the Seine after dark.'),
      ('Pastry workshop', 75, 4.8, 'Make croissants with a baker.'),
    ],
  ),
  ..._at(
    'louvre',
    hotels: [
      ('Palais Garden Hotel', 210, 4.6, 'Quiet courtyard by the museum.'),
      ('Canal Side Inn', 98, 4.2, 'Simple rooms, easy metro ride.'),
    ],
    activities: [
      ('Guided highlights tour', 48, 4.7, 'The famous works in two hours.'),
      (
        'Sketching in the galleries',
        35,
        4.5,
        'A relaxed lesson with an artist.',
      ),
    ],
  ),
  ..._at(
    'chambord',
    hotels: [
      ('Forest Gate Manor', 165, 4.7, 'Country house at the edge of the park.'),
      ('Loire Cottage Rooms', 82, 4.4, 'Home-made breakfast included.'),
    ],
    activities: [
      ('Bike the castle trail', 20, 4.6, 'Flat paths through the woods.'),
      ('Vineyard tasting', 40, 4.7, 'Local wines with the grower.'),
    ],
  ),
  ..._at(
    'riviera',
    hotels: [
      ('Azure Promenade Hotel', 220, 4.6, 'Sea-facing balconies.'),
      ('Old Port Pension', 90, 4.2, 'Cosy rooms above the harbour.'),
    ],
    activities: [
      ('Coastal sailing trip', 85, 4.8, 'Half a day with a swim stop.'),
      ('Hill village walk', 30, 4.5, 'Narrow lanes and wide views.'),
    ],
  ),
  ..._at(
    'mont-saint-michel',
    hotels: [
      ('Tide Watch Inn', 140, 4.5, 'See the abbey from your window.'),
      ('Bay Farm Stay', 75, 4.4, 'Quiet rooms a short drive away.'),
    ],
    activities: [
      ('Guided bay walk', 18, 4.8, 'Cross the sands at low tide.'),
      ('Abbey tour', 25, 4.7, 'Climb through centuries of building.'),
    ],
  ),
  ..._at(
    'cappadocia',
    hotels: [
      ('Cave Terrace Hotel', 130, 4.9, 'Rooms carved into the rock.'),
      ('Valley Pension', 48, 4.4, 'Rooftop breakfast under the balloons.'),
    ],
    activities: [
      ('Hot air balloon flight', 180, 4.9, 'An hour in the air at sunrise.'),
      ('Underground city tour', 35, 4.6, 'Explore tunnels deep below ground.'),
    ],
  ),
  ..._at(
    'kyoto',
    hotels: [
      ('Maple Lane Ryokan', 175, 4.8, 'Tatami rooms and a shared bath.'),
      ('Station Capsule Stay', 40, 4.2, 'Clean, quiet and close to trains.'),
    ],
    activities: [
      ('Tea ceremony', 32, 4.8, 'Learn the steps in a wooden tea house.'),
      ('Early temple walk', 28, 4.7, 'Beat the crowds with a local guide.'),
    ],
  ),
  ..._at(
    'santorini',
    hotels: [
      ('Caldera White Suites', 260, 4.8, 'Private terraces over the water.'),
      ('Village Rooms Pyrgos', 85, 4.4, 'Calmer, inland and good value.'),
    ],
    activities: [
      ('Sunset catamaran', 95, 4.8, 'Swim, eat on board, watch the sun set.'),
      ('Volcano and hot springs', 40, 4.3, 'A boat trip to the crater.'),
    ],
  ),
  ..._at(
    'maldives',
    hotels: [
      (
        'Lagoon Overwater Villas',
        420,
        4.9,
        'Steps lead straight into the sea.',
      ),
      ('Island Guesthouse', 110, 4.3, 'A local island stay near the reef.'),
    ],
    activities: [
      ('Reef snorkelling', 55, 4.8, 'Swim with turtles if you are lucky.'),
      ('Dolphin cruise', 65, 4.6, 'Head out in the late afternoon.'),
    ],
  ),
  ..._at(
    'machu-picchu',
    hotels: [
      ('Cloud Forest Lodge', 155, 4.7, 'Surrounded by birds and orchids.'),
      ('Riverside Hostel', 35, 4.1, 'Basic rooms near the bus stop.'),
    ],
    activities: [
      ('Guided ruins tour', 45, 4.9, 'The story behind the stones.'),
      ('Mountain viewpoint hike', 30, 4.7, 'Steep, short and worth it.'),
    ],
  ),
];

/// One bookable package for each destination.
final _packages = <Listing>[
  _package(
    'phuket',
    'Phuket Island Escape',
    420,
    4.7,
    'Beaches, boats and the old town.',
    [
      'Arrive and settle in by the beach',
      'Island hopping by boat',
      'Old town walk and night market',
      'Free morning, then departure',
    ],
  ),
  _package(
    'bali',
    'Bali Culture and Coast',
    520,
    4.8,
    'Temples, rice terraces and surf.',
    [
      'Arrive in Ubud',
      'Rice terrace walk and cooking class',
      'Temple visits and a dance show',
      'Move to the coast',
      'Beach morning, then departure',
    ],
  ),
  _package(
    'eiffel',
    'Paris Highlights',
    380,
    4.6,
    'The big sights with time to wander.',
    [
      'Arrive and walk along the Seine',
      'Eiffel Tower and an evening river cruise',
      'Montmartre, then departure',
    ],
  ),
  _package(
    'louvre',
    'Paris Art Weekend',
    340,
    4.7,
    'Museums and quiet cafes.',
    [
      'Arrive and explore the Marais',
      'Guided Louvre highlights',
      'Orsay Museum, then departure',
    ],
  ),
  _package(
    'chambord',
    'Loire Castles Tour',
    360,
    4.6,
    'Three castles by car and bike.',
    [
      'Arrive and tour Chambord',
      'Cycle to Cheverny and Blois',
      'Vineyard tasting, then departure',
    ],
  ),
  _package(
    'riviera',
    'Riviera Coast Break',
    560,
    4.7,
    'Sea views from Nice to Monaco.',
    [
      'Arrive in Nice',
      'Old town and the seafront',
      'Coastal train to Monaco',
      'Sailing trip, then departure',
    ],
  ),
  _package(
    'mont-saint-michel',
    'Normandy Abbey Trip',
    210,
    4.7,
    'The abbey at low and high tide.',
    [
      'Arrive and walk the bay at low tide',
      'Abbey tour at dawn, then departure',
    ],
  ),
  _package(
    'cappadocia',
    'Cappadocia Balloon Break',
    450,
    4.9,
    'Cave hotels and a sunrise flight.',
    [
      'Arrive and settle into a cave hotel',
      'Sunrise balloon flight and valley hike',
      'Underground city, then departure',
    ],
  ),
  _package(
    'kyoto',
    'Kyoto Temples and Tea',
    600,
    4.8,
    'Quiet temples and a tea ceremony.',
    [
      'Arrive and stroll through Gion',
      'Early temple walk',
      'Tea ceremony and Arashiyama',
      'Free morning, then departure',
    ],
  ),
  _package(
    'santorini',
    'Santorini Sunset Stay',
    640,
    4.8,
    'Caldera views and slow evenings.',
    [
      'Arrive and watch the sunset in Oia',
      'Sunset catamaran cruise',
      'Volcano and hot springs',
      'Free morning, then departure',
    ],
  ),
  _package(
    'maldives',
    'Maldives Reef Retreat',
    1100,
    4.9,
    'Lagoons, snorkelling and rest.',
    [
      'Seaplane transfer and arrival',
      'Reef snorkelling',
      'Dolphin cruise',
      'Free day by the water',
      'Departure',
    ],
  ),
  _package(
    'machu-picchu',
    'Machu Picchu Express',
    780,
    4.9,
    'From Cusco to the citadel.',
    [
      'Arrive in Cusco and rest for the altitude',
      'Sacred Valley tour',
      'Train and guided Machu Picchu visit',
      'Return to Cusco, then departure',
    ],
  ),
];

/// Two ways to get to each destination, with made-up times and prices.
final _transport = <Listing>[
  _ride(
    'phuket',
    0,
    TransportMode.flight,
    'Direct flight to Phuket',
    140,
    4.5,
    'Departs 08:30, about 2 h 40 min.',
  ),
  _ride(
    'phuket',
    1,
    TransportMode.bus,
    'Overnight bus from Bangkok',
    35,
    4.0,
    'Departs 19:00, about 12 h.',
  ),
  _ride(
    'bali',
    0,
    TransportMode.flight,
    'Direct flight to Denpasar',
    160,
    4.6,
    'Departs 10:15, about 3 h 30 min.',
  ),
  _ride(
    'bali',
    1,
    TransportMode.ferry,
    'Fast boat from Lombok',
    40,
    4.2,
    'Departs 09:00, about 2 h.',
  ),
  _ride(
    'eiffel',
    0,
    TransportMode.train,
    'High-speed train to Paris',
    85,
    4.7,
    'Departs 07:15, about 2 h 20 min.',
  ),
  _ride(
    'eiffel',
    1,
    TransportMode.flight,
    'Flight to Paris',
    120,
    4.4,
    'Departs 11:40, about 1 h 30 min.',
  ),
  _ride(
    'louvre',
    0,
    TransportMode.train,
    'Regional train to Paris',
    40,
    4.3,
    'Departs 08:05, about 3 h.',
  ),
  _ride(
    'louvre',
    1,
    TransportMode.bus,
    'Coach to Paris',
    25,
    4.1,
    'Departs 06:30, about 5 h.',
  ),
  _ride(
    'chambord',
    0,
    TransportMode.train,
    'Train to Blois, then shuttle',
    55,
    4.4,
    'Departs 09:10, about 2 h 15 min.',
  ),
  _ride(
    'chambord',
    1,
    TransportMode.bus,
    'Coach from Paris',
    30,
    4.2,
    'Departs 08:00, about 3 h.',
  ),
  _ride(
    'riviera',
    0,
    TransportMode.train,
    'High-speed train to Nice',
    95,
    4.6,
    'Departs 07:45, about 5 h 30 min.',
  ),
  _ride(
    'riviera',
    1,
    TransportMode.flight,
    'Flight to Nice',
    110,
    4.5,
    'Departs 12:20, about 1 h 25 min.',
  ),
  _ride(
    'mont-saint-michel',
    0,
    TransportMode.train,
    'Train to Pontorson, then bus',
    60,
    4.3,
    'Departs 07:30, about 4 h.',
  ),
  _ride(
    'mont-saint-michel',
    1,
    TransportMode.bus,
    'Direct coach from Paris',
    35,
    4.2,
    'Departs 08:15, about 4 h 30 min.',
  ),
  _ride(
    'cappadocia',
    0,
    TransportMode.flight,
    'Flight to Kayseri',
    90,
    4.5,
    'Departs 09:50, about 1 h 20 min.',
  ),
  _ride(
    'cappadocia',
    1,
    TransportMode.bus,
    'Overnight bus from Istanbul',
    30,
    4.1,
    'Departs 20:00, about 10 h.',
  ),
  _ride(
    'kyoto',
    0,
    TransportMode.train,
    'Bullet train from Tokyo',
    110,
    4.9,
    'Departs 08:00, about 2 h 15 min.',
  ),
  _ride(
    'kyoto',
    1,
    TransportMode.flight,
    'Flight to Osaka, then train',
    130,
    4.4,
    'Departs 10:30, about 2 h.',
  ),
  _ride(
    'santorini',
    0,
    TransportMode.flight,
    'Direct flight to Santorini',
    130,
    4.5,
    'Departs 11:00, about 55 min.',
  ),
  _ride(
    'santorini',
    1,
    TransportMode.ferry,
    'Ferry from Athens',
    60,
    4.3,
    'Departs 07:30, about 5 h.',
  ),
  _ride(
    'maldives',
    0,
    TransportMode.flight,
    'Flight to Malé',
    380,
    4.7,
    'Departs 13:10, about 4 h.',
  ),
  _ride(
    'maldives',
    1,
    TransportMode.ferry,
    'Speedboat to a local island',
    45,
    4.4,
    'Departs 15:00, about 1 h.',
  ),
  _ride(
    'machu-picchu',
    0,
    TransportMode.train,
    'Scenic train from Cusco',
    75,
    4.8,
    'Departs 06:40, about 3 h 30 min.',
  ),
  _ride(
    'machu-picchu',
    1,
    TransportMode.bus,
    'Bus to Ollantaytambo',
    20,
    4.2,
    'Departs 06:00, about 2 h.',
  ),
];

Listing _ride(
  String destinationId,
  int index,
  TransportMode mode,
  String name,
  int price,
  double rating,
  String description,
) => Listing(
  id: '$destinationId-transport-$index',
  destinationId: destinationId,
  kind: ListingKind.transport,
  name: name,
  price: price,
  rating: rating,
  description: description,
  mode: mode,
);

Listing _package(
  String destinationId,
  String name,
  int price,
  double rating,
  String description,
  List<String> itinerary,
) => Listing(
  id: '$destinationId-package-0',
  destinationId: destinationId,
  kind: ListingKind.package,
  name: name,
  price: price,
  rating: rating,
  description: description,
  days: itinerary.length,
  itinerary: itinerary,
);

typedef _Entry = (String name, int price, double rating, String description);

List<Listing> _at(
  String destinationId, {
  required List<_Entry> hotels,
  required List<_Entry> activities,
}) => [
  for (final (kind, entries) in [
    (ListingKind.hotel, hotels),
    (ListingKind.activity, activities),
  ])
    for (final (i, (name, price, rating, description)) in entries.indexed)
      Listing(
        id: '$destinationId-${kind.name}-$i',
        destinationId: destinationId,
        kind: kind,
        name: name,
        price: price,
        rating: rating,
        description: description,
      ),
];
