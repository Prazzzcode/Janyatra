import '../models/route.dart';
import '../models/stop.dart';
import '../models/trip.dart';
import '../models/user.dart';
import 'fare_engine.dart';

/// What the assistant is allowed to know. It answers only from the signed-in
/// user's own data — it cannot invent a balance or a fare.
class AssistantContext {
  final AppUser? user;
  final List<Trip> trips;
  final List<Stop> stops;
  final List<TransitRoute> routes;
  final bool isNe;

  const AssistantContext({
    required this.user,
    required this.trips,
    required this.stops,
    required this.routes,
    required this.isNe,
  });
}

class AssistantReply {
  final String text;

  /// Follow-up questions the user can tap instead of typing. Most people will
  /// never type a full sentence at a bus stop.
  final List<String> suggestions;

  const AssistantReply(this.text, {this.suggestions = const []});
}

/// A transit assistant that runs entirely on-device.
///
/// Deliberately not an LLM call: a bus stop in Kathmandu has no reliable
/// network, and a demo on a conference wifi has no reliable network either. It
/// resolves intent from the question and answers from real Firebase data, so
/// every number it says is one the user can verify elsewhere in the app.
class AssistantService {
  const AssistantService();

  static const _greeting = [
    'namaste', 'hello', 'hi', 'hey', 'नमस्ते',
  ];

  AssistantReply welcome(AssistantContext ctx) {
    final name = ctx.user?.name.split(' ').first;
    return AssistantReply(
      ctx.isNe
          ? 'नमस्ते${name == null ? '' : ' $name'}! म तपाईंको यात्रा सहायक हुँ। '
              'सोध्नुहोस् — ब्यालेन्स, भाडा, यात्रा, वा कार्ड।'
          : 'Namaste${name == null ? '' : ' $name'}! I can answer questions '
              'about your balance, fares, trips and card. Ask me anything.',
      suggestions: _suggestionsFor(ctx),
    );
  }

  List<String> _suggestionsFor(AssistantContext ctx) {
    final out = <String>[];
    if ((ctx.user?.outstandingCredit ?? 0) > 0) {
      out.add(ctx.isNe ? 'मेरो ऋण कति छ?' : 'How much credit do I owe?');
    }
    out.add(ctx.isNe ? 'मेरो ब्यालेन्स कति छ?' : "What's my balance?");
    if (ctx.trips.any((t) => t.status == TripStatus.active)) {
      out.add(ctx.isNe ? 'म कुन बसमा छु?' : 'Which bus am I on?');
    }
    out.add(ctx.isNe
        ? 'रत्न पार्कदेखि कोटेश्वरसम्म कति लाग्छ?'
        : 'How much from Ratna Park to Koteshwor?');
    out.add(ctx.isNe ? 'मेरो अन्तिम भाडा किन त्यति थियो?' : 'Why was I charged that?');
    return out.take(4).toList();
  }

  AssistantReply ask(String question, AssistantContext ctx) {
    final q = question.toLowerCase().trim();
    if (q.isEmpty) return welcome(ctx);

    if (_greeting.any((g) => q == g || q.startsWith('$g '))) {
      return welcome(ctx);
    }

    // Order matters: the more specific intents are tried first, because
    // "how much is my fare to X" also contains "fare".
    final handlers = <AssistantReply? Function(String, AssistantContext)>[
      _fareEstimate,
      _credit,
      _balance,
      _activeTrip,
      _lastFareExplained,
      _spend,
      _card,
      _fraud,
      _discount,
      _topUp,
      _sos,
      _qr,
      _howItWorks,
    ];

    for (final handler in handlers) {
      final reply = handler(q, ctx);
      if (reply != null) return reply;
    }

    return AssistantReply(
      ctx.isNe
          ? 'माफ गर्नुहोस्, मैले बुझिनँ। म ब्यालेन्स, भाडा, यात्रा, कार्ड र '
              'सुरक्षाबारे सोधेको जवाफ दिन सक्छु।'
          : "I didn't catch that. I can help with your balance, fares, trips, "
              'your card, credit, and safety.',
      suggestions: _suggestionsFor(ctx),
    );
  }

  String _money(double v) => 'रु ${v.toStringAsFixed(0)}';

  bool _has(String q, List<String> words) => words.any(q.contains);

  // ------------------------------------------------------------- intents

  AssistantReply? _balance(String q, AssistantContext ctx) {
    if (!_has(q, ['balance', 'how much money', 'ब्यालेन्स', 'पैसा'])) return null;
    final user = ctx.user;
    if (user == null) return null;

    final low = user.balance < 50;
    return AssistantReply(
      ctx.isNe
          ? 'तपाईंको ब्यालेन्स ${_money(user.balance)} छ।'
              '${low ? ' यो कम छ — टप-अप गर्नुहोस्।' : ''}'
          : 'Your balance is ${_money(user.balance)}.'
              '${low ? " That's low — top up before your next ride." : ''}',
      suggestions: low
          ? [ctx.isNe ? 'कसरी टप-अप गर्ने?' : 'How do I top up?']
          : const [],
    );
  }

  AssistantReply? _credit(String q, AssistantContext ctx) {
    if (!_has(q, ['credit', 'owe', 'debt', 'loan', 'ऋण', 'तिर्न'])) return null;
    final user = ctx.user;
    if (user == null) return null;

    if (user.outstandingCredit <= 0) {
      return AssistantReply(ctx.isNe
          ? 'तपाईंको कुनै ऋण छैन। ब्यालेन्स सकिए रु १०० सम्म आपतकालीन क्रेडिट पाउनुहुन्छ।'
          : 'You owe nothing. If your balance ever runs out mid-journey, you '
              'can borrow up to ${_money(100)} in emergency travel credit '
              'rather than being stranded.');
    }

    final owed = user.outstandingCredit * 1.02;
    final days = user.creditDueAt?.difference(DateTime.now()).inDays;

    return AssistantReply(
      ctx.isNe
          ? 'तपाईंले ${_money(user.outstandingCredit)} आपतकालीन क्रेडिट लिनुभएको छ। '
              '${_money(owed)} तिर्नुपर्छ'
              '${days == null ? '' : ' ($days दिनभित्र)'}।'
          : 'You borrowed ${_money(user.outstandingCredit)} in emergency credit. '
              'You owe ${_money(owed)} back'
              '${days == null ? '' : ' — $days days left'}. '
              'Repay from the banner on your home screen.',
    );
  }

  AssistantReply? _activeTrip(String q, AssistantContext ctx) {
    if (!_has(q, [
      'which bus', 'am i on', 'current trip', 'active trip', 'my trip',
      'कुन बस', 'यात्रा',
    ])) {
      return null;
    }

    final active =
        ctx.trips.where((t) => t.status == TripStatus.active).firstOrNull;
    if (active == null) {
      return AssistantReply(ctx.isNe
          ? 'तपाईं अहिले कुनै यात्रामा हुनुहुन्न। बसमा कार्ड ट्याप गर्नुहोस्।'
          : "You're not on a trip right now. Tap your card on a bus validator "
              'to start one.');
    }

    final stop = ctx.isNe ? active.tapIn.stopNameNe : active.tapIn.stopName;
    final mins = DateTime.now().difference(active.tapIn.timestamp).inMinutes;

    return AssistantReply(ctx.isNe
        ? 'तपाईं ${active.busId} मा हुनुहुन्छ। $stop बाट $mins मिनेट अघि चढ्नुभयो। '
            'ओर्लंदा कार्ड ट्याप गर्न नबिर्सनुहोस् — नत्र भाडा अनुमान गरिन्छ।'
        : "You're on ${active.busId}, boarded at $stop about $mins minutes ago. "
            "Remember to tap out when you get off — if you don't, we estimate "
            'your exit from the bus GPS and flag the trip.');
  }

  AssistantReply? _lastFareExplained(String q, AssistantContext ctx) {
    if (!_has(q, [
      'why was i charged', 'why did i pay', 'explain', 'last fare',
      'last trip', 'किन', 'भाडा किन',
    ])) {
      return null;
    }

    final last = ctx.trips
        .where((t) => t.fare != null && t.status != TripStatus.active)
        .firstOrNull;
    if (last == null) {
      return AssistantReply(ctx.isNe
          ? 'तपाईंको कुनै पूरा भएको यात्रा छैन।'
          : "You don't have a completed trip yet.");
    }

    final from = ctx.isNe ? last.tapIn.stopNameNe : last.tapIn.stopName;
    final to = last.tapOut == null
        ? '—'
        : (ctx.isNe ? last.tapOut!.stopNameNe : last.tapOut!.stopName);
    final km = last.distanceKm ?? 0;
    final type = ctx.user?.type ?? UserType.regular;
    final discount = ((1 - type.fareMultiplier) * 100).round();

    final parts = <String>[
      'From $from to $to is ${km.toStringAsFixed(1)} km along the route.',
      'Base ${_money(15)} + ${_money(6)}/km '
          '= ${_money(15 + km * 6)}.',
      if (discount > 0)
        'Your $discount% ${type.labelEn.toLowerCase()} concession '
            'brought it to ${_money(last.fare!)}.'
      else
        'That comes to ${_money(last.fare!)}.',
      if (last.exitEstimated)
        'Note: you never tapped out, so we estimated where you got off.',
    ];

    return AssistantReply(
      ctx.isNe
          ? '$from देखि $to — ${km.toStringAsFixed(1)} किमी। '
              'आधार रु १५ + रु ६/किमी'
              '${discount > 0 ? ", $discount% छुट" : ''} '
              '= ${_money(last.fare!)}।'
          : parts.join(' '),
    );
  }

  AssistantReply? _fareEstimate(String q, AssistantContext ctx) {
    if (!_has(q, ['how much', 'fare', 'cost', 'price', 'कति', 'भाडा'])) {
      return null;
    }
    // Only treat this as an estimate if two known stops are named — otherwise
    // it's a generic fare question and a later handler owns it.
    final named = ctx.stops
        .where((s) =>
            q.contains(s.name.toLowerCase()) || q.contains(s.nameNe))
        .toList();
    if (named.length < 2) return null;

    final from = named[0];
    final to = named[1];
    final type = ctx.user?.type ?? UserType.regular;

    final result = FareEngine.estimate(
      from: from,
      to: to,
      userType: type,
      stops: ctx.stops,
      routes: ctx.routes,
    );

    final fromName = ctx.isNe ? from.nameNe : from.name;
    final toName = ctx.isNe ? to.nameNe : to.name;
    final discount = ((1 - type.fareMultiplier) * 100).round();

    return AssistantReply(
      ctx.isNe
          ? '$fromName देखि $toName सम्म ${result.distanceKm.toStringAsFixed(1)} किमी। '
              'भाडा ${_money(result.finalFare)}'
              '${discount > 0 ? " ($discount% छुट सहित)" : ''}।'
          : '$fromName to $toName is ${result.distanceKm.toStringAsFixed(1)} km '
              'along the route. Your fare would be ${_money(result.finalFare)}'
              '${discount > 0 ? ' (with your $discount% concession)' : ''}.',
    );
  }

  AssistantReply? _spend(String q, AssistantContext ctx) {
    if (!_has(q, ['spend', 'spent', 'total', 'this month', 'खर्च'])) return null;

    final now = DateTime.now();
    final month = ctx.trips.where((t) =>
        t.fare != null &&
        t.createdAt.isAfter(DateTime(now.year, now.month, 1)));
    final total = month.fold<double>(0, (s, t) => s + (t.fare ?? 0));

    return AssistantReply(ctx.isNe
        ? 'यो महिना तपाईंले ${month.length} यात्रामा ${_money(total)} खर्च गर्नुभयो।'
        : "You've spent ${_money(total)} on ${month.length} "
            '${month.length == 1 ? 'trip' : 'trips'} this month.');
  }

  AssistantReply? _card(String q, AssistantContext ctx) {
    if (!_has(q, ['card', 'lost', 'stolen', 'block', 'कार्ड', 'हरायो'])) {
      return null;
    }

    if (_has(q, ['lost', 'stolen', 'block', 'हरायो'])) {
      return AssistantReply(ctx.isNe
          ? 'कार्ड हराएमा तुरुन्तै ब्लक गर्नुहोस् — सेटिङ्स → लिंक गरिएका कार्ड। '
              'ब्लक भएपछि कसैले प्रयोग गर्न सक्दैन र ब्यालेन्स सुरक्षित रहन्छ।'
          : 'Report it immediately from Settings → Linked Cards. The card is '
              'blocked within seconds, so nobody can travel on your balance. '
              'Your money stays with your account, not the card.');
    }

    final uids = ctx.user?.cardUids ?? const [];
    if (uids.isEmpty) {
      return AssistantReply(ctx.isNe
          ? 'तपाईंसँग कुनै कार्ड लिंक छैन।'
          : 'You have no card linked yet.');
    }
    return AssistantReply(ctx.isNe
        ? 'तपाईंको कार्ड •••• ${uids.first.substring(uids.first.length - 4)} '
            'सक्रिय छ।'
        : 'Your card •••• ${uids.first.substring(uids.first.length - 4)} '
            'is active and linked to this account.');
  }

  AssistantReply? _fraud(String q, AssistantContext ctx) {
    if (!_has(q, ['flag', 'flagged', 'fraud', 'suspicious', 'incomplete'])) {
      return null;
    }

    final flagged = ctx.trips
        .where((t) => t.flags.isNotEmpty || t.status == TripStatus.flagged)
        .toList();

    if (flagged.isEmpty) {
      return AssistantReply(ctx.isNe
          ? 'तपाईंको कुनै यात्रा फ्ल्याग भएको छैन। सबै ठीक छ।'
          : 'None of your trips are flagged. You’re all clear.');
    }

    final reasons = flagged
        .expand((t) => t.flags)
        .toSet()
        .map((f) => f.replaceAll('_', ' '))
        .join(', ');

    return AssistantReply(ctx.isNe
        ? '${flagged.length} यात्रा फ्ल्याग भएका छन्: $reasons।'
        : '${flagged.length} of your trips '
            '${flagged.length == 1 ? 'is' : 'are'} flagged: $reasons. '
            'Most often this means you forgot to tap out — always tap on the '
            'way off and it will not happen.');
  }

  AssistantReply? _discount(String q, AssistantContext ctx) {
    if (!_has(q, [
      'discount', 'concession', 'student', 'senior', 'cheaper', 'छुट',
    ])) {
      return null;
    }

    final type = ctx.user?.type ?? UserType.regular;
    final pct = ((1 - type.fareMultiplier) * 100).round();

    if (pct > 0) {
      return AssistantReply(ctx.isNe
          ? 'तपाईं ${type.labelNe} हुनुहुन्छ — हरेक यात्रामा $pct% छुट स्वतः लाग्छ।'
          : "You're registered as ${type.labelEn.toLowerCase()}, so a $pct% "
              'concession is applied automatically to every fare. You never '
              'have to ask a conductor for it.');
    }

    return AssistantReply(ctx.isNe
        ? 'विद्यार्थी र वरिष्ठ नागरिकले ५०% छुट पाउँछन्। '
            'योग्य हुनुहुन्छ भने कार्ड अपडेट गर्न अपरेटरलाई सम्पर्क गर्नुहोस्।'
        : 'Students and senior citizens get 50% off every fare, applied '
            'automatically. If you qualify, ask the operator to update your '
            'card type.');
  }

  AssistantReply? _topUp(String q, AssistantContext ctx) {
    if (!_has(q, ['top up', 'topup', 'recharge', 'add money', 'टप', 'पैसा हाल'])) {
      return null;
    }
    return AssistantReply(ctx.isNe
        ? 'वालेट ट्याबमा जानुहोस् → रकम छान्नुहोस् → eSewa, Khalti वा बैंक। '
            'ब्यालेन्स तुरुन्तै अपडेट हुन्छ।'
        : 'Open the Wallet tab, pick an amount, and pay with eSewa, Khalti or '
            'a bank transfer. Your balance updates instantly — no queue, no '
            'exact change.');
  }

  AssistantReply? _sos(String q, AssistantContext ctx) {
    if (!_has(q, ['sos', 'emergency', 'unsafe', 'help me', 'harass', 'आपत'])) {
      return null;
    }
    return AssistantReply(ctx.isNe
        ? 'सुरक्षा ट्याबमा SOS बटन थिचिराख्नुहोस्। तपाईंको स्थान, बस नम्बर र '
            'चालकको विवरण तुरुन्तै अपरेटरकहाँ पुग्छ। १०० मा फोन पनि गर्न सकिन्छ।'
        : 'Open the Safety tab and hold the SOS button. It sends your live '
            'location, the bus number and the driver’s details to the operator '
            'straight away. You can also dial 100 from the same screen.');
  }

  AssistantReply? _qr(String q, AssistantContext ctx) {
    if (!_has(q, ['qr', 'ticket', 'offline', 'no internet', 'टिकट'])) {
      return null;
    }
    return AssistantReply(ctx.isNe
        ? 'फोनमा इन्टरनेट नभए पनि QR टिकट काम गर्छ। सेटिङ्स → QR टिकट। '
            'यो HMAC ले साइन गरिएको हुन्छ, त्यसैले नक्कली बनाउन सकिँदैन।'
        : 'Your QR ticket works with no internet at all. Settings → Generate '
            'QR. It is cryptographically signed, so a conductor can verify it '
            'offline and nobody can forge one.');
  }

  AssistantReply? _howItWorks(String q, AssistantContext ctx) {
    if (!_has(q, ['how does', 'how do i ride', 'tap', 'how it works', 'कसरी'])) {
      return null;
    }
    return AssistantReply(ctx.isNe
        ? 'बसमा चढ्दा कार्ड ट्याप गर्नुहोस्, ओर्लंदा फेरि ट्याप गर्नुहोस्। '
            'तपाईंले हिँडेको दूरी अनुसार मात्र भाडा लाग्छ — बढी होइन।'
        : 'Tap your card when you board, and tap again when you get off. You '
            'are charged only for the distance you actually travelled — no '
            'haggling, no overcharging, no exact change.');
  }
}
