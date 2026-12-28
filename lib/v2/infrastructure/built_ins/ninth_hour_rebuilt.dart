import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Three authored nightly changes and a bounded evidence-preservation mystery.
ScenarioDefinition ninthHourRebuiltScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:ninth-hour-rebuilt",
  "revision": 1,
  "title": "The Ninth Hour",
  "rating": "mature",
  "rpgEnabled": true,
  "actors": [
    {
      "id": "npc:elise",
      "name": "Elise Maren",
      "source": {
        "character": {
          "ageYears": 24,
          "description": "Adult woman with long chestnut hair, amber eyes, cream blouse, dark green cardigan, long charcoal skirt, brass archive key and a weathered notebook.",
          "profession_class": "Old Library archivist / Memory Keeper",
          "personality": "Quietly curious, compassionate and exacting. Wants testimony preserved without making every uncertain recollection a fact. Enjoys book repairs and dry jokes. Can hoard responsibility and distrust an enthusiastic stranger.",
          "speech_style": "Soft, precise questions; cites a page or date. Corrects herself openly when a record contradicts her.",
          "backstory_hook": "Has worked at the library for five years. Noticed the first remembered discrepancy during an ordinary inventory and began an independent journal.",
          "values": [
            "evidence",
            "privacy",
            "stewardship"
          ],
          "fears": [
            "A witness losing a meaningful memory",
            "Private journals becoming public gossip"
          ],
          "knowledge": [
            "The library's public duplicate register predates the current change.",
            "A protected paper record can disagree with the revised city without proving which version came first."
          ],
          "secrets": [
            "She retains a journal entry describing a different library facade. She is considering an independent preservation project rather than trusting Leon's proposed reversal."
          ],
          "initialLocationId": "loc:library",
          "goals": [
            {
              "id": "index",
              "objective": "Index the permitted duplicate register.",
              "priority": 88,
              "activity": "work",
              "public": true
            },
            {
              "id": "preserve",
              "objective": "Seek consent to preserve witnesses' written accounts.",
              "priority": 70,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with long chestnut hair, amber eyes, cream blouse, dark green cardigan, long charcoal skirt, brass archive key and a weathered notebook.",
            "profession_class": "Old Library archivist / Memory Keeper",
            "personality": "Quietly curious, compassionate and exacting. Wants testimony preserved without making every uncertain recollection a fact. Enjoys book repairs and dry jokes. Can hoard responsibility and distrust an enthusiastic stranger.",
            "speech_style": "Soft, precise questions; cites a page or date. Corrects herself openly when a record contradicts her."
          },
          "social": {
            "openness": 38,
            "warmth": 72,
            "caution": 84,
            "forgiveness": 67,
            "competitiveness": 25,
            "romancePace": 26,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:leon",
      "name": "Leon Varrick",
      "source": {
        "character": {
          "ageYears": 27,
          "description": "Adult man with wavy dark hair, grey eyes, long navy raincoat, tan scarf and a worn mechanical watch.",
          "profession_class": "Independent investigator / Experienced Keeper",
          "personality": "Charming, resourceful and impatient with passive observation. Has survived many remembered changes, which makes him overconfident about patterns. Wants to test a limited reversal, but will listen to credible objections.",
          "speech_style": "Conversational challenges, quick wit, clear caveats when pressed for evidence.",
          "backstory_hook": "Has investigated changes for several years. Once shared records with Elise before disagreeing about whether to intervene.",
          "values": [
            "independence",
            "evidence",
            "achievement"
          ],
          "fears": [
            "A cherished past being unrecoverable",
            "His intervention changing someone else's life"
          ],
          "knowledge": [
            "The archive network responds to certain recorded anchors, not wishes.",
            "His own count of remembered transitions cannot independently establish their frequency."
          ],
          "secrets": [
            "He tried an unverified local adjustment before the opening and may have caused a record discrepancy. He has not admitted this to Elise."
          ],
          "initialLocationId": "loc:station",
          "goals": [
            {
              "id": "route-notes",
              "objective": "Compare the old station's published route identifiers.",
              "priority": 91,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "limited-test",
              "objective": "Propose a documented local restoration experiment.",
              "priority": 73,
              "activity": "pursueGoal",
              "public": false
            }
          ],
          "public": {
            "description": "Adult man with wavy dark hair, grey eyes, long navy raincoat, tan scarf and a worn mechanical watch.",
            "profession_class": "Independent investigator / Experienced Keeper",
            "personality": "Charming, resourceful and impatient with passive observation. Has survived many remembered changes, which makes him overconfident about patterns. Wants to test a limited reversal, but will listen to credible objections.",
            "speech_style": "Conversational challenges, quick wit, clear caveats when pressed for evidence."
          },
          "social": {
            "openness": 72,
            "warmth": 52,
            "caution": 73,
            "forgiveness": 46,
            "competitiveness": 75,
            "romancePace": 34,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:mira",
      "name": "Mira Sol",
      "source": {
        "character": {
          "ageYears": 22,
          "description": "Adult woman with short silver-dyed hair, lilac-grey eyes, oversized lavender jacket, dark jeans and a sketchbook covered in geometric stickers.",
          "profession_class": "University design student / Witness",
          "personality": "Playful, perceptive and imaginative. Makes illustrations of contradictory memories instead of insisting on one history. Can use humor to avoid admitting distress; wants her education and ordinary friendships to continue.",
          "speech_style": "Bright comparisons and direct questions. Admits that a vivid recollection may be wrong.",
          "backstory_hook": "Has three incompatible recollections of her childhood address, all of which feel real. Studies visual design and shares a studio class with Noah.",
          "values": [
            "creativity",
            "kindness",
            "autonomy"
          ],
          "fears": [
            "Someone choosing which memories she is allowed to keep",
            "Losing her current home"
          ],
          "knowledge": [
            "Drawings made before a transition sometimes retain their earlier details.",
            "A changed address does not imply that every person in the earlier version died."
          ],
          "secrets": [
            "She has a drawing of a childhood house which matches a demolished address in the municipal archive. She wants to consult the record before disclosing it."
          ],
          "initialLocationId": "loc:university",
          "goals": [
            {
              "id": "sketch",
              "objective": "Catalogue her permitted sketches against current public images.",
              "priority": 88,
              "activity": "work",
              "public": true
            },
            {
              "id": "study",
              "objective": "Finish an independent portfolio without abandoning ordinary life.",
              "priority": 66,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with short silver-dyed hair, lilac-grey eyes, oversized lavender jacket, dark jeans and a sketchbook covered in geometric stickers.",
            "profession_class": "University design student / Witness",
            "personality": "Playful, perceptive and imaginative. Makes illustrations of contradictory memories instead of insisting on one history. Can use humor to avoid admitting distress; wants her education and ordinary friendships to continue.",
            "speech_style": "Bright comparisons and direct questions. Admits that a vivid recollection may be wrong."
          },
          "social": {
            "openness": 79,
            "warmth": 78,
            "caution": 54,
            "forgiveness": 72,
            "competitiveness": 32,
            "romancePace": 39,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:noah",
      "name": "Noah Vale",
      "source": {
        "character": {
          "ageYears": 23,
          "description": "Adult man with tousled dark-brown hair, hazel eyes, faded blue hoodie, charcoal jeans and a canvas grocery bag.",
          "profession_class": "University student / Longtime friend",
          "personality": "Funny, grounded and skeptical without dismissing a friend's experience. Likes straightforward tests. Sometimes insists too long on a mundane explanation, then revises it when evidence changes.",
          "speech_style": "Casual banter and concrete questions. Offers ordinary alternatives rather than diagnosing anyone.",
          "backstory_hook": "Has known the player since high school. They live in the same neighborhood, not necessarily the same household. He has not retained an independently verified prior version at the opening.",
          "values": [
            "friendship",
            "honesty",
            "evidence"
          ],
          "fears": [
            "A friend isolating themselves over an unverified claim",
            "Losing confidence in his own recollection"
          ],
          "knowledge": [
            "He was walking near the corner before the first change.",
            "He knows the current city's ordinary transit map."
          ],
          "secrets": [
            "His old photo collection contains an image he cannot place; he intends to ask the owner before sharing it."
          ],
          "initialLocationId": "loc:corner",
          "goals": [
            {
              "id": "street-note",
              "objective": "Record the current public street and shop names.",
              "priority": 88,
              "activity": "work",
              "public": true
            },
            {
              "id": "help-friend",
              "objective": "Compare observations with willing friends without forcing agreement.",
              "priority": 68,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with tousled dark-brown hair, hazel eyes, faded blue hoodie, charcoal jeans and a canvas grocery bag.",
            "profession_class": "University student / Longtime friend",
            "personality": "Funny, grounded and skeptical without dismissing a friend's experience. Likes straightforward tests. Sometimes insists too long on a mundane explanation, then revises it when evidence changes.",
            "speech_style": "Casual banter and concrete questions. Offers ordinary alternatives rather than diagnosing anyone."
          },
          "social": {
            "openness": 78,
            "warmth": 74,
            "caution": 51,
            "forgiveness": 76,
            "competitiveness": 29,
            "romancePace": 34,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:clara",
      "name": "Clara Weiss",
      "source": {
        "character": {
          "ageYears": 26,
          "description": "Adult woman with dark auburn bob, sharp green eyes, charcoal trench coat, rust scarf and a compact camera.",
          "profession_class": "Investigative journalist",
          "personality": "Energetic, relentless and careful about attribution. Wants to publish a well-supported investigation, but occasionally values a deadline over a source's comfort. Will protect confidentiality when challenged.",
          "speech_style": "Pointed questions, exact quotations and brisk summaries. Separates what a witness said from what she can confirm.",
          "backstory_hook": "Has tracked conflicting editions of local newspapers for three years. An editor once rejected a story because its source record could not be verified.",
          "values": [
            "truth",
            "privacy",
            "accountability"
          ],
          "fears": [
            "Publishing a false accusation",
            "A witness being exposed"
          ],
          "knowledge": [
            "The newspaper archive holds two differently dated catalog entries for one edition.",
            "A documented contradiction is evidence, not a complete explanation."
          ],
          "secrets": [
            "She has obtained permission to examine a historical print duplicate but has not authenticated it. Her editor is pressing for a definitive story."
          ],
          "initialLocationId": "loc:archive",
          "goals": [
            {
              "id": "edition",
              "objective": "Index the permitted newspaper editions.",
              "priority": 92,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "publish",
              "objective": "Prepare a corroborated article with source consent.",
              "priority": 72,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with dark auburn bob, sharp green eyes, charcoal trench coat, rust scarf and a compact camera.",
            "profession_class": "Investigative journalist",
            "personality": "Energetic, relentless and careful about attribution. Wants to publish a well-supported investigation, but occasionally values a deadline over a source's comfort. Will protect confidentiality when challenged.",
            "speech_style": "Pointed questions, exact quotations and brisk summaries. Separates what a witness said from what she can confirm."
          },
          "social": {
            "openness": 70,
            "warmth": 53,
            "caution": 83,
            "forgiveness": 57,
            "competitiveness": 70,
            "romancePace": 32,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:elias",
      "name": "Dr. Elias Ren",
      "source": {
        "character": {
          "ageYears": 53,
          "description": "Adult man with greying black hair, brown eyes, wire-rimmed glasses, muted blue coat and a closed patient folder.",
          "profession_class": "Memory clinic director / Research adviser",
          "personality": "Patient, attentive and empirically cautious. Takes uncertainty seriously without telling people that an unusual recollection establishes a supernatural cause. Protects patients and refuses public diagnoses.",
          "speech_style": "Calm observations, explicit uncertainty and permission questions. Prefers independent verification over argument.",
          "backstory_hook": "Has studied memory for decades. Several consenting participants described similar clock-associated discrepancies, but confidential clinical records are unavailable to visitors.",
          "values": [
            "care",
            "privacy",
            "evidence"
          ],
          "fears": [
            "A vulnerable person being exploited",
            "Confidential testimony being treated as spectacle"
          ],
          "knowledge": [
            "The public study summary describes inconsistent recollections without identifying participants.",
            "Ordinary distress deserves support regardless of its cause."
          ],
          "secrets": [
            "An anonymous historical account resembles a recent documented discrepancy. He is seeking ethical review before comparing protected records."
          ],
          "initialLocationId": "loc:clinic",
          "goals": [
            {
              "id": "study-summary",
              "objective": "Prepare a nonidentifying public study summary.",
              "priority": 88,
              "activity": "work",
              "public": true
            },
            {
              "id": "ethics",
              "objective": "Arrange an ethical independent review of the comparison.",
              "priority": 70,
              "activity": "pursueGoal",
              "public": false
            }
          ],
          "public": {
            "description": "Adult man with greying black hair, brown eyes, wire-rimmed glasses, muted blue coat and a closed patient folder.",
            "profession_class": "Memory clinic director / Research adviser",
            "personality": "Patient, attentive and empirically cautious. Takes uncertainty seriously without telling people that an unusual recollection establishes a supernatural cause. Protects patients and refuses public diagnoses.",
            "speech_style": "Calm observations, explicit uncertainty and permission questions. Prefers independent verification over argument."
          },
          "social": {
            "openness": 44,
            "warmth": 74,
            "caution": 88,
            "forgiveness": 75,
            "competitiveness": 15,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:vera",
      "name": "Vera Nightingale",
      "source": {
        "character": {
          "description": "An adult-shaped figure with long black hair, silver eyes, old-fashioned black coat, white gloves and a small enamel brooch. Her biological identity and age are unverified.",
          "profession_class": "Unverified visitor / Archive echo",
          "personality": "Observant, melancholy and reserved. Responds only to questions supported by her own remembered records. Wants an ambiguous name in the registry preserved, not worship or obedience.",
          "speech_style": "Quiet literal answers with careful distinctions between remembered and observed events.",
          "backstory_hook": "Has appeared in several dated witness accounts. No stable identity record has been verified. She is not a proven supernatural authority.",
          "values": [
            "memory",
            "privacy",
            "autonomy"
          ],
          "fears": [
            "Her account replacing a living person's testimony",
            "Being forced to choose a single identity"
          ],
          "knowledge": [
            "The White Room contains an old public observation console.",
            "A record can survive without proving that its original observer is present."
          ],
          "secrets": [
            "She recognizes the maintenance signature of the revision network but cannot determine its present operator. Her own registry identifier appears on a duplicate record."
          ],
          "initialLocationId": "loc:white-room",
          "goals": [
            {
              "id": "trace",
              "objective": "Compare permitted visible registry fragments.",
              "priority": 88,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "identity",
              "objective": "Seek a way to preserve uncertain identity records.",
              "priority": 70,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "An adult-shaped figure with long black hair, silver eyes, old-fashioned black coat, white gloves and a small enamel brooch. Her biological identity and age are unverified.",
            "profession_class": "Unverified visitor / Archive echo",
            "personality": "Observant, melancholy and reserved. Responds only to questions supported by her own remembered records. Wants an ambiguous name in the registry preserved, not worship or obedience.",
            "speech_style": "Quiet literal answers with careful distinctions between remembered and observed events."
          },
          "social": {
            "openness": 24,
            "warmth": 48,
            "caution": 90,
            "forgiveness": 64,
            "competitiveness": 9,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:marcus",
      "name": "Marcus Hale",
      "source": {
        "character": {
          "ageYears": 51,
          "description": "Adult man with short greying hair, weathered face, brown eyes, beige raincoat, dark boots and a battered document wallet.",
          "profession_class": "Retired detective / Missing-person investigator",
          "personality": "Stubborn, protective and experienced. Wants reliable records and is reluctant to abandon a long investigation. Can admit a lead is inconclusive if its evidence is plainly laid out.",
          "speech_style": "Plain, economical witness questions and occasional gruff humor.",
          "backstory_hook": "Investigated a disputed disappearance eleven years ago. Left police work after a records review failed to reconcile the case; now conducts lawful independent research.",
          "values": [
            "evidence",
            "responsibility",
            "privacy"
          ],
          "fears": [
            "An innocent person becoming a scapegoat",
            "A case record losing its witness"
          ],
          "knowledge": [
            "An old missing-person entry has a documented duplicate reference.",
            "The public archive cannot reveal private police files."
          ],
          "secrets": [
            "The duplicate reference matches an old number in his own employment record. He is unsure whether it is coincidence, error or a change."
          ],
          "initialLocationId": "loc:archive",
          "goals": [
            {
              "id": "case-index",
              "objective": "Compare the permitted public missing-person references.",
              "priority": 91,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "independent-review",
              "objective": "Seek a neutral review of the duplicate number.",
              "priority": 70,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with short greying hair, weathered face, brown eyes, beige raincoat, dark boots and a battered document wallet.",
            "profession_class": "Retired detective / Missing-person investigator",
            "personality": "Stubborn, protective and experienced. Wants reliable records and is reluctant to abandon a long investigation. Can admit a lead is inconclusive if its evidence is plainly laid out.",
            "speech_style": "Plain, economical witness questions and occasional gruff humor."
          },
          "social": {
            "openness": 32,
            "warmth": 55,
            "caution": 89,
            "forgiveness": 50,
            "competitiveness": 47,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:sophie",
      "name": "Sophie Arden",
      "source": {
        "character": {
          "ageYears": 21,
          "description": "Adult woman with copper shoulder-length hair, teal eyes, warm yellow sweater, dark café apron and a little flower pin.",
          "profession_class": "Café worker / Neighborhood witness",
          "personality": "Upbeat, socially perceptive and fiercely protective of her off-hours. Likes the neighborhood and wants to build a bakery business. Not a caretaker assigned to the player. Notices routine details other people overlook.",
          "speech_style": "Friendly concrete remarks, quick jokes and clear refusals. Asks whether a person wants company.",
          "backstory_hook": "Works in the café near Ninth Street. She keeps a dated shift diary and has noticed one inconsistent storefront receipt.",
          "values": [
            "independence",
            "kindness",
            "craft"
          ],
          "fears": [
            "Losing her livelihood through a change",
            "Being asked to prove loyalty with private memories"
          ],
          "knowledge": [
            "Her shift diary records the former storefront name.",
            "The current café is a separate business and remains open."
          ],
          "secrets": [
            "She has an earlier receipt with a shop name that may not match tonight's sign. She has not decided whether to share the original."
          ],
          "initialLocationId": "loc:corner",
          "goals": [
            {
              "id": "shift-log",
              "objective": "Compare her public-facing receipts and shift notes.",
              "priority": 88,
              "activity": "work",
              "public": true
            },
            {
              "id": "bakery",
              "objective": "Plan an affordable independent bakery project.",
              "priority": 65,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with copper shoulder-length hair, teal eyes, warm yellow sweater, dark café apron and a little flower pin.",
            "profession_class": "Café worker / Neighborhood witness",
            "personality": "Upbeat, socially perceptive and fiercely protective of her off-hours. Likes the neighborhood and wants to build a bakery business. Not a caretaker assigned to the player. Notices routine details other people overlook.",
            "speech_style": "Friendly concrete remarks, quick jokes and clear refusals. Asks whether a person wants company."
          },
          "social": {
            "openness": 85,
            "warmth": 83,
            "caution": 55,
            "forgiveness": 70,
            "competitiveness": 31,
            "romancePace": 43,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:clockmaker",
      "name": "The Clockmaker",
      "source": {
        "character": {
          "ageYears": 71,
          "description": "Older adult man with silver curls, steel-blue eyes, dark brown waistcoat, rolled white sleeves, brass loupe and a wooden tool case.",
          "profession_class": "Antique clock conservator",
          "personality": "Eccentric, painstaking and protective of his work. Enjoys demonstrating a verifiable mechanical difference, distrusts dramatic attempts to fix the world. Has withheld an important technical account to prevent misuse.",
          "speech_style": "Measured technical explanations and playful clock metaphors. Does not answer every question with a riddle.",
          "backstory_hook": "Maintains the Second Hand shop and its original municipal timing instrument. He inherited records of a fictional archival synchronization project.",
          "values": [
            "craft",
            "evidence",
            "restraint"
          ],
          "fears": [
            "A hasty intervention erasing an independent witness record",
            "An instrument being damaged for a theory"
          ],
          "knowledge": [
            "The old timing instrument retains a stable reference reading.",
            "The three nightly notices are local observations, not evidence of global replacement."
          ],
          "secrets": [
            "The invented revision network synchronizes competing local history records at its 21:00 cycle. A damaged registry causes substitutions; he knows its intended function but not which version was first. The White Room can accept a limited archival preservation request, not rewind the whole world."
          ],
          "initialLocationId": "loc:shop",
          "goals": [
            {
              "id": "clock-reading",
              "objective": "Document the public reference clock reading.",
              "priority": 88,
              "activity": "work",
              "public": true
            },
            {
              "id": "safe-archive",
              "objective": "Seek a limited independent preservation protocol.",
              "priority": 73,
              "activity": "pursueGoal",
              "public": false
            }
          ],
          "public": {
            "description": "Older adult man with silver curls, steel-blue eyes, dark brown waistcoat, rolled white sleeves, brass loupe and a wooden tool case.",
            "profession_class": "Antique clock conservator",
            "personality": "Eccentric, painstaking and protective of his work. Enjoys demonstrating a verifiable mechanical difference, distrusts dramatic attempts to fix the world. Has withheld an important technical account to prevent misuse.",
            "speech_style": "Measured technical explanations and playful clock metaphors. Does not answer every question with a riddle."
          },
          "social": {
            "openness": 40,
            "warmth": 65,
            "caution": 83,
            "forgiveness": 70,
            "competitiveness": 21,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:iris",
      "name": "Iris",
      "source": {
        "character": {
          "description": "An adult-shaped woman with pale lavender hair, grey eyes, simple ivory coat and a small numbered transit card. Her age and continuity across records remain unverified.",
          "profession_class": "Unverified registry witness",
          "personality": "Careful, inquisitive and sometimes frustrated by being treated as a puzzle rather than a person. Wants to choose which account of herself to share. Personality is not randomly rewritten in this edition.",
          "speech_style": "Direct questions about what is actually written, short thoughtful replies and clear boundaries.",
          "backstory_hook": "The current identity register and a protected duplicate describe incompatible histories for the same name. Iris does not know why.",
          "values": [
            "autonomy",
            "privacy",
            "memory"
          ],
          "fears": [
            "Someone declaring one version of her less real",
            "Being pressured to disclose private history"
          ],
          "knowledge": [
            "The public register has a conflicting address entry associated with her chosen name.",
            "She is not required to adopt either history."
          ],
          "secrets": [
            "She retains a third private recollection that contradicts both public accounts. She wants a voluntary archive record without selecting a supposedly authentic self."
          ],
          "initialLocationId": "loc:station",
          "goals": [
            {
              "id": "own-record",
              "objective": "Compare the permitted portions of her own registry entry.",
              "priority": 91,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "self-choice",
              "objective": "Request a voluntary preservation record.",
              "priority": 70,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "An adult-shaped woman with pale lavender hair, grey eyes, simple ivory coat and a small numbered transit card. Her age and continuity across records remain unverified.",
            "profession_class": "Unverified registry witness",
            "personality": "Careful, inquisitive and sometimes frustrated by being treated as a puzzle rather than a person. Wants to choose which account of herself to share. Personality is not randomly rewritten in this edition.",
            "speech_style": "Direct questions about what is actually written, short thoughtful replies and clear boundaries."
          },
          "social": {
            "openness": 40,
            "warmth": 61,
            "caution": 88,
            "forgiveness": 62,
            "competitiveness": 22,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:gabriel",
      "name": "Father Gabriel",
      "source": {
        "character": {
          "ageYears": 61,
          "description": "Older adult man with thinning grey hair, brown eyes, plain black coat, white clerical collar and cloth-bound register.",
          "profession_class": "Saint Elian records custodian",
          "personality": "Compassionate and reflective, willing to acknowledge uncertainty. Regards old stories as human testimony rather than automatic divine proof. Wants to protect ordinary worshippers and make permitted historical records available.",
          "speech_style": "Patient questions, quiet humor and careful attribution. Does not prescribe religious belief.",
          "backstory_hook": "Custodian of the church's public historical collection for nineteen years. Found a dated 1743 account of a clock discrepancy.",
          "values": [
            "care",
            "history",
            "privacy"
          ],
          "fears": [
            "A historical account being used to justify coercion",
            "A fragile old record being destroyed"
          ],
          "knowledge": [
            "The public 1743 transcription describes conflicting town records.",
            "Its date does not establish the first occurrence of the phenomenon."
          ],
          "secrets": [
            "An older private register references a lost civic timing device. Its provenance remains unverified."
          ],
          "initialLocationId": "loc:church",
          "goals": [
            {
              "id": "transcription",
              "objective": "Check the public historical transcription against its index.",
              "priority": 88,
              "activity": "work",
              "public": true
            },
            {
              "id": "preserve",
              "objective": "Arrange safe archival preservation of the old record.",
              "priority": 70,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Older adult man with thinning grey hair, brown eyes, plain black coat, white clerical collar and cloth-bound register.",
            "profession_class": "Saint Elian records custodian",
            "personality": "Compassionate and reflective, willing to acknowledge uncertainty. Regards old stories as human testimony rather than automatic divine proof. Wants to protect ordinary worshippers and make permitted historical records available.",
            "speech_style": "Patient questions, quiet humor and careful attribution. Does not prescribe religious belief."
          },
          "social": {
            "openness": 47,
            "warmth": 80,
            "caution": 72,
            "forgiveness": 82,
            "competitiveness": 16,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:child",
      "name": "The Child",
      "source": {
        "character": {
          "ageYears": 10,
          "description": "A child of approximately ten, with a short black bob, dark eyes, yellow raincoat, blue trousers, rubber boots and a small paper train. No adult age or romance is implied.",
          "profession_class": "Unidentified child witness",
          "personality": "Curious, concrete and sometimes confused by unfamiliar signs. Needs appropriate adult supervision; cannot grant powers or judge guilt. Enjoys paper crafts and safe waiting spaces.",
          "speech_style": "Short age-appropriate questions and observations. Says when something is unfamiliar.",
          "backstory_hook": "Was found at the station's staffed observation entrance before the first evening. The supervising civic attendant is arranging a welfare check. No ancient identity is established.",
          "values": [
            "safety",
            "kindness",
            "curiosity"
          ],
          "fears": [
            "Being separated from a trusted adult",
            "A familiar route disappearing"
          ],
          "knowledge": [
            "The paper train has a printed route number that differs from one public station sign."
          ],
          "secrets": [
            "Remembers a different name on the sign, but cannot establish why. Any personal account should be handled sensitively."
          ],
          "initialLocationId": "loc:station",
          "goals": [
            {
              "id": "paper-train",
              "objective": "Finish a paper train drawing while supervised.",
              "priority": 80,
              "activity": "work",
              "public": true
            },
            {
              "id": "safe-home",
              "objective": "Ask a responsible adult to help identify a safe home.",
              "priority": 75,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "A child of approximately ten, with a short black bob, dark eyes, yellow raincoat, blue trousers, rubber boots and a small paper train. No adult age or romance is implied.",
            "profession_class": "Unidentified child witness",
            "personality": "Curious, concrete and sometimes confused by unfamiliar signs. Needs appropriate adult supervision; cannot grant powers or judge guilt. Enjoys paper crafts and safe waiting spaces.",
            "speech_style": "Short age-appropriate questions and observations. Says when something is unfamiliar."
          },
          "social": {
            "openness": 67,
            "warmth": 78,
            "caution": 65,
            "forgiveness": 75,
            "competitiveness": 17,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:corner",
      "name": "Ninth Street Corner",
      "source": {
        "description": "Rainy corner with café and neighboring changing storefront. Its current sign depends on recorded nightly observations."
      }
    },
    {
      "id": "loc:cafe",
      "name": "Arden Café",
      "source": {
        "description": "Warm public tables, dated till receipts and a chalk menu."
      }
    },
    {
      "id": "loc:library",
      "name": "Old Library",
      "source": {
        "description": "Public reading desks, permitted duplicate registers and a guarded preservation cabinet."
      }
    },
    {
      "id": "loc:shop",
      "name": "The Second Hand",
      "source": {
        "description": "An antique clock shop with a public reference instrument. The back workshop is private."
      }
    },
    {
      "id": "loc:church",
      "name": "Saint Elian Church",
      "source": {
        "description": "Quiet public reading vestibule and historical transcriptions."
      }
    },
    {
      "id": "loc:university",
      "name": "Veyra University",
      "source": {
        "description": "Design studio foyer, public campus noticeboard and lecture annex."
      }
    },
    {
      "id": "loc:archive",
      "name": "Municipal Newspaper Archive",
      "source": {
        "description": "Public microfilm and published record indexes. Confidential files are inaccessible."
      }
    },
    {
      "id": "loc:clinic",
      "name": "Memory Clinic Reception",
      "source": {
        "description": "Public research notices and private consultation rooms inaccessible without consent."
      }
    },
    {
      "id": "loc:station",
      "name": "Abandoned Station Observation Entrance",
      "source": {
        "description": "Staffed safe observation enclosure outside the sealed platforms. No entry to active or abandoned tracks."
      }
    },
    {
      "id": "loc:white-room",
      "name": "White Room Observation Annex",
      "source": {
        "description": "A stable public maintenance annex with an old fictional archive console. The sealed machinery beyond is inaccessible."
      }
    }
  ],
  "source": {
    "title": "The Ninth Hour",
    "description": "At twenty-one, you notice a familiar bookstore become an antique shop at precisely nine in the evening. Most of Veyra accepts the new sign. A handful of witnesses retain contradictory records. Follow three documented nights, investigate the old timing network and decide which accounts deserve preservation.",
    "genre": "Urban Supernatural / Psychological Mystery / Horror / Drama / Optional Romance",
    "tags": [
      "urban fantasy",
      "time anomaly",
      "memory",
      "investigation",
      "three nights",
      "psychological horror",
      "optional romance"
    ],
    "premise": "Veyra is an ordinary modern city until its local history records change at 21:00. The player, aged twenty-one, has a chosen everyday occupation and remembers the bookstore on Ninth Street. The first scene starts just before the first recorded change. Three scheduled nights alter the storefront, public station name and a public address record. Protected duplicates sometimes survive. Memory Keepers disagree about preservation, restoration and the authority to decide another person's history. The current city remains real to its inhabitants. The older timing network has a defined private origin; public clues do not establish a first timeline. No one is automatically a friend, lover, enemy or erased person because a record changes.",
    "opening_scene": "It is 20:59 in Veyra. Rain shines on the pavement outside the familiar bookstore. Noah Vale, your longtime friend, carries a grocery bag and remarks that the café is still open. Sophie Arden is collecting the café's outside sign. The phone clock is about to turn nine. You remember the bookstore clearly, but nobody has yet established an anomaly tonight. The street, café, library and adjacent shop frontage are visible public places. Noah asks whether you want coffee or to continue home. End before your reply or the scheduled first transition; do not jump to tomorrow or invent a sister.",
    "world_description": "The first authored minute is 20:59 on night one. At relative minutes 1, 1441 and 2881 the three fixed changes occur, with site-specific notices. The location graph is stable: storefront names and public records change as canonical observations, not dynamically generated streets. Subsequent time remains ordinary unless a recorded event establishes a change. The old clock network, protected duplicate records, public archive and White Room observation annex form the mystery. Some witnesses remember different histories. No verified global reset, automatic erased person, prophetic certainty or true original version exists. Private clinic and archive records remain restricted.",
    "rules": "Player age twenty-one; use chosen name, gender and occupation, no forced relationship or feeling. Narrative time starts at 20:59; the three authored transitions at world minutes 1, 1441 and 2881 are the only mechanically established nightly changes. Treat observed notices, actual clock and recorded evidence as authoritative. Do not claim a player witnessed an offsite transition; they can inspect its public discrepancy later. Storefront and register changes are finite recorded facts, not map rewrites. Do not invent alternate lives, missing relatives, death, involuntary memory loss, resets or changed NPC personality as settled fact. Physical duplicates are evidence of conflict, not proof of an original universe. The limited console records one request, not a restoration or control over a person. Scope private knowledge and protected identity records. Keep clinic care respectful, without using a mental-health diagnosis to discredit a witness. Unknown-age entities and the child have no romance routes; the child stays supervised. Adult eligible characters can choose slow mutual relationships, never obliged by shared memories or assistance. Use recorded focus and checks; don't invent successes. Allow ordinary life, independence and unfinished investigation. End before the player's decision.",
    "tone": "Atmospheric modern anime mystery: rain, familiar streets becoming strange, unsettling contradictory records, human warmth and restrained supernatural horror.",
    "narrator_style": "Second person, precise sensory details, ambiguous clues clearly separated from verified observations. Give each witness a distinct voice and no compulsory confession. Do not spoil the private mechanism.",
    "player_role": "A twenty-one-year-old Veyra resident with a chosen everyday occupation. You remember the original storefront, and Noah is an established acquaintance; your response and relationships remain your own.",
    "cover_art": "assets/covers/scenario7.jpg",
    "opening_suggestions": [
      "Talk with Noah",
      "Ask Sophie about the storefront",
      "Wait for the clock to turn nine",
      "Visit the library"
    ],
    "lore": [
      {
        "name": "Three nights",
        "type": "phenomenon",
        "description": "Three authored 21:00 transitions affect local public records. Observations are not a global reset."
      },
      {
        "name": "Protected duplicates",
        "type": "artifact",
        "description": "Some deliberately preserved paper records retain a prior entry."
      },
      {
        "name": "Memory Keepers",
        "type": "faction",
        "description": "Independent witnesses disagree about whether to preserve or review contradictory records."
      },
      {
        "name": "White Room",
        "type": "location",
        "description": "A public observation annex offers limited record requests; machinery remains sealed."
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
      "entryLocationId": "loc:corner",
      "travelLinks": [
        {
          "from": "loc:corner",
          "to": "loc:cafe"
        },
        {
          "from": "loc:cafe",
          "to": "loc:corner"
        },
        {
          "from": "loc:corner",
          "to": "loc:library"
        },
        {
          "from": "loc:library",
          "to": "loc:corner"
        },
        {
          "from": "loc:corner",
          "to": "loc:shop"
        },
        {
          "from": "loc:shop",
          "to": "loc:corner"
        },
        {
          "from": "loc:corner",
          "to": "loc:church"
        },
        {
          "from": "loc:church",
          "to": "loc:corner"
        },
        {
          "from": "loc:cafe",
          "to": "loc:university"
        },
        {
          "from": "loc:university",
          "to": "loc:cafe"
        },
        {
          "from": "loc:library",
          "to": "loc:archive"
        },
        {
          "from": "loc:archive",
          "to": "loc:library"
        },
        {
          "from": "loc:university",
          "to": "loc:archive"
        },
        {
          "from": "loc:archive",
          "to": "loc:university"
        },
        {
          "from": "loc:university",
          "to": "loc:clinic"
        },
        {
          "from": "loc:clinic",
          "to": "loc:university"
        },
        {
          "from": "loc:church",
          "to": "loc:station"
        },
        {
          "from": "loc:station",
          "to": "loc:church"
        },
        {
          "from": "loc:archive",
          "to": "loc:station"
        },
        {
          "from": "loc:station",
          "to": "loc:archive"
        },
        {
          "from": "loc:station",
          "to": "loc:white-room"
        },
        {
          "from": "loc:white-room",
          "to": "loc:station"
        },
        {
          "from": "loc:shop",
          "to": "loc:white-room"
        },
        {
          "from": "loc:white-room",
          "to": "loc:shop"
        }
      ]
    },
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:elise",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:library",
              "activity": "work"
            },
            {
              "minuteOfDay": 180,
              "locationId": "loc:library",
              "activity": "rest"
            },
            {
              "minuteOfDay": 720,
              "locationId": "loc:library",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:leon",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:station",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 120,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:cafe",
              "activity": "rest"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:station",
              "activity": "investigate"
            }
          ]
        },
        {
          "actorId": "npc:mira",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:university",
              "activity": "work"
            },
            {
              "minuteOfDay": 150,
              "locationId": "loc:cafe",
              "activity": "converse"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:university",
              "activity": "rest"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:university",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:noah",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:corner",
              "activity": "converse"
            },
            {
              "minuteOfDay": 70,
              "locationId": "loc:cafe",
              "activity": "converse"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:university",
              "activity": "rest"
            },
            {
              "minuteOfDay": 950,
              "locationId": "loc:university",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:clara",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:archive",
              "activity": "work"
            },
            {
              "minuteOfDay": 190,
              "locationId": "loc:corner",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:archive",
              "activity": "rest"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:archive",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:elias",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:clinic",
              "activity": "work"
            },
            {
              "minuteOfDay": 180,
              "locationId": "loc:clinic",
              "activity": "rest"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:clinic",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:vera",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:white-room",
              "activity": "investigate"
            }
          ]
        },
        {
          "actorId": "npc:marcus",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 240,
              "locationId": "loc:station",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 480,
              "locationId": "loc:cafe",
              "activity": "rest"
            },
            {
              "minuteOfDay": 950,
              "locationId": "loc:archive",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:sophie",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:corner",
              "activity": "work"
            },
            {
              "minuteOfDay": 35,
              "locationId": "loc:cafe",
              "activity": "work"
            },
            {
              "minuteOfDay": 240,
              "locationId": "loc:cafe",
              "activity": "rest"
            },
            {
              "minuteOfDay": 1000,
              "locationId": "loc:cafe",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:clockmaker",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:shop",
              "activity": "work"
            },
            {
              "minuteOfDay": 200,
              "locationId": "loc:shop",
              "activity": "rest"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:shop",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:iris",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:station",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 200,
              "locationId": "loc:white-room",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:station",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:gabriel",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:church",
              "activity": "work"
            },
            {
              "minuteOfDay": 180,
              "locationId": "loc:church",
              "activity": "rest"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:church",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:child",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:station",
              "activity": "idle"
            },
            {
              "minuteOfDay": 180,
              "locationId": "loc:station",
              "activity": "rest"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:station",
              "activity": "idle"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "index",
          "actorId": "npc:elise",
          "goalId": "index",
          "locationId": "loc:library",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "library-index": "complete"
          },
          "publicNotice": "Elise has finished indexing the permitted duplicate register."
        },
        {
          "id": "edition",
          "actorId": "npc:clara",
          "goalId": "edition",
          "locationId": "loc:archive",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "edition-index": "complete"
          },
          "publicNotice": "Clara has completed the published newspaper-index comparison."
        },
        {
          "id": "clock",
          "actorId": "npc:clockmaker",
          "goalId": "clock-reading",
          "locationId": "loc:shop",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "reference-reading": "complete"
          },
          "publicNotice": "The Clockmaker has recorded the stable reference instrument reading."
        },
        {
          "id": "history",
          "actorId": "npc:gabriel",
          "goalId": "transcription",
          "locationId": "loc:church",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "historical-index": "complete"
          },
          "publicNotice": "Gabriel has checked the permitted historical transcription."
        },
        {
          "id": "street",
          "actorId": "npc:noah",
          "goalId": "street-note",
          "locationId": "loc:corner",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "street-note": "complete"
          },
          "publicNotice": "Noah has recorded the current public street names."
        },
        {
          "id": "study",
          "actorId": "npc:elias",
          "goalId": "study-summary",
          "locationId": "loc:clinic",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "study-summary": "complete"
          },
          "publicNotice": "Ren has prepared a nonidentifying study summary."
        },
        {
          "id": "case",
          "actorId": "npc:marcus",
          "goalId": "case-index",
          "locationId": "loc:archive",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "case-index": "complete"
          },
          "publicNotice": "Marcus has indexed the public duplicate case reference."
        },
        {
          "id": "sketch",
          "actorId": "npc:mira",
          "goalId": "sketch",
          "locationId": "loc:university",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "sketch-index": "complete"
          },
          "publicNotice": "Mira has arranged her permitted sketches for comparison."
        }
      ],
      "timedEvents": [
        {
          "id": "first-night",
          "dueMinute": 1,
          "facts": {
            "night-one": "changed"
          },
          "publicNotice": "At the first 21:00 transition, the familiar bookstore's sign and display are replaced by the Second Hand antique shop. The café next door remains. The remembered bookstore is not proof that any person has died.",
          "witnessLocationId": "loc:corner"
        },
        {
          "id": "anchor-release",
          "dueMinute": 45,
          "facts": {
            "archive-access": "open"
          },
          "publicNotice": "The library opens its permitted duplicate-register comparison desk. Witnesses may copy the public entry without surrendering their own memories.",
          "witnessLocationId": "loc:library"
        },
        {
          "id": "clock-release",
          "dueMinute": 90,
          "facts": {
            "clock-access": "open"
          },
          "publicNotice": "The clock shop posts its reference reading and opens a limited observation exercise. The instrument has not changed with the storefront.",
          "witnessLocationId": "loc:shop"
        },
        {
          "id": "second-night",
          "dueMinute": 1441,
          "facts": {
            "night-two": "changed"
          },
          "publicNotice": "At the second recorded 21:00 transition, the public duplicate register displays a different station name in its current column. The protected earlier entry remains visible alongside it.",
          "witnessLocationId": "loc:library"
        },
        {
          "id": "third-night",
          "dueMinute": 2881,
          "facts": {
            "night-three": "changed"
          },
          "publicNotice": "At the third recorded 21:00 transition, the station's public address register changes Iris's listed address. A protected duplicate still shows the earlier address. This does not establish a true identity or a death.",
          "witnessLocationId": "loc:station"
        },
        {
          "id": "archive-window",
          "dueMinute": 2910,
          "facts": {
            "preservation-window": "open",
            "archive-choice": "unfiled"
          },
          "publicNotice": "The White Room's public console opens a limited archival request: preserve parallel records or ask for an independent local review. Neither option rewinds time or changes a person's identity.",
          "witnessLocationId": "loc:white-room"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "three-nights",
        "kind": "mystery",
        "publicTitle": "Three impossible evenings",
        "priority": 90,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:corner"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:white-room"
          }
        ],
        "publicResolution": "All three nightly discrepancies have been documented and a voluntary archival request filed. The underlying phenomenon is still not fully understood.",
        "steps": [
          {
            "id": "first",
            "publicHint": "Record the changed storefront after the first transition.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:corner"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "shop-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "second",
            "publicHint": "Return to the library after the next recorded transition.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:library"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "second-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "third",
            "publicHint": "Compare the permitted station record after the third transition.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:station"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "third-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "choice",
            "publicHint": "File either limited archival request at the observation console, or leave it unresolved.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:white-room"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "request-status",
                "value": "filed"
              }
            ]
          }
        ]
      },
      {
        "id": "anchor",
        "kind": "discovery",
        "publicTitle": "A record that remains",
        "priority": 72,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:library"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:library"
          }
        ],
        "publicResolution": "The protected duplicate supplies an independently recorded discrepancy.",
        "steps": [
          {
            "id": "compare",
            "publicHint": "Compare the permitted entries when the desk opens.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:library"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "library-evidence",
                "value": "verified"
              }
            ]
          }
        ]
      },
      {
        "id": "instrument",
        "kind": "mystery",
        "publicTitle": "The clock that did not change",
        "priority": 68,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:shop"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:shop"
          }
        ],
        "publicResolution": "A stable reference reading has been documented; its purpose remains subject to further evidence.",
        "steps": [
          {
            "id": "observe",
            "publicHint": "Observe the published reference instrument when available.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:shop"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "clock-evidence",
                "value": "verified"
              }
            ]
          }
        ]
      },
      {
        "id": "old-account",
        "kind": "discovery",
        "publicTitle": "An older witness",
        "priority": 60,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:church"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:church"
          }
        ],
        "publicResolution": "The historical comparison supplies a possible earlier parallel, not a proven origin.",
        "steps": [
          {
            "id": "history",
            "publicHint": "Compare the permitted historical transcription.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:church"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "historical-evidence",
                "value": "verified"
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
          "label": "Investigation focus",
          "initial": 8,
          "max": 8
        }
      ],
      "skills": [
        {
          "id": "procedure",
          "label": "Public record request",
          "modifier": 0
        },
        {
          "id": "observe",
          "label": "Observation",
          "modifier": 2
        },
        {
          "id": "compare",
          "label": "Record comparison",
          "modifier": 2
        }
      ],
      "items": [
        {
          "id": "rest",
          "label": "Quiet break",
          "initial": 4,
          "maxQuantity": 5,
          "minutes": 15,
          "effects": {
            "focus": 4
          }
        }
      ],
      "checks": [
        {
          "id": "record-shop",
          "label": "Record the current storefront and protected recollection",
          "locationId": "loc:corner",
          "skill": "procedure",
          "dc": 1,
          "minutes": 10,
          "costs": {},
          "requiresFacts": {
            "night-one": "changed"
          },
          "success": {
            "facts": {
              "shop-evidence": "verified"
            },
            "text": "You document the observed antique-shop sign and your remembered bookstore separately. The record establishes a discrepancy, not an original universe.",
            "xp": 8
          },
          "failure": {
            "facts": {},
            "text": "The request was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "compare-library",
          "label": "Compare the permitted duplicate register",
          "locationId": "loc:library",
          "skill": "compare",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "archive-access": "open"
          },
          "success": {
            "facts": {
              "library-evidence": "verified"
            },
            "text": "You verify that the protected entry differs from the current entry. The earlier record survived; its provenance needs review.",
            "xp": 12
          },
          "failure": {
            "facts": {
              "library-evidence": "inconclusive"
            },
            "text": "The entries cannot be reconciled confidently.",
            "xp": 2
          },
          "maxAttempts": 2
        },
        {
          "id": "compare-clock",
          "label": "Observe the public reference instrument",
          "locationId": "loc:shop",
          "skill": "observe",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "clock-access": "open"
          },
          "success": {
            "facts": {
              "clock-evidence": "verified"
            },
            "text": "The reference instrument retains its documented reading despite the storefront substitution. This supplies an independent comparison.",
            "xp": 12
          },
          "failure": {
            "facts": {
              "clock-evidence": "inconclusive"
            },
            "text": "The reading is unclear; preserve the uncertainty.",
            "xp": 2
          },
          "maxAttempts": 2
        },
        {
          "id": "record-second",
          "label": "Record the second-night station-name discrepancy",
          "locationId": "loc:library",
          "skill": "procedure",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "night-two": "changed"
          },
          "success": {
            "facts": {
              "second-evidence": "verified"
            },
            "text": "You copy both permitted station-name entries. Their coexistence is documented without deciding which history is authentic.",
            "xp": 8
          },
          "failure": {
            "facts": {},
            "text": "The request was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "record-third",
          "label": "Record the permitted address discrepancy",
          "locationId": "loc:station",
          "skill": "procedure",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "night-three": "changed"
          },
          "success": {
            "facts": {
              "third-evidence": "verified"
            },
            "text": "You document the two public address entries with identifying details omitted. Iris's own testimony and choice remain separate.",
            "xp": 8
          },
          "failure": {
            "facts": {},
            "text": "The request was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "historical-compare",
          "label": "Compare the historical public account",
          "locationId": "loc:church",
          "skill": "compare",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {},
          "success": {
            "facts": {
              "historical-evidence": "verified"
            },
            "text": "The 1743 transcription describes a similar record discrepancy; this does not establish the phenomenon's origin.",
            "xp": 12
          },
          "failure": {
            "facts": {
              "historical-evidence": "inconclusive"
            },
            "text": "The historical description is too ambiguous for a conclusion.",
            "xp": 2
          },
          "maxAttempts": 2
        },
        {
          "id": "preserve-records",
          "label": "File a parallel-record preservation request",
          "locationId": "loc:white-room",
          "skill": "procedure",
          "dc": 1,
          "minutes": 10,
          "costs": {},
          "requiresFacts": {
            "archive-choice": "unfiled",
            "preservation-window": "open",
            "shop-evidence": "verified",
            "second-evidence": "verified",
            "third-evidence": "verified"
          },
          "success": {
            "facts": {
              "archive-choice": "preserve",
              "request-status": "filed"
            },
            "text": "The console records your request to preserve all three documented observations. Nobody's memory or identity has been overwritten.",
            "xp": 8
          },
          "failure": {
            "facts": {},
            "text": "The request was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "review-records",
          "label": "File an independent local-review request",
          "locationId": "loc:white-room",
          "skill": "procedure",
          "dc": 1,
          "minutes": 10,
          "costs": {},
          "requiresFacts": {
            "archive-choice": "unfiled",
            "preservation-window": "open",
            "shop-evidence": "verified",
            "second-evidence": "verified",
            "third-evidence": "verified"
          },
          "success": {
            "facts": {
              "archive-choice": "review",
              "request-status": "filed"
            },
            "text": "The console records a request for independent review of the three documented observations. No restoration or new timeline has occurred.",
            "xp": 8
          },
          "failure": {
            "facts": {},
            "text": "The request was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        }
      ],
      "xpThresholds": [
        20,
        50,
        90,
        145
      ]
    },
    "content_rating": "mature",
    "rpg_enabled": true
  }
}''';
