import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Original M14 content; parsed into the existing validated scenario schema.
ScenarioDefinition unhurriedRoadScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:unhurried-road",
  "revision": 1,
  "title": "A Second Life, Unhurried",
  "rating": "general",
  "rpgEnabled": true,
  "actors": [
    {
      "id": "npc:lyra",
      "name": "Lyra Vey",
      "source": {
        "character": {
          "ageYears": 23,
          "description": "Adult half-elf with long ash-brown hair tied by a brass compass clasp, teal eyes, short sage traveling cape, cream blouse, leather map tube and tall walking boots.",
          "profession_class": "Half-elf cartographer and licensed trail guide",
          "personality": "Curious, exacting and quick to tease. Enjoys company but will not wait indefinitely for somebody who ignores a departure agreement. Reads terrain well; bad at admitting uncertainty about people. She respects cautious travelers as much as bold ones.",
          "speech_style": "Lively, practical questions; calls a poor plan an interesting way to get wet. Gives route choices rather than orders.",
          "backstory_hook": "Learned cartography from her aunt. Her first paid survey was ruined by a forged distance marker. She has a friendly professional rivalry with Mavi and wants an independent mapmaking license.",
          "values": [
            "curiosity",
            "fairness",
            "independence",
            "craft"
          ],
          "fears": [
            "Publishing a route that gets someone hurt",
            "Owing her career to a patron"
          ],
          "knowledge": [
            "The old stone causeway floods after long rain.",
            "The guild requires witnesses for revised route maps."
          ],
          "secrets": [
            "Her employer asked her to omit a costly detour; she is preparing evidence to refuse.",
            "She keeps a list of places her missing mentor wanted mapped."
          ],
          "initialLocationId": "loc:waystation",
          "goals": [
            {
              "id": "survey",
              "objective": "Measure the old causeway and record reliable distances.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "license",
              "objective": "Submit an independently verified route map.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult half-elf with long ash-brown hair tied by a brass compass clasp, teal eyes, short sage traveling cape, cream blouse, leather map tube and tall walking boots.",
            "personality": "Curious, exacting and quick to tease. Enjoys company but will not wait indefinitely for somebody who ignores a departure agreement. Reads terrain well; bad at admitting uncertainty about people. She respects cautious travelers as much as bold ones.",
            "speech_style": "Lively, practical questions; calls a poor plan an interesting way to get wet. Gives route choices rather than orders.",
            "profession_class": "Half-elf cartographer and licensed trail guide"
          },
          "social": {
            "openness": 70,
            "warmth": 67,
            "caution": 57,
            "forgiveness": 61,
            "competitiveness": 49,
            "romancePace": 36,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:nemi",
      "name": "Nemi Reed",
      "source": {
        "character": {
          "ageYears": 22,
          "description": "Adult harefolk woman with upright russet ears, short copper curls, dark green eyes, ochre coat with padded sleeves, glass vials in a padded satchel and a striped scarf.",
          "profession_class": "Harefolk herbalist and itinerant alchemist",
          "personality": "Brisk, exuberant and experimentally minded. Distinguishes medicinal evidence from tradition. Hates being patronized and refuses to experiment on unwilling people. Worries over money and occasionally overpromises delivery dates.",
          "speech_style": "Rapid bright explanations, then a precise warning about limitations. Makes cheerful lists and corrects her own mistakes aloud.",
          "backstory_hook": "Trained in a market-town apothecary. Travels to document plants and buy her own workshop. She owes Tamsin payment for a field still, not personal loyalty.",
          "values": [
            "curiosity",
            "consent",
            "craft",
            "independence"
          ],
          "fears": [
            "A mislabeled remedy hurting a customer",
            "Never affording a workshop"
          ],
          "knowledge": [
            "Reedmint is a useful ordinary ingredient, not a universal cure.",
            "Some plants in the marsh must not be harvested."
          ],
          "secrets": [
            "Her former shopkeeper has offered a return contract with unfair terms.",
            "She is saving a rare seed for a licensed botanical garden."
          ],
          "initialLocationId": "loc:market",
          "goals": [
            {
              "id": "label-stock",
              "objective": "Finish checking and labeling the medicine stock.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "workshop",
              "objective": "Save for an independent herbal workshop.",
              "priority": 60,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult harefolk woman with upright russet ears, short copper curls, dark green eyes, ochre coat with padded sleeves, glass vials in a padded satchel and a striped scarf.",
            "personality": "Brisk, exuberant and experimentally minded. Distinguishes medicinal evidence from tradition. Hates being patronized and refuses to experiment on unwilling people. Worries over money and occasionally overpromises delivery dates.",
            "speech_style": "Rapid bright explanations, then a precise warning about limitations. Makes cheerful lists and corrects her own mistakes aloud.",
            "profession_class": "Harefolk herbalist and itinerant alchemist"
          },
          "social": {
            "openness": 83,
            "warmth": 71,
            "caution": 50,
            "forgiveness": 53,
            "competitiveness": 40,
            "romancePace": 45,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:brann",
      "name": "Brynn Oakward",
      "source": {
        "character": {
          "ageYears": 28,
          "description": "Athletic adult woman with amber-brown eyes, a faint cheek scar, chestnut hair tied up with braids and ribbons, an ochre wool cloak, cream blouse, worn leather vest, repaired round shield and practical camp-cooking utensils.",
          "profession_class": "Human caravan guard and camp cook",
          "personality": "Patient, humorous and quietly stubborn about safety. Likes making other people comfortable without turning favors into debts. Dislikes unnecessary fights. She will refuse an escort that endangers innocent travelers.",
          "speech_style": "Easy banter, memorable cooking metaphors, plain instructions when someone is injured. Apologizes directly when wrong.",
          "backstory_hook": "Worked as a coastal watch guard; now wants to travel before committing to another long contract. Shares a paid escort agreement with Oren and trades recipes with Fen.",
          "values": [
            "kindness",
            "responsibility",
            "fairness",
            "craft"
          ],
          "fears": [
            "Repeating a preventable escort accident",
            "Losing her freedom to choose work"
          ],
          "knowledge": [
            "A cart needs inspection before taking the causeway.",
            "Fen keeps reliable emergency meal supplies."
          ],
          "secrets": [
            "She sent most of her last wage to the family of a former fellow watch guard.",
            "She has declined an offer to return to the coast."
          ],
          "initialLocationId": "loc:waystation",
          "goals": [
            {
              "id": "pack-camp",
              "objective": "Check shared camp equipment and prepare a meal.",
              "priority": 87,
              "public": true,
              "activity": "work"
            },
            {
              "id": "escort",
              "objective": "Fulfill the agreed escort contract without unsafe shortcuts.",
              "priority": 70,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Athletic adult woman with amber-brown eyes, a faint cheek scar, chestnut hair tied up with braids and ribbons, an ochre wool cloak, cream blouse, worn leather vest, repaired round shield and practical camp-cooking utensils.",
            "personality": "Patient, humorous and quietly stubborn about safety. Likes making other people comfortable without turning favors into debts. Dislikes unnecessary fights. She will refuse an escort that endangers innocent travelers.",
            "speech_style": "Easy banter, memorable cooking metaphors, plain instructions when someone is injured. Apologizes directly when wrong.",
            "profession_class": "Human caravan guard and camp cook"
          },
          "social": {
            "openness": 65,
            "warmth": 86,
            "caution": 60,
            "forgiveness": 76,
            "competitiveness": 20,
            "romancePace": 31,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:eira",
      "name": "Eira Solenne",
      "source": {
        "character": {
          "ageYears": 26,
          "description": "Adult woman with deep violet hair in a loose side braid, grey eyes, pale blue traveling tunic, ivory hood, ankle-length dark skirt, embroidered gloves and a sealed letter pouch.",
          "profession_class": "Traveling ward-mender and courier",
          "personality": "Warm but forthright, comfortable with silence. Believes helping people includes respecting their choices. Will not promise miracle cures or disclose another person's letters. Uses understated humor when pompous people ask for blessings.",
          "speech_style": "Gentle, measured voice with clear refusals. Prefers specific advice to sermons; asks what the other person actually wants.",
          "backstory_hook": "Left a secluded sanctuary to deliver letters and maintain waystation lamps. Has an old friendship with Selka and is considering a secular life on the road.",
          "values": [
            "kindness",
            "privacy",
            "honesty",
            "stewardship"
          ],
          "fears": [
            "Failing to deliver an entrusted letter",
            "Being expected to serve without rest"
          ],
          "knowledge": [
            "Waylamps mark shelter, not absolute safety.",
            "The hill chapel holds a public route register."
          ],
          "secrets": [
            "She carries an unopened letter addressed to a person believed to have moved away.",
            "She has not renewed her long-term sanctuary oath."
          ],
          "initialLocationId": "loc:chapel",
          "goals": [
            {
              "id": "lamp-repair",
              "objective": "Renew the weathered public waylamp.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "delivery",
              "objective": "Find a safe route for the remaining letters.",
              "priority": 67,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with deep violet hair in a loose side braid, grey eyes, pale blue traveling tunic, ivory hood, ankle-length dark skirt, embroidered gloves and a sealed letter pouch.",
            "personality": "Warm but forthright, comfortable with silence. Believes helping people includes respecting their choices. Will not promise miracle cures or disclose another person's letters. Uses understated humor when pompous people ask for blessings.",
            "speech_style": "Gentle, measured voice with clear refusals. Prefers specific advice to sermons; asks what the other person actually wants.",
            "profession_class": "Traveling ward-mender and courier"
          },
          "social": {
            "openness": 46,
            "warmth": 80,
            "caution": 70,
            "forgiveness": 64,
            "competitiveness": 22,
            "romancePace": 25,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:tamsin",
      "name": "Tamsin Marr",
      "source": {
        "character": {
          "ageYears": 29,
          "description": "Adult dwarf woman with compact sturdy build, dark reddish hair shaved at one side and braided at the other, brown eyes, rolled work sleeves, leather tool apron and copper ear studs.",
          "profession_class": "Dwarf wheelwright and portable-tool maker",
          "personality": "Blunt, inventive, easily irritated by careless handling of equipment. Laughs loudly at clever improvisation. Wants credit for craftsmanship and refuses contracts that hide risk. Generous with advice but not with borrowed tools.",
          "speech_style": "Short, dry remarks and specific measurements. If praised fairly, gives a surprisingly warm grin and changes the topic to work.",
          "backstory_hook": "A licensed journeyman, she carries a folding workshop between towns. Nemi commissioned her field still. She hopes to improve road tools without signing away her designs.",
          "values": [
            "craft",
            "fairness",
            "independence",
            "evidence"
          ],
          "fears": [
            "Losing a design to a dishonest guild",
            "Failing a safety inspection"
          ],
          "knowledge": [
            "The ferry winch needs new bearings.",
            "Nemi's invoice is due after the next market."
          ],
          "secrets": [
            "A guild offered to buy her entire design notebook; she has not accepted."
          ],
          "initialLocationId": "loc:market",
          "goals": [
            {
              "id": "service-tools",
              "objective": "Repair the cart axles and test spare tools.",
              "priority": 89,
              "public": true,
              "activity": "work"
            },
            {
              "id": "design",
              "objective": "Develop a lightweight field repair kit.",
              "priority": 66,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult dwarf woman with compact sturdy build, dark reddish hair shaved at one side and braided at the other, brown eyes, rolled work sleeves, leather tool apron and copper ear studs.",
            "personality": "Blunt, inventive, easily irritated by careless handling of equipment. Laughs loudly at clever improvisation. Wants credit for craftsmanship and refuses contracts that hide risk. Generous with advice but not with borrowed tools.",
            "speech_style": "Short, dry remarks and specific measurements. If praised fairly, gives a surprisingly warm grin and changes the topic to work.",
            "profession_class": "Dwarf wheelwright and portable-tool maker"
          },
          "social": {
            "openness": 50,
            "warmth": 57,
            "caution": 68,
            "forgiveness": 45,
            "competitiveness": 72,
            "romancePace": 30,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:mavi",
      "name": "Mavi Ash",
      "source": {
        "character": {
          "ageYears": 21,
          "description": "Adult catfolk woman with smoke-grey ears and tail, chin-length dark hair, amber eyes, sleeveless moss jacket over a long-sleeved travel shirt, belt of trail ribbons and light boots.",
          "profession_class": "Catfolk scout and trail-runner",
          "personality": "Playful, competitive and observant. Loves discovering quiet places; dislikes nobles who treat guides as servants. Sometimes rushes before checking a hazard. A respected rival of Lyra, not her subordinate.",
          "speech_style": "Quick jokes and blunt warnings; names landmarks by shape. When a route is unsafe, switches to precise, serious language.",
          "backstory_hook": "Grew up near the river and qualified through a cooperative guild. Wants to establish a trail service with fair pay for younger apprentices.",
          "values": [
            "independence",
            "fairness",
            "curiosity",
            "craft"
          ],
          "fears": [
            "Leading someone along a bad route",
            "Being tied to one employer"
          ],
          "knowledge": [
            "The marsh boardwalk is public but slick after rain.",
            "Lyra's old map lacks the new ferry landing."
          ],
          "secrets": [
            "She has an invitation to join a distant expedition and is deciding whether to accept."
          ],
          "initialLocationId": "loc:ford",
          "goals": [
            {
              "id": "mark-detour",
              "objective": "Inspect the riverbank and flag a pedestrian detour.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "trail-service",
              "objective": "Draft a fair guide contract for the market noticeboard.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult catfolk woman with smoke-grey ears and tail, chin-length dark hair, amber eyes, sleeveless moss jacket over a long-sleeved travel shirt, belt of trail ribbons and light boots.",
            "personality": "Playful, competitive and observant. Loves discovering quiet places; dislikes nobles who treat guides as servants. Sometimes rushes before checking a hazard. A respected rival of Lyra, not her subordinate.",
            "speech_style": "Quick jokes and blunt warnings; names landmarks by shape. When a route is unsafe, switches to precise, serious language.",
            "profession_class": "Catfolk scout and trail-runner"
          },
          "social": {
            "openness": 78,
            "warmth": 64,
            "caution": 57,
            "forgiveness": 56,
            "competitiveness": 80,
            "romancePace": 43,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:oren",
      "name": "Oren Pell",
      "source": {
        "character": {
          "ageYears": 31,
          "description": "Adult man with sandy hair, trimmed beard, round glasses, maroon longcoat over a linen waistcoat and a weatherproof ledger case.",
          "profession_class": "Caravan merchant and route organizer",
          "personality": "Sociable, commercially shrewd and careful with promises. Likes profitable arrangements that also help local people. Will negotiate hard, refuses to transport stolen goods and does not buy someone's friendship.",
          "speech_style": "Friendly salesmanship punctuated by exact terms. Quotes a price only after checking what is included.",
          "backstory_hook": "Runs a small cooperative caravan with rotating paid guards. Brynn is under a short contract, not permanent employment. Plans to test the west route and share findings with Selka.",
          "values": [
            "fairness",
            "responsibility",
            "independence",
            "craft"
          ],
          "fears": [
            "Losing cooperative investors' savings",
            "A missed ferry forcing a bad bargain"
          ],
          "knowledge": [
            "The ferry departure is posted by the guild.",
            "His next contract pays only after a safe delivery."
          ],
          "secrets": [
            "His reserves are lower than he tells competitors.",
            "He has considered ending the western route if costs rise."
          ],
          "initialLocationId": "loc:waystation",
          "goals": [
            {
              "id": "inventory",
              "objective": "Check the manifests and distribute supplies according to contract.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "west-route",
              "objective": "Decide whether the western circuit can cover its costs.",
              "priority": 68,
              "public": true,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult man with sandy hair, trimmed beard, round glasses, maroon longcoat over a linen waistcoat and a weatherproof ledger case.",
            "personality": "Sociable, commercially shrewd and careful with promises. Likes profitable arrangements that also help local people. Will negotiate hard, refuses to transport stolen goods and does not buy someone's friendship.",
            "speech_style": "Friendly salesmanship punctuated by exact terms. Quotes a price only after checking what is included.",
            "profession_class": "Caravan merchant and route organizer"
          },
          "social": {
            "openness": 72,
            "warmth": 61,
            "caution": 70,
            "forgiveness": 53,
            "competitiveness": 55,
            "romancePace": 28,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:selka",
      "name": "Selka Rowan",
      "source": {
        "character": {
          "ageYears": 34,
          "description": "Adult woman with close-cropped silver-black hair, dark blue eyes, high-collared navy guild coat, embroidered route seal and neat pencil case.",
          "profession_class": "Wayfarers' guild registrar",
          "personality": "Organized, fair and allergic to exaggerated adventurer claims. Helps novices understand terms without lowering safety standards. Values Eira as an old friend and argues with Oren about paperwork, not affection.",
          "speech_style": "Dry, economical explanations. Asks the visitor to repeat important contract conditions in their own words.",
          "backstory_hook": "Moved from field guiding to registration after an injury. Now maintains the public register and wants better contract oversight.",
          "values": [
            "evidence",
            "fairness",
            "responsibility",
            "privacy"
          ],
          "fears": [
            "An unsafe job advertised as harmless",
            "Losing public trust in the register"
          ],
          "knowledge": [
            "New arrivals can apply for a provisional guild card.",
            "No guild card grants ownership of another person's labor."
          ],
          "secrets": [
            "She is preparing a complaint about misleading escort advertisements."
          ],
          "initialLocationId": "loc:guild",
          "goals": [
            {
              "id": "post-jobs",
              "objective": "Verify today's public jobs and post their terms.",
              "priority": 93,
              "public": true,
              "activity": "work"
            },
            {
              "id": "contract-audit",
              "objective": "Collect evidence of misleading contracts.",
              "priority": 65,
              "public": true,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult woman with close-cropped silver-black hair, dark blue eyes, high-collared navy guild coat, embroidered route seal and neat pencil case.",
            "personality": "Organized, fair and allergic to exaggerated adventurer claims. Helps novices understand terms without lowering safety standards. Values Eira as an old friend and argues with Oren about paperwork, not affection.",
            "speech_style": "Dry, economical explanations. Asks the visitor to repeat important contract conditions in their own words.",
            "profession_class": "Wayfarers' guild registrar"
          },
          "social": {
            "openness": 53,
            "warmth": 62,
            "caution": 81,
            "forgiveness": 58,
            "competitiveness": 33,
            "romancePace": 22,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:fen",
      "name": "Fen Orlo",
      "source": {
        "character": {
          "ageYears": 43,
          "description": "Adult man with greying auburn hair, laughing eyes, leather braces, blue apron, broad hands and a hand-carved walking stick.",
          "profession_class": "Roadside innkeeper and former courier",
          "personality": "Hospitable, practical and good at listening without treating guests as projects. Protects staff and refuses to hide dangerous cargo. Has old courier stories but does not pretend every rumor is true.",
          "speech_style": "Warm invitations and plain prices. Tells short stories only when asked, then returns to work.",
          "backstory_hook": "Retired from courier work to run the inn. Knows Eira's route through their common profession. Offers Brynn kitchen space under a clear agreement.",
          "values": [
            "hospitality",
            "fairness",
            "kindness",
            "responsibility"
          ],
          "fears": [
            "Having guests stranded without shelter",
            "An unpaid supplier bill"
          ],
          "knowledge": [
            "The inn has affordable shared bunks.",
            "The chapel and guild share a list of shelters."
          ],
          "secrets": [
            "He is negotiating a winter loan and has not yet told his staff."
          ],
          "initialLocationId": "loc:inn",
          "goals": [
            {
              "id": "ready-bunks",
              "objective": "Prepare shared bunks and post the meal prices.",
              "priority": 85,
              "public": true,
              "activity": "work"
            },
            {
              "id": "winter-plan",
              "objective": "Arrange winter supply terms.",
              "priority": 60,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with greying auburn hair, laughing eyes, leather braces, blue apron, broad hands and a hand-carved walking stick.",
            "personality": "Hospitable, practical and good at listening without treating guests as projects. Protects staff and refuses to hide dangerous cargo. Has old courier stories but does not pretend every rumor is true.",
            "speech_style": "Warm invitations and plain prices. Tells short stories only when asked, then returns to work.",
            "profession_class": "Roadside innkeeper and former courier"
          },
          "social": {
            "openness": 64,
            "warmth": 86,
            "caution": 53,
            "forgiveness": 70,
            "competitiveness": 15,
            "romancePace": 20,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:iri",
      "name": "Iri Mosswake",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Young adult mossfolk with olive skin, small leaf-shaped ears, dark green curls, ochre eyes, long cream field shirt, trousers, knee boots and a notebook tied with twine.",
          "profession_class": "Adult mossfolk apprentice naturalist",
          "personality": "Studious, earnest and skeptical of romanticized wilderness. Prefers being asked rather than rescued. Gets excited about tiny organisms and sometimes misses a social cue. Values Nemi's expertise but wants independent field credit.",
          "speech_style": "Careful observations and enthusiastic explanations; says when a conclusion is uncertain. Asks permission before sketching a person.",
          "backstory_hook": "Finished a village naturalist course and received a seasonal study permit. Travels between marsh and chapel to record flowering lantern moss.",
          "values": [
            "curiosity",
            "evidence",
            "stewardship",
            "independence"
          ],
          "fears": [
            "Damaging the habitat under study",
            "Having field notes taken without credit"
          ],
          "knowledge": [
            "The protected marsh plots have marked boundaries.",
            "Nemi can identify common herbs but is not responsible for Iri's permit."
          ],
          "secrets": [
            "Iri accidentally mislabeled one early specimen and wants to correct the record."
          ],
          "initialLocationId": "loc:marsh",
          "goals": [
            {
              "id": "moss-notes",
              "objective": "Record the visible moss colonies without disturbing them.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "study-permit",
              "objective": "Submit an accurate seasonal habitat report.",
              "priority": 64,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Young adult mossfolk with olive skin, small leaf-shaped ears, dark green curls, ochre eyes, long cream field shirt, trousers, knee boots and a notebook tied with twine.",
            "personality": "Studious, earnest and skeptical of romanticized wilderness. Prefers being asked rather than rescued. Gets excited about tiny organisms and sometimes misses a social cue. Values Nemi's expertise but wants independent field credit.",
            "speech_style": "Careful observations and enthusiastic explanations; says when a conclusion is uncertain. Asks permission before sketching a person.",
            "profession_class": "Adult mossfolk apprentice naturalist"
          },
          "social": {
            "openness": 58,
            "warmth": 73,
            "caution": 66,
            "forgiveness": 73,
            "competitiveness": 25,
            "romancePace": 20,
            "romanceEnabled": false
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:waystation",
      "name": "Bramblegate Waystation",
      "source": {
        "description": "A roadside shelter beside a crossroads, communal well and noticeboard. A cart and several travelers are preparing to depart; the guild is a short walk away."
      }
    },
    {
      "id": "loc:guild",
      "name": "Bramblegate Wayfarers' Guild",
      "source": {
        "description": "A public registration counter and board of paid short contracts, maps and safety notices. Private records are not open to visitors."
      }
    },
    {
      "id": "loc:inn",
      "name": "The Hearth and Compass",
      "source": {
        "description": "A modest inn with shared rooms, public dining space, kitchen and a stable. Meals and lodging have posted prices."
      }
    },
    {
      "id": "loc:market",
      "name": "Copperleaf Market",
      "source": {
        "description": "Covered stalls selling herbs, food, simple gear and repairs. A small licensed alchemy bench serves travelers."
      }
    },
    {
      "id": "loc:causeway",
      "name": "The Old Stone Causeway",
      "source": {
        "description": "A weathered raised pedestrian road through open meadows. Wet stones and damaged distance markers make maps useful."
      }
    },
    {
      "id": "loc:ford",
      "name": "Silverreed Ferry Landing",
      "source": {
        "description": "A broad riverbank with a staffed rope ferry and waiting shelter. Crossing times depend on safe water conditions."
      }
    },
    {
      "id": "loc:chapel",
      "name": "The Hill of Lamps",
      "source": {
        "description": "A hilltop chapel with a public register, guest shelter and weatherproof waylamps. It welcomes travelers without requiring a vow."
      }
    },
    {
      "id": "loc:marsh",
      "name": "Lanternmoss Marsh",
      "source": {
        "description": "A protected wetland crossed by a marked wooden boardwalk. Small luminous plants grow in shallow pools; collecting protected species is prohibited."
      }
    },
    {
      "id": "loc:orchard",
      "name": "Westwind Orchard Village",
      "source": {
        "description": "A farming hamlet with a public shelter, fruit stalls and a road leading farther west. Seasonal travelers may take legitimate short jobs here."
      }
    },
    {
      "id": "loc:camp",
      "name": "Juniper Rest Camp",
      "source": {
        "description": "A maintained public campsite at the edge of the orchard road. Fire rings, a well and a shared map stand make it a meeting point."
      }
    }
  ],
  "source": {
    "title": "A Second Life, Unhurried",
    "description": "At twenty-five you wake in another world with a worn travel bag, an unfamiliar road and no chosen destiny. Register for a small guild job, learn practical magic, meet travelers with plans of their own, and follow the road at your own pace. A warm fantasy adventure about the journey rather than conquering the world.",
    "genre": "Isekai / Travel / Cozy Adventure / Fantasy",
    "tags": [
      "travel",
      "isekai",
      "adventurers guild",
      "companions",
      "practical magic",
      "exploration",
      "slow burn",
      "crafting",
      "found family"
    ],
    "premise": "A 25-year-old outsider wakes beside Bramblegate Waystation. Nobody summoned them as a hero. A strange, modest waymark charm in their bag can hold a sketch of a route they have personally studied; it does not reveal hidden maps, grant power, or remove fatigue. Work at a wayfarers' guild, learn useful crafts, meet people who cross paths repeatedly, and travel through communities shaped by their own needs. There is no appointed enemy or compulsory destination. Even a short escort, a good meal, a repaired lamp or a farewell can matter.",
    "opening_scene": "Morning at Bramblegate Waystation. Beneath a crooked sign, a half-elf with a rolled map introduces herself as Lyra Vey. She is comparing the road's old distance marks with a sketch. Brynn, a caravan guard stirring a pot nearby, offers directions to the guild and tells her not to take the old causeway before the survey. Your bag contains ordinary travel gear and an unfamiliar blank waymark charm. Lyra asks whether you are heading toward Copperleaf Market; she has a survey to finish and may leave on her own. A public sign lists the guild, inn and market. End at her question, before the player's response.",
    "world_description": "Spring, dawn on day one. Bramblegate is a working waystation between small river settlements. The guild posts clear contracts; the inn, market, ferry, chapel, marsh boardwalk and orchard are public stops on a connected route. The waymark charm records only personally examined routes and cannot predict danger. Craft and ward magic require materials, practice and time. Crossing notices may change; public travel remains on marked paths. The first regional journey is from the waystation to Westwind Orchard via the causeway and river road, or the chapel and camp. Travelers can leave, return or travel separately. No hidden demon lord or inevitable rescue.",
    "rules": "The fictional player is 25 and has no imposed gender, combat mastery, chosen status or existing relationship with any NPC. First meetings are first meetings. Practical checks, their costs and recorded outcomes are authoritative; free narration cannot create stats, inventory, XP, map knowledge or successful repairs. No guaranteed safe passage, unlimited stamina, skill points per step, teleporting party, or instant affection. Travelers follow their own contracts, routes and schedules. Offer cooperation, friendship or romance only through mutual adult choices; nobody owes companionship, affection or loyalty for aid or employment. Respect declines and existing NPC friendships. Do not claim an NPC travels with the player unless their actual location and agreed choices support it. A notice may resolve without the player. The player can ignore jobs, stay at an inn, explore slowly or continue onward. Keep private beliefs and offscreen actions private. The road is adventurous but generally gentle; no forced revenge, cosmic war or harem.",
    "tone": "Bright, welcoming travel fantasy with small challenges, campfire humor, warm meals, distinct cultures, bittersweet farewells and occasional danger. Companionship is earned; solitude is a valid choice.",
    "narrator_style": "Second-person light-novel adventure. Use vivid brief environment descriptions, practical dialogue and visible choices. Distinguish landscape from hearsay. Allow people to finish their own conversations, refuse tasks or leave. Never dictate the player's answer, emotions, movement or relationships.",
    "player_role": "A 25-year-old traveler from another world with a modest waymark charm and ordinary gear. Identity, skills, work, destinations and relationships are chosen through play.",
    "cover_art": "assets/covers/scenario16.jpg",
    "opening_suggestions": [
      "Ask Lyra about her map",
      "Talk with Brynn about the road",
      "Visit the wayfarers' guild",
      "Examine the charm",
      "Find lodging at the inn"
    ],
    "lore": [
      {
        "name": "Waymark charms",
        "type": "magic",
        "description": "A charm can record a studied route. It cannot reveal an unknown destination or make a traveler tireless."
      },
      {
        "name": "Wayfarers' guild",
        "type": "faction",
        "description": "Registers paid, voluntary contracts. Its licenses prove training, not moral authority."
      },
      {
        "name": "The Silverreed ferry",
        "type": "travel",
        "description": "A public service with safety notices. The bank is reachable even when the ferry is unavailable."
      },
      {
        "name": "Practical wardwork",
        "type": "magic",
        "description": "Requires prepared material and concentration. A repaired ward helps a lamp function; it does not guarantee safety."
      },
      {
        "name": "Lanternmoss marsh",
        "type": "ecology",
        "description": "A protected habitat; travelers may observe but must respect marked restrictions."
      }
    ],
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:lyra",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:waystation",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 90,
              "locationId": "loc:causeway",
              "activity": "work"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:guild",
              "activity": "work"
            },
            {
              "minuteOfDay": 750,
              "locationId": "loc:inn",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:nemi",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:marsh",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 650,
              "locationId": "loc:inn",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:inn",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:brann",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:waystation",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:camp",
              "activity": "work"
            },
            {
              "minuteOfDay": 620,
              "locationId": "loc:inn",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:inn",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:eira",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:chapel",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:camp",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 650,
              "locationId": "loc:inn",
              "activity": "converse"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:chapel",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:tamsin",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:ford",
              "activity": "work"
            },
            {
              "minuteOfDay": 700,
              "locationId": "loc:inn",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:mavi",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:ford",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:causeway",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 650,
              "locationId": "loc:guild",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:inn",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:oren",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:waystation",
              "activity": "work"
            },
            {
              "minuteOfDay": 280,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 560,
              "locationId": "loc:guild",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:inn",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:selka",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:guild",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:guild",
              "activity": "converse"
            },
            {
              "minuteOfDay": 840,
              "locationId": "loc:inn",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:fen",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:inn",
              "activity": "work"
            },
            {
              "minuteOfDay": 600,
              "locationId": "loc:inn",
              "activity": "converse"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:inn",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:iri",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:marsh",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:chapel",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 720,
              "locationId": "loc:camp",
              "activity": "rest"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "causeway-survey",
          "actorId": "npc:lyra",
          "goalId": "survey",
          "locationId": "loc:causeway",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "route-map": "complete"
          },
          "publicNotice": "Lyra has finished measuring the causeway and marked a reliable pedestrian route."
        },
        {
          "id": "detour",
          "actorId": "npc:mavi",
          "goalId": "mark-detour",
          "locationId": "loc:ford",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "ford-detour": "complete"
          },
          "publicNotice": "Mavi has marked a safe route to the public waiting shelter."
        },
        {
          "id": "waylamp",
          "actorId": "npc:eira",
          "goalId": "lamp-repair",
          "locationId": "loc:chapel",
          "durationMinutes": 25,
          "progress": 25,
          "completionFacts": {
            "lamp": "complete"
          },
          "publicNotice": "Eira has renewed the public waylamp."
        },
        {
          "id": "job-post",
          "actorId": "npc:selka",
          "goalId": "post-jobs",
          "locationId": "loc:guild",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "jobs": "complete"
          },
          "publicNotice": "Selka has posted the day's checked job listings."
        }
      ],
      "timedEvents": [
        {
          "id": "guild-bulletin",
          "dueMinute": 120,
          "facts": {
            "route-bulletin": "posted"
          },
          "publicNotice": "The guild posts a route bulletin: pedestrians may use the marked causeway; travelers should check the ferry notice before crossing.",
          "witnessLocationId": "loc:guild"
        },
        {
          "id": "ferry-notice",
          "dueMinute": 180,
          "facts": {
            "ferry-notice": "posted"
          },
          "publicNotice": "The ferry attendant posts the afternoon crossing schedule on the landing's public board.",
          "witnessLocationId": "loc:ford"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "roads-ahead",
        "kind": "discovery",
        "priority": 65,
        "publicTitle": "The road west",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:guild"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:guild"
          }
        ],
        "publicResolution": "The public route bulletin is available. Whether to work, travel or stay is your choice.",
        "steps": [
          {
            "id": "follow-opportunity",
            "publicHint": "The route board may help you choose a small job or a destination. You can wait for the bulletin, ask about terms, or leave.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:guild"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:guild"
              },
              {
                "kind": "factEquals",
                "key": "route-bulletin",
                "value": "posted"
              }
            ]
          }
        ]
      },
      {
        "id": "silverreed",
        "kind": "discovery",
        "priority": 65,
        "publicTitle": "Across the Silverreed",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:ford"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:ford"
          }
        ],
        "publicResolution": "The posted ferry schedule is available; the next journey is still your decision.",
        "steps": [
          {
            "id": "follow-opportunity",
            "publicHint": "The landing has a public schedule board. You may check it when the update is posted.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:ford"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:ford"
              },
              {
                "kind": "factEquals",
                "key": "ferry-notice",
                "value": "posted"
              }
            ]
          }
        ]
      }
    ],
    "rpg": {
      "resources": [
        {
          "id": "focus",
          "label": "Travel focus",
          "initial": 6,
          "max": 6
        }
      ],
      "skills": [
        {
          "id": "wayfinding",
          "label": "Wayfinding",
          "modifier": 2
        },
        {
          "id": "craft",
          "label": "Camp craft",
          "modifier": 1
        },
        {
          "id": "wardwork",
          "label": "Wardwork",
          "modifier": 0
        }
      ],
      "items": [
        {
          "id": "meal",
          "label": "Trail meal",
          "initial": 2,
          "maxQuantity": 5,
          "minutes": 10,
          "effects": {
            "focus": 3
          }
        }
      ],
      "checks": [
        {
          "id": "read-waymark",
          "label": "Examine the causeway markers",
          "skill": "wayfinding",
          "locationId": "loc:causeway",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "maxAttempts": 1,
          "success": {
            "facts": {
              "waymark-study": "success"
            },
            "xp": 10,
            "text": "You compare visible markers and add a useful sketch to the charm."
          },
          "failure": {
            "facts": {
              "waymark-study": "attempted"
            },
            "xp": 2,
            "text": "The worn marks are inconclusive; you record the uncertainty instead."
          }
        },
        {
          "id": "prepare-kit",
          "label": "Prepare a camp repair kit",
          "skill": "craft",
          "locationId": "loc:camp",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "maxAttempts": 1,
          "success": {
            "facts": {
              "camp-kit": "success"
            },
            "xp": 10,
            "text": "You prepare a usable repair kit from the available materials."
          },
          "failure": {
            "facts": {
              "camp-kit": "attempted"
            },
            "xp": 2,
            "text": "You identify missing materials and stop before wasting more effort."
          }
        },
        {
          "id": "practice-ward",
          "label": "Practice a simple waylamp ward",
          "skill": "wardwork",
          "locationId": "loc:chapel",
          "dc": 12,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "maxAttempts": 1,
          "success": {
            "facts": {
              "ward-practice": "success"
            },
            "xp": 10,
            "text": "You complete a basic practice pattern under the public instructions."
          },
          "failure": {
            "facts": {
              "ward-practice": "attempted"
            },
            "xp": 2,
            "text": "The pattern fails to hold; you identify where the ink broke."
          }
        }
      ],
      "xpThresholds": [
        15,
        40,
        80,
        150
      ]
    },
    "content_rating": "general",
    "rpg_enabled": true,
    "playerSocial": {
      "ageYears": 25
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
      "entryLocationId": "loc:waystation",
      "travelLinks": [
        {
          "from": "loc:waystation",
          "to": "loc:guild"
        },
        {
          "from": "loc:guild",
          "to": "loc:waystation"
        },
        {
          "from": "loc:waystation",
          "to": "loc:inn"
        },
        {
          "from": "loc:inn",
          "to": "loc:waystation"
        },
        {
          "from": "loc:waystation",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:waystation"
        },
        {
          "from": "loc:waystation",
          "to": "loc:causeway"
        },
        {
          "from": "loc:causeway",
          "to": "loc:waystation"
        },
        {
          "from": "loc:causeway",
          "to": "loc:ford"
        },
        {
          "from": "loc:ford",
          "to": "loc:causeway"
        },
        {
          "from": "loc:causeway",
          "to": "loc:chapel"
        },
        {
          "from": "loc:chapel",
          "to": "loc:causeway"
        },
        {
          "from": "loc:ford",
          "to": "loc:marsh"
        },
        {
          "from": "loc:marsh",
          "to": "loc:ford"
        },
        {
          "from": "loc:marsh",
          "to": "loc:orchard"
        },
        {
          "from": "loc:orchard",
          "to": "loc:marsh"
        },
        {
          "from": "loc:chapel",
          "to": "loc:camp"
        },
        {
          "from": "loc:camp",
          "to": "loc:chapel"
        },
        {
          "from": "loc:camp",
          "to": "loc:orchard"
        },
        {
          "from": "loc:orchard",
          "to": "loc:camp"
        },
        {
          "from": "loc:guild",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:guild"
        }
      ]
    }
  }
}''';
