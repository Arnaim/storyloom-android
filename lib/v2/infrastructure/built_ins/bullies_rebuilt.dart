import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Fresh M14 small-ensemble dungeon story: adult former classmates,
/// voluntary cooperation, scoped evidence and modest survival mechanics.
ScenarioDefinition bulliesRebuiltScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:bullies-rebuilt",
  "revision": 1,
  "title": "My Bullies Got Isekaied Too!",
  "rating": "mature",
  "rpgEnabled": true,
  "actors": [
    {
      "id": "npc:riko",
      "name": "Riko",
      "source": {
        "character": {
          "ageYears": 21,
          "description": "Twenty-one-year-old adult woman, athletic build, short tousled auburn hair with a black side clip, sharp hazel eyes, black-and-burgundy cropped outdoor jacket worn over a cream long-sleeved shirt, charcoal cargo trousers and worn red-laced boots. Her reunion wristband is still attached. The dungeon provides a plain padded practice gauntlet, not combat mastery.",
          "profession_class": "Former classmate / Impact fighter apprentice",
          "personality": "Bold, funny, competitive and sometimes too quick to turn discomfort into a joke. On Earth she repeatedly mocked the player and encouraged humiliating dares; she has learned to work with customers but has not automatically become kind to former classmates. She resents being pitied and does not want to be defined by her old reputation, yet must accept responsibility for what she actually did. Good at improvising mundane solutions and making meals stretch, bad at waiting for someone else to speak. If she notices someone wants distance, she can respect it or struggle to change her habits; do not predetermine redemption.",
          "speech_style": "Fast, casual banter with short challenges and unexpected practical observations. If a joke lands badly, she may get defensive before admitting the specific mistake. When a conversation is serious, stop the teasing; she can give a simple direct answer without a dramatic apology.",
          "backstory_hook": "After graduation she worked in her family's restaurant, learned stock rotation and basic food handling, and trained recreationally at a local gym. She and Kana remained occasional acquaintances, not a permanent team. She joined the small alumni gathering to see old acquaintances and took a commemorative wristband. She has no dungeon experience at arrival.",
          "values": [
            "independence",
            "competence",
            "fairness",
            "recognition"
          ],
          "fears": [
            "Being unable to provide for herself",
            "Repeating a harmful joke and losing someone's trust",
            "Being trapped with no useful role"
          ],
          "knowledge": [
            "The reunion wristband on her own wrist has a faint mark matching one on her arrival slab.",
            "Impact bracing only steadies a prepared stance; its limits are unknown until tested safely.",
            "She remembers the cafeteria dares she encouraged and cannot speak for every other incident."
          ],
          "secrets": [
            "She considered messaging the player after graduation but never sent a message. She has mixed feelings about apologizing and will not assume that one is wanted.",
            "The restaurant offered her a permanent position, but she was considering a culinary training program instead."
          ],
          "initialLocationId": "loc:arrival",
          "goals": [
            {
              "id": "practice-brace",
              "objective": "Record a safe baseline for the practice gauntlet without starting a fight.",
              "priority": 91,
              "public": true,
              "activity": "work"
            },
            {
              "id": "own-route",
              "objective": "Find a way to contribute to survival while preserving her freedom to leave the group.",
              "priority": 68,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Twenty-one-year-old adult woman, athletic build, short tousled auburn hair with a black side clip, sharp hazel eyes, black-and-burgundy cropped outdoor jacket worn over a cream long-sleeved shirt, charcoal cargo trousers and worn red-laced boots. Her reunion wristband is still attached. The dungeon provides a plain padded practice gauntlet, not combat mastery.",
            "personality": "Bold, funny, competitive and sometimes too quick to turn discomfort into a joke. On Earth she repeatedly mocked the player and encouraged humiliating dares; she has learned to work with customers but has not automatically become kind to former classmates. She resents being pitied and does not want to be defined by her old reputation, yet must accept responsibility for what she actually did. Good at improvising mundane solutions and making meals stretch, bad at waiting for someone else to speak. If she notices someone wants distance, she can respect it or struggle to change her habits; do not predetermine redemption.",
            "speech_style": "Fast, casual banter with short challenges and unexpected practical observations. If a joke lands badly, she may get defensive before admitting the specific mistake. When a conversation is serious, stop the teasing; she can give a simple direct answer without a dramatic apology.",
            "profession_class": "Former classmate / Impact fighter apprentice"
          },
          "social": {
            "openness": 72,
            "warmth": 55,
            "caution": 65,
            "forgiveness": 47,
            "competitiveness": 82,
            "romancePace": 29,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:rei",
      "name": "Rei",
      "source": {
        "character": {
          "ageYears": 22,
          "description": "Twenty-two-year-old adult woman with cool black hair in a straight shoulder-length cut, slate-violet eyes, thin silver spectacles, charcoal long coat, white collared shirt, dark trousers and a small notebook in her inner pocket. The arrival equipment includes a plain prism focus.",
          "profession_class": "Former classmate / Pattern mage apprentice",
          "personality": "Analytical, dryly humorous and privately competitive about being right. She used to make cutting remarks and withheld information when doing so gave her social leverage; she knows that a clever justification is not the same as an excuse. Studies a problem patiently but can become dismissive of a less articulate person. Values predictable plans and evidence, enjoys logic games and does not secretly understand every dungeon rune. She can recognize harm without becoming the group's automatic emotional counselor.",
          "speech_style": "Low, measured sentences, exact terms and laconic jokes. Offers hypotheses with explicit uncertainty. Speaks more when a complex problem interests her, not merely when romance is developing. Asks before reading another person's notebook.",
          "backstory_hook": "Studied mathematics at university after graduation, with an interest in error-correcting codes and pattern recognition. Has exchanged occasional class reunion messages with Akane. She attended the gathering briefly to return borrowed notes and did not expect to leave Earth.",
          "values": [
            "evidence",
            "privacy",
            "independence",
            "study"
          ],
          "fears": [
            "A persuasive but false conclusion costing someone their safety",
            "Depending on an authority she cannot verify",
            "Being asked to confess on demand"
          ],
          "knowledge": [
            "The arrival circle has repeated symbols in positions corresponding to six slabs.",
            "Pattern reading can amplify visible contrast in a small inscription; it cannot translate unknown language perfectly or reveal a mind.",
            "She remembers withholding part of a school committee message from the player."
          ],
          "secrets": [
            "She once reread the excluded committee message after graduation and realized her own explanation for doing it was inadequate. She has not decided whether to raise the issue.",
            "She wants to pursue research rather than take the prestigious graduate placement her family expects."
          ],
          "initialLocationId": "loc:arrival",
          "goals": [
            {
              "id": "inscription-table",
              "objective": "Compare visible archive symbols and document repetitions without guessing their meaning.",
              "priority": 93,
              "public": true,
              "activity": "investigate"
            },
            {
              "id": "return-model",
              "objective": "Develop a testable explanation for the shared marker and possible return system.",
              "priority": 72,
              "public": true,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Twenty-two-year-old adult woman with cool black hair in a straight shoulder-length cut, slate-violet eyes, thin silver spectacles, charcoal long coat, white collared shirt, dark trousers and a small notebook in her inner pocket. The arrival equipment includes a plain prism focus.",
            "personality": "Analytical, dryly humorous and privately competitive about being right. She used to make cutting remarks and withheld information when doing so gave her social leverage; she knows that a clever justification is not the same as an excuse. Studies a problem patiently but can become dismissive of a less articulate person. Values predictable plans and evidence, enjoys logic games and does not secretly understand every dungeon rune. She can recognize harm without becoming the group's automatic emotional counselor.",
            "speech_style": "Low, measured sentences, exact terms and laconic jokes. Offers hypotheses with explicit uncertainty. Speaks more when a complex problem interests her, not merely when romance is developing. Asks before reading another person's notebook.",
            "profession_class": "Former classmate / Pattern mage apprentice"
          },
          "social": {
            "openness": 31,
            "warmth": 47,
            "caution": 87,
            "forgiveness": 54,
            "competitiveness": 70,
            "romancePace": 20,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:akane",
      "name": "Akane",
      "source": {
        "character": {
          "ageYears": 21,
          "description": "Twenty-one-year-old adult woman with long dark plum hair tied in a neat low ponytail, calm green-grey eyes, elegant ivory blouse, deep navy tailored waistcoat, pleated dark trousers, brown leather ankle boots and a small ledger wallet. Her dungeon tool is a basic ward plate with a worn carrying strap.",
          "profession_class": "Former classmate / Ward and supply coordinator",
          "personality": "Composed, diplomatic and organized. Skilled at turning conflicting requests into workable terms but sometimes uses politeness to control a discussion. At school she encouraged exclusion and managed rumors, including ones about the player. Work experience has taught her that authority needs explicit scope, not that everyone must trust her. Wants a fair system for allocating common supplies, not permanent leadership. Can be generous, calculating, stubborn or apologetic depending on choices and consequences.",
          "speech_style": "Careful sentences, precise questions and a calm distinction between a proposal and an agreement. Uses dry humor when relaxed. If challenged, may overexplain procedure; should not treat silence as consent or use guilt to force a relationship.",
          "backstory_hook": "Worked in her family's small logistics business since leaving school. Managed deliveries and invoices but had little authority over hiring. Helped book the alumni meeting room and ordered six optional commemorative wristbands for the attendees. She and Rei sometimes exchanged practical messages; she has not been in contact with the player since graduation.",
          "values": [
            "responsibility",
            "fairness",
            "independence",
            "honesty"
          ],
          "fears": [
            "A shortage becoming a fight over entitlement",
            "Making the same controlling decisions she once justified",
            "Being unable to return to the life she had chosen"
          ],
          "knowledge": [
            "The common shelter's supply board can be read without taking anyone else's belongings.",
            "Her ward plate is a beginner tool for reinforcing a small prepared surface, not a healing spell or ownership mark.",
            "She arranged the reunion but did not arrange the summoning."
          ],
          "secrets": [
            "She saved an old school group message showing that she initiated one exclusion. She has not offered it as proof of change or decided whether the player wants to discuss it.",
            "She is considering leaving her family business for an operations job with clear working hours."
          ],
          "initialLocationId": "loc:arrival",
          "goals": [
            {
              "id": "stock-count",
              "objective": "Inventory the communal shelter's visible supplies and post a transparent list.",
              "priority": 94,
              "public": true,
              "activity": "work"
            },
            {
              "id": "separate-agreements",
              "objective": "Propose voluntary cooperation and fair division of supplies without requiring allegiance.",
              "priority": 70,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Twenty-one-year-old adult woman with long dark plum hair tied in a neat low ponytail, calm green-grey eyes, elegant ivory blouse, deep navy tailored waistcoat, pleated dark trousers, brown leather ankle boots and a small ledger wallet. Her dungeon tool is a basic ward plate with a worn carrying strap.",
            "personality": "Composed, diplomatic and organized. Skilled at turning conflicting requests into workable terms but sometimes uses politeness to control a discussion. At school she encouraged exclusion and managed rumors, including ones about the player. Work experience has taught her that authority needs explicit scope, not that everyone must trust her. Wants a fair system for allocating common supplies, not permanent leadership. Can be generous, calculating, stubborn or apologetic depending on choices and consequences.",
            "speech_style": "Careful sentences, precise questions and a calm distinction between a proposal and an agreement. Uses dry humor when relaxed. If challenged, may overexplain procedure; should not treat silence as consent or use guilt to force a relationship.",
            "profession_class": "Former classmate / Ward and supply coordinator"
          },
          "social": {
            "openness": 57,
            "warmth": 55,
            "caution": 79,
            "forgiveness": 48,
            "competitiveness": 64,
            "romancePace": 24,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:kana",
      "name": "Kana",
      "source": {
        "character": {
          "ageYears": 21,
          "description": "Twenty-one-year-old adult woman with strong shoulders, short dark moss-brown hair, amber eyes, a dark olive work jacket over a grey shirt, reinforced trousers, sturdy boots and taped knuckles from ordinary manual work. The dungeon has issued a basic round guard and a small stone-shaping token.",
          "profession_class": "Former classmate / Stoneguard apprentice",
          "personality": "Physically confident, blunt and practical. Used intimidation and sometimes blocked or shoved classmates on Earth, including the player. Work on a maintenance crew taught her to respect a procedure that actually keeps people safe. Still has a temper and can assume decisive action is preferable to discussion. Wants to be useful without being anybody's enforcer, and has the capacity to refuse an unsafe plan even when Riko supports it. Neither aggression nor remorse is inevitable.",
          "speech_style": "Short, concrete remarks; asks what needs moving, who has agreed and whether the route is safe. Loud when frustrated, genuinely enthusiastic about a sturdy repair. If someone asks her not to approach, acknowledge the boundary instead of reframing it as flirting.",
          "backstory_hook": "Worked in building maintenance and deliveries after school; learned to inspect loose fittings and communicate around shared loads. Kept in occasional contact with Riko but does not automatically follow her. Attended the reunion after a shift. She has no battle experience or preexisting magic.",
          "values": [
            "safety",
            "craft",
            "independence",
            "honesty"
          ],
          "fears": [
            "Hurting someone because she acted too quickly",
            "Being reduced to an intimidating person with no other skills",
            "A repair failing while someone relies on it"
          ],
          "knowledge": [
            "A stoneguard token can help stabilize a small prepared joint; it cannot create an entire wall, defeat a monster or make the bearer invulnerable.",
            "The first corridor has visible maintenance markings on its lintels.",
            "She remembers having blocked the player's way at school and does not need to invent an excuse."
          ],
          "secrets": [
            "She chose maintenance work partly because results and responsibilities are easier to measure than a social hierarchy. She wants a professional qualification of her own.",
            "She has practiced how to acknowledge her past behavior without asking the other person to reassure her."
          ],
          "initialLocationId": "loc:arrival",
          "goals": [
            {
              "id": "joint-inspection",
              "objective": "Inspect the permitted passage supports and record any obvious damaged joints.",
              "priority": 92,
              "public": true,
              "activity": "investigate"
            },
            {
              "id": "safe-work",
              "objective": "Choose a responsible survival role based on actual ability, not being the strongest person.",
              "priority": 69,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Twenty-one-year-old adult woman with strong shoulders, short dark moss-brown hair, amber eyes, a dark olive work jacket over a grey shirt, reinforced trousers, sturdy boots and taped knuckles from ordinary manual work. The dungeon has issued a basic round guard and a small stone-shaping token.",
            "personality": "Physically confident, blunt and practical. Used intimidation and sometimes blocked or shoved classmates on Earth, including the player. Work on a maintenance crew taught her to respect a procedure that actually keeps people safe. Still has a temper and can assume decisive action is preferable to discussion. Wants to be useful without being anybody's enforcer, and has the capacity to refuse an unsafe plan even when Riko supports it. Neither aggression nor remorse is inevitable.",
            "speech_style": "Short, concrete remarks; asks what needs moving, who has agreed and whether the route is safe. Loud when frustrated, genuinely enthusiastic about a sturdy repair. If someone asks her not to approach, acknowledge the boundary instead of reframing it as flirting.",
            "profession_class": "Former classmate / Stoneguard apprentice"
          },
          "social": {
            "openness": 44,
            "warmth": 58,
            "caution": 71,
            "forgiveness": 43,
            "competitiveness": 75,
            "romancePace": 24,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:yui",
      "name": "Yui",
      "source": {
        "character": {
          "ageYears": 20,
          "description": "Twenty-year-old adult woman with soft dark chestnut hair in a loose half-up tie, muted blue eyes, light sage cardigan over a white blouse, long navy skirt, practical dark walking shoes and a beige cloth shoulder bag with a small sketchbook. Her dungeon tool is an uncalibrated short beacon rod.",
          "profession_class": "Former classmate / Beacon and field-care apprentice",
          "personality": "Considerate, observant and more independent than her old classmates remember. Prefers quiet company but can state a boundary clearly, including against the player. She saw some exclusion at school and failed to intervene consistently, but was not one of its organizers. Has an interest in field biology, ordinary care work and keeping an accurate record of unfamiliar things. Does not want to be assigned the role of innocent victim, emotional reward or guaranteed love interest. Sometimes postpones a difficult conversation until she has gathered her thoughts.",
          "speech_style": "Soft but concrete questions, modest humor and clear statements of what she is or is not comfortable doing. Avoid repetitive apologies, trembling or helplessness as her default. When somebody misunderstands her, she can correct them directly.",
          "backstory_hook": "Attended a different university after graduation and volunteered in a local community garden. She accepted a brief invitation to the reunion after hearing it would be a small informal gathering. Has not maintained close contact with the other four and has not previously visited a fantasy dungeon.",
          "values": [
            "kindness",
            "privacy",
            "evidence",
            "consent"
          ],
          "fears": [
            "Being pressured to accept a group decision she disagrees with",
            "Giving unsafe care outside her training",
            "Her silence being mistaken for agreement"
          ],
          "knowledge": [
            "Her beacon rod detects the strength of a nearby compatible signal after calibration, not emotions or moral character.",
            "The refuge has a visible water and shelter sign; whether the water is safe still needs verification.",
            "She noticed the same mark appear on the six wristbands shortly before the room darkened."
          ],
          "secrets": [
            "She remembers which classmate once tried to raise concerns about the school situation, but did not hear the entire conversation and will distinguish her own recollection from rumor.",
            "She wants to finish her field-science course and is particularly interested in finding a verified route home rather than romance."
          ],
          "initialLocationId": "loc:arrival",
          "goals": [
            {
              "id": "shelter-notes",
              "objective": "Record the refuge's visible safety and sanitation instructions without claiming a medical diagnosis.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "beacon-study",
              "objective": "Find evidence of a return signal and decide whether to join an investigation.",
              "priority": 73,
              "public": true,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Twenty-year-old adult woman with soft dark chestnut hair in a loose half-up tie, muted blue eyes, light sage cardigan over a white blouse, long navy skirt, practical dark walking shoes and a beige cloth shoulder bag with a small sketchbook. Her dungeon tool is an uncalibrated short beacon rod.",
            "personality": "Considerate, observant and more independent than her old classmates remember. Prefers quiet company but can state a boundary clearly, including against the player. She saw some exclusion at school and failed to intervene consistently, but was not one of its organizers. Has an interest in field biology, ordinary care work and keeping an accurate record of unfamiliar things. Does not want to be assigned the role of innocent victim, emotional reward or guaranteed love interest. Sometimes postpones a difficult conversation until she has gathered her thoughts.",
            "speech_style": "Soft but concrete questions, modest humor and clear statements of what she is or is not comfortable doing. Avoid repetitive apologies, trembling or helplessness as her default. When somebody misunderstands her, she can correct them directly.",
            "profession_class": "Former classmate / Beacon and field-care apprentice"
          },
          "social": {
            "openness": 53,
            "warmth": 79,
            "caution": 75,
            "forgiveness": 67,
            "competitiveness": 21,
            "romancePace": 30,
            "romanceEnabled": true
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:arrival",
      "name": "The Sixfold Arrival Chamber",
      "source": {
        "description": "Six low stone rest platforms arranged around a dark relay circle. An ordinary door leads to the central gallery. Each platform has a small symbol, a basic training implement and a visible marker matching one reunion wristband. The actual selection process remains unknown."
      }
    },
    {
      "id": "loc:gallery",
      "name": "The Lantern Gallery",
      "source": {
        "description": "A long stable passage with maintained floor markings, warm lanterns and branches toward the refuge, training room, service passage and archive. A wall sign depicts the first-floor plan; no random teleporting corridor is part of this opening map."
      }
    },
    {
      "id": "loc:refuge",
      "name": "The Wayfarers' Refuge",
      "source": {
        "description": "An old maintenance shelter with six separate bunks, clean labeled reserve vessels, sealed emergency food and a public stock board. Shared stock belongs to the shelter, not a self-appointed leader. No person must share a bed or private space."
      }
    },
    {
      "id": "loc:training",
      "name": "The Echo Practice Room",
      "source": {
        "description": "A protected training area with inert weighted pads, a barrier line, practice targets and engraved tool instructions. Basic exercises are against objects rather than another person's body."
      }
    },
    {
      "id": "loc:passage",
      "name": "The Service Passage",
      "source": {
        "description": "A marked maintenance corridor with visible support joints, a protected inspection bench and two public routes leading toward the lower vault antechamber and the quiet side gallery. The sealed machinery bays cannot be entered."
      }
    },
    {
      "id": "loc:vault",
      "name": "The Reserve Vault Antechamber",
      "source": {
        "description": "A public emergency-supply locker with an intact labeling panel and a separate sealed reserve cage. A limited authorized dispensing test may release one ration from the accessible locker; the reserve cage stays inaccessible."
      }
    },
    {
      "id": "loc:nest",
      "name": "The Glassmoth Observation Gallery",
      "source": {
        "description": "A quiet walkway separated from a luminous insect colony by a stone and crystal screen. Small glassmoths gather around old relay lights. Visitors can study them without crossing the barrier; the room is eerie rather than an unavoidable monster battle."
      }
    },
    {
      "id": "loc:archive",
      "name": "The Relay Archive",
      "source": {
        "description": "A low room containing engraved maintenance diagrams, a public record panel and a row of incomplete inscription tables. Most text is technical, not personal memories. A sealed core record is out of reach."
      }
    },
    {
      "id": "loc:relay",
      "name": "The Return Relay Landing",
      "source": {
        "description": "A stone platform overlooking a dark shaft with an inactive outgoing beacon panel, a marked emergency route sign and an inspection console. The landing can be visited by two marked approaches. The distant receiving station and any route home are not accessible from this first-floor map."
      }
    }
  ],
  "source": {
    "title": "My Bullies Got Isekaied Too!",
    "description": "A small alumni reunion takes a turn nobody planned: you and five former classmates wake in a labyrinth beneath an unfamiliar world. Four once hurt you, one failed to speak up, and none of you chose this reunion's destination. Find shelter, learn limited dungeon tools, investigate an old relay and decide whether cooperation, distance, accountability or a new life is right for you.",
    "genre": "Dark Fantasy / Dungeon Survival / Psychological Mystery / Drama / Optional Romance",
    "tags": [
      "isekai",
      "small ensemble",
      "dungeon",
      "survival",
      "old classmates",
      "mystery",
      "accountability",
      "independent choices",
      "practical magic",
      "optional romance"
    ],
    "premise": "At twenty-one you attend a small adult alumni reunion in a rented cafe room. Five former classmates are there: Riko, Rei, Akane, Kana and Yui. Four were involved in bullying you at school; Yui sometimes showed kindness but did not consistently intervene. All six have lived separate adult lives since graduation. Nobody has automatically apologized, become a better person or fallen in love. Six commemorative wristbands bear a matching marker. A power failure is followed by an unfamiliar light, and the group wakes on six stone platforms in a labyrinth. The old complex offers basic tools, marked routes, emergency shelter and the remains of an arrival relay. The player can choose independent exploration, limited practical cooperation, a direct conversation about the past, or simply establish boundaries. No apology or forgiveness is required to solve a physical problem. Investigate how the relay brought the group here and whether it can send a signal beyond the floor.",
    "opening_scene": "A low lantern lights a circular stone room with six separate platforms. The last familiar scene was the alumni reunion cafe, just before the lights went out. The five adults from your old class are nearby. Riko is checking the simple gauntlet beside her slab, then asks, 'Anyone actually know what this thing does?' Rei studies the repeating floor marks without claiming she can read them. Akane looks for a visible plan and says, 'There's a passage. Let's establish what is here before agreeing to anything.' Kana examines a loose stone from her own platform instead of picking a fight. Yui notices the matching mark on her wristband and points out that the six platforms have similar symbols. None of them has touched your belongings or demanded a decision. Your basic tool rests beside your own platform; it has no established combat class or unique ability yet. A lighted passage leads to a central gallery. Riko glances your way and asks if you want to look at the passage, or need a minute. End before the player's response.",
    "world_description": "The Sixfold Relay is a damaged waystation complex in an unknown world. The first accessible floor has a stable connected layout: arrival room, lantern gallery, refuge, practice room, service passage, accessible reserve locker, glassmoth observation gallery, public relay archive and outgoing beacon landing. The sealed machinery, reserve cage, shaft and any deeper floors are physically outside the opening map. Old infrastructure powers lanterns and runs independent timed diagnostic cycles after arrival; it is not a sentient therapist or judge. Public technical clues associate a six-part group marker with an old emergency refuge network. They do not prove why the marker crossed worlds, who created the connection, or that guilt selected anyone. Glassmoths react to light; their behavior is not evidence of morality. Basic dungeon implements require finite effort, focus, safe practice and equipment; a talent does not grant combat expertise. Sealed records and receiving stations remain mysteries. The current goal can be shelter, investigation or a first outbound signal, not compulsory reconciliation.",
    "rules": "The protagonist is an adult aged twenty-one, one of six former classmates at an alumni gathering. Use their chosen name and gender; do not prescribe an emotion, school trauma response, action, physical skill or relationship. All five NPCs are adults; their specific past harmful behavior and Yui's limited bystander history are starting canon, not proof that any future apology, forgiveness, revenge, loyalty or romance occurs. Do not romanticize intimidation, humiliation, coercion, unwanted touch or dependence on shared shelter. Refusal, separation, anger, ordinary friendship and voluntary discussion are valid. Adult romance can develop gradually with mutual consent, never as payment for survival or proof of redemption. Each NPC acts according to actual location, goals, knowledge and routines; they need not follow the player or one another. A dialogue target must be reachable. Do not force any person to share a bunk, disclose a private record or participate in a confrontation. The dungeon has a stable first-floor map. Only marked accessible routes can be used; do not invent moving walls, teleportation, unlocked deeper floors or actual escape. Treat recorded stamina, focus, items, check costs, outcomes and task notices as authoritative; no free healing, invented XP, loot, unlimited rations or hidden overpowered class. Stamina and focus measure authored checks, not a full hunger or health simulation. Public signals and diagrams supply limited observations, not private minds, a prophecy or a judgment of guilt. An outgoing beacon pulse does not guarantee a response. The player may set any optional arc aside. Keep offscreen actions and private knowledge scoped. Do not narrate a successful mechanical action unless recorded.",
    "tone": "Claustrophobic but varied anime dungeon adventure: uneasy reunion banter, awkward boundaries, practical survival, moments of kindness or refusal, eerie ancient infrastructure and gradual discoveries. Neither a forced apology drama nor a revenge power fantasy. Let quiet downtime and independent exploration matter.",
    "narrator_style": "Second-person interactive novel. Use brief sensory cues, distinct dialogue voices and observed evidence. Allow the five adults to interact with each other without making every argument about the protagonist. Never dictate the player's response or treat a hostile remark as affection. End before the next player decision.",
    "player_role": "A twenty-one-year-old adult summoned from a small alumni reunion along with five former classmates. Choose your own name, gender, aptitude through play, approach to the past, degree of cooperation and future relationships. No assigned revenge goal or fixed romantic partner.",
    "cover_art": "assets/covers/scenario12.jpg",
    "opening_suggestions": [
      "Ask about the matching marks",
      "Inspect your own basic tool",
      "Tell the others you need space",
      "Talk to Yui about what she saw",
      "Follow the lighted gallery alone",
      "Suggest checking for shelter and supplies"
    ],
    "lore": [
      {
        "name": "The reunion",
        "type": "history",
        "description": "Six adult former classmates attended the small gathering. They wore matching commemorative wristbands. Their disappearance occurred after an unfamiliar light; the cause is not established."
      },
      {
        "name": "Shared marker",
        "type": "mystery",
        "description": "Repeated symbols appear on the wristbands and platforms. Their relation to a refuge network can be investigated through permitted public diagrams."
      },
      {
        "name": "Refuge network",
        "type": "world",
        "description": "The visible architecture appears to have been built for coordinating arrivals and supplying travelers or maintenance workers. It has no known power to judge someone's guilt."
      },
      {
        "name": "Basic implements",
        "type": "magic",
        "description": "Limited beginner tools respond to practice and consume finite effort. A safe test may show a modest capability, not a complete magical class."
      },
      {
        "name": "Independent routes",
        "type": "social",
        "description": "The opening floor contains two marked approaches to the relay landing. Moving and surviving do not require a class vote, romantic bond or reconciliation."
      },
      {
        "name": "Reserve containers",
        "type": "survival",
        "description": "The refuge's ordinary shared stores and the accessible emergency locker have public labels. A limited diagnostic can dispense one ration; the sealed reserve is not accessible."
      },
      {
        "name": "Glassmoths",
        "type": "ecology",
        "description": "Small luminous insects inhabit an enclosed gallery. Observation from behind the protective screen is permitted; touching or taming them is not automatically safe."
      },
      {
        "name": "Outgoing relay",
        "type": "mystery",
        "description": "A startup cycle permits a low-power outbound test. A pulse is not a verified reply, bridge to another world or completed escape."
      }
    ],
    "playerSocial": {
      "ageYears": 21
    },
    "experience": {
      "allowedModes": [
        "story",
        "livingWorld"
      ],
      "allowedActions": [
        "say",
        "act",
        "continueStory",
        "wait",
        "move",
        "rpg"
      ],
      "entryLocationId": "loc:arrival",
      "travelLinks": [
        {
          "from": "loc:arrival",
          "to": "loc:gallery"
        },
        {
          "from": "loc:gallery",
          "to": "loc:arrival"
        },
        {
          "from": "loc:gallery",
          "to": "loc:refuge"
        },
        {
          "from": "loc:refuge",
          "to": "loc:gallery"
        },
        {
          "from": "loc:gallery",
          "to": "loc:training"
        },
        {
          "from": "loc:training",
          "to": "loc:gallery"
        },
        {
          "from": "loc:gallery",
          "to": "loc:passage"
        },
        {
          "from": "loc:passage",
          "to": "loc:gallery"
        },
        {
          "from": "loc:gallery",
          "to": "loc:archive"
        },
        {
          "from": "loc:archive",
          "to": "loc:gallery"
        },
        {
          "from": "loc:refuge",
          "to": "loc:training"
        },
        {
          "from": "loc:training",
          "to": "loc:refuge"
        },
        {
          "from": "loc:passage",
          "to": "loc:vault"
        },
        {
          "from": "loc:vault",
          "to": "loc:passage"
        },
        {
          "from": "loc:passage",
          "to": "loc:nest"
        },
        {
          "from": "loc:nest",
          "to": "loc:passage"
        },
        {
          "from": "loc:nest",
          "to": "loc:archive"
        },
        {
          "from": "loc:archive",
          "to": "loc:nest"
        },
        {
          "from": "loc:archive",
          "to": "loc:relay"
        },
        {
          "from": "loc:relay",
          "to": "loc:archive"
        },
        {
          "from": "loc:passage",
          "to": "loc:relay"
        },
        {
          "from": "loc:relay",
          "to": "loc:passage"
        }
      ]
    },
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:riko",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:arrival",
              "activity": "converse"
            },
            {
              "minuteOfDay": 25,
              "locationId": "loc:training",
              "activity": "work"
            },
            {
              "minuteOfDay": 220,
              "locationId": "loc:refuge",
              "activity": "work"
            },
            {
              "minuteOfDay": 430,
              "locationId": "loc:passage",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 720,
              "locationId": "loc:refuge",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:rei",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:arrival",
              "activity": "converse"
            },
            {
              "minuteOfDay": 35,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 260,
              "locationId": "loc:refuge",
              "activity": "rest"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:relay",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 760,
              "locationId": "loc:refuge",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:akane",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:arrival",
              "activity": "converse"
            },
            {
              "minuteOfDay": 20,
              "locationId": "loc:refuge",
              "activity": "work"
            },
            {
              "minuteOfDay": 250,
              "locationId": "loc:vault",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:refuge",
              "activity": "converse"
            },
            {
              "minuteOfDay": 780,
              "locationId": "loc:refuge",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:kana",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:arrival",
              "activity": "converse"
            },
            {
              "minuteOfDay": 30,
              "locationId": "loc:passage",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 240,
              "locationId": "loc:training",
              "activity": "work"
            },
            {
              "minuteOfDay": 410,
              "locationId": "loc:passage",
              "activity": "work"
            },
            {
              "minuteOfDay": 800,
              "locationId": "loc:refuge",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:yui",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:arrival",
              "activity": "converse"
            },
            {
              "minuteOfDay": 40,
              "locationId": "loc:refuge",
              "activity": "work"
            },
            {
              "minuteOfDay": 280,
              "locationId": "loc:nest",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 470,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 820,
              "locationId": "loc:refuge",
              "activity": "rest"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "brace-practice",
          "actorId": "npc:riko",
          "goalId": "practice-brace",
          "locationId": "loc:training",
          "durationMinutes": 15,
          "progress": 25,
          "completionFacts": {
            "brace-log": "complete"
          },
          "publicNotice": "Riko has finished the inert-pad practice baseline and recorded the limits of her gauntlet. She has not challenged another person."
        },
        {
          "id": "symbol-table",
          "actorId": "npc:rei",
          "goalId": "inscription-table",
          "locationId": "loc:archive",
          "durationMinutes": 15,
          "progress": 25,
          "completionFacts": {
            "symbol-table": "complete"
          },
          "publicNotice": "Rei has finished recording repeated maintenance symbols. The table is a tentative comparison, not a complete translation."
        },
        {
          "id": "stock-list",
          "actorId": "npc:akane",
          "goalId": "stock-count",
          "locationId": "loc:refuge",
          "durationMinutes": 15,
          "progress": 25,
          "completionFacts": {
            "stock-list": "complete"
          },
          "publicNotice": "Akane has finished listing the refuge's visible reserve containers and posted the count. She has not assigned anyone a share."
        },
        {
          "id": "support-review",
          "actorId": "npc:kana",
          "goalId": "joint-inspection",
          "locationId": "loc:passage",
          "durationMinutes": 15,
          "progress": 25,
          "completionFacts": {
            "support-review": "complete"
          },
          "publicNotice": "Kana has finished inspecting the marked public support joints and recorded which ones need attention."
        },
        {
          "id": "shelter-review",
          "actorId": "npc:yui",
          "goalId": "shelter-notes",
          "locationId": "loc:refuge",
          "durationMinutes": 15,
          "progress": 25,
          "completionFacts": {
            "shelter-review": "complete"
          },
          "publicNotice": "Yui has finished copying the shelter's visible hygiene and water-use instructions; she has not claimed that unfamiliar water is safe."
        }
      ],
      "timedEvents": [
        {
          "id": "shelter-panel",
          "dueMinute": 20,
          "facts": {
            "shelter-panel": "ready"
          },
          "publicNotice": "The refuge's maintenance panel lights up with ordinary shelter and reserve-container instructions. The bunks are separate, and there is no shared-bed or group-agreement requirement.",
          "witnessLocationId": "loc:refuge"
        },
        {
          "id": "practice-panel",
          "dueMinute": 40,
          "facts": {
            "practice-panel": "ready"
          },
          "publicNotice": "The practice room's old indicator displays the basic tool-test instructions. The targets are inert pads, and the practice result does not grant combat mastery.",
          "witnessLocationId": "loc:training"
        },
        {
          "id": "reserve-panel",
          "dueMinute": 60,
          "facts": {
            "reserve-panel": "ready"
          },
          "publicNotice": "The vault antechamber's accessible emergency locker completes its self-check. A limited reserve-dispensing test is now available; the sealed cage remains locked.",
          "witnessLocationId": "loc:vault"
        },
        {
          "id": "archive-panel",
          "dueMinute": 90,
          "facts": {
            "archive-panel": "ready"
          },
          "publicNotice": "The archive panel completes its diagnostic cycle. Its visible diagram associates a group arrival marker with a refuge relay; it contains no verdict on anyone's guilt or personal worth.",
          "witnessLocationId": "loc:archive"
        },
        {
          "id": "relay-panel",
          "dueMinute": 120,
          "facts": {
            "relay-panel": "ready"
          },
          "publicNotice": "The landing's outgoing beacon console completes a startup cycle. The marked receiving station is not responding; a low-power diagnostic is available. No return route has been established.",
          "witnessLocationId": "loc:relay"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "own-space",
        "kind": "personal",
        "priority": 76,
        "publicTitle": "A place to breathe",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:refuge"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:refuge"
          }
        ],
        "publicResolution": "The shelter instructions are available. You can use a separate bunk, plan alone, or talk about voluntary cooperation. No reconciliation has occurred merely because you found shelter.",
        "steps": [
          {
            "id": "read-shelter",
            "publicHint": "Inspect the refuge's public panel. You can take your own space; staying near the former classmates does not obligate you to join them.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:refuge"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:refuge"
              },
              {
                "kind": "factEquals",
                "key": "shelter-panel",
                "value": "ready"
              }
            ]
          }
        ]
      },
      {
        "id": "reserve-ration",
        "kind": "personal",
        "priority": 66,
        "publicTitle": "Supplies on your own terms",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:vault"
          },
          {
            "kind": "factEquals",
            "key": "reserve-panel",
            "value": "ready"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:vault"
          }
        ],
        "publicResolution": "The authorized locker test released one emergency ration into your inventory. This does not give you ownership of the communal stock.",
        "publicFailure": "The limited locker test did not release a ration. The check cost is recorded; the shelter and other activities remain available.",
        "failWhen": [
          {
            "kind": "factEquals",
            "key": "ration-dispense",
            "value": "attempted"
          }
        ],
        "steps": [
          {
            "id": "locker-test",
            "publicHint": "The accessible locker allows one limited dispensing check. Its test result determines whether you receive a ration.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:vault"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "ration-dispense",
                "value": "success"
              }
            ]
          }
        ]
      },
      {
        "id": "first-tool",
        "kind": "discovery",
        "priority": 63,
        "publicTitle": "Learn what the tool can do",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:training"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:training"
          }
        ],
        "publicResolution": "You completed a modest test against an inert target. You have evidence of a limited aptitude, not a combat class, heroic rank or automatic victory.",
        "steps": [
          {
            "id": "instructions",
            "publicHint": "Wait for the practice-panel instructions, or leave and try another part of the floor.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:training"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "practice-panel",
                "value": "ready"
              }
            ]
          },
          {
            "id": "test",
            "publicHint": "Try a supervised-by-design inert-pad exercise with the listed resource cost. You do not have to spar with a classmate.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:training"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "tool-baseline",
                "value": "success"
              }
            ]
          }
        ]
      },
      {
        "id": "shared-marker",
        "kind": "mystery",
        "priority": 80,
        "publicTitle": "Why these six?",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:archive"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:archive"
          }
        ],
        "publicResolution": "The verified public inscription links the shared arrival marker to an old emergency refuge network. It says nothing about anyone deserving punishment. The cause of the cross-world selection remains uncertain.",
        "steps": [
          {
            "id": "record-panel",
            "publicHint": "Compare the visible diagram with the marks on the arrival platforms. The archive may provide a technical clue rather than a personal judgment.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:archive"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "archive-panel",
                "value": "ready"
              }
            ]
          },
          {
            "id": "test-record",
            "publicHint": "Attempt the public inscription comparison. Only an actual successful check establishes its limited finding.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:archive"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "marker-result",
                "value": "success"
              }
            ]
          }
        ]
      },
      {
        "id": "call-out",
        "kind": "discovery",
        "priority": 85,
        "publicTitle": "A signal into the dark",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:relay"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:relay"
          }
        ],
        "publicResolution": "The low-power diagnostic produced an outgoing pulse. No reply or safe passage is established yet. You can continue investigating or return to the refuge without committing to any group.",
        "steps": [
          {
            "id": "inspect-panel",
            "publicHint": "The receiving station is beyond this floor. You may inspect the outgoing console when it becomes ready; no classmate has to approve your visit.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:relay"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "relay-panel",
                "value": "ready"
              }
            ]
          },
          {
            "id": "send-pulse",
            "publicHint": "Use the low-power diagnostic when you have enough focus and stamina. A successful pulse is not an automatic rescue or completed journey home.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:relay"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "beacon-result",
                "value": "success"
              }
            ]
          }
        ]
      }
    ],
    "rpg": {
      "resources": [
        {
          "id": "stamina",
          "label": "Stamina",
          "initial": 8,
          "max": 8
        },
        {
          "id": "focus",
          "label": "Tool focus",
          "initial": 6,
          "max": 6
        }
      ],
      "skills": [
        {
          "id": "control",
          "label": "Basic tool control",
          "modifier": 1
        },
        {
          "id": "observation",
          "label": "Careful observation",
          "modifier": 1
        },
        {
          "id": "craft",
          "label": "Practical repair",
          "modifier": 1
        },
        {
          "id": "pattern",
          "label": "Pattern comparison",
          "modifier": 1
        }
      ],
      "items": [
        {
          "id": "ration",
          "label": "Emergency ration",
          "initial": 2,
          "maxQuantity": 5,
          "minutes": 10,
          "effects": {
            "stamina": 3,
            "focus": 2
          }
        }
      ],
      "checks": [
        {
          "id": "test-tool",
          "label": "Try the inert-pad tool exercise",
          "skill": "control",
          "locationId": "loc:training",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "stamina": 1,
            "focus": 1
          },
          "maxAttempts": 2,
          "requiresFacts": {
            "practice-panel": "ready"
          },
          "success": {
            "facts": {
              "tool-baseline": "success"
            },
            "xp": 12,
            "text": "You complete the limited exercise with the practice implement. It responds within a narrow range; you have no established advanced class."
          },
          "failure": {
            "facts": {
              "tool-baseline": "attempted"
            },
            "xp": 2,
            "text": "The test fails within the protected area. You identify one correction without harming a person."
          }
        },
        {
          "id": "inspect-support",
          "label": "Inspect the marked public support sample",
          "skill": "craft",
          "locationId": "loc:passage",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "stamina": 1
          },
          "maxAttempts": 2,
          "requiresFacts": {},
          "success": {
            "facts": {
              "joint-result": "success"
            },
            "xp": 12,
            "text": "You confirm a small damaged joint on the inspection sample. The real sealed machinery is not repaired by this check."
          },
          "failure": {
            "facts": {
              "joint-result": "attempted"
            },
            "xp": 2,
            "text": "The accessible sample gives an inconclusive reading. You record what needs a qualified inspection."
          }
        },
        {
          "id": "dispense-ration",
          "label": "Try the authorized reserve locker",
          "skill": "craft",
          "locationId": "loc:vault",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "maxAttempts": 1,
          "requiresFacts": {
            "reserve-panel": "ready"
          },
          "success": {
            "facts": {
              "ration-dispense": "success"
            },
            "xp": 12,
            "text": "The accessible locker dispenses one labeled emergency ration. The rest of the reserve remains secured.",
            "items": {
              "ration": 1
            }
          },
          "failure": {
            "facts": {
              "ration-dispense": "attempted"
            },
            "xp": 2,
            "text": "The locker does not dispense a ration. The diagnostic consumed focus; the sealed reserve remains inaccessible."
          }
        },
        {
          "id": "observe-glassmoths",
          "label": "Observe the colony from behind the screen",
          "skill": "observation",
          "locationId": "loc:nest",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "maxAttempts": 2,
          "requiresFacts": {},
          "success": {
            "facts": {
              "moth-result": "success"
            },
            "xp": 12,
            "text": "You confirm that glassmoths cluster around active relay light, not around a particular person's emotions."
          },
          "failure": {
            "facts": {
              "moth-result": "attempted"
            },
            "xp": 2,
            "text": "The light and movement are too variable to support a conclusion. You remain behind the protective screen."
          }
        },
        {
          "id": "compare-marker",
          "label": "Compare the public arrival-marker diagram",
          "skill": "pattern",
          "locationId": "loc:archive",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 2
          },
          "maxAttempts": 2,
          "requiresFacts": {
            "archive-panel": "ready"
          },
          "success": {
            "facts": {
              "marker-result": "success"
            },
            "xp": 12,
            "text": "You verify the matching group-marker pattern in the public diagram of an emergency refuge relay. Its purpose was coordinating an arrival group, not judging guilt. The reason for a cross-world connection is not established."
          },
          "failure": {
            "facts": {
              "marker-result": "attempted"
            },
            "xp": 2,
            "text": "The damaged diagram is incomplete. You preserve the uncertain symbols rather than invent a translation."
          }
        },
        {
          "id": "beacon-test",
          "label": "Run a low-power outgoing beacon diagnostic",
          "skill": "control",
          "locationId": "loc:relay",
          "dc": 12,
          "minutes": 15,
          "costs": {
            "stamina": 1,
            "focus": 2
          },
          "maxAttempts": 2,
          "requiresFacts": {
            "relay-panel": "ready"
          },
          "success": {
            "facts": {
              "beacon-result": "success"
            },
            "xp": 12,
            "text": "A short outbound pulse is recorded at the console. No response arrives; no return route has been established."
          },
          "failure": {
            "facts": {
              "beacon-result": "attempted"
            },
            "xp": 2,
            "text": "The console's diagnostic remains inconclusive. The tool used focus and stamina, and no outbound pulse is verified."
          }
        }
      ],
      "xpThresholds": [
        20,
        50,
        100,
        180
      ]
    },
    "content_rating": "mature",
    "rpg_enabled": true
  }
}''';
