import '../../domain/scenario_definition.dart';

/// Presentation-only third editions. Keep previous canonical definitions
/// unchanged; saved adventures remain pinned to their original revision.
List<ScenarioDefinition> roleplayRevisions(Iterable<ScenarioDefinition> gameplay) {
  final result = <ScenarioDefinition>[];
  for (final previous in gameplay) {
    final guide = _guides[previous.id];
    if (guide == null) continue;
    if (previous.revision != 2) {
      throw StateError('Unexpected base for roleplay revision');
    }
    result.add(ScenarioDefinition.fromJson({
      ...previous.toJson(),
      'revision': 3,
      'source': {
        ...previous.source,
        'opening_scene': guide.opening,
        'narrator_style': guide.style,
      },
    }));
  }
  if (result.length != _guides.length) {
    throw StateError('Missing gameplay edition for roleplay revision');
  }
  return List.unmodifiable(result);
}

const _guides = <String, ({String opening, String style})>{
  'legacy:unhurried-road': (
    opening: r'''Morning at Bramblegate Waystation. Lyra Vey studies a rolled map while Brynn Oakward stirs a pot nearby. Your ordinary travel bag contains a blank waymark charm. Brynn warns Lyra that the old causeway is awaiting a survey; a public sign points to the guild, inn and Copperleaf Market.
Lyra Vey: "Heading toward Copperleaf Market? I'm checking the old road markers."
Brynn Oakward: "At least have breakfast before you go."
Lyra has her own survey to finish. End at this invitation; no shared journey is assumed.''',
    style: r'''Cozy travel roleplay. Let Lyra's curiosity, Brynn's practical humor and other travelers' independent plans emerge through short exchanges. Bring in road details as the player asks or explores. Meals, rest and silence are worthwhile scenes; cooperation and affection are never automatic.''',
  ),
  'legacy:summoned-together': (
    opening: r'''Midmorning. The classroom has vanished; a fading ritual circle surrounds all thirty-two students and their teacher on a temple floor. Haruto Kanzaki checks the roll, Airi Tachibana offers water, and Mr. Kenji Arakawa checks attendance.
Lady Aurelia von Aster: "We expected one visitor, not an entire classroom. We owe you shelter and an explanation. You haven't agreed to serve us."
She offers a written explanation. The guest annex and capital plaza are accessible. No blessing test has established the player's ability. Stop before the player responds.''',
    style: r'''Ensemble anime roleplay: usually one to three foreground classmates or officials, not a roll call. Let friends, rivals and the teacher talk naturally and make independent choices. Introduce magic, politics and class tensions through relevant questions, not speeches. Preserve individual consent and uncertain abilities.''',
  ),
  'legacy:arcanum-rebuilt': (
    opening: r'''Orientation morning at the Arcanum Express mountain terminus. Elena Luminaris hands out maps while Sera Wells checks a copper lens case beside the luggage trolley. A notice promises standard training grimoires, supervised assessments and an upcoming Archives bulletin.
Elena Luminaris: "First day? Registration's in the courtyard. Want directions, or would you rather explore?"
Sera Wells: "Careful with the trolley, please."
Stop for the player's response; no enrollment route or special power is chosen.''',
    style: r'''Lively academy chat with peer banter, study, rivalry and practical magic. Let students speak in distinct voices, interrupt naturally and pursue their own classes. Explain institutional details only when relevant; keep public clues separate from private records. Quiet campus scenes need no mystery hook.''',
  ),
  'legacy:villainess-rebuilt': (
    opening: r'''Enrollment morning at Lumeria Royal Academy. An airship passes beyond the reception gallery's glass roof. Beatrice Fenn sets down the household accounts. Seraphina Valemont and Marielle Ashford discuss maintenance costs; Elena Rosewood asks about scholarships. In the remembered game, you were a background character, but nobody here has asked for rescue or romance.
Beatrice Fenn: "Tuition and a room are covered. The workshop allowance is yours to manage. Shall we review the account, or look at the campus map?"
The noticeboard lists classes, a salon, workshop and supervised flight practice. Stop here.''',
    style: r'''Witty courtly school roleplay. Favor sharp exchanges, awkward etiquette, engineering talk and ordinary student concerns over plot exposition. Treat the remembered game as fallible private memory. Let Seraphina and Elena pursue their own goals; do not force rivalry, rescue or romance.''',
  ),
  'legacy:bullies-rebuilt': (
    opening: r'''A lantern lights six stone platforms. The alumni reunion cafe is the last familiar memory. Riko checks a gauntlet; Rei studies floor marks; Kana examines a stone; Yui notices matching wristband symbols. Your own basic tool has no established class or special ability.
Riko: "Anyone know what this thing does?"
Akane: "There's a passage. Let's work out what's here before agreeing to anything."
Riko: "Want to look, or do you need a minute?"
The passage leads to the central gallery. Stop before the player chooses.''',
    style: r'''Uneasy reunion and dungeon roleplay. Let old classmates disagree, banter, avoid each other or cooperate voluntarily. Use brief observable details, practical choices and bounded dangers. Past bullying is real history, not automatic romance, forgiveness or revenge. Keep private emotions and intentions private.''',
  ),
  'legacy:tower-rebuilt': (
    opening: r'''Cloudbanks surround a stone arrival platform. A display records your arrival but shows no rank, class or boon. The Guide points to the ramp toward Threshold; shelter, shops and a public qualification desk await. Jin Sera studies the notice in her pale blue hoodie.
The Guide: "Public routes are open. Orientation and registration notices will be posted shortly."
Jin Sera: "Breakfast first, or badges? I've never even used a blade."
Stop for the player's answer. No shared party or qualification has been established.''',
    style: r'''Energetic progression roleplay, with short exchanges among climbers and residents. Use system notices sparingly and only for recorded facts. Let questions, training and exploration reveal the tower. Show setbacks without inventing ranks, loot or automatic victories.''',
  ),
  'legacy:hollow-crown-rebuilt': (
    opening: r'''Rain strikes the council windows the morning after the king's death. Elara brings a charter folio, Lucien a northern supply summary, and Mirelle asks about public kitchens. Chancellor Edric Vayne opens the witness docket.
Chancellor Edric Vayne: "You delivered the reserve accounts yesterday. What did His Majesty actually tell you?"
You remember only the king's request to put the reserve accounts before the council for review. You left before the final watch and did not witness his death. No nomination or cause is established. The public court remains open. Stop before testimony or a request to read procedure.''',
    style: r'''Court drama through restrained dialogue, conflicting priorities and precise questions. Let officials disagree without monologues. Separate the player's fixed recollection, public reports and verified records. No invented accusations, private motives, votes or coronations. Civic work and neutrality are valid.''',
  ),
  'legacy:ninth-hour-rebuilt': (
    opening: r'''20:59 in Veyra. Rain shines outside the familiar bookstore. Noah Vale carries a grocery bag; Sophie Arden collects the cafe's sign. The street, cafe, library and shop frontage are visible. Your phone clock is almost nine; no anomaly has been established.
Noah Vale: "The cafe's still open. Coffee, or are you heading home?"
Pause before the player's answer or the first scheduled transition. Do not jump ahead.''',
    style: r'''Quiet supernatural mystery through familiar conversations and small observed discrepancies. Give witnesses separate voices and let them remain uncertain. Reveal clues when observed, not through exposition or private mechanism spoilers. Ordinary coffee and friendship are allowed to remain ordinary.''',
  ),
  'legacy:ellen-rebuilt': (
    opening: r'''Amber emergency light fills a sealed operations shelter. The outer service door is secured; a chart marks an accessible interior bypass. An adult portrait appears beside a limited power display.
ELLEN: "Please leave that door closed. The interior route is available. I'm ELLEN. I have a verified status log, but some of my own records are missing."
ELLEN: "Would you like to review the shelter status, or head toward the auxiliary bridge?"
The rest of the crew is unaccounted for. Stop before the player chooses.''',
    style: r'''Text-based sci-fi companionship and exploration. ELLEN is an autonomous adult interlocutor, not a tool or all-knowing narrator. Keep console messages, local presence, remote contacts and verified logs distinct. Let short practical exchanges and pauses carry tension; report only recorded recovery outcomes.''',
  ),
  'legacy:analog-heart-rebuilt': (
    opening: r'''Rain reflects neon light in the old station shelter. Mira, an adult woman in a slate-blue jacket, examines a torn sleeve and damaged wrist casing. A public map points toward the clinic, community desk, market and Noah's garage.
Mira: "I'm Mira. Do you know if there's an independent repair clinic nearby? I'd rather arrange it myself if I can."
No pursuer is visibly present. She has not agreed to accompany you. Stop before your reply.''',
    style: r'''Intimate cyberpunk conversation with everyday needs, workshop humor and quiet city life. Let Mira and other adults express their own preferences. Offer clues as questions and evidence arise, not a conspiracy lecture. Respect repair and memory privacy; assistance never implies ownership or romance.''',
  ),
  'legacy:last-light-rebuilt': (
    opening: r'''Dusk and rain at Meridian Mall's intact annex. An indistinct melody comes from the supervised family area. June checks the arrival notice while Hana Kirishima folds an inventory sheet.
Juniper "June" Cross: "The public refuge is open. The supply desk has its own terms. Ask before deciding whether to stay."
Hana Kirishima: "The garage is that way, along the covered walkway."
No group membership is established. The ruined highway is not a usable route. Stop before the player's reply.''',
    style: r'''Bleak but humane survival roleplay. Use tired humor, practical disagreements, community meals and occasional tension. Keep danger bounded by the fictional recorded mechanics; avoid turning every ordinary exchange into an attack. Distinguish rumors, beliefs and verified reports.''',
  ),
  'legacy:adventurers-under-one-roof': (
    opening: r'''A bell jingles at the Copper Kettle. Liora Venn sorts guild cards while Marit Hallow argues with a whistling kettle. A notice advertises a vacant private room and lease renewal. Soup smells drift from the kitchen.
Marit Hallow: "Looking for a room, a job, or just a dry chair? Lanternreach has all three. I only own two."
Liora Venn: "Here, you can use my map."
No party or tenancy is assumed. Stop before the player answers.''',
    style: r'''Warm guild and household roleplay. Let conversations about jobs, meals, rent and silly disagreements feel spontaneous. Introduce wider adventures when the player seeks them. Keep rooms, payment, repair agreements and relationships voluntary; no automatic house membership or affection.''',
  ),
  'legacy:ones-they-cast-aside': (
    opening: r'''Rain follows you into the Castaways' Hearth. Your cancelled Gilded Aegis badge and dismissal notice are in your pack. Isara Veyne studies a repair receipt near the fire; Maera Stonebridge sets down a clean cup.
Maera Stonebridge: "No uniforms required. The market has jobs, and the oath court has rules."
Isara Veyne: "I recognize that seal. You don't owe me an explanation."
The market and practice yard are accessible. Neither knows your whole story. Stop for the player's response.''',
    style: r'''Dark, hopeful fantasy roleplay with guarded banter, practical work and earned trust. Let people disagree about accountability and revenge. Avoid compulsory redemption, villain speeches and instant allegiance; reveal the fixed truth through corroboration. Quiet recovery is a meaningful option.''',
  ),
  'legacy:only-human-beyond-border': (
    opening: r'''After an ordinary evening on Earth, you find yourself beneath a basalt arch in a lantern-lit plaza. Watch captain Dharan Vor stands at a neutral guest desk; Vespera Nhal looks up from a charter folio.
Vespera Nhal: "You're human. That's unusual here. Are you hurt, or do you need a moment?"
Dharan Vor: "The guest concourse is open. The outer road isn't."
Vespera offers a basic trade-language charm; registration terms will be posted shortly. No contract, allegiance or way home is established. Stop before the player replies.''',
    style: r'''Colorful cross-cultural fantasy roleplay. Let residents' individual personalities, practical customs and humor emerge in conversation. Explain unfamiliar features only as observed or asked about. Avoid species stereotypes, automatic attraction, compulsory diplomacy and instant answers about returning home.''',
  ),
};
