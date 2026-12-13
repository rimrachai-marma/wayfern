import 'package:wayfern/domain/models/destination_image.dart';

const _wiki = 'https://thumb.wikimedia.org/wikipedia/commons/thumb';

/// Extra photos for the demo destinations, from Wikimedia Commons under free
/// licences. In real mode the photos come from the destination_images table.
final sampleExtraImages = <String, List<DestinationImage>>{
  'phuket': [
    DestinationImage(
      url:
          '$_wiki/d/df/Puerto_de_Phuket%2C_Tailandia%2C_2013-08-19%2C_DD_02.JPG/960px-Puerto_de_Phuket%2C_Tailandia%2C_2013-08-19%2C_DD_02.JPG',
      credit: 'Diego Delso, CC BY-SA 3.0',
    ),
    DestinationImage(
      url:
          '$_wiki/f/f1/Puerto_de_Phuket%2C_Tailandia%2C_2013-08-19%2C_DD_05.JPG/960px-Puerto_de_Phuket%2C_Tailandia%2C_2013-08-19%2C_DD_05.JPG',
      credit: 'Diego Delso, CC BY-SA 3.0',
    ),
  ],
  'bali': [
    DestinationImage(
      url:
          '$_wiki/e/e0/Sunset%2C_Kuta%2C_Bali%2C_Indonesia%2C_20220825_1755_0879.jpg/960px-Sunset%2C_Kuta%2C_Bali%2C_Indonesia%2C_20220825_1755_0879.jpg',
      credit: 'Jakub Hałun, CC BY-SA 4.0',
    ),
    DestinationImage(
      url:
          '$_wiki/3/3b/Mount_Lempuyang%2C_Bali%2C_Indonesia.jpg/960px-Mount_Lempuyang%2C_Bali%2C_Indonesia.jpg',
      credit: 'Vyacheslav Argenberg, CC BY 4.0',
    ),
    DestinationImage(
      url:
          '$_wiki/8/88/Bali%2C_Rice_fields%2C_Rice_terraces_in_East_Bali%2C_Indonesia.jpg/960px-Bali%2C_Rice_fields%2C_Rice_terraces_in_East_Bali%2C_Indonesia.jpg',
      credit: 'Vyacheslav Argenberg, CC BY 4.0',
    ),
  ],
  'eiffel': [
    DestinationImage(
      url:
          '$_wiki/0/0e/Champ_de_Mars_from_the_Eiffel_Tower_-_July_2006_edit.jpg/960px-Champ_de_Mars_from_the_Eiffel_Tower_-_July_2006_edit.jpg',
      credit: 'Diliff, edited by Fir0002, CC BY 2.5',
    ),
    DestinationImage(
      url:
          '$_wiki/d/de/Eiffel_Tower_and_Pont_Alexandre_III_at_night.jpg/960px-Eiffel_Tower_and_Pont_Alexandre_III_at_night.jpg',
      credit: 'Getfunky Paris, CC BY 2.0',
    ),
    DestinationImage(
      url:
          '$_wiki/b/b7/Paris_-_The_Eiffel_Tower_in_spring_-_2307.jpg/960px-Paris_-_The_Eiffel_Tower_in_spring_-_2307.jpg',
      credit: 'Jorge Royan, CC BY-SA 3.0',
    ),
  ],
  'louvre': [
    DestinationImage(
      url:
          '$_wiki/2/28/Cour_Napol%C3%A9on_at_night_-_Louvre.jpg/960px-Cour_Napol%C3%A9on_at_night_-_Louvre.jpg',
      credit: 'Benh LIEU SONG, CC BY 2.5',
    ),
    DestinationImage(
      url: '$_wiki/8/82/Louvre_Cour_Carree.jpg/960px-Louvre_Cour_Carree.jpg',
      credit: 'Benh LIEU SONG, CC BY-SA 3.0',
    ),
    DestinationImage(
      url:
          '$_wiki/a/a2/Louvre_Courtyard%2C_Looking_West.jpg/960px-Louvre_Courtyard%2C_Looking_West.jpg',
      credit: 'Benh LIEU SONG (Flickr), CC BY-SA 4.0',
    ),
  ],
  'chambord': [
    DestinationImage(
      url: '$_wiki/2/22/Chambord_Castle.jpg/960px-Chambord_Castle.jpg',
      credit: 'Martin Falbisoner, CC BY-SA 3.0',
    ),
    DestinationImage(
      url:
          '$_wiki/2/29/Ch%C3%A2teau_de_Chambord%2C_Southeast_view_20170610_1.jpg/960px-Ch%C3%A2teau_de_Chambord%2C_Southeast_view_20170610_1.jpg',
      credit: 'DXR, CC BY-SA 4.0',
    ),
    DestinationImage(
      url:
          '$_wiki/e/e3/South-West_facade_of_the_Castle_of_Chambord_02.jpg/960px-South-West_facade_of_the_Castle_of_Chambord_02.jpg',
      credit: 'Krzysztof Golik, CC BY-SA 4.0',
    ),
  ],
  'riviera': [
    DestinationImage(
      url:
          '$_wiki/5/51/Cannes_C%C3%B4te_D_%27_Azur_Lake_Promenade_Palm_Trees.jpg/960px-Cannes_C%C3%B4te_D_%27_Azur_Lake_Promenade_Palm_Trees.jpg',
      credit: 'hpgruesen, CC0',
    ),
    DestinationImage(
      url:
          '$_wiki/0/03/Sunrise_C%C3%B4te_D_Azur_%28179033469%29.jpeg/960px-Sunrise_C%C3%B4te_D_Azur_%28179033469%29.jpeg',
      credit: 'Robin Stumm, CC BY 3.0',
    ),
    DestinationImage(
      url:
          '$_wiki/a/ad/Backlit_view_of_the_complete_French_Riviera.jpg/960px-Backlit_view_of_the_complete_French_Riviera.jpg',
      credit: 'Olivier Cleynen, CC BY 4.0',
    ),
  ],
  'mont-saint-michel': [
    DestinationImage(
      url: '$_wiki/c/c5/MSM_sunset_02.JPG/960px-MSM_sunset_02.JPG',
      credit: 'Benh LIEU SONG, CC BY 2.5',
    ),
    DestinationImage(
      url:
          '$_wiki/9/9d/Mont_st_michel_vue_baie_tombelaine.jpg/960px-Mont_st_michel_vue_baie_tombelaine.jpg',
      credit: 'Velvet, CC BY-SA 4.0',
    ),
    DestinationImage(
      url:
          '$_wiki/0/0d/Mont_St_Michel_at_sunrise.jpg/960px-Mont_St_Michel_at_sunrise.jpg',
      credit: 'Lynx1211, CC BY-SA 4.0',
    ),
  ],
  'kyoto': [
    DestinationImage(
      url:
          '$_wiki/8/83/Kiyomizu-dera%2C_Kyoto%2C_November_2016_-01.jpg/960px-Kiyomizu-dera%2C_Kyoto%2C_November_2016_-01.jpg',
      credit: 'Martin Falbisoner, CC BY-SA 4.0',
    ),
    DestinationImage(
      url:
          '$_wiki/d/de/Water_reflection_of_Kinkaku-ji_Temple_a_sunny_day%2C_Kyoto%2C_Japan.jpg/960px-Water_reflection_of_Kinkaku-ji_Temple_a_sunny_day%2C_Kyoto%2C_Japan.jpg',
      credit: 'Basile Morin, CC BY-SA 4.0',
    ),
    DestinationImage(
      url:
          '$_wiki/0/0e/Torii_path_with_lantern_at_Fushimi_Inari_Taisha_Shrine%2C_Kyoto%2C_Japan.jpg/960px-Torii_path_with_lantern_at_Fushimi_Inari_Taisha_Shrine%2C_Kyoto%2C_Japan.jpg',
      credit: 'Basile Morin, CC BY-SA 4.0',
    ),
  ],
  'santorini': [
    DestinationImage(
      url:
          '$_wiki/5/58/Chapel_in_Akrotiri_-_Santorini_-_Greece_-_02.jpg/960px-Chapel_in_Akrotiri_-_Santorini_-_Greece_-_02.jpg',
      credit: 'Norbert Nagel, CC BY-SA 3.0',
    ),
    DestinationImage(
      url:
          '$_wiki/d/d7/Crater_rim_-_Fira_-_Santorini_-_Greece_-_10.jpg/960px-Crater_rim_-_Fira_-_Santorini_-_Greece_-_10.jpg',
      credit: 'Norbert Nagel, CC BY-SA 3.0',
    ),
    DestinationImage(
      url:
          '$_wiki/e/e7/Palea_Kameni_-_Santorini_-_Greece_-_11.jpg/960px-Palea_Kameni_-_Santorini_-_Greece_-_11.jpg',
      credit: 'Norbert Nagel, CC BY-SA 3.0',
    ),
  ],
  'maldives': [
    DestinationImage(
      url:
          '$_wiki/1/14/Maldives_Islands_-_Flickr_-_nattu.jpg/960px-Maldives_Islands_-_Flickr_-_nattu.jpg',
      credit: 'Nattu from Male\', Maldives, CC BY 2.0',
    ),
    DestinationImage(
      url:
          '$_wiki/6/62/Maldives_-_aerial_view1.jpg/960px-Maldives_-_aerial_view1.jpg',
      credit: 'Hotel Kaesong, CC BY-SA 2.0',
    ),
    DestinationImage(
      url:
          '$_wiki/e/e6/Maldives_-_June_2017.jpg/960px-Maldives_-_June_2017.jpg',
      credit: 'Hotel Kaesong, CC BY-SA 2.0',
    ),
  ],
  'machu-picchu': [
    DestinationImage(
      url: '$_wiki/b/b0/Machu_picchu_grande.jpg/960px-Machu_picchu_grande.jpg',
      credit: 'Thomas Quine, CC BY 2.0',
    ),
    DestinationImage(
      url:
          '$_wiki/0/08/Machu_Picchu%2C_Per%C3%BA%2C_2015-07-30%2C_DD_40.JPG/960px-Machu_Picchu%2C_Per%C3%BA%2C_2015-07-30%2C_DD_40.JPG',
      credit: 'Diego Delso, CC BY-SA 4.0',
    ),
    DestinationImage(
      url:
          '$_wiki/6/6c/Machu_Picchu%2C_Per%C3%BA%2C_2015-07-30%2C_DD_41.JPG/960px-Machu_Picchu%2C_Per%C3%BA%2C_2015-07-30%2C_DD_41.JPG',
      credit: 'Diego Delso, CC BY-SA 4.0',
    ),
  ],
  'cappadocia': [
    DestinationImage(
      url:
          '$_wiki/7/78/View_of_Cappadocia_edit.jpg/960px-View_of_Cappadocia_edit.jpg',
      credit: 'Brocken Inaglory Edit by CillanXC, CC BY-SA 3.0',
    ),
    DestinationImage(
      url:
          '$_wiki/8/89/Cappadocia_Balloon_Inflating_Wikimedia_Commons.JPG/960px-Cappadocia_Balloon_Inflating_Wikimedia_Commons.JPG',
      credit: 'Benh LIEU SONG (Flickr), CC BY-SA 3.0',
    ),
    DestinationImage(
      url:
          '$_wiki/a/ae/Cappadocia_Chimneys_Wikimedia_Commons.jpg/960px-Cappadocia_Chimneys_Wikimedia_Commons.jpg',
      credit: 'Benh LIEU SONG, CC BY-SA 3.0',
    ),
  ],
};
