/// Pure-Dart offline English-to-Telugu translator.
///
/// Uses zero internet access, APIs, or external packages:
/// 1. Exact matches for the 5 sample messages from the task brief.
/// 2. Common everyday chat phrases.
/// 3. Word-by-word lookup fallback while preserving punctuation and numbers.
class OfflineTranslator {
  OfflineTranslator._();

  /// Exact translations provided in the task brief.
  static const Map<String, String> _samplePhrases = {
    'good morning': 'శుభోదయం',
    'how are you': 'మీరు ఎలా ఉన్నారు',
    'i am fine, thank you': 'నేను బాగున్నాను, ధన్యవాదాలు',
    'i am fine thank you': 'నేను బాగున్నాను, ధన్యవాదాలు',
    'are you coming to the meeting': 'మీరు సమావేశానికి వస్తున్నారా',
    'yes, i will be there at 10': 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను',
    'yes i will be there at 10': 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను',
  };

  /// Common offline chat phrases.
  static const Map<String, String> _commonPhrases = {
    'hi': 'హాయ్',
    'hello': 'హలో',
    'hey': 'హే',
    'good afternoon': 'శుభ మధ్యాహ్నం',
    'good evening': 'శుభ సాయంత్రం',
    'good night': 'శుభరాత్రి',
    'thank you': 'ధన్యవాదాలు',
    'thank you so much': 'చాలా ధన్యవాదాలు',
    'thanks': 'ధన్యవాదాలు',
    'thanks a lot': 'చాలా ధన్యవాదాలు',
    'you are welcome': 'స్వాగతం',
    'welcome': 'స్వాగతం',
    'sorry': 'క్షమించండి',
    'please': 'దయచేసి',
    'excuse me': 'క్షమించండి',
    'yes': 'అవును',
    'yeah': 'అవును',
    'yep': 'అవును',
    'no': 'కాదు',
    'nope': 'కాదు',
    'ok': 'సరే',
    'okay': 'సరే',
    'alright': 'సరే',
    'sure': 'తప్పకుండా',
    'bye': 'వీడ్కోలు',
    'goodbye': 'వీడ్కోలు',
    'good bye': 'వీడ్కోలు',
    'see you': 'మళ్ళీ కలుద్దాం',
    'see you soon': 'త్వరలో కలుద్దాం',
    'see you later': 'తర్వాత కలుద్దాం',
    'see you tomorrow': 'రేపు కలుద్దాం',
    'take care': 'జాగ్రత్తగా ఉండండి',
    'all the best': 'ఆల్ ది బెస్ట్',
    'good luck': 'శుభం కలుగుగాక',
    'have a nice day': 'మీ రోజు శుభంగా ఉండాలి',
    'nice to meet you': 'మిమ్మల్ని కలవడం ఆనందంగా ఉంది',
    'how is it going': 'ఎలా జరుగుతోంది',
    'what are you doing': 'మీరు ఏమి చేస్తున్నారు',
    'what is your name': 'మీ పేరు ఏమిటి',
    'where are you': 'మీరు ఎక్కడ ఉన్నారు',
    'where are you going': 'మీరు ఎక్కడికి వెళ్తున్నారు',
    'when are you coming': 'మీరు ఎప్పుడు వస్తున్నారు',
    'i am fine': 'నేను బాగున్నాను',
    'i am good': 'నేను బాగున్నాను',
    'i am coming': 'నేను వస్తున్నాను',
    'i am going': 'నేను వెళ్తున్నాను',
    'i am busy': 'నేను బిజీగా ఉన్నాను',
    'i am free': 'నేను ఖాళీగా ఉన్నాను',
    'i am ready': 'నేను సిద్ధంగా ఉన్నాను',
    'i am hungry': 'నాకు ఆకలిగా ఉంది',
    'i am tired': 'నేను అలసిపోయాను',
    'i am happy': 'నేను సంతోషంగా ఉన్నాను',
    'i am sorry': 'నన్ను క్షమించండి',
    'i am at home': 'నేను ఇంట్లో ఉన్నాను',
    'i am at office': 'నేను ఆఫీసులో ఉన్నాను',
    'on the way': 'దారిలో ఉన్నాను',
    'i am on the way': 'నేను దారిలో ఉన్నాను',
    'i will be there': 'నేను అక్కడ ఉంటాను',
    'i will call you': 'నేను మీకు కాల్ చేస్తాను',
    'call me': 'నాకు కాల్ చేయండి',
    'call me later': 'తర్వాత నాకు కాల్ చేయండి',
    'talk to you later': 'తర్వాత మాట్లాడతాను',
    'wait a minute': 'ఒక్క నిమిషం ఆగండి',
    'one minute': 'ఒక్క నిమిషం',
    'just a second': 'ఒక్క సెకను',
    'no problem': 'సమస్య లేదు',
    'do not worry': 'చింతించకండి',
    "don't worry": 'చింతించకండి',
    'did you eat': 'మీరు తిన్నారా',
    'had lunch': 'భోజనం చేశారా',
    'had breakfast': 'టిఫిన్ చేశారా',
    'had dinner': 'రాత్రి భోజనం చేశారా',
    'come here': 'ఇక్కడికి రండి',
    'go there': 'అక్కడికి వెళ్ళండి',
    'let us go': 'వెళ్దాం',
    "let's go": 'వెళ్దాం',
    'happy birthday': 'పుట్టినరోజు శుభాకాంక్షలు',
    'congratulations': 'అభినందనలు',
    'well done': 'బాగా చేశారు',
    'great job': 'చాలా బాగా చేశారు',
    'i love you': 'నేను నిన్ను ప్రేమిస్తున్నాను',
    'i miss you': 'నేను నిన్ను మిస్ అవుతున్నాను',
    'i need help': 'నాకు సహాయం కావాలి',
    'help me': 'నాకు సహాయం చేయండి',
    'what time': 'ఎన్ని గంటలకు',
    'in a meeting': 'సమావేశంలో ఉన్నాను',
    'meeting started': 'సమావేశం ప్రారంభమైంది',
    'meeting ended': 'సమావేశం ముగిసింది',
    'send me': 'నాకు పంపండి',
    'got it': 'అర్థమైంది',
    'i understand': 'నాకు అర్థమైంది',
    "i don't understand": 'నాకు అర్థం కాలేదు',
    'i know': 'నాకు తెలుసు',
    "i don't know": 'నాకు తెలియదు',
    'very good': 'చాలా బాగుంది',
    'looks good': 'బాగుంది',
    'sounds good': 'మంచిది',
    'of course': 'తప్పకుండా',
    'not yet': 'ఇంకా లేదు',
    'right now': 'ఇప్పుడే',
    'what happened': 'ఏమైంది',
  };

  /// Word-by-word offline dictionary for composing custom sentences.
  static const Map<String, String> _wordDictionary = {
    // Pronouns
    'i': 'నేను',
    'me': 'నన్ను',
    'my': 'నా',
    'mine': 'నాది',
    'you': 'మీరు',
    'your': 'మీ',
    'yours': 'మీది',
    'we': 'మేము',
    'us': 'మమ్మల్ని',
    'our': 'మా',
    'they': 'వారు',
    'them': 'వారిని',
    'their': 'వారి',
    'he': 'అతను',
    'him': 'అతనిని',
    'his': 'అతని',
    'she': 'ఆమె',
    'her': 'ఆమెకు',
    'it': 'అది',
    'this': 'ఇది',
    'that': 'అది',
    'these': 'ఇవి',
    'those': 'అవి',

    // Helping / common verbs
    'am': 'ఉన్నాను',
    'is': 'ఉంది',
    'are': 'ఉన్నారు',
    'was': 'ఉండెను',
    'were': 'ఉన్నారు',
    'be': 'ఉండండి',
    'will': 'చేస్తాను',
    'can': 'గలరు',
    'do': 'చేయండి',
    'does': 'చేస్తుంది',
    'did': 'చేశారు',
    'done': 'పూర్తయింది',
    'have': 'ఉంది',
    'has': 'ఉంది',
    'had': 'ఉండెను',
    'go': 'వెళ్ళండి',
    'going': 'వెళ్తున్నాను',
    'went': 'వెళ్ళాను',
    'come': 'రండి',
    'coming': 'వస్తున్నాను',
    'came': 'వచ్చాను',
    'see': 'చూడండి',
    'seeing': 'చూస్తున్నాను',
    'meet': 'కలుద్దాం',
    'meeting': 'సమావేశం',
    'call': 'కాల్',
    'calling': 'కాల్ చేస్తున్నాను',
    'talk': 'మాట్లాడండి',
    'talking': 'మాట్లాడుతున్నాను',
    'speak': 'మాట్లాడండి',
    'tell': 'చెప్పండి',
    'say': 'చెప్పండి',
    'ask': 'అడగండి',
    'send': 'పంపండి',
    'sent': 'పంపాను',
    'sending': 'పంపుతున్నాను',
    'get': 'తీసుకోండి',
    'give': 'ఇవ్వండి',
    'take': 'తీసుకోండి',
    'wait': 'ఆగండి',
    'waiting': 'వేచి ఉన్నాను',
    'stop': 'ఆపండి',
    'start': 'ప్రారంభించండి',
    'started': 'ప్రారంభమైంది',
    'finish': 'పూర్తి చేయండి',
    'finished': 'పూర్తయింది',
    'eat': 'తినండి',
    'eating': 'తింటున్నాను',
    'drink': 'తాగండి',
    'sleep': 'నిద్రపోండి',
    'sleeping': 'నిద్రపోతున్నాను',
    'read': 'చదవండి',
    'write': 'రాయండి',
    'learn': 'నేర్చుకోండి',
    'work': 'పని',
    'working': 'పని చేస్తున్నాను',
    'play': 'ఆడండి',
    'study': 'చదవండి',
    'help': 'సహాయం',
    'need': 'కావాలి',
    'want': 'కావాలి',
    'like': 'ఇష్టం',
    'love': 'ప్రేమ',
    'know': 'తెలుసు',
    'think': 'అనుకుంటున్నాను',
    'understand': 'అర్థమైంది',
    'open': 'తెరవండి',
    'close': 'మూయండి',
    'check': 'చూడండి',
    'buy': 'కొనండి',
    'bring': 'తీసుకురండి',
    'leave': 'బయలుదేరండి',
    'reach': 'చేరుకుంటాను',
    'reached': 'చేరుకున్నాను',
    'try': 'ప్రయత్నించండి',
    'watch': 'చూడండి',
    'listen': 'వినండి',
    'smile': 'నవ్వండి',

    // Question words
    'what': 'ఏమిటి',
    'where': 'ఎక్కడ',
    'when': 'ఎప్పుడు',
    'why': 'ఎందుకు',
    'who': 'ఎవరు',
    'which': 'ఏది',
    'how': 'ఎలా',

    // Adjectives & adverbs
    'good': 'మంచి',
    'great': 'గొప్ప',
    'nice': 'మంచిది',
    'bad': 'చెడు',
    'fine': 'బాగుంది',
    'best': 'ఉత్తమం',
    'better': 'మెరుగైన',
    'happy': 'సంతోషం',
    'sad': 'బాధ',
    'angry': 'కోపం',
    'busy': 'బిజీ',
    'free': 'ఖాళీ',
    'ready': 'సిద్ధం',
    'late': 'ఆలస్యం',
    'early': 'ముందుగా',
    'fast': 'వేగంగా',
    'slow': 'నెమ్మదిగా',
    'big': 'పెద్దది',
    'small': 'చిన్నది',
    'new': 'కొత్త',
    'old': 'పాత',
    'hot': 'వేడి',
    'cold': 'చల్లని',
    'easy': 'సులభం',
    'hard': 'కష్టం',
    'true': 'నిజం',
    'false': 'తప్పు',
    'right': 'సరి',
    'wrong': 'తప్పు',
    'beautiful': 'అందమైన',
    'cool': 'చల్లగా',
    'very': 'చాలా',
    'so': 'చాలా',
    'too': 'కూడా',
    'also': 'కూడా',
    'only': 'మాత్రమే',
    'now': 'ఇప్పుడు',
    'later': 'తర్వాత',
    'soon': 'త్వరలో',
    'always': 'ఎల్లప్పుడూ',
    'never': 'ఎప్పుడూ కాదు',
    'sometimes': 'కొన్నిసార్లు',
    'again': 'మళ్ళీ',
    'already': 'ఇప్పటికే',
    'maybe': 'బహుశా',
    'here': 'ఇక్కడ',
    'there': 'అక్కడ',
    'not': 'కాదు',

    // Time words
    'today': 'ఈరోజు',
    'tomorrow': 'రేపు',
    'yesterday': 'నిన్న',
    'morning': 'ఉదయం',
    'afternoon': 'మధ్యాహ్నం',
    'evening': 'సాయంత్రం',
    'night': 'రాత్రి',
    'day': 'రోజు',
    'week': 'వారం',
    'month': 'నెల',
    'year': 'సంవత్సరం',
    'time': 'సమయం',
    'hour': 'గంట',
    'hours': 'గంటలు',
    'minute': 'నిమిషం',
    'minutes': 'నిమిషాలు',
    'second': 'సెకను',
    'monday': 'సోమవారం',
    'tuesday': 'మంగళవారం',
    'wednesday': 'బుధవారం',
    'thursday': 'గురువారం',
    'friday': 'శుక్రవారం',
    'saturday': 'శనివారం',
    'sunday': 'ఆదివారం',

    // People & places & nouns
    'friend': 'స్నేహితుడు',
    'friends': 'స్నేహితులు',
    'family': 'కుటుంబం',
    'home': 'ఇల్లు',
    'house': 'ఇల్లు',
    'office': 'ఆఫీసు',
    'school': 'పాఠశాల',
    'college': 'కళాశాల',
    'room': 'గది',
    'city': 'నగరం',
    'road': 'రోడ్డు',
    'way': 'దారి',
    'food': 'భోజనం',
    'lunch': 'మధ్యాహ్న భోజనం',
    'dinner': 'రాత్రి భోజనం',
    'breakfast': 'అల్పాహారం',
    'water': 'నీళ్ళు',
    'tea': 'టీ',
    'coffee': 'కాఫీ',
    'phone': 'ఫోన్',
    'message': 'సందేశం',
    'msg': 'సందేశం',
    'chat': 'చాట్',
    'name': 'పేరు',
    'book': 'పుస్తకం',
    'money': 'డబ్బు',
    'car': 'కారు',
    'bus': 'బస్సు',
    'train': 'రైలు',
    'bike': 'బైక్',
    'weather': 'వాతావరణం',
    'rain': 'వర్షం',
    'mother': 'అమ్మ',
    'mom': 'అమ్మ',
    'father': 'నాన్న',
    'dad': 'నాన్న',
    'brother': 'సోదరుడు',
    'sister': 'సోదరి',
    'sir': 'సార్',
    'madam': 'మేడమ్',
    'team': 'బృందం',
    'project': 'ప్రాజెక్ట్',
    'file': 'ఫైల్',
    'link': 'లింక్',
    'photo': 'ఫోటో',
    'video': 'వీడియో',
    'problem': 'సమస్య',
    'plan': 'ప్రణాళిక',
    'place': 'ప్రదేశం',

    // Prepositions & connectors
    'to': 'కి',
    'in': 'లో',
    'on': 'మీద',
    'at': 'వద్ద',
    'from': 'నుండి',
    'with': 'తో',
    'for': 'కోసం',
    'of': 'యొక్క',
    'and': 'మరియు',
    'or': 'లేదా',
    'but': 'కానీ',
    'if': 'అయితే',
    'because': 'ఎందుకంటే',
    'about': 'గురించి',
    'after': 'తర్వాత',
    'before': 'ముందు',
    'without': 'లేకుండా',
    'the': '',
    'a': '',
    'an': '',

    // Greetings & polite words
    'hi': 'హాయ్',
    'hello': 'హలో',
    'hey': 'హే',
    'yes': 'అవును',
    'no': 'కాదు',
    'ok': 'సరే',
    'okay': 'సరే',
    'thanks': 'ధన్యవాదాలు',
    'thank': 'ధన్యవాదాలు',
    'sorry': 'క్షమించండి',
    'please': 'దయచేసి',
    'bye': 'వీడ్కోలు',
    'welcome': 'స్వాగతం',
    'extra': 'అదనపు',
    'test': 'పరీక్ష',
    'app': 'యాప్',
  };

  /// Translates [englishText] to Telugu offline using local data only.
  ///
  /// Returns `null` if no word in the message matches the offline dictionary.
  static String? toTelugu(String englishText) {
    final String trimmed = englishText.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    // Extract optional trailing punctuation (e.g. "!", "?", ".") to preserve it.
    final RegExp trailingPunctuation = RegExp(r'([!?.,]+)$');
    final Match? punctMatch = trailingPunctuation.firstMatch(trimmed);
    final String suffix = punctMatch?.group(0) ?? '';
    final String core =
        trimmed.substring(0, trimmed.length - suffix.length).trim();
    final String normalized =
        core.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

    // 1. Exact match with the 5 sample phrases from the brief.
    if (_samplePhrases.containsKey(normalized)) {
      return '${_samplePhrases[normalized]}$suffix';
    }

    // 2. Exact match with common offline chat phrases.
    if (_commonPhrases.containsKey(normalized)) {
      return '${_commonPhrases[normalized]}$suffix';
    }

    // 3. Word-by-word lookup fallback while keeping punctuation and numbers.
    final RegExp tokenPattern = RegExp(r"([A-Za-z']+)|([^A-Za-z']+)");
    final StringBuffer result = StringBuffer();
    int matchedWords = 0;

    for (final Match match in tokenPattern.allMatches(trimmed)) {
      final String? word = match.group(1);
      final String? separator = match.group(2);

      if (word != null) {
        final String key = word.toLowerCase();
        if (_wordDictionary.containsKey(key)) {
          final String translated = _wordDictionary[key]!;
          if (translated.isNotEmpty) {
            result.write(translated);
            matchedWords++;
          }
        } else {
          result.write(word);
        }
      } else if (separator != null) {
        result.write(separator);
      }
    }

    if (matchedWords == 0) {
      return null;
    }

    return result.toString().replaceAll(RegExp(r' {2,}'), ' ').trim();
  }
}
