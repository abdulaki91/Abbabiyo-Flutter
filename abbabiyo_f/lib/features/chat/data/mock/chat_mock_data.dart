/// Canned answers for demo mode, chosen by keywords in the question.
abstract final class ChatMockData {
  static String answerFor(String prompt, String languageCode) {
    // Only the farmer's latest question decides the topic.
    final marker = prompt.lastIndexOf("Farmer's new question:");
    final question = (marker == -1 ? prompt : prompt.substring(marker))
        .toLowerCase();

    if (languageCode == 'am') return _amharicGeneric;
    if (languageCode == 'om') return _oromoGeneric;
    if (question.contains('armyworm') || question.contains('pest')) {
      return _armyworm;
    }
    if (question.contains('teff')) return _teff;
    if (question.contains('fertili') || question.contains('wheat')) {
      return _fertilizer;
    }
    if (question.contains('coffee')) return _coffee;
    if (question.contains('soil') || question.contains('compost')) {
      return _soil;
    }
    if (question.contains('store') || question.contains('storage')) {
      return _storage;
    }
    return _generic;
  }

  static const _armyworm = '''
**Fall armyworm** is one of the most damaging maize pests in Ethiopia. Act early:

1. **Scout twice a week** from emergence. Look for "window panes" on leaves and sawdust-like frass in the funnel.
2. **Hand-pick** egg masses and young larvae on small farms.
3. Apply a **pinch of ash, sand or soil** into the leaf funnel to hurt young larvae.
4. If more than **20% of plants** are damaged, spray an approved product such as *emamectin benzoate* or *spinetoram*, aiming into the funnel early in the morning.
5. **Rotate** with legumes and plant early with the first rains.

Always read the product label and wear protective equipment.''';

  static const _teff = '''
The best time to plant **teff** depends on your area, but generally:

- **Meher season:** sow from **late June to mid-July**, once the main rains (Kiremt) are established.
- Prepare a **fine, firm seedbed**: plough 3–4 times and compact lightly.
- Seed rate: **10–15 kg/ha** broadcast, or **5 kg/ha** in rows (row planting saves seed and raises yield).
- Do not cover the seed deeply; a light cover of soil is enough.

Ask your local development agent which improved variety (e.g. *Quncho*) suits your altitude.''';

  static const _fertilizer = '''
For **wheat**, a common recommendation in the highlands is:

- **NPS: 100–150 kg/ha** at planting, placed in the row.
- **Urea: 100–150 kg/ha**, split: one third at planting and two thirds at tillering (about 30–35 days after emergence).

Rates depend on your soil test and previous crop. If you rotated with faba bean or field pea, you can **reduce urea** by about a quarter.''';

  static const _coffee = '''
To prevent **coffee berry disease (CBD)**:

1. Plant **CBD-resistant varieties** released by research centres.
2. **Prune** to keep the canopy open and reduce humidity.
3. **Remove and destroy** mummified berries from trees and the ground.
4. Where the disease is severe, a **copper fungicide** applied before and during the rainy season helps; follow the label.
5. Keep shade trees managed: not too dense.''';

  static const _soil = '''
You can improve soil fertility naturally by:

- **Composting** crop residues, manure and kitchen waste; apply **5–10 t/ha** before planting.
- **Rotating** cereals with legumes (faba bean, chickpea, haricot bean) that fix nitrogen.
- Keeping the soil **covered** with mulch or cover crops to reduce erosion.
- **Terracing** and planting grass strips on slopes.
- Applying **lime** on acidic soils (common in high-rainfall areas), based on a soil test.''';

  static const _storage = '''
To store grain safely:

1. **Dry well**: grain should be hard and rattle; about 12–13% moisture.
2. **Clean** the store and remove old grain and dust.
3. Use **hermetic (airtight) bags** such as PICS bags; they kill weevils without chemicals.
4. Keep bags **off the floor** on pallets and away from walls.
5. Check every two weeks for insects, mould or heat.''';

  static const _generic = '''
Thank you for your question. Here are some general good practices:

- Use **improved, certified seed** suited to your altitude and rainfall.
- Plant **on time** with the onset of the rains.
- Manage **weeds early**: the first 4–6 weeks are critical.
- Scout fields weekly for **pests and diseases**.
- Talk to your **development agent (DA)** for advice specific to your kebele.

Can you tell me which crop and region you are asking about?''';

  static const _amharicGeneric = '''
ስለ ጥያቄዎ እናመሰግናለን። አንዳንድ ጠቃሚ የግብርና ምክሮች፦

- ለአካባቢዎ የሚስማማ **የተሻሻለ ዘር** ይጠቀሙ።
- ዝናቡ እንደጀመረ **በወቅቱ** ይዝሩ።
- በመጀመሪያዎቹ 4–6 ሳምንታት **አረምን** ይቆጣጠሩ።
- ማሳዎን በየሳምንቱ ለ**ተባይና በሽታ** ይጎብኙ።
- ለአካባቢዎ የተለየ ምክር **የልማት ሰራተኛዎን** ያማክሩ።''';

  static const _oromoGeneric = '''
Gaaffii keetiif galatoomi. Gorsa qonnaa barbaachisoo muraasa:

- **Sanyii fooyya'aa** naannoo keetiif mijatu fayyadami.
- Akkuma roobni jalqabeen **yeroodhaan** facaasi.
- Torban 4–6 jalqabaa keessatti **aramaa** to'adhu.
- Torbanitti al tokko maasii kee **ilbiisaa fi dhukkubaaf** daawwadhu.
- Gorsa naannoo keetiif addaa ta'eef **hojjetaa misoomaa (DA)** kee mariisisi.''';
}
