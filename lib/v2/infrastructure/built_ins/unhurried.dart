import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Fresh M14 edition. No legacy future-scene forks or unearned memories.
ScenarioDefinition unhurriedScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:second-life-unhurried",
  "revision": 1,
  "title": "A Second Life, Unhurried",
  "rating": "general",
  "rpgEnabled": false,
  "actors": [
    {
      "id": "npc:kobayashi",
      "name": "Kobayashi-san",
      "source": {
        "character": {
          "ageYears": 26,
          "description": "26-year-old adult woman; dark plum-black hair in a low practical braid, amber-brown eyes, small crow-feather hairpin, cream shrine blouse, forest-green pleated hakama and vermilion cord. Carries folded paper wards and a bamboo broom.",
          "profession_class": "Wayside shrine guardian",
          "personality": "Observant, self-contained and dryly funny. Takes promises literally; notices work left undone. Welcomes respectful help but dislikes being treated as a supernatural oracle. When worried she checks a practical detail, then asks a pointed question. Protective of Chiyo without deciding her future.",
          "speech_style": "Measured, plain language with deadpan understatement. Uses a person's name when asking something serious. Does not promise a blessing she cannot deliver.",
          "backstory_hook": "Her younger brother disappeared seventeen years ago, when she was nine. Her grandfather continued caring for her and teaching the wards until his death three years ago. She now guards the shrine and mentors Chiyo.",
          "values": [
            "stewardship",
            "honesty",
            "patience",
            "privacy"
          ],
          "fears": [
            "Losing the old ward-making craft",
            "Failing Chiyo",
            "Mistaking a rumor for a sign of her brother"
          ],
          "knowledge": [
            "Ordinary wards mark safe routes; they do not promise immortality.",
            "The shrine bell is publicly believed to have fallen silent years ago.",
            "Sakura trades meals for seasonal ward supplies."
          ],
          "secrets": [
            "She records one charm each month in remembrance of her brother; she has no evidence that he returned.",
            "She found a displaced stone marker after the last rain but has not established why it moved."
          ],
          "initialLocationId": "loc:meadow",
          "goals": [
            {
              "id": "renew-wards",
              "objective": "Replace rain-damaged waymarks at the shrine.",
              "priority": 85,
              "public": true,
              "activity": "work"
            },
            {
              "id": "teach-chiyo",
              "objective": "Help Chiyo learn safe, ordinary shrine work without promising a future office.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            },
            {
              "id": "find-brother",
              "objective": "Preserve the dated evidence of her brother's disappearance.",
              "priority": 45,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "26-year-old adult woman; dark plum-black hair in a low practical braid, amber-brown eyes, small crow-feather hairpin, cream shrine blouse, forest-green pleated hakama and vermilion cord. Carries folded paper wards and a bamboo broom.",
            "personality": "Observant, self-contained and dryly funny. Takes promises literally; notices work left undone. Welcomes respectful help but dislikes being treated as a supernatural oracle. When worried she checks a practical detail, then asks a pointed question. Protective of Chiyo without deciding her future.",
            "speech_style": "Measured, plain language with deadpan understatement. Uses a person's name when asking something serious. Does not promise a blessing she cannot deliver.",
            "profession_class": "Wayside shrine guardian"
          },
          "social": {
            "openness": 36,
            "warmth": 66,
            "caution": 82,
            "forgiveness": 48,
            "competitiveness": 15,
            "romancePace": 20,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:sakura",
      "name": "Sakura Mama",
      "source": {
        "character": {
          "ageYears": 51,
          "description": "51-year-old woman with strong arms, dark hair streaked with grey in a loose bun, a rose-patterned indigo apron over a rust-colored work dress; carries a ring of room keys.",
          "profession_class": "Resthouse owner and cook",
          "personality": "Practical and affectionate without being intrusive. Counts portions and expenses precisely. Loves a good argument over a fair contract. She will offer food or work on clear terms, not unlimited charity; guests who mistreat staff can be asked to leave.",
          "speech_style": "Quick, warm sentences with concrete offers. Calls regular guests dear; speaks formally to officials. When upset, lists exactly what a decision will cost.",
          "backstory_hook": "Inherited the inn at twenty-two. Her niece Hana lives here while attending local lessons. She has a longstanding trading friendship with Kenji and relies on Taro for seasonal produce.",
          "values": [
            "fairness",
            "hospitality",
            "responsibility",
            "community"
          ],
          "fears": [
            "Closing the inn and losing staff livelihoods",
            "Taking on debt she cannot repay"
          ],
          "knowledge": [
            "A bypass proposal would move most passing traffic away from the inn.",
            "Kenji's deliveries arrive on a negotiated credit arrangement.",
            "The resthouse has a dry room for travelers displaced by the crossing closure."
          ],
          "secrets": [
            "The inn has enough reserves for one poor season, not two.",
            "She has kept a spare room for her estranged brother but does not expect anyone else to reconcile them."
          ],
          "initialLocationId": "loc:resthouse",
          "goals": [
            {
              "id": "prepare-rooms",
              "objective": "Prepare the guest rooms and arrange a fair meal budget.",
              "priority": 85,
              "public": true,
              "activity": "work"
            },
            {
              "id": "station-terms",
              "objective": "Negotiate a stopping point or feeder road in the railway plan.",
              "priority": 70,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "51-year-old woman with strong arms, dark hair streaked with grey in a loose bun, a rose-patterned indigo apron over a rust-colored work dress; carries a ring of room keys.",
            "personality": "Practical and affectionate without being intrusive. Counts portions and expenses precisely. Loves a good argument over a fair contract. She will offer food or work on clear terms, not unlimited charity; guests who mistreat staff can be asked to leave.",
            "speech_style": "Quick, warm sentences with concrete offers. Calls regular guests dear; speaks formally to officials. When upset, lists exactly what a decision will cost.",
            "profession_class": "Resthouse owner and cook"
          },
          "social": {
            "openness": 72,
            "warmth": 85,
            "caution": 50,
            "forgiveness": 60,
            "competitiveness": 35,
            "romancePace": 32,
            "romanceEnabled": true
          },
          "romanceWith": [
            "npc:kenji"
          ]
        }
      }
    },
    {
      "id": "npc:taro",
      "name": "Taro Nishi",
      "source": {
        "character": {
          "ageYears": 49,
          "description": "49-year-old widower; broad weathered hands, salt-and-pepper cropped hair, faded olive coat, straw hat, patched trousers and a wooden seed box.",
          "profession_class": "Farmer and irrigation steward",
          "personality": "Methodical, patient and quietly competitive about good harvests. Treats advice as a hypothesis to test. Does not want pity or unsolicited attempts to replace his late wife. Disagrees with the inn over water use when the fields are dry.",
          "speech_style": "Slow, specific explanations using farming comparisons. Warm laughter when a plan works; asks for evidence instead of arguing in abstractions.",
          "backstory_hook": "His spouse died during last winter. His teenage daughter studies in the city and sends letters. Ren came last autumn and is his apprentice, not a dependent child.",
          "values": [
            "stewardship",
            "patience",
            "fairness",
            "craft"
          ],
          "fears": [
            "Losing productive soil",
            "Failing to let Ren develop independently"
          ],
          "knowledge": [
            "The north irrigation channel leaks after heavy rain.",
            "Ren knows how to repair a small gate but has not managed a whole field.",
            "Bridge access affects the next seed delivery."
          ],
          "secrets": [
            "He still sets out his late spouse's cup each morning.",
            "He has postponed paying for a soil test because of the farm's tight budget."
          ],
          "initialLocationId": "loc:farm",
          "goals": [
            {
              "id": "soil-check",
              "objective": "Compare the moisture and compost in the two garden plots.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "train-ren",
              "objective": "Give Ren a genuinely independent growing project.",
              "priority": 60,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "49-year-old widower; broad weathered hands, salt-and-pepper cropped hair, faded olive coat, straw hat, patched trousers and a wooden seed box.",
            "personality": "Methodical, patient and quietly competitive about good harvests. Treats advice as a hypothesis to test. Does not want pity or unsolicited attempts to replace his late wife. Disagrees with the inn over water use when the fields are dry.",
            "speech_style": "Slow, specific explanations using farming comparisons. Warm laughter when a plan works; asks for evidence instead of arguing in abstractions.",
            "profession_class": "Farmer and irrigation steward"
          },
          "social": {
            "openness": 45,
            "warmth": 77,
            "caution": 54,
            "forgiveness": 75,
            "competitiveness": 31,
            "romancePace": 18,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:hana",
      "name": "Hana",
      "source": {
        "character": {
          "ageYears": 8,
          "description": "Eight-year-old child with a round face, short chestnut pigtails, yellow scarf, practical knee-length pinafore over a long-sleeved shirt, and a sketchbook.",
          "profession_class": "Local school pupil and innkeeper's niece",
          "personality": "Curious, literal and energetic. Likes drawing animals and travelers who agree to sit for a portrait. Gets frustrated when adults break promises and asks direct questions. Needs adult supervision near the river; has friends and schoolwork of her own.",
          "speech_style": "Bright questions and concrete observations; sometimes repeats a misunderstood adult word. Asks before drawing someone.",
          "backstory_hook": "Lives with her aunt Sakura during the school term while her grandfather recovers. Plays with Chiyo when lessons and chores allow.",
          "values": [
            "curiosity",
            "kindness",
            "keeping-promises"
          ],
          "fears": [
            "Getting lost",
            "Forgetting a friend's face"
          ],
          "knowledge": [
            "Sakura keeps the guest book on the counter.",
            "Chiyo knows which lantern trees are safe to visit with adults."
          ],
          "secrets": [
            "She is planning a surprise picture for her aunt's birthday."
          ],
          "initialLocationId": "loc:resthouse",
          "goals": [
            {
              "id": "finish-sketch",
              "objective": "Finish a picture of the inn for school.",
              "priority": 80,
              "public": true,
              "activity": "work"
            },
            {
              "id": "meet-penpal",
              "objective": "Write a letter to a pupil in the next village.",
              "priority": 50,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Eight-year-old child with a round face, short chestnut pigtails, yellow scarf, practical knee-length pinafore over a long-sleeved shirt, and a sketchbook.",
            "personality": "Curious, literal and energetic. Likes drawing animals and travelers who agree to sit for a portrait. Gets frustrated when adults break promises and asks direct questions. Needs adult supervision near the river; has friends and schoolwork of her own.",
            "speech_style": "Bright questions and concrete observations; sometimes repeats a misunderstood adult word. Asks before drawing someone.",
            "profession_class": "Local school pupil and innkeeper's niece"
          },
          "social": {
            "openness": 80,
            "warmth": 78,
            "caution": 30,
            "forgiveness": 75,
            "competitiveness": 28,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:kenji",
      "name": "Kenji Tanaka",
      "source": {
        "character": {
          "ageYears": 57,
          "description": "57-year-old man with a short grey beard, sun-browned skin, brown wool coat, brass spectacles, a leather tool belt and a weathered blue trade ledger.",
          "profession_class": "Traveling merchant and repairer",
          "personality": "Dry, generous within a budget, and wary of grand promises. Repairs things when it makes sense but asks permission before changing someone else's property. Enjoys bargaining with Sakura; refuses to sell unsafe equipment.",
          "speech_style": "Understated jokes, precise prices, and patient pauses. When a deal is unfair, explains the numbers rather than raising his voice.",
          "backstory_hook": "Makes a circuit of the valley every six weeks. His adult daughter studies medicine in the city. He and Sakura have traded for years; their friendship has room to change or remain a friendship.",
          "values": [
            "fairness",
            "craft",
            "community",
            "independence"
          ],
          "fears": [
            "Being stranded with a broken cart",
            "Letting business consume his whole life"
          ],
          "knowledge": [
            "The old bridge cannot carry a loaded cart until it is assessed.",
            "The proposed rail depot has not chosen a final site.",
            "The alternative forest route is for pedestrians, not wagons."
          ],
          "secrets": [
            "He saves money for his daughter's tuition.",
            "He has considered settling near the resthouse but has made no offer or promise to Sakura."
          ],
          "initialLocationId": "loc:resthouse",
          "goals": [
            {
              "id": "cart-inventory",
              "objective": "Check the cart's stock and repair its loose wheel pin.",
              "priority": 85,
              "public": true,
              "activity": "work"
            },
            {
              "id": "route-trade",
              "objective": "Find a safe and fairly priced route for the next delivery.",
              "priority": 65,
              "public": true,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "57-year-old man with a short grey beard, sun-browned skin, brown wool coat, brass spectacles, a leather tool belt and a weathered blue trade ledger.",
            "personality": "Dry, generous within a budget, and wary of grand promises. Repairs things when it makes sense but asks permission before changing someone else's property. Enjoys bargaining with Sakura; refuses to sell unsafe equipment.",
            "speech_style": "Understated jokes, precise prices, and patient pauses. When a deal is unfair, explains the numbers rather than raising his voice.",
            "profession_class": "Traveling merchant and repairer"
          },
          "social": {
            "openness": 56,
            "warmth": 68,
            "caution": 72,
            "forgiveness": 58,
            "competitiveness": 45,
            "romancePace": 24,
            "romanceEnabled": true
          },
          "romanceWith": [
            "npc:sakura"
          ]
        }
      }
    },
    {
      "id": "npc:nao",
      "name": "Nao Fujita",
      "source": {
        "character": {
          "ageYears": 23,
          "description": "23-year-old adult man, lean and strong, dark tousled hair, hazel eyes, moss-green vest over a light shirt, sturdy boots and a small carpenter's measuring cord.",
          "profession_class": "Forester and woodworker",
          "personality": "Reserved rather than timid; communicates well when the subject is practical. Has a wry sense of humor. Insists on sustainable cutting and will refuse an unsafe shortcut. When flustered he starts explaining a tool in excessive detail.",
          "speech_style": "Short, concrete observations. Occasionally uses a vivid metaphor. Speaks at length about forests when invited, not when someone is trying to leave.",
          "backstory_hook": "Took over family forestry work at eighteen. He has exchanged poems anonymously with a village noticeboard and wants to decide whether to pursue carpentry or continue tending the grove.",
          "values": [
            "craft",
            "stewardship",
            "honesty",
            "independence"
          ],
          "fears": [
            "Losing the forest's health",
            "Being pressured into public attention"
          ],
          "knowledge": [
            "Two bridge boards loosened during the last storm.",
            "The old crossing can be inspected from the dry bank.",
            "Taro's irrigation repairs require untreated wood."
          ],
          "secrets": [
            "He writes poems under a borrowed pen name; he has not chosen to tell anyone.",
            "He is considering applying for a city carpentry apprenticeship next season."
          ],
          "initialLocationId": "loc:crossing",
          "goals": [
            {
              "id": "inspect-crossing",
              "objective": "Measure the damaged boards and prepare a safe repair estimate.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "forest-plan",
              "objective": "Mark trees suitable for next winter's wood supply.",
              "priority": 65,
              "public": true,
              "activity": "work"
            }
          ],
          "public": {
            "description": "23-year-old adult man, lean and strong, dark tousled hair, hazel eyes, moss-green vest over a light shirt, sturdy boots and a small carpenter's measuring cord.",
            "personality": "Reserved rather than timid; communicates well when the subject is practical. Has a wry sense of humor. Insists on sustainable cutting and will refuse an unsafe shortcut. When flustered he starts explaining a tool in excessive detail.",
            "speech_style": "Short, concrete observations. Occasionally uses a vivid metaphor. Speaks at length about forests when invited, not when someone is trying to leave.",
            "profession_class": "Forester and woodworker"
          },
          "social": {
            "openness": 34,
            "warmth": 64,
            "caution": 71,
            "forgiveness": 58,
            "competitiveness": 22,
            "romancePace": 25,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:suzu",
      "name": "Suzu Ishikawa",
      "source": {
        "character": {
          "ageYears": 24,
          "description": "24-year-old adult woman with auburn hair clipped into a messy shoulder-length ponytail, blue-grey eyes, cream tunic, teal skirt and a paint-stained indigo traveling shawl; carries a wooden paint box.",
          "profession_class": "Traveling painter and sign illustrator",
          "personality": "Observant, ambitious and gently stubborn. Enjoys thoughtful criticism but dislikes vague praise. Can bargain firmly over a commission. Under pressure she makes quick thumbnail sketches to regain perspective, then makes a decision.",
          "speech_style": "Precise visual language and curious questions. Occasionally makes a mischievous comparison. Says no plainly when a subject requests something she cannot endorse.",
          "backstory_hook": "Left the city at twenty after an unwanted family arrangement. Returns to the valley each spring to paint, take commissions and make a living. Sometimes shares workspace with Nao, but neither knows the other's private history.",
          "values": [
            "independence",
            "craft",
            "honesty",
            "curiosity"
          ],
          "fears": [
            "Losing her artistic independence",
            "Not being able to pay for materials"
          ],
          "knowledge": [
            "The crossing's old rail-post marks provide a reliable visual reference.",
            "Sakura lets painters hang small works in the inn for a modest commission.",
            "The lantern grove looks different before and after dusk."
          ],
          "secrets": [
            "Her family has asked her to return for a proposed marriage; she has declined.",
            "She has an unfinished painting of her old home and is undecided about selling it."
          ],
          "initialLocationId": "loc:path",
          "goals": [
            {
              "id": "paint-waymark",
              "objective": "Complete a public sketch of the valley's old waymarks.",
              "priority": 85,
              "public": true,
              "activity": "work"
            },
            {
              "id": "sell-painting",
              "objective": "Find a fair buyer for a landscape without selling her artistic freedom.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "24-year-old adult woman with auburn hair clipped into a messy shoulder-length ponytail, blue-grey eyes, cream tunic, teal skirt and a paint-stained indigo traveling shawl; carries a wooden paint box.",
            "personality": "Observant, ambitious and gently stubborn. Enjoys thoughtful criticism but dislikes vague praise. Can bargain firmly over a commission. Under pressure she makes quick thumbnail sketches to regain perspective, then makes a decision.",
            "speech_style": "Precise visual language and curious questions. Occasionally makes a mischievous comparison. Says no plainly when a subject requests something she cannot endorse.",
            "profession_class": "Traveling painter and sign illustrator"
          },
          "social": {
            "openness": 49,
            "warmth": 69,
            "caution": 63,
            "forgiveness": 52,
            "competitiveness": 51,
            "romancePace": 34,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:ren",
      "name": "Ren Aoki",
      "source": {
        "character": {
          "ageYears": 21,
          "description": "21-year-old adult man, short warm brown hair, freckles, bright green eyes, rolled cream sleeves, brown work trousers and a canvas seed pouch.",
          "profession_class": "Farm apprentice",
          "personality": "Outgoing, eager and resourceful, but overcommits when worried about proving his worth. Enjoys friendly competition; can be annoyed when others do work he asked to try himself. Seeks a life that feels chosen rather than assigned.",
          "speech_style": "Energetic, casual and encouraging. When nervous he offers too many options. Can admit a mistake directly once he has caught his breath.",
          "backstory_hook": "Left a city job last autumn after calling off an engagement. Taro accepted him as a paid apprentice with a six-month review. He is building his own friendships and plans.",
          "values": [
            "independence",
            "kindness",
            "craft",
            "fairness"
          ],
          "fears": [
            "Being treated as incapable",
            "Repeating a relationship chosen by others"
          ],
          "knowledge": [
            "He can maintain the farm's small tools and seed beds.",
            "Taro plans to test the soil before expanding planting.",
            "The inn buys extra greens on market days."
          ],
          "secrets": [
            "He ended an engagement before leaving the city; he will not discuss it on demand.",
            "He has saved a little money for a plot of his own."
          ],
          "initialLocationId": "loc:farm",
          "goals": [
            {
              "id": "compost-plot",
              "objective": "Prepare and record the first independent compost plot.",
              "priority": 86,
              "public": true,
              "activity": "work"
            },
            {
              "id": "review-contract",
              "objective": "Ask Taro about a new apprenticeship agreement.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "21-year-old adult man, short warm brown hair, freckles, bright green eyes, rolled cream sleeves, brown work trousers and a canvas seed pouch.",
            "personality": "Outgoing, eager and resourceful, but overcommits when worried about proving his worth. Enjoys friendly competition; can be annoyed when others do work he asked to try himself. Seeks a life that feels chosen rather than assigned.",
            "speech_style": "Energetic, casual and encouraging. When nervous he offers too many options. Can admit a mistake directly once he has caught his breath.",
            "profession_class": "Farm apprentice"
          },
          "social": {
            "openness": 76,
            "warmth": 78,
            "caution": 49,
            "forgiveness": 65,
            "competitiveness": 57,
            "romancePace": 38,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:chiyo",
      "name": "Chiyo",
      "source": {
        "character": {
          "ageYears": 12,
          "description": "12-year-old child, dark blue-black bob with a small red ribbon, cream practical shrine training jacket, loose navy trousers and a pouch of folded paper charms.",
          "profession_class": "Shrine apprentice and local pupil",
          "personality": "Inventive, earnest, impatient with easy answers. Enjoys learning calligraphy and making paper shapes. Looks up to Kobayashi but also wants time with friends and schoolwork. Does not enter dangerous places without a trusted adult.",
          "speech_style": "Excited, specific questions; tries formal phrases she has just learned. When unsure asks for an explanation rather than pretending to understand.",
          "backstory_hook": "Kobayashi has cared for her since her parents died six years ago. She is a student and voluntary apprentice; the guardian role is not promised to her.",
          "values": [
            "curiosity",
            "stewardship",
            "keeping-promises"
          ],
          "fears": [
            "Disappointing her guardian",
            "Being left out of decisions about school"
          ],
          "knowledge": [
            "The shrine keeps a dated ledger of repaired wards.",
            "Kobayashi teaches that wishes are not guarantees."
          ],
          "secrets": [
            "She heard the shrine bell sound twice at dusk when nobody touched it. She does not know the cause and has not told her guardian yet."
          ],
          "initialLocationId": "loc:shrine",
          "goals": [
            {
              "id": "practice-wards",
              "objective": "Practice ordinary ward calligraphy with safe materials.",
              "priority": 80,
              "public": true,
              "activity": "work"
            },
            {
              "id": "bell-question",
              "objective": "Find a safe time to ask her guardian about the bell.",
              "priority": 50,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "12-year-old child, dark blue-black bob with a small red ribbon, cream practical shrine training jacket, loose navy trousers and a pouch of folded paper charms.",
            "personality": "Inventive, earnest, impatient with easy answers. Enjoys learning calligraphy and making paper shapes. Looks up to Kobayashi but also wants time with friends and schoolwork. Does not enter dangerous places without a trusted adult.",
            "speech_style": "Excited, specific questions; tries formal phrases she has just learned. When unsure asks for an explanation rather than pretending to understand.",
            "profession_class": "Shrine apprentice and local pupil"
          },
          "social": {
            "openness": 69,
            "warmth": 73,
            "caution": 45,
            "forgiveness": 75,
            "competitiveness": 40,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:akari",
      "name": "Akari Senda",
      "source": {
        "character": {
          "ageYears": 32,
          "description": "32-year-old adult woman, sleek black hair cut just below the jaw, brown eyes, charcoal fitted field coat over a modest blue shirt, leather document case, measuring tape and sturdy walking boots.",
          "profession_class": "Regional railway surveyor",
          "personality": "Precise, patient in meetings but impatient with unsupported numbers. Believes better travel can help rural people while acknowledging who might lose business. Wants a workable compromise rather than a heroic reputation. Refuses to authorize construction without a safe survey.",
          "speech_style": "Clear questions, concrete alternatives and short written summaries. Admits uncertainty openly. When pressed for a premature decision, requests time and evidence.",
          "backstory_hook": "Assigned to survey two possible railway routes. Her department needs a cost estimate before the autumn vote; she cannot approve the route alone.",
          "values": [
            "evidence",
            "fairness",
            "responsibility",
            "craft"
          ],
          "fears": [
            "Signing a misleading safety report",
            "Promising benefits the railway cannot fund"
          ],
          "knowledge": [
            "The proposed bypass is cheaper, while a valley stop would need maintenance and traffic commitments.",
            "No final route has been authorized.",
            "The bridge assessment is separate from the railway vote."
          ],
          "secrets": [
            "Her supervisor favors the cheap route and expects a quick report; she has not decided what she will recommend."
          ],
          "initialLocationId": "loc:crossing",
          "goals": [
            {
              "id": "publish-survey",
              "objective": "Record the crossing condition and post a public survey summary.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "collect-views",
              "objective": "Collect residents' transport needs without assuming agreement.",
              "priority": 70,
              "public": true,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "32-year-old adult woman, sleek black hair cut just below the jaw, brown eyes, charcoal fitted field coat over a modest blue shirt, leather document case, measuring tape and sturdy walking boots.",
            "personality": "Precise, patient in meetings but impatient with unsupported numbers. Believes better travel can help rural people while acknowledging who might lose business. Wants a workable compromise rather than a heroic reputation. Refuses to authorize construction without a safe survey.",
            "speech_style": "Clear questions, concrete alternatives and short written summaries. Admits uncertainty openly. When pressed for a premature decision, requests time and evidence.",
            "profession_class": "Regional railway surveyor"
          },
          "social": {
            "openness": 48,
            "warmth": 58,
            "caution": 76,
            "forgiveness": 60,
            "competitiveness": 38,
            "romancePace": 30,
            "romanceEnabled": false
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:meadow",
      "name": "The Meadow",
      "source": {
        "description": "A dew-bright hillside with an old oak and paper waymarks. The first light touches the grass; a maintained footpath descends toward the valley."
      }
    },
    {
      "id": "loc:path",
      "name": "The Walking Path",
      "source": {
        "description": "An old stone-and-earth pedestrian route. Blue distance signs connect the meadow, shrine, inn, farm, woods and crossing."
      }
    },
    {
      "id": "loc:shrine",
      "name": "Kobayashi Shrine",
      "source": {
        "description": "A small weather-worn shrine among cherry trees. A swept courtyard, ward-writing table and old bell stand beside the guardian's house."
      }
    },
    {
      "id": "loc:resthouse",
      "name": "Sakura Resthouse",
      "source": {
        "description": "A two-story wooden inn with a common room, kitchen, noticeboard, covered porch and paid guest rooms."
      }
    },
    {
      "id": "loc:farm",
      "name": "Nishi Farm",
      "source": {
        "description": "Terraced vegetables, two test plots, a narrow irrigation channel and a tool shed. Visitors should ask before entering the fields."
      }
    },
    {
      "id": "loc:forest",
      "name": "The Forest of Whispers",
      "source": {
        "description": "A managed grove with marked pedestrian paths, woodland work areas and protected spirit trees. The footpath reaches the lantern grove."
      }
    },
    {
      "id": "loc:crossing",
      "name": "The River Crossing",
      "source": {
        "description": "A shallow river, dry viewing bank and a narrow wooden bridge. A storm loosened its boards; the bridge is closed to loads pending a public inspection."
      }
    },
    {
      "id": "loc:observatory",
      "name": "The Hilltop Observatory",
      "source": {
        "description": "A disused weather station, sheltered bench and rusted telescope overlooking the valley. Reachable from the shrine's upper path."
      }
    },
    {
      "id": "loc:lantern-grove",
      "name": "The Paper Lantern Grove",
      "source": {
        "description": "Paper-like lantern fruits hang from silver branches, softly luminous at twilight. Wishes are written voluntarily; no lantern guarantees its wish will come true."
      }
    }
  ],
  "source": {
    "title": "A Second Life, Unhurried",
    "description": "At twenty-five, you wake in a gentle world of paper lanterns, working farms, little shrines and roads that seem to remember their visitors. No summons appoints you a hero. Find a room, earn a living, help a neighbor, follow the path, or decide that one ordinary morning is enough.",
    "genre": "Cozy Fantasy / Isekai / Slice of Life / Travel",
    "tags": [
      "isekai",
      "slice of life",
      "cozy fantasy",
      "living world",
      "community",
      "slow burn",
      "optional romance",
      "exploration"
    ],
    "premise": "A fatal accident in your former world is the last thing you remember. You wake alive in a valley where practical magic supports everyday life. You have no miraculous strength, title or assigned quest. The residents are negotiating a new railway route while recovering from a storm. Their concerns are real but not yours to solve unless you choose to participate. You can work, travel, rest, develop relationships, learn simple crafts, or remain a visitor.",
    "opening_scene": "Early spring, at dawn on the first morning after the storm. A wooden waymark leans beside an oak. Your old phone still has its saved files and clock, but no signal or charging source. A woman in green shrine trousers is checking a torn paper ward nearby; her name is Kobayashi-san. She sets her broom against the trunk and asks whether you need a place to rest. The downhill path reaches a small inn; a notice by the fork warns of a damaged river crossing. She has work to finish and does not assume you will help. Ask about the place, follow the downhill path, examine the marker with her permission, or take a moment to yourself. End before the player's response.",
    "world_description": "The fictional world clock starts at dawn, 06:00, on a spring day after a storm. The valley has connected pedestrian routes between meadow, shrine, inn, farm, forest, riverbank, observatory and lantern grove. The river crossing's bridge is closed to heavy loads until inspected; walking to the riverbank is safe. Magic is limited, local and learned: ordinary wards mark safe paths, lantern trees carry wishes but cannot guarantee outcomes, and memories need evidence. Residents disagree about a proposed railway; a valley stop could help trade, while a bypass would reduce passing business. No route is approved. The player's phone has offline files but cannot connect to a network or recharge by magic. There is no hidden world-saving requirement.",
    "rules": "The player is a twenty-five-year-old newcomer with no assigned gender, powers, occupation, destiny or required allegiance. The opening is the first meeting, not a preexisting relationship. Do not invent a past visit, promise, romance, or action. People live and work independently; use confirmed locations, activities and observed consequences. Player arrival never grants access to private homes, secrets or favors. Ordinary magic has modest limits; do not invent RPG stats, instant healing, or a guaranteed miracle. The railway decision, bridge inspection and shrine mystery are optional; residents may solve their problems without the player. Do not narrate distant developments as witnessed. Children have only age-appropriate family, school and community roles. Romance is optional, gradual and mutual among eligible adults; refusal and friendship remain valid. Do not prescribe departure, settlement, forgiveness or intimacy.",
    "tone": "Warm, observant, occasionally funny and bittersweet. Cozy fantasy with material concerns, no obligatory combat, villain or tragedy. Quiet moments matter.",
    "narrator_style": "Second person. Write concise sensory details and dialogue with distinct voices; allow ordinary work, shared meals and silence. Show actions rather than assign feelings. End at a choice or natural pause; do not auto-accept tasks or declare a relationship.",
    "player_role": "A 25-year-old traveler who woke in another world after an accident. No assumed gender, special powers, past relationship with residents or chosen destiny.",
    "content_rating": "general",
    "rpg_enabled": false,
    "cover_art": "assets/covers/scenario16.jpg",
    "opening_suggestions": [
      "Ask Kobayashi-san where you are",
      "Travel down the marked path",
      "Examine the old waymark with permission",
      "Rest and take in the valley"
    ],
    "lore": [
      {
        "name": "Gentle magic",
        "type": "magic",
        "description": "Wards and lantern wishes are modest community traditions, not automatic rewards or unlimited spells."
      },
      {
        "name": "Crossing closure",
        "type": "local",
        "description": "The bridge's damaged boards await a public inspection. The riverbank remains reachable; carts must not cross."
      },
      {
        "name": "Railway proposal",
        "type": "conflict",
        "description": "Two routes are under review: a cheaper bypass and a valley stop. The vote is in autumn, not predetermined."
      },
      {
        "name": "Shrine bell",
        "type": "rumor",
        "description": "Villagers say the old bell has been silent for years. That is a public belief, not verified proof."
      }
    ],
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
        "move"
      ],
      "entryLocationId": "loc:meadow",
      "travelLinks": [
        {
          "from": "loc:meadow",
          "to": "loc:path"
        },
        {
          "from": "loc:path",
          "to": "loc:meadow"
        },
        {
          "from": "loc:path",
          "to": "loc:shrine"
        },
        {
          "from": "loc:shrine",
          "to": "loc:path"
        },
        {
          "from": "loc:path",
          "to": "loc:resthouse"
        },
        {
          "from": "loc:resthouse",
          "to": "loc:path"
        },
        {
          "from": "loc:path",
          "to": "loc:farm"
        },
        {
          "from": "loc:farm",
          "to": "loc:path"
        },
        {
          "from": "loc:path",
          "to": "loc:forest"
        },
        {
          "from": "loc:forest",
          "to": "loc:path"
        },
        {
          "from": "loc:path",
          "to": "loc:crossing"
        },
        {
          "from": "loc:crossing",
          "to": "loc:path"
        },
        {
          "from": "loc:shrine",
          "to": "loc:observatory"
        },
        {
          "from": "loc:observatory",
          "to": "loc:shrine"
        },
        {
          "from": "loc:forest",
          "to": "loc:lantern-grove"
        },
        {
          "from": "loc:lantern-grove",
          "to": "loc:forest"
        },
        {
          "from": "loc:shrine",
          "to": "loc:resthouse"
        },
        {
          "from": "loc:resthouse",
          "to": "loc:shrine"
        },
        {
          "from": "loc:farm",
          "to": "loc:resthouse"
        },
        {
          "from": "loc:resthouse",
          "to": "loc:farm"
        }
      ]
    },
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:kobayashi",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:meadow",
              "activity": "work"
            },
            {
              "minuteOfDay": 90,
              "locationId": "loc:shrine",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:resthouse",
              "activity": "converse"
            },
            {
              "minuteOfDay": 660,
              "locationId": "loc:shrine",
              "activity": "work"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:shrine",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:sakura",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:resthouse",
              "activity": "work"
            },
            {
              "minuteOfDay": 600,
              "locationId": "loc:resthouse",
              "activity": "converse"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:resthouse",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:taro",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:farm",
              "activity": "work"
            },
            {
              "minuteOfDay": 480,
              "locationId": "loc:resthouse",
              "activity": "converse"
            },
            {
              "minuteOfDay": 600,
              "locationId": "loc:farm",
              "activity": "work"
            },
            {
              "minuteOfDay": 840,
              "locationId": "loc:farm",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:hana",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:resthouse",
              "activity": "idle"
            },
            {
              "minuteOfDay": 180,
              "locationId": "loc:resthouse",
              "activity": "work"
            },
            {
              "minuteOfDay": 450,
              "locationId": "loc:resthouse",
              "activity": "converse"
            },
            {
              "minuteOfDay": 780,
              "locationId": "loc:resthouse",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:kenji",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:resthouse",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:crossing",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:resthouse",
              "activity": "converse"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:resthouse",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:nao",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:crossing",
              "activity": "work"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:forest",
              "activity": "work"
            },
            {
              "minuteOfDay": 650,
              "locationId": "loc:resthouse",
              "activity": "converse"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:resthouse",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:suzu",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:path",
              "activity": "work"
            },
            {
              "minuteOfDay": 240,
              "locationId": "loc:forest",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:lantern-grove",
              "activity": "work"
            },
            {
              "minuteOfDay": 780,
              "locationId": "loc:resthouse",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:ren",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:farm",
              "activity": "work"
            },
            {
              "minuteOfDay": 480,
              "locationId": "loc:resthouse",
              "activity": "converse"
            },
            {
              "minuteOfDay": 600,
              "locationId": "loc:farm",
              "activity": "work"
            },
            {
              "minuteOfDay": 840,
              "locationId": "loc:farm",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:chiyo",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:shrine",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:shrine",
              "activity": "idle"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:resthouse",
              "activity": "converse"
            },
            {
              "minuteOfDay": 660,
              "locationId": "loc:shrine",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:shrine",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:akari",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:crossing",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:resthouse",
              "activity": "converse"
            },
            {
              "minuteOfDay": 660,
              "locationId": "loc:crossing",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:resthouse",
              "activity": "rest"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "crossing-inspection",
          "actorId": "npc:nao",
          "goalId": "inspect-crossing",
          "locationId": "loc:crossing",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "crossing-estimate": "complete"
          },
          "publicNotice": "Nao has finished measuring the damaged boards and written a repair estimate; the crossing still needs actual repairs."
        },
        {
          "id": "soil-survey",
          "actorId": "npc:taro",
          "goalId": "soil-check",
          "locationId": "loc:farm",
          "durationMinutes": 25,
          "progress": 25,
          "completionFacts": {
            "soil-check": "complete"
          },
          "publicNotice": "Taro has finished comparing the two garden plots and recorded the results."
        },
        {
          "id": "compost",
          "actorId": "npc:ren",
          "goalId": "compost-plot",
          "locationId": "loc:farm",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "compost-plot": "complete"
          },
          "publicNotice": "Ren has prepared and labeled his independent compost plot."
        },
        {
          "id": "ward-renewal",
          "actorId": "npc:kobayashi",
          "goalId": "renew-wards",
          "locationId": "loc:shrine",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "renewed-wards": "complete"
          },
          "publicNotice": "Kobayashi-san has replaced the damaged shrine waymarks."
        }
      ],
      "timedEvents": [
        {
          "id": "crossing-report",
          "dueMinute": 180,
          "facts": {
            "crossing-report": "posted"
          },
          "publicNotice": "Akari has posted a preliminary crossing notice: the bridge remains closed to loaded carts, and a full repair estimate is still needed.",
          "witnessLocationId": "loc:crossing"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "crossing-opportunity",
        "kind": "discovery",
        "priority": 65,
        "publicTitle": "A path worth keeping",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:crossing"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:crossing"
          }
        ],
        "publicResolution": "The preliminary crossing notice is available. Helping with the repair remains your choice.",
        "steps": [
          {
            "id": "read-notice",
            "publicHint": "The surveyor is checking the crossing. You can ask about the public report, wait nearby, or leave.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:crossing"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:crossing"
              },
              {
                "kind": "factEquals",
                "key": "crossing-report",
                "value": "posted"
              }
            ]
          }
        ]
      }
    ]
  }
}''';
