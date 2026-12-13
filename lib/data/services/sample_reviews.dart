import 'package:wayfern/domain/models/review.dart';

/// Made-up reviews for the demo.
final sampleReviews = <Review>[
  for (final (id, author, rating, comment) in const [
    ('phuket', 'Maya', 5, 'The viewpoints at sunset were the best part.'),
    ('phuket', 'Jonas', 4, 'Great beaches. The busy ones fill up by noon.'),
    ('bali', 'Priya', 5, 'Rice terraces in the morning, then the sea.'),
    ('bali', 'Leo', 4, 'Lovely, but allow extra time for the traffic.'),
    ('eiffel', 'Sofia', 5, 'Go after dark and wait for it to sparkle.'),
    ('eiffel', 'Omar', 4, 'Book ahead, the queue for the lift is long.'),
    ('louvre', 'Hana', 5, 'Two visits were still not enough.'),
    ('louvre', 'Marco', 4, 'Pick a few wings instead of trying to see it all.'),
    ('chambord', 'Elena', 5, 'The double staircase is worth the trip alone.'),
    ('riviera', 'Noah', 4, 'Beautiful coast. Take the train between towns.'),
    ('mont-saint-michel', 'Aisha', 5, 'Magical at high tide.'),
    (
      'cappadocia',
      'Daniel',
      5,
      'The balloon ride at sunrise is unforgettable.',
    ),
    ('cappadocia', 'Yuki', 4, 'Bring a warm layer for early mornings.'),
    ('kyoto', 'Clara', 5, 'Quiet temples if you start early.'),
    ('santorini', 'Ravi', 4, 'Stunning views, crowded around sunset.'),
    ('maldives', 'Lina', 5, 'Clearest water I have ever swum in.'),
    ('machu-picchu', 'Tom', 5, 'The early start pays off when the mist lifts.'),
  ])
    Review(
      destinationId: id,
      author: author,
      rating: rating,
      comment: comment,
      date: DateTime(2026, 10, 1),
      isSample: true,
    ),
];
