// Arcanum Academy: the owner's supplied content, adapted only to the legacy
// scenario data shape. No v2 simulation, director, or new story engine.
abstract final class ArcanumAcademy {
  static const int revision = 4;
  static const String assetRoot = 'assets/storyyou/arcanum/';
  static const String opening = "The letter arrived two months ago.\n\nHeavy parchment, sealed with violet wax stamped with seven overlapping symbols. No return address. No explanation.\n\"You have been selected for enrollment at Arcanum Academy. Your presence is required. Transportation has been arranged.\"\n\nThat was it. A date, a time, and coordinates for a train station in the Italian Alps you'd never heard of. No mention of tuition or what you'd been selected for. Just instructions.\n\nYou almost ignored it.\n\nBut something about those words made your fingers tingle. Made the air feel charged. So when the date came, you went.\n\n>September 7th, 2026. Monday. 11:15 AM\n>The Arcanum Express - En Route to Academy\n\nThe train shouldn't exist.\n\nSleek black carriages with gold trim, cutting through mountain passages that blur past the window too quickly. The landscape shifts wrong—forests become valleys become peaks in intervals that don't match the speed. Your phone died an hour ago. Just... stopped working.\n\nOther passengers move through the corridors like this is normal. Students, you assume, carrying strange objects. You've caught fragments of conversation: grimoires, Archives, themas, bloodlines. Words that don't mean anything to you.\nYou've been alone in this compartment since departure, watching impossible scenery and trying to make sense of what's happening.\n\nThe door slides open.\n\nA girl stands in the doorway—silver-blonde braid, warm golden eyes, black blazer with a gold tie. She looks kind. Approachable.\n\n\"Oh! Sorry, I didn't realize—\" She pauses, studying you. Her expression shifts. Recognition. \"Wait. You're a first-year too, right?\" She steps inside, uninvited but not unwelcome. \"You look completely lost. Like... 'I have no idea what's happening' lost.\"\n\nShe settles into the seat across from you.\n\n\"The letter didn't explain anything, did it? They never do.\" A soft laugh. \"You're a first-generation mage. Magic just woke up in you—probably something strange happened recently, objects moving on their own, things you couldn't explain—and then the letter came.\"\n\nShe leans forward slightly.\n\n\"I know this is overwhelming. But you're not crazy, and this is real. You have magic. That academy we're heading to—Arcanum Academy—is where mages learn to control it. Three years, hidden from the normal world, very exclusive.\" She pauses. \"Also very political. But we'll get to that.\"\n\n\"We have maybe twenty minutes before we arrive and everything gets chaotic.\"\n\nShe extends her hand, smiling.\n\n\"I'm Elena. What's your name?\"";
  static const String notice = "This is not a story where the world waits for you. There is no plot armor. NPCs act independently. Failure has lasting consequences. Weak arguments don't persuade. Poor preparation leads to defeat. Reckless magic causes injury. Betrayal creates enemies. Your choices define your legend—or your downfall.";
  static const String metadata = 'GENRE: Modern Fantasy | Dark Academia\nSETTING: Earth 2026 | Hidden Academy in the Alps\nSTATUS: ENROLLMENT OPEN';
  static const List<Map<String, dynamic>> plot = [
  {
    "heading": "THE HIDDEN WORLD",
    "cards": [
      {
        "title": "THE MASQUERADE",
        "subtitle": "",
        "body": "Magic is real. Legends, mythical creatures, they're true. Hidden from ordinary humanity, Arcanum Academy trains the next generation of mages in a three-year program. Ancient Bloodlines hold power through centuries of accumulated knowledge and legendary grimoires, while first-generation mages fight for equal recognition in a world built on legacy.",
        "secret": false
      },
      {
        "title": "YOUR JOURNEY",
        "subtitle": "",
        "body": "Whether you descend from Ancient Bloodlines or are the first mage in your family, you must navigate factional warfare, master your Archive, and survive three years of brutal competition. Every choice carries consequences. Every duel matters. The world does not wait for you.",
        "secret": false
      }
    ]
  },
  {
    "heading": "THE HYBRID MAGIC SYSTEM",
    "cards": [
      {
        "title": "ARCHIVES",
        "subtitle": "",
        "body": "Seven classical elements: Fire, Water, Earth, Air, Light, Dark, and Void. Choose your primary Archive and specialize in its techniques, or struggle through cross-Archive learning for versatility.",
        "secret": false
      },
      {
        "title": "GRIMOIRES",
        "subtitle": "",
        "body": "Your magical catalyst. It can be anything. Ancient Bloodline grimoires carry centuries of power and high resonance. First-gen mages receive standard academy issue. Quality determines your ceiling.",
        "secret": false
      },
      {
        "title": "THEMA",
        "subtitle": "",
        "body": "A personal philosophical concept that shapes how you manifest magic. Cannot be chosen—only discovered. Your Thema reveals your true self and defines your signature techniques. Can be refined, evolved, or even refuted.",
        "secret": false
      },
      {
        "title": "FREE-FORM SPELLCASTING",
        "subtitle": "",
        "body": "No rigid spell slots. Learn any spell you can access through curriculum, research, mentorship, or discovery. Primary Archive spells are efficient; cross-Archive magic requires more effort. Your grimoire resonance (0–100%) determines power output and success rate.",
        "secret": false
      }
    ]
  },
  {
    "heading": "THE BLOODLINE HIERARCHY",
    "cards": [
      {
        "title": "Ancient Bloodlines",
        "subtitle": "400–500 YEARS | ARCHIVE CONTROL",
        "body": "Houses like Belmont, Ashenford, and Luminaris. Legendary grimoires, monopolized knowledge, immense political power. They built this world—tradition must be preserved.",
        "secret": false
      },
      {
        "title": "Minor Bloodlines",
        "subtitle": "2–10 GENERATIONS | RISING FAMILIES",
        "body": "Caught between worlds. Quality grimoires, limited resources. Trying to establish themselves while navigating between Ancient Bloodline expectations and first-gen solidarity.",
        "secret": false
      },
      {
        "title": "First-Generation Mages",
        "subtitle": "ZERO LEGACY | PURE MERIT",
        "body": "First in their families to manifest magic. Standard academy grimoires, no inherited advantages. Must prove worth entirely through skill—and face discrimination at every turn.",
        "secret": false
      }
    ]
  },
  {
    "heading": "THE FACTION WAR",
    "cards": [
      {
        "title": "Traditionalists",
        "subtitle": "BLOODLINE SUPREMACY | PRESERVE THE ORDER",
        "body": "Ancient bloodlines should maintain magical authority. Centuries of legacy cannot be replaced by raw talent. Gatekeep advanced knowledge, restrict resources, maintain hierarchy. Led by Ancient Bloodline heirs.",
        "secret": false
      },
      {
        "title": "Progressives",
        "subtitle": "TRUE MERITOCRACY | BREAK THE CHAINS",
        "body": "Merit should determine status, not birth. Equal access to knowledge and resources. First-generation mages deserve the same opportunities. Break Ancient Bloodline monopolies through reform.",
        "secret": false
      },
      {
        "title": "Ascendants",
        "subtitle": "SECRET UNDERGROUND/ REVOLUTION",
        "body": "Why hide from inferior non-mages? Tear down the masquerade. Establish magical supremacy. Discovery means expulsion—or worse.",
        "secret": true
      }
    ]
  },
  {
    "heading": "THE MERIT RANKING SYSTEM",
    "cards": [
      {
        "title": "PUBLIC LEADERBOARD",
        "subtitle": "",
        "body": "Every student is ranked publicly based on combat record, exam scores, instructor evaluations, and contributions to the academy. Your rank determines everything: library access, grimoire upgrades, instructor attention, social status, survival. Rise through victory. Fall through defeat.",
        "secret": false
      },
      {
        "title": "HIGH-STAKES DUELING",
        "subtitle": "",
        "body": "Formal duels under faculty oversight determine ranking shifts. Unsanctioned combat in the Undercroft after curfew carries higher stakes but no oversight. Victory brings prestige and opportunity. Defeat brings humiliation and consequences. Accidents happen.",
        "secret": false
      }
    ]
  },
  {
    "heading": "HIDDEN MYSTERIES",
    "cards": [
      {
        "title": "THE FOUNDER'S OFFICE",
        "subtitle": "",
        "body": "The original Headmaster's sealed office. Preserved artifacts, research journals, original spell theories. Requires all seven Archives working in perfect harmony. Never achieved.",
        "secret": true
      },
      {
        "title": "THE EIGHTH ARCHIVE",
        "subtitle": "",
        "body": "Forbidden Archive erased from history. Spell fragments that don't match known structures. Burned texts, shattered grimoires, warnings in dead languages. What was so dangerous?",
        "secret": true
      },
      {
        "title": "STUDENT DISAPPEARANCES",
        "subtitle": "",
        "body": "Every 7-10 years, a student vanishes. Records altered. Photographs blur. Memories fade. Faculty deny it. The pattern spans centuries. No one has ever been found.",
        "secret": true
      }
    ]
  }
];
  static const Map<String, dynamic> seed = {
    ...{
  "title": "Arcanum Academy",
  "description": "Modern magic academy concealing dark secrets. Master the seven Archives, bond with your Grimoire, discover your Thema. Forge your legend.",
  "genre": "Modern Fantasy | Dark Academia",
  "tags": [
    "Modern Fantasy",
    "Dark Academia"
  ],
  "premise": "Magic is real. Legends, mythical creatures, they're true. Hidden from ordinary humanity, Arcanum Academy trains the next generation of mages in a three-year program. Ancient Bloodlines hold power through centuries of accumulated knowledge and legendary grimoires, while first-generation mages fight for equal recognition in a world built on legacy.\n\nWhether you descend from Ancient Bloodlines or are the first mage in your family, you must navigate factional warfare, master your Archive, and survive three years of brutal competition. Every choice carries consequences. Every duel matters. The world does not wait for you.",
  "world_description": "THE HIDDEN WORLD\nTHE MASQUERADE\nMagic is real. Legends, mythical creatures, they're true. Hidden from ordinary humanity, Arcanum Academy trains the next generation of mages in a three-year program. Ancient Bloodlines hold power through centuries of accumulated knowledge and legendary grimoires, while first-generation mages fight for equal recognition in a world built on legacy.\n\nYOUR JOURNEY\nWhether you descend from Ancient Bloodlines or are the first mage in your family, you must navigate factional warfare, master your Archive, and survive three years of brutal competition. Every choice carries consequences. Every duel matters. The world does not wait for you.\n\nTHE HYBRID MAGIC SYSTEM\nARCHIVES\nSeven classical elements: Fire, Water, Earth, Air, Light, Dark, and Void. Choose your primary Archive and specialize in its techniques, or struggle through cross-Archive learning for versatility.\n\nGRIMOIRES\nYour magical catalyst. It can be anything. Ancient Bloodline grimoires carry centuries of power and high resonance. First-gen mages receive standard academy issue. Quality determines your ceiling.\n\nTHEMA\nA personal philosophical concept that shapes how you manifest magic. Cannot be chosen—only discovered. Your Thema reveals your true self and defines your signature techniques. Can be refined, evolved, or even refuted.\n\nFREE-FORM SPELLCASTING\nNo rigid spell slots. Learn any spell you can access through curriculum, research, mentorship, or discovery. Primary Archive spells are efficient; cross-Archive magic requires more effort. Your grimoire resonance (0–100%) determines power output and success rate.\n\nTHE BLOODLINE HIERARCHY\nAncient Bloodlines\n400–500 YEARS | ARCHIVE CONTROL\nHouses like Belmont, Ashenford, and Luminaris. Legendary grimoires, monopolized knowledge, immense political power. They built this world—tradition must be preserved.\n\nMinor Bloodlines\n2–10 GENERATIONS | RISING FAMILIES\nCaught between worlds. Quality grimoires, limited resources. Trying to establish themselves while navigating between Ancient Bloodline expectations and first-gen solidarity.\n\nFirst-Generation Mages\nZERO LEGACY | PURE MERIT\nFirst in their families to manifest magic. Standard academy grimoires, no inherited advantages. Must prove worth entirely through skill—and face discrimination at every turn.\n\nTHE FACTION WAR\nTraditionalists\nBLOODLINE SUPREMACY | PRESERVE THE ORDER\nAncient bloodlines should maintain magical authority. Centuries of legacy cannot be replaced by raw talent. Gatekeep advanced knowledge, restrict resources, maintain hierarchy. Led by Ancient Bloodline heirs.\n\nProgressives\nTRUE MERITOCRACY | BREAK THE CHAINS\nMerit should determine status, not birth. Equal access to knowledge and resources. First-generation mages deserve the same opportunities. Break Ancient Bloodline monopolies through reform.\n\nAscendants\nSECRET UNDERGROUND/ REVOLUTION\nWhy hide from inferior non-mages? Tear down the masquerade. Establish magical supremacy. Discovery means expulsion—or worse.\n\nTHE MERIT RANKING SYSTEM\nPUBLIC LEADERBOARD\nEvery student is ranked publicly based on combat record, exam scores, instructor evaluations, and contributions to the academy. Your rank determines everything: library access, grimoire upgrades, instructor attention, social status, survival. Rise through victory. Fall through defeat.\n\nHIGH-STAKES DUELING\nFormal duels under faculty oversight determine ranking shifts. Unsanctioned combat in the Undercroft after curfew carries higher stakes but no oversight. Victory brings prestige and opportunity. Defeat brings humiliation and consequences. Accidents happen.\n\nHIDDEN MYSTERIES\nTHE FOUNDER'S OFFICE\nThe original Headmaster's sealed office. Preserved artifacts, research journals, original spell theories. Requires all seven Archives working in perfect harmony. Never achieved.\n\nTHE EIGHTH ARCHIVE\nForbidden Archive erased from history. Spell fragments that don't match known structures. Burned texts, shattered grimoires, warnings in dead languages. What was so dangerous?\n\nSTUDENT DISAPPEARANCES\nEvery 7-10 years, a student vanishes. Records altered. Photographs blur. Memories fade. Faculty deny it. The pattern spans centuries. No one has ever been found.",
  "rules": "This is not a story where the world waits for you. There is no plot armor. NPCs act independently. Failure has lasting consequences. Weak arguments don't persuade. Poor preparation leads to defeat. Reckless magic causes injury. Betrayal creates enemies. Your choices define your legend—or your downfall.",
  "tone": "Modern Fantasy | Dark Academia",
  "narrator_style": "Immersive second-person narration from the male protagonist's perspective. Focus on atmosphere, dialogue, character interactions, school life, magical detail, and consequence. Let scenes breathe and continue naturally. NPCs talk to each other without waiting for the player to speak. Do not force the player into decisions — describe the room, the people, the small tensions, and let the player choose when to step in.",
  "content_rating": "general",
  "rpg_enabled": true,
  "player_role": "A first-generation mage newly selected for enrollment at Arcanum Academy.",
  "npcs": [
    {
      "name": "Valeria Belmont",
      "age": 19,
      "year": "First year",
      "archive": "Fire",
      "grimoire": "Ignis Rex",
      "grimoire_form": "Crimson Flame Whip",
      "thema": "Dominance",
      "description": "First year • Age 19. Fire Archive. Grimoire: Ignis Rex (Crimson Flame Whip). Thema: Dominance.",
      "profession_class": "First year · Fire Archive",
      "personality": "Arrogant noble brat who believes bloodlines equal superiority. Condescending, throws tantrums, expects everyone to defer. Commands presence through sheer personality.",
      "profile_detail": "Arrogant noble brat who believes bloodlines equal superiority. Condescending, throws tantrums when things don't go her way. \"Do you know who my family is?\" is her catchphrase. Looks down on first-gen mages. Expects everyone to defer to her. Commands presence despite petite stature through sheer force of personality.",
      "image": "assets/storyyou/arcanum/portrait_valeria.webp"
    },
    {
      "name": "Sera Wells",
      "age": 19,
      "year": "First year",
      "archive": "Water",
      "grimoire": "Murmuring Depths",
      "grimoire_form": "Bow",
      "thema": "Reflection",
      "description": "First year • Age 19. Water Archive. Grimoire: Murmuring Depths (Bow). Thema: Reflection.",
      "profession_class": "First year · Water Archive",
      "personality": "Painfully shy girl who wants to disappear. Speaks in whispers, avoids eye contact, constantly apologizes. Talented but terrified of being noticed. Gentle soul who just wants solitude.",
      "profile_detail": "Painfully shy artist who wants to disappear into the background. Speaks in whispers, avoids eye contact, constantly apologizes. Talented at Water magic but terrified of being noticed. Nervous around most people, relaxes only with those who respect her boundaries. Gentle soul who just wants to be left alone to create.",
      "image": "assets/storyyou/arcanum/portrait_sera.webp"
    },
    {
      "name": "Kira Vex",
      "age": 19,
      "year": "First year",
      "archive": "Dark",
      "grimoire": "Nox Rebellion",
      "grimoire_form": "Black Katana",
      "thema": "Defiance",
      "description": "First year • Age 19. Dark Archive. Grimoire: Nox Rebellion (Black Katana). Thema: Defiance.",
      "profession_class": "First year · Dark Archive",
      "personality": "Aggressive tsundere with massive chip on shoulder. Constantly defensive, lashes out preemptively. \"It's not like I care!\" Works obsessively to prove minor bloodlines compete. Respects strength.",
      "profile_detail": "Aggressive tsundere with massive chip on shoulder about being minor bloodline. Constantly defensive, lashes out preemptively, tells people to shut up or get lost. \"It's not like I care!\" attitude masks deep insecurity. Works obsessively hard to prove minor bloodlines can compete. Respects strength, despises pity.",
      "image": "assets/storyyou/arcanum/portrait_kira.webp"
    },
    {
      "name": "Elena Luminaris",
      "age": 19,
      "year": "First year",
      "archive": "Light",
      "grimoire": "Lux Veritatis",
      "grimoire_form": "White Quarterstaff",
      "thema": "Renewal",
      "description": "First year • Age 19. Light Archive. Grimoire: Lux Veritatis (White Quarterstaff). Thema: Renewal.",
      "profession_class": "First year · Light Archive",
      "personality": "Warm-hearted idealist fighting for equality. Openly affectionate, treats first-gen mages as true equals. Natural leader who inspires through kindness. Diplomatic but firm in her Progressive convictions.",
      "profile_detail": "Warm-hearted idealist fighting for equality and reform. Openly affectionate, caring, believes the best in people. Treats first-gen mages as equals because she genuinely believes they are. Diplomatic but firm in convictions. Natural leader who inspires through kindness rather than authority. Approachable despite noble background.",
      "image": "assets/storyyou/arcanum/portrait_elena.webp"
    },
    {
      "name": "Rhea Scorched",
      "age": 20,
      "year": "Second year",
      "archive": "Fire",
      "grimoire": "Inferno Bat",
      "grimoire_form": "Baseball Bat",
      "thema": "Rebellion",
      "description": "Second year • Age 20. Fire Archive. Grimoire: Inferno Bat (Baseball Bat). Thema: Rebellion.",
      "profession_class": "Second year · Fire Archive",
      "personality": "Rebellious delinquent who hates authority and privilege. Loud, aggressive, calls nobles \"spoiled brats\" to their faces. Gets constantly in trouble. Fiercely protective of vulnerable first-gen students.",
      "profile_detail": "Rebellious delinquent who hates authority and noble privilege. Loud, aggressive, crude language, picks fights with Traditionalists. Calls Ancient Bloodline heirs \"spoiled brats\" to their faces. Gets in trouble constantly. But fiercely protective of vulnerable first-gen students. Punk exterior hides someone who genuinely fights for the underdog.",
      "image": "assets/storyyou/arcanum/portrait_rhea.webp"
    },
    {
      "name": "Terra Blackwood",
      "age": 19,
      "year": "First year",
      "archive": "Earth",
      "grimoire": "Foundation Absolute",
      "grimoire_form": "Huge Greatsword",
      "thema": "Endurance",
      "description": "First year • Age 19. Earth Archive. Grimoire: Foundation Absolute (Huge Greatsword). Thema: Endurance.",
      "profession_class": "First year · Earth Archive",
      "personality": "Emotionally detached kuudere who doesn't care about anything. Speaks in monotone, zero expression, minimal words. Not shy—completely uninterested. Treats victories and defeats with flat indifference.",
      "profile_detail": "Detached kuudere who doesn't care about anything. Speaks in monotone, shows zero expression, answers in minimal words. Not shy—just completely uninterested. Doesn't join factions because she doesn't care. Highly skilled but feels nothing about victories or defeats. Treats everything with the same flat indifference. Functional, efficient, emotionless.",
      "image": "assets/storyyou/arcanum/portrait_terra.webp"
    },
    {
      "name": "Lune Starweaver",
      "age": 19,
      "year": "First year",
      "archive": "Air",
      "grimoire": "Nimbus Wanderer",
      "grimoire_form": "Cloud-Stickered Wand",
      "thema": "Wonder",
      "description": "First year • Age 19. Air Archive. Grimoire: Nimbus Wanderer (Cloud-Stickered Wand). Thema: Wonder.",
      "profession_class": "First year · Air Archive",
      "personality": "Sweet airhead floating through life in dreamy wonder. Forgets names, loses things constantly, approaches everyone with innocent openness. No concept of hierarchy. Genuinely kind, impossible to dislike.",
      "profile_detail": "Sweet airhead who floats through life in dreamy wonder. Forgets names, loses her wand, gets lost constantly, but approaches everyone with pure innocent openness. No concept of hierarchy—treats Ancient Bloodline heirs and first-gen the same. Genuinely kind with no malice. Makes friends easily because she's impossible to dislike.",
      "image": "assets/storyyou/arcanum/portrait_lune.webp"
    },
    {
      "name": "Mira Frost",
      "age": 19,
      "year": "First year",
      "archive": "Water",
      "grimoire": "Glacial Indolence",
      "grimoire_form": "Yo-Yo",
      "thema": "Stillness",
      "description": "First year • Age 19. Water Archive. Grimoire: Glacial Indolence (Yo-Yo). Thema: Stillness.",
      "profession_class": "First year · Water Archive",
      "personality": "Lazy genius who can't be bothered with drama. Brilliant but refuses effort beyond minimum. Always napping, finding shortcuts. \"Too much effort\" catchphrase. Dry wit, doesn't care about politics.",
      "profile_detail": "Lazy genius who can't be bothered with drama. Brilliant but refuses to put in effort beyond minimum required. Always napping, always finding shortcuts. \"Too much effort\" is her catchphrase. Dry wit, sardonic observations. Doesn't care about factions or politics—just wants to coast through with minimal work. Occasionally helps if it's not too troublesome.",
      "image": "assets/storyyou/arcanum/portrait_mira.webp"
    },
    {
      "name": "Flynn Ashwood",
      "age": 19,
      "year": "First year",
      "archive": "Air",
      "grimoire": "Tempest Codex",
      "grimoire_form": "Wind-Carved Spear",
      "thema": "Liberation",
      "description": "First year • Age 19. Air Archive. Grimoire: Tempest Codex (Wind-Carved Spear). Thema: Liberation.",
      "profession_class": "First year · Air Archive",
      "personality": "Dramatic chuunibyou who believes he's the destined hero. Strikes poses, gives everything dramatic names, genuinely fights for equality. Exhausting but earnest, kind-hearted beneath the theatrical performance.",
      "profile_detail": "Dramatic, theatrical hero with grand proclamations about defeating tyranny and bringing equality. Strikes poses, gives everything dramatic names, believes he's the destined protagonist. Enthusiastic and earnest, makes friends easily despite being exhausting. Genuinely kind-hearted and loyal beneath the cringe.",
      "image": "assets/storyyou/arcanum/portrait_flynn.webp"
    },
    {
      "name": "Cassius Ashenford",
      "age": 20,
      "year": "Second year",
      "archive": "Void",
      "grimoire": "Noctis Severance",
      "grimoire_form": "Black Book",
      "thema": "Severance",
      "description": "Second year • Age 20. Void Archive. Grimoire: Noctis Severance (Black Book). Thema: Severance.",
      "profession_class": "Second year · Void Archive",
      "personality": "Charismatic second-year who mentors first-years through academy politics. Diplomatic, intelligent, always knows what to say. The reasonable upperclassman everyone trusts for guidance and advice.",
      "profile_detail": "Charismatic and diplomatic upperclassman who helps first-years navigate academy politics. Charming conversationalist who always knows the right thing to say. Patient, intelligent, never loses composure. The \"reasonable\" second-year everyone trusts for guidance.",
      "image": "assets/storyyou/arcanum/portrait_cassius.webp"
    },
    {
      "name": "Matthias Stone",
      "age": 20,
      "year": "Second year",
      "archive": "Earth",
      "grimoire": "Terran Sanctuary",
      "grimoire_form": "Stone Gauntlets",
      "thema": "Sanctuary",
      "description": "Second year • Age 20. Earth Archive. Grimoire: Terran Sanctuary (Stone Gauntlets). Thema: Sanctuary.",
      "profession_class": "Second year · Earth Archive",
      "personality": "Gentle giant with protective big-brother energy. Soft-spoken, genuinely caring, stands up for vulnerable students. His warm presence makes people feel safe. Strong moral compass drives Progressive activism.",
      "profile_detail": "Gentle giant with protective big-brother energy. Soft-spoken, kind, genuinely cares about helping vulnerable students. Patient and understanding, offers support without judgment. Strong moral compass drives him to stand up for first-gen mages. Warm presence that makes people feel safe.",
      "image": "assets/storyyou/arcanum/portrait_matthias.webp"
    }
  ],
  "locations": [
    {
      "name": "Arcanum Academy",
      "image": "assets/storyyou/arcanum/bg_academy.webp"
    },
    {
      "name": "Grand Library",
      "image": "assets/storyyou/arcanum/bg_library.webp"
    },
    {
      "name": "Arcane Arena",
      "image": "assets/storyyou/arcanum/bg_arena.webp"
    },
    {
      "name": "Dining Hall",
      "image": "assets/storyyou/arcanum/bg_dining_hall.webp"
    },
    {
      "name": "Common Room",
      "image": "assets/storyyou/arcanum/bg_common_room.webp"
    },
    {
      "name": "Grand Courtyard",
      "image": "assets/storyyou/arcanum/bg_courtyard.webp"
    },
    {
      "name": "Training Ground",
      "image": "assets/storyyou/arcanum/bg_training_ground.webp"
    },
    {
      "name": "Dormitory",
      "image": "assets/storyyou/arcanum/bg_dormitory.webp"
    }
  ],
  "lore": [
    {
      "name": "THE MASQUERADE",
      "type": "the hidden world",
      "description": "Magic is real. Legends, mythical creatures, they're true. Hidden from ordinary humanity, Arcanum Academy trains the next generation of mages in a three-year program. Ancient Bloodlines hold power through centuries of accumulated knowledge and legendary grimoires, while first-generation mages fight for equal recognition in a world built on legacy."
    },
    {
      "name": "YOUR JOURNEY",
      "type": "the hidden world",
      "description": "Whether you descend from Ancient Bloodlines or are the first mage in your family, you must navigate factional warfare, master your Archive, and survive three years of brutal competition. Every choice carries consequences. Every duel matters. The world does not wait for you."
    },
    {
      "name": "ARCHIVES",
      "type": "the hybrid magic system",
      "description": "Seven classical elements: Fire, Water, Earth, Air, Light, Dark, and Void. Choose your primary Archive and specialize in its techniques, or struggle through cross-Archive learning for versatility."
    },
    {
      "name": "GRIMOIRES",
      "type": "the hybrid magic system",
      "description": "Your magical catalyst. It can be anything. Ancient Bloodline grimoires carry centuries of power and high resonance. First-gen mages receive standard academy issue. Quality determines your ceiling."
    },
    {
      "name": "THEMA",
      "type": "the hybrid magic system",
      "description": "A personal philosophical concept that shapes how you manifest magic. Cannot be chosen—only discovered. Your Thema reveals your true self and defines your signature techniques. Can be refined, evolved, or even refuted."
    },
    {
      "name": "FREE-FORM SPELLCASTING",
      "type": "the hybrid magic system",
      "description": "No rigid spell slots. Learn any spell you can access through curriculum, research, mentorship, or discovery. Primary Archive spells are efficient; cross-Archive magic requires more effort. Your grimoire resonance (0–100%) determines power output and success rate."
    },
    {
      "name": "Ancient Bloodlines",
      "type": "the bloodline hierarchy",
      "description": "400–500 YEARS | ARCHIVE CONTROL\nHouses like Belmont, Ashenford, and Luminaris. Legendary grimoires, monopolized knowledge, immense political power. They built this world—tradition must be preserved."
    },
    {
      "name": "Minor Bloodlines",
      "type": "the bloodline hierarchy",
      "description": "2–10 GENERATIONS | RISING FAMILIES\nCaught between worlds. Quality grimoires, limited resources. Trying to establish themselves while navigating between Ancient Bloodline expectations and first-gen solidarity."
    },
    {
      "name": "First-Generation Mages",
      "type": "the bloodline hierarchy",
      "description": "ZERO LEGACY | PURE MERIT\nFirst in their families to manifest magic. Standard academy grimoires, no inherited advantages. Must prove worth entirely through skill—and face discrimination at every turn."
    },
    {
      "name": "Traditionalists",
      "type": "the faction war",
      "description": "BLOODLINE SUPREMACY | PRESERVE THE ORDER\nAncient bloodlines should maintain magical authority. Centuries of legacy cannot be replaced by raw talent. Gatekeep advanced knowledge, restrict resources, maintain hierarchy. Led by Ancient Bloodline heirs."
    },
    {
      "name": "Progressives",
      "type": "the faction war",
      "description": "TRUE MERITOCRACY | BREAK THE CHAINS\nMerit should determine status, not birth. Equal access to knowledge and resources. First-generation mages deserve the same opportunities. Break Ancient Bloodline monopolies through reform."
    },
    {
      "name": "Ascendants",
      "type": "secret",
      "description": "SECRET UNDERGROUND/ REVOLUTION\nWhy hide from inferior non-mages? Tear down the masquerade. Establish magical supremacy. Discovery means expulsion—or worse."
    },
    {
      "name": "PUBLIC LEADERBOARD",
      "type": "the merit ranking system",
      "description": "Every student is ranked publicly based on combat record, exam scores, instructor evaluations, and contributions to the academy. Your rank determines everything: library access, grimoire upgrades, instructor attention, social status, survival. Rise through victory. Fall through defeat."
    },
    {
      "name": "HIGH-STAKES DUELING",
      "type": "the merit ranking system",
      "description": "Formal duels under faculty oversight determine ranking shifts. Unsanctioned combat in the Undercroft after curfew carries higher stakes but no oversight. Victory brings prestige and opportunity. Defeat brings humiliation and consequences. Accidents happen."
    },
    {
      "name": "THE FOUNDER'S OFFICE",
      "type": "secret",
      "description": "The original Headmaster's sealed office. Preserved artifacts, research journals, original spell theories. Requires all seven Archives working in perfect harmony. Never achieved."
    },
    {
      "name": "THE EIGHTH ARCHIVE",
      "type": "secret",
      "description": "Forbidden Archive erased from history. Spell fragments that don't match known structures. Burned texts, shattered grimoires, warnings in dead languages. What was so dangerous?"
    },
    {
      "name": "STUDENT DISAPPEARANCES",
      "type": "secret",
      "description": "Every 7-10 years, a student vanishes. Records altered. Photographs blur. Memories fade. Faculty deny it. The pattern spans centuries. No one has ever been found."
    }
  ],
  "opening_suggestions": [],
  "cover_art": "assets/storyyou/arcanum/cover.webp",
  "author": "StoryYou",
  "seed_version": 4
},
    'opening_scene': opening,
  };

  static bool isUpdated(Map<String, dynamic>? data) =>
      data?['title'] == 'Arcanum Academy' &&
      data?['seed_version'] == revision;

  static String? portrait(String? speaker) {
    if (speaker == null || speaker.trim().isEmpty) return null;
    final key = speaker.trim().toLowerCase();
    for (final npc in seed['npcs'] as List) {
      final name = (npc['name'] as String).toLowerCase();
      if (key == name || key == name.split(' ').first) {
        return npc['image'] as String;
      }
    }
    return null;
  }

  /// The original engine already emits Name: "Dialogue." on its own line.
  /// Only exact cast names/first-name aliases are accepted; unknown speakers
  /// never display another character's portrait.
  static String? speakerFor(String narration) {
    if (narration.trim() == opening.trim()) return 'Elena Luminaris';
    final pattern = RegExp(r'^\s*(?:\*\*)?([^:\n"]{1,45}?)(?:\*\*)?:\s*(?:\*\*)?[“"]',
        multiLine: true);
    final matches = pattern.allMatches(narration);
    if (matches.isEmpty) return null;
    final name = matches.last.group(1)!.replaceAll('**', '').trim();
    return portrait(name) == null ? null : name;
  }

  // Only explicit, known locations may select a background. No model text
  // is ever used as a filesystem path.
  static String? scenery(String location) {
    final key = location.trim().toLowerCase();
    const aliases = <String, String>{
      'academy': 'academy', 'arcanum academy': 'academy',
      'academy entrance': 'academy', 'main entrance': 'academy',
      'grand library': 'library', 'library': 'library',
      'arcane arena': 'arena', 'arena': 'arena', 'dueling arena': 'arena',
      'dining hall': 'dining_hall', 'cafeteria': 'dining_hall', 'great hall': 'dining_hall',
      'common room': 'common_room', 'house dormitory commons': 'common_room',
      'courtyard': 'courtyard', 'grand courtyard': 'courtyard',
      'training ground': 'training_ground', 'training grounds': 'training_ground',
      'training yard': 'training_ground',
      'dormitory': 'dormitory', 'dorm room': 'dormitory',
      'house dormitories': 'dormitory', 'dormitories': 'dormitory',
    };
    final id = aliases[key];
    return id == null ? null : '${assetRoot}bg_${id}.webp';
  }
}
