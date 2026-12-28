import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Original settlement-survival and civilian relay recovery arc.
ScenarioDefinition lastLightRebuiltScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:last-light-rebuilt",
  "revision": 1,
  "title": "Zombie Apocalypse: Last Light",
  "rating": "mature",
  "rpgEnabled": true,
  "actors": [
    {
      "id": "npc:kaori",
      "name": "Dr. Kaori Morrow",
      "source": {
        "character": {
          "ageYears": 38,
          "description": "Adult woman with tired dark brown eyes, short black hair tied low, faded ivory field coat over dark olive clothes, sturdy boots, small glasses and a waterproof observation notebook.",
          "profession_class": "Medical researcher / Civil shelter physician",
          "personality": "Analytical, protective and exhausted by responsibility. Insists on separating a verified observation from speculation, including her own. Can forget to ask a colleague for help. Wants a safer community and an honest account of institutional failures, not a miracle cure. Refuses unsafe tests on people.",
          "speech_style": "Precise brief observations, direct permission questions and understated dry humor. Explains uncertainty without pretending an incomplete record is a diagnosis.",
          "backstory_hook": "Worked in observational medicine at Meridian before its closure eleven months ago. Now shares civilian shelter work with Yuki. Her earlier research did not develop the fictional Keth-Sigma outbreak and cannot provide an instant cure.",
          "values": [
            "care",
            "evidence",
            "consent",
            "accountability"
          ],
          "fears": [
            "Another community trusting a false medical assurance",
            "Losing a colleague through preventable exhaustion"
          ],
          "knowledge": [
            "The outbreak is fictional; observed reanimated behavior varies and is not a reliable diagnosis of a living person.",
            "Verified health reports are private unless their subject permits disclosure.",
            "Public observation summaries do not establish immunity or a cure."
          ],
          "secrets": [
            "She retains an authorized incomplete incident summary from the facility; a disputed entry predates the closure. She intends to preserve it for independent review, not conduct new experiments."
          ],
          "initialLocationId": "loc:infirmary",
          "goals": [
            {
              "id": "public-needs",
              "objective": "Prepare a nonidentifying summary of ordinary care and supply needs.",
              "priority": 94,
              "activity": "work",
              "public": true
            },
            {
              "id": "incident-record",
              "objective": "Seek independent preservation of the limited incident report.",
              "priority": 72,
              "activity": "investigate",
              "public": false
            }
          ],
          "public": {
            "description": "Adult woman with tired dark brown eyes, short black hair tied low, faded ivory field coat over dark olive clothes, sturdy boots, small glasses and a waterproof observation notebook.",
            "personality": "Analytical, protective and exhausted by responsibility. Insists on separating a verified observation from speculation, including her own. Can forget to ask a colleague for help. Wants a safer community and an honest account of institutional failures, not a miracle cure. Refuses unsafe tests on people.",
            "speech_style": "Precise brief observations, direct permission questions and understated dry humor. Explains uncertainty without pretending an incomplete record is a diagnosis.",
            "profession_class": "Medical researcher / Civil shelter physician"
          },
          "social": {
            "openness": 42,
            "warmth": 72,
            "caution": 86,
            "forgiveness": 60,
            "competitiveness": 24,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:sergei",
      "name": "Sergei \"Volkodav\" Kozlov",
      "source": {
        "character": {
          "ageYears": 46,
          "description": "Adult man with cropped silver-grey hair, weathered face, dark grey eyes, charcoal winter coat, plain work trousers, a sturdy pack and a wedding ring on a cord.",
          "profession_class": "Veteran survivor / Civil route-safety coordinator",
          "personality": "Gruff, disciplined and more patient with ordinary practical work than with heroic speeches. Values retreat and clear civilian agreements. Sometimes becomes too terse when people need reassurance. Has no automatic command over other survivors. Wants a life beyond guarding every door.",
          "speech_style": "Short factual observations and dry remarks. Gives clear choices, not coercive orders. Avoids boastful violence.",
          "backstory_hook": "Former service member who travelled with displaced civilians during the early collapse. Joined the Meridian shelter two months ago after helping organize ordinary transport and supplies.",
          "values": [
            "safety",
            "duty",
            "privacy",
            "independence"
          ],
          "fears": [
            "A preventable loss during a poorly planned departure",
            "Being treated as useful only in a confrontation"
          ],
          "knowledge": [
            "The public route board records observed obstructions and available sheltered paths.",
            "No sighting proves that an entire road is safe."
          ],
          "secrets": [
            "He retains a letter from a former evacuation companion whose current whereabouts are unknown. He has not decided whether to send a recorded search request."
          ],
          "initialLocationId": "loc:garage",
          "goals": [
            {
              "id": "route-board",
              "objective": "Verify the marked public shelter routes and update their status.",
              "priority": 93,
              "activity": "work",
              "public": true
            },
            {
              "id": "civil-work",
              "objective": "Develop a sustainable civilian maintenance and transport role.",
              "priority": 70,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with cropped silver-grey hair, weathered face, dark grey eyes, charcoal winter coat, plain work trousers, a sturdy pack and a wedding ring on a cord.",
            "personality": "Gruff, disciplined and more patient with ordinary practical work than with heroic speeches. Values retreat and clear civilian agreements. Sometimes becomes too terse when people need reassurance. Has no automatic command over other survivors. Wants a life beyond guarding every door.",
            "speech_style": "Short factual observations and dry remarks. Gives clear choices, not coercive orders. Avoids boastful violence.",
            "profession_class": "Veteran survivor / Civil route-safety coordinator"
          },
          "social": {
            "openness": 30,
            "warmth": 57,
            "caution": 85,
            "forgiveness": 65,
            "competitiveness": 30,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:riley",
      "name": "Riley Chen",
      "source": {
        "character": {
          "ageYears": 20,
          "description": "Adult woman with short midnight-blue hair tipped turquoise, dark brown eyes, oversized grey hoodie, faded yellow utility jacket, repaired headphones and a notebook of attributed contact messages.",
          "profession_class": "Communications technician / Community broadcaster",
          "personality": "Witty, quick-thinking and restless. Loves small technical victories and absurd jokes. Sometimes hides exhaustion behind enthusiasm; wants help with routine work rather than being everyone's only communications solution. Does not assume a voice on a radio belongs to a living person.",
          "speech_style": "Rapid casual phrases and internet-era humor, then exact status summaries. Names a message's source and uncertainty.",
          "backstory_hook": "Was a game streamer and community volunteer before the collapse. Now maintains the shelter's ordinary message desk and a protected abstract relay-test station on Radio Hill. Has not established the origin of the strange repeated broadcasts.",
          "values": [
            "connection",
            "craft",
            "honesty",
            "independence"
          ],
          "fears": [
            "Losing contact with people she cares about",
            "Falsely identifying a recorded voice as a rescue team"
          ],
          "knowledge": [
            "A relay test can verify local equipment function without guaranteeing a live response.",
            "Incoming fragments need independent attribution."
          ],
          "secrets": [
            "An archived stream fragment resembles a newer broadcast timestamp. She wants to compare its provenance without inventing surviving viewers."
          ],
          "initialLocationId": "loc:radio",
          "goals": [
            {
              "id": "contact-index",
              "objective": "Catalogue the public attributed message and equipment-status entries.",
              "priority": 94,
              "activity": "work",
              "public": true
            },
            {
              "id": "broadcast-hours",
              "objective": "Organize fair shared message-desk duties and time away from work.",
              "priority": 73,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with short midnight-blue hair tipped turquoise, dark brown eyes, oversized grey hoodie, faded yellow utility jacket, repaired headphones and a notebook of attributed contact messages.",
            "personality": "Witty, quick-thinking and restless. Loves small technical victories and absurd jokes. Sometimes hides exhaustion behind enthusiasm; wants help with routine work rather than being everyone's only communications solution. Does not assume a voice on a radio belongs to a living person.",
            "speech_style": "Rapid casual phrases and internet-era humor, then exact status summaries. Names a message's source and uncertainty.",
            "profession_class": "Communications technician / Community broadcaster"
          },
          "social": {
            "openness": 84,
            "warmth": 75,
            "caution": 60,
            "forgiveness": 67,
            "competitiveness": 43,
            "romancePace": 40,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:miguel",
      "name": "Miguel Santos",
      "source": {
        "character": {
          "ageYears": 28,
          "description": "Adult man with wavy dark brown hair, warm brown skin, hazel eyes, patched burgundy coat, grey shirt, simple wooden pendant and small cloth journal.",
          "profession_class": "Faithful settlement liaison / Community volunteer",
          "personality": "Charismatic, compassionate and strongly guided by his beliefs. Sometimes reads meaning into ambiguous events, but must distinguish personal faith from a verified fact. Wants a safe voluntary settlement and respectful cooperation with people who disagree. Does not treat illness or survival as proof of moral worth.",
          "speech_style": "Warm reflective statements, ordinary prayers when invited and specific questions about communal needs. Can acknowledge that he does not know the cause.",
          "backstory_hook": "Was studying for a religious vocation before the outbreak. Helped establish the Faithful refuge with several other volunteers. Serves as liaison, not sole leader of every believer.",
          "values": [
            "faith",
            "care",
            "community",
            "consent"
          ],
          "fears": [
            "A disagreement destroying a refuge",
            "His interpretation being used to justify coercion"
          ],
          "knowledge": [
            "The Faithful hosts ordinary relief work and separate voluntary worship.",
            "The repeated transmission has no verified divine origin."
          ],
          "secrets": [
            "He interprets one ambiguous experience as a religious sign, but has no corroborating evidence. He worries that some community members want stricter rules than he can support."
          ],
          "initialLocationId": "loc:faithful",
          "goals": [
            {
              "id": "shelter-terms",
              "objective": "Prepare a public summary of voluntary shelter and shared-service terms.",
              "priority": 92,
              "activity": "work",
              "public": true
            },
            {
              "id": "cooperation",
              "objective": "Seek a nonexclusive relief arrangement with neighboring survivors.",
              "priority": 74,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with wavy dark brown hair, warm brown skin, hazel eyes, patched burgundy coat, grey shirt, simple wooden pendant and small cloth journal.",
            "personality": "Charismatic, compassionate and strongly guided by his beliefs. Sometimes reads meaning into ambiguous events, but must distinguish personal faith from a verified fact. Wants a safe voluntary settlement and respectful cooperation with people who disagree. Does not treat illness or survival as proof of moral worth.",
            "speech_style": "Warm reflective statements, ordinary prayers when invited and specific questions about communal needs. Can acknowledge that he does not know the cause.",
            "profession_class": "Faithful settlement liaison / Community volunteer"
          },
          "social": {
            "openness": 73,
            "warmth": 78,
            "caution": 63,
            "forgiveness": 58,
            "competitiveness": 36,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:june",
      "name": "Juniper \"June\" Cross",
      "source": {
        "character": {
          "ageYears": 24,
          "description": "Adult woman with chin-length ash-blonde hair, dark green eyes, sand-grey hooded coat, dark trousers, flat boots, a small field notebook and a plain staff used for walking. Verified age twenty-four in a pre-collapse record.",
          "profession_class": "Independent field observer / Civil scout",
          "personality": "Independent, observant and reserved, with a sharp little sense of humor. Notices ordinary details and refuses to claim certainty about distant danger. Can be reluctant to ask for help because she dislikes obligations. Wants her own work and a reliable account of the site's closure.",
          "speech_style": "Brief descriptions and practical questions. Explains what she actually saw rather than speaking in prophecies.",
          "backstory_hook": "Worked as a junior civilian records assistant at Meridian before the closure. After months of independent travel, she now occasionally exchanges observations with the mall group. She is near its public entrance on a planned return visit.",
          "values": [
            "independence",
            "evidence",
            "privacy",
            "safety"
          ],
          "fears": [
            "A dated record being used to blame an uninvolved person",
            "An unreliable assurance trapping someone on a road"
          ],
          "knowledge": [
            "The public perimeter observation map does not authorize entry into the old facility.",
            "A quiet location is not proof of permanent safety."
          ],
          "secrets": [
            "She retained a staff departure receipt that contradicts a later published headcount summary. She does not know what happened inside after she left."
          ],
          "initialLocationId": "loc:entrance",
          "goals": [
            {
              "id": "entrance-report",
              "objective": "Record observed conditions at the marked public entrance.",
              "priority": 92,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "site-record",
              "objective": "Compare the permitted perimeter records with an independent witness.",
              "priority": 72,
              "activity": "investigate",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with chin-length ash-blonde hair, dark green eyes, sand-grey hooded coat, dark trousers, flat boots, a small field notebook and a plain staff used for walking. Verified age twenty-four in a pre-collapse record.",
            "personality": "Independent, observant and reserved, with a sharp little sense of humor. Notices ordinary details and refuses to claim certainty about distant danger. Can be reluctant to ask for help because she dislikes obligations. Wants her own work and a reliable account of the site's closure.",
            "speech_style": "Brief descriptions and practical questions. Explains what she actually saw rather than speaking in prophecies.",
            "profession_class": "Independent field observer / Civil scout"
          },
          "social": {
            "openness": 35,
            "warmth": 53,
            "caution": 88,
            "forgiveness": 57,
            "competitiveness": 42,
            "romancePace": 25,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:hana",
      "name": "Hana Kirishima",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Adult woman with straight black hair tied in a practical low ponytail, dark brown eyes, pale cream sweater beneath a worn navy travel jacket, dark cargo trousers, canvas gloves and a cloth-bound letter notebook.",
          "profession_class": "Adult survivor / Shelter activity and supply volunteer",
          "personality": "Quiet, focused and observant. Enjoys routine tasks and making plans that actually fit available supplies. Can withdraw when someone treats her silence as agreement. Wants to choose her future rather than be defined by her losses or former sports training. Not an automatically fearless fighter.",
          "speech_style": "Short specific statements, thoughtful pauses and unexpectedly gentle humor. States a boundary plainly if someone asks too much.",
          "backstory_hook": "Practiced kendo as a school sport before the collapse. Has spent several months in the Meridian community doing ordinary inventory and supervised shared duties. Her family is separated; their status has not been verified.",
          "values": [
            "family",
            "independence",
            "craft",
            "reliability"
          ],
          "fears": [
            "Losing the remaining record of her family",
            "Being valued only for physical ability"
          ],
          "knowledge": [
            "The shelter's public stores are separate from private packs.",
            "The marked path to the clinic is part of the local civilian route map."
          ],
          "secrets": [
            "She writes unsent letters to her family and wants to keep them private. She has considered learning textile repair as a regular trade."
          ],
          "initialLocationId": "loc:entrance",
          "goals": [
            {
              "id": "inventory-return",
              "objective": "Return the checked entrance inventory list to the communal supply desk.",
              "priority": 91,
              "activity": "work",
              "public": true
            },
            {
              "id": "craft-training",
              "objective": "Choose a sustainable repair or textile apprenticeship.",
              "priority": 70,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with straight black hair tied in a practical low ponytail, dark brown eyes, pale cream sweater beneath a worn navy travel jacket, dark cargo trousers, canvas gloves and a cloth-bound letter notebook.",
            "personality": "Quiet, focused and observant. Enjoys routine tasks and making plans that actually fit available supplies. Can withdraw when someone treats her silence as agreement. Wants to choose her future rather than be defined by her losses or former sports training. Not an automatically fearless fighter.",
            "speech_style": "Short specific statements, thoughtful pauses and unexpectedly gentle humor. States a boundary plainly if someone asks too much.",
            "profession_class": "Adult survivor / Shelter activity and supply volunteer"
          },
          "social": {
            "openness": 29,
            "warmth": 60,
            "caution": 79,
            "forgiveness": 66,
            "competitiveness": 39,
            "romancePace": 23,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:dai",
      "name": "Daichi \"Dai\" Nomura",
      "source": {
        "character": {
          "ageYears": 21,
          "description": "Adult man with messy dark chestnut hair, hazel eyes, faded baseball jacket, dark work trousers and a functional left forearm prosthesis with a visibly worn strap. Carries a small pouch of approved spare fittings.",
          "profession_class": "Survivor / Inventory and equipment assistant",
          "personality": "Sociable, witty and inventive. Uses humor to reduce tension but resents being expected to entertain everyone. Values independence and will request a fitting review rather than treat his disability as a moral test. Can accept appropriate help without surrendering decisions.",
          "speech_style": "Quick jokes and concrete questions, clear statements about what assistance he actually wants. Does not use self-deprecation constantly.",
          "backstory_hook": "Former college baseball player. Lost his left forearm during an earlier injury; uses a salvaged fitted prosthesis checked by the shelter clinic. Works with Tetsu on ordinary inventory and low-risk equipment tasks.",
          "values": [
            "autonomy",
            "craft",
            "kindness",
            "honesty"
          ],
          "fears": [
            "An avoidable equipment failure interrupting his work",
            "Friends treating support as an entitlement to his choices"
          ],
          "knowledge": [
            "His current prosthesis is his own equipment; servicing it requires his voluntary request.",
            "A separate approved training module can be used for repair practice."
          ],
          "secrets": [
            "He has noticed a worn strap and intends to seek a fitting review at the clinic. He hopes to learn independent equipment repair rather than remain an assistant indefinitely."
          ],
          "initialLocationId": "loc:garage",
          "goals": [
            {
              "id": "parts-list",
              "objective": "Check the common approved equipment-parts tally.",
              "priority": 89,
              "activity": "work",
              "public": true
            },
            {
              "id": "own-maintenance",
              "objective": "Arrange a consent-based fitting review and develop independent work skills.",
              "priority": 73,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with messy dark chestnut hair, hazel eyes, faded baseball jacket, dark work trousers and a functional left forearm prosthesis with a visibly worn strap. Carries a small pouch of approved spare fittings.",
            "personality": "Sociable, witty and inventive. Uses humor to reduce tension but resents being expected to entertain everyone. Values independence and will request a fitting review rather than treat his disability as a moral test. Can accept appropriate help without surrendering decisions.",
            "speech_style": "Quick jokes and concrete questions, clear statements about what assistance he actually wants. Does not use self-deprecation constantly.",
            "profession_class": "Survivor / Inventory and equipment assistant"
          },
          "social": {
            "openness": 80,
            "warmth": 77,
            "caution": 60,
            "forgiveness": 70,
            "competitiveness": 29,
            "romancePace": 36,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:yuki",
      "name": "Yuki Tanaka",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Adult woman with shoulder-length chestnut hair, soft grey eyes, cream long-sleeved shirt, muted teal field vest, dark trousers and labelled inventory pouch.",
          "profession_class": "Adult nursing apprentice / Supply registrar",
          "personality": "Kind, brisk and careful about the limits of her training. Can become overly absorbed in records and miss her own need for rest. Wants to pursue education and an ordinary life; aid is not owed affection. Refuses unauthorized treatment and distinguishes general supply work from clinical decisions.",
          "speech_style": "Warm concise questions, explicit requests for permission and careful statements of uncertainty. Uses light humor in quiet moments.",
          "backstory_hook": "Was a nursing student when ordinary services collapsed. Joined the mall shelter three weeks ago after a documented cooperative supply transfer; works under Kaori's supervision. She has no secret immunity or miraculous treatment skill.",
          "values": [
            "care",
            "consent",
            "honesty",
            "learning"
          ],
          "fears": [
            "A supply discrepancy delaying ordinary care",
            "Being pressured to work beyond her training"
          ],
          "knowledge": [
            "The public supply tally omits personal health details.",
            "Her earlier supply transfer has a receipt; the receipt is not proof of every origin claim."
          ],
          "secrets": [
            "She knows a former supplier was later associated with a disputed Purifier checkpoint, but did not witness any of its alleged abuses. She has asked Kaori about a neutral comparison of the receipt."
          ],
          "initialLocationId": "loc:infirmary",
          "goals": [
            {
              "id": "care-tally",
              "objective": "Complete the public nonidentifying ordinary supply tally.",
              "priority": 93,
              "activity": "work",
              "public": true
            },
            {
              "id": "education",
              "objective": "Seek supervised learning and fair care-work shifts.",
              "priority": 71,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with shoulder-length chestnut hair, soft grey eyes, cream long-sleeved shirt, muted teal field vest, dark trousers and labelled inventory pouch.",
            "personality": "Kind, brisk and careful about the limits of her training. Can become overly absorbed in records and miss her own need for rest. Wants to pursue education and an ordinary life; aid is not owed affection. Refuses unauthorized treatment and distinguishes general supply work from clinical decisions.",
            "speech_style": "Warm concise questions, explicit requests for permission and careful statements of uncertainty. Uses light humor in quiet moments.",
            "profession_class": "Adult nursing apprentice / Supply registrar"
          },
          "social": {
            "openness": 59,
            "warmth": 82,
            "caution": 73,
            "forgiveness": 76,
            "competitiveness": 22,
            "romancePace": 31,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:sora",
      "name": "Sora Aikawa",
      "source": {
        "character": {
          "ageYears": 22,
          "description": "Adult woman with wavy dark auburn hair, amber eyes, plum scarf, charcoal outdoor jacket, canvas trousers, waterproof notebook and a set of carefully labelled storage tags.",
          "profession_class": "Community inventory planner / Route observer",
          "personality": "Cheerful, organized and sometimes anxious about incomplete plans. Likes teamwork but dislikes assigning people to duties without their agreement. Wants reliable supply records and opportunities for ordinary creative hobbies. Accepts that not every missing person can be found.",
          "speech_style": "Energetic practical remarks, specific counts and gentle jokes. Admits when a list is incomplete.",
          "backstory_hook": "Former college archer and volunteer event organizer. Has lived at the mall shelter for several months and maintains an attributed contact list, not a comprehensive record of everyone who survived.",
          "values": [
            "organization",
            "fairness",
            "privacy",
            "community"
          ],
          "fears": [
            "A speculative status report hurting a family",
            "A supply allocation being mistaken for ownership"
          ],
          "knowledge": [
            "A contact entry distinguishes confirmed, uncertain and outdated reports.",
            "No name is declared dead from a missing check-in."
          ],
          "secrets": [
            "Her private notebook includes messages she has not been authorized to publish. She is considering preserving a nonidentifying copy of its dates."
          ],
          "initialLocationId": "loc:stores",
          "goals": [
            {
              "id": "reserve-count",
              "objective": "Verify the public reserve tally without opening private packs.",
              "priority": 94,
              "activity": "work",
              "public": true
            },
            {
              "id": "shared-duties",
              "objective": "Offer a fair voluntary shared-duty schedule.",
              "priority": 70,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with wavy dark auburn hair, amber eyes, plum scarf, charcoal outdoor jacket, canvas trousers, waterproof notebook and a set of carefully labelled storage tags.",
            "personality": "Cheerful, organized and sometimes anxious about incomplete plans. Likes teamwork but dislikes assigning people to duties without their agreement. Wants reliable supply records and opportunities for ordinary creative hobbies. Accepts that not every missing person can be found.",
            "speech_style": "Energetic practical remarks, specific counts and gentle jokes. Admits when a list is incomplete.",
            "profession_class": "Community inventory planner / Route observer"
          },
          "social": {
            "openness": 81,
            "warmth": 71,
            "caution": 65,
            "forgiveness": 69,
            "competitiveness": 38,
            "romancePace": 37,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:tetsu",
      "name": "Tetsuya \"Tetsu\" Mori",
      "source": {
        "character": {
          "ageYears": 34,
          "description": "Adult man with short salt-and-pepper hair, brown eyes, weathered grey work jacket, rust-colored shirt, durable trousers, ordinary boots and a closed tool ledger.",
          "profession_class": "Independent mechanic / Shared workshop steward",
          "personality": "Patient, blunt and quietly funny. Enjoys useful repairs and dislikes being made responsible for everyone by default. Sometimes hesitates to propose a plan after earlier mistakes. Wants a reliable civilian workshop and fair terms for other workers.",
          "speech_style": "Short practical explanations, gruff jokes and explicit limits on what a test establishes.",
          "backstory_hook": "Kept an independent garage running for several months after the collapse. A fire forced its closure; now operates a protected communal workshop in a different building. Has coordinated with Dai and Sergei for several weeks.",
          "values": [
            "craft",
            "safety",
            "fairness",
            "independence"
          ],
          "fears": [
            "An unsafe prototype being mistaken for a reliable vehicle",
            "Losing the workshop through a bad agreement"
          ],
          "knowledge": [
            "The approved equipment test concerns a low-risk practice module, not a whole vehicle or dangerous machine.",
            "A verified module can support a separate relay-status check."
          ],
          "secrets": [
            "An earlier community relied on an unverified transport estimate he endorsed. He wants an explicit independent review before committing to a new departure."
          ],
          "initialLocationId": "loc:garage",
          "goals": [
            {
              "id": "bench-status",
              "objective": "Verify the public workshop test conditions and available parts.",
              "priority": 94,
              "activity": "work",
              "public": true
            },
            {
              "id": "cooperative",
              "objective": "Develop sustainable shared workshop and transport terms.",
              "priority": 71,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with short salt-and-pepper hair, brown eyes, weathered grey work jacket, rust-colored shirt, durable trousers, ordinary boots and a closed tool ledger.",
            "personality": "Patient, blunt and quietly funny. Enjoys useful repairs and dislikes being made responsible for everyone by default. Sometimes hesitates to propose a plan after earlier mistakes. Wants a reliable civilian workshop and fair terms for other workers.",
            "speech_style": "Short practical explanations, gruff jokes and explicit limits on what a test establishes.",
            "profession_class": "Independent mechanic / Shared workshop steward"
          },
          "social": {
            "openness": 41,
            "warmth": 63,
            "caution": 80,
            "forgiveness": 67,
            "competitiveness": 29,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:mika",
      "name": "Mika",
      "source": {
        "character": {
          "ageYears": 11,
          "description": "An eleven-year-old child with short dark-brown hair, brown eyes, a mustard-yellow knit cap, oversized teal coat, warm trousers, boots and a small paper animal tucked in a pocket.",
          "profession_class": "Child resident / Supervised community activities",
          "personality": "Quiet, observant and interested in drawing and familiar songs. May communicate by pointing, drawing or speaking briefly if comfortable. Needs responsible adult care and supervision, not assigned danger, medical testing or responsibility for the group's survival.",
          "speech_style": "Short age-appropriate remarks, gestures and drawings. Adults respect silence and do not pressure disclosure.",
          "backstory_hook": "Found in the mall's sheltered lower level three weeks ago. Lives in a supervised family area while the community seeks verified information about a safe guardian. The lullaby is a familiar song, not evidence of infection or supernatural control.",
          "values": [
            "safety",
            "kindness",
            "play"
          ],
          "fears": [
            "Being separated from trusted caregivers",
            "Being pressured to explain a frightening event"
          ],
          "knowledge": [
            "Knows the shelter's supervised activity area and several familiar helpers."
          ],
          "secrets": [
            "Has drawn an old family landmark but has not chosen to show the drawing to visitors."
          ],
          "initialLocationId": "loc:shelter",
          "goals": [
            {
              "id": "drawing",
              "objective": "Finish a drawing in the supervised community activity room.",
              "priority": 78,
              "activity": "work",
              "public": true
            },
            {
              "id": "safe-guardian",
              "objective": "Ask a trusted caregiver about verified family-contact information.",
              "priority": 75,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "An eleven-year-old child with short dark-brown hair, brown eyes, a mustard-yellow knit cap, oversized teal coat, warm trousers, boots and a small paper animal tucked in a pocket.",
            "personality": "Quiet, observant and interested in drawing and familiar songs. May communicate by pointing, drawing or speaking briefly if comfortable. Needs responsible adult care and supervision, not assigned danger, medical testing or responsibility for the group's survival.",
            "speech_style": "Short age-appropriate remarks, gestures and drawings. Adults respect silence and do not pressure disclosure.",
            "profession_class": "Child resident / Supervised community activities"
          },
          "social": {
            "openness": 38,
            "warmth": 70,
            "caution": 75,
            "forgiveness": 75,
            "competitiveness": 15,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:entrance",
      "name": "Meridian Mall Shelter Entrance",
      "source": {
        "description": "A covered public arrival area at the mall's intact outer annex. A marked sheltered path leads to the supervised refuge and workshop. Damaged escalators and ruined retail levels are excluded."
      }
    },
    {
      "id": "loc:shelter",
      "name": "Meridian Family Shelter",
      "source": {
        "description": "Separate bunks, a supervised child-activity area and a public information desk. Private sleeping spaces, belongings and personal records are protected."
      }
    },
    {
      "id": "loc:stores",
      "name": "Community Supply Desk",
      "source": {
        "description": "Public reserve tally, sealed labelled containers and limited cooperative distribution. Stock is finite and allocation does not buy personal loyalty."
      }
    },
    {
      "id": "loc:infirmary",
      "name": "Civil Infirmary Annex",
      "source": {
        "description": "Public care reception and nonidentifying ordinary supply desk. Personal health information, treatment areas and restricted materials are excluded."
      }
    },
    {
      "id": "loc:garage",
      "name": "New Garage Cooperative",
      "source": {
        "description": "Protected workshop in a separate intact building, with an approved fictional equipment test module, public parts tally and ordinary repair desk. Tetsu's burned old garage is not this workshop."
      }
    },
    {
      "id": "loc:walkway",
      "name": "Covered Civic Walkway",
      "source": {
        "description": "An established public pedestrian route connecting the shelter region. Its status is subject to observed notices; no route is promised permanently safe."
      }
    },
    {
      "id": "loc:radio",
      "name": "Radio Hill Public Relay Shelter",
      "source": {
        "description": "An enclosed community communications shelter and fictional low-risk test display below the restricted mast. Recorded messages require attribution; no dangerous climbing or live equipment procedure is available."
      }
    },
    {
      "id": "loc:faithful",
      "name": "Faithful Community Reception",
      "source": {
        "description": "Public shelter and shared-service reception beside a converted church. Worship is voluntary; private family areas are not open to visitors."
      }
    },
    {
      "id": "loc:meadow",
      "name": "Meadow Observation Shelter",
      "source": {
        "description": "A small enclosed public observation room overlooking the open field. The unverified field beyond is excluded; quiet conditions are observations, not guaranteed immunity."
      }
    },
    {
      "id": "loc:perimeter",
      "name": "Containment Site 19 Public Record Perimeter",
      "source": {
        "description": "A protected former civic information shelter outside the sealed facility, containing permitted historical public summaries. No laboratory entry, pathogen samples or experimental equipment are accessible."
      }
    },
    {
      "id": "loc:checkpoint",
      "name": "North Road Civil Contact Office",
      "source": {
        "description": "A protected noncombat information point holding attributed settlement and travel reports. The distant Purifier camp and contested road segments are not accessible."
      }
    },
    {
      "id": "loc:overlook",
      "name": "Red Mile Observation Annex",
      "source": {
        "description": "An enclosed observation platform overlooking the distant damaged highway. It offers a limited public sighting record; entry onto the highway is not available."
      }
    },
    {
      "id": "loc:courtyard",
      "name": "Exposed Service Courtyard",
      "source": {
        "description": "An optional exposed courtyard outside the intact annex. A damaged service cart and an abandoned reserve crate are visible. The outer fence does not guarantee protection; the player can retreat through the marked return passage. The ordinary sheltered routes avoid this area."
      }
    }
  ],
  "source": {
    "title": "Zombie Apocalypse: Last Light",
    "description": "Eleven months after the collapse, a twenty-three-year-old traveller reaches Meridian's battered but inhabited refuge. Help restore a local communications link, trade scarce supplies, discover competing survivor communities and investigate conflicting reports without assuming that anyone owes you trust or loyalty. The dead are changing; the living still have choices.",
    "genre": "Post-apocalyptic / Zombie Horror / Survival Drama / Mystery / Optional Romance",
    "tags": [
      "zombie apocalypse",
      "survival",
      "settlements",
      "radio mystery",
      "resources",
      "found family",
      "optional romance",
      "independent choices"
    ],
    "premise": "Eleven months after the fictional Keth-Sigma catastrophe, displaced communities maintain scattered protected shelters. At twenty-three, the player is an independent traveller arriving at the Meridian Mall's intact public annex. Eleven individually authored residents and contacts have distinct occupations, goals, friendships and boundaries. No mandatory rescue or joining event occurs. Ordinary supplies are scarce. The reanimated sometimes show coordinated movement and repeat fragments of sounds, but apparent speech does not establish consciousness or a survivor's identity. The first regional objective is optional: verify a cooperative module, compare attributed civilian reports, assess a protected local relay and send a status packet. The exposed courtyard offers an optional risky cache encounter, with recorded rewards or withdrawal. Settlement cooperation, independent work and preserving historical evidence are alternatives. The outbreak's origin and the repeated radio fragments remain distinct unresolved questions. No real pathogen details, cure or experiment exists in the scenario.",
    "opening_scene": "Dusk gathers around the intact annex of Meridian Mall. Rain stains an abandoned shop sign; a dim lamp marks the covered public shelter entrance. An ordinary melody drifts from the supervised family area inside, but you cannot identify the singer from here. Juniper Cross is checking the arrival notice; Hana Kirishima folds a checked inventory sheet. June looks at your travel pack and says, 'The public refuge is open. The supply desk has its own terms. You can ask before deciding whether to stay.' Hana points out the marked route toward the garage and the covered walkway. Neither person has declared you a member of their group. The distant ruined highway is not a usable route. End before your reply.",
    "world_description": "The opening region comprises thirteen connected public locations, predominantly protected around the mall refuge, cooperative workshop, civil walkway, Radio Hill, Faithful reception and separate observation/contact shelters. The burned original garage, sealed research facility, ruined mall levels, distant Purifier camp and open highway are excluded. The optional exposed service courtyard contains a bounded reserve-cache encounter with success or costly withdrawal; the sheltered route bypasses it. The setting begins eleven months after the fictional catastrophe. Reanimated behavior is documented only through local attributed observation: movement, repeated sounds and occasional coordination do not prove motive, identity or a universal safe route. Communities disagree about relief and governance. The Faithful is a varied religious community with voluntary worship; the Purifiers and Collective are distant disputed reports, not automatic enemies or verified hive-mind entities. Abstract effort, supplies, and relay reserve units limit authored tasks; there is no continuous hunger, infection, health or combat simulator. No verified cure, mass casualty tally, global safety map or automatic evacuation is established.",
    "rules": "Player age twenty-three, ordinary independent traveller with chosen name, gender and background. Opening is a first meeting with the current refuge contacts, not a prior group history. Use actual locations, recorded notices, observations, resources, item changes and check outcomes. Do not narrate a successful repair, cure, rescue, group membership, attack, forced movement, infection, death or evacuation as an established mechanical outcome unless recorded. Threats are fictional and may create atmosphere; never provide real pathogen design, medical experimentation, actionable weapons tactics or hazardous equipment instructions. The public map consists of protected observation and service locations plus one optional exposed courtyard with a recorded abstract threat encounter and resource consequences. No tactical instructions, guaranteed combat victory or forced injury. No entry to sealed facilities, unsafe highway or distant faction camp. Distinguish attributed reports, faith, rumor and observations; no sound proves a live person, divine origin or harmless infected individual. Keep ordinary care and private records consent-based. Mika is eleven, remains supervised, has no romance route and must never be sexualized or given responsibility for hazardous work. All eligible adult relationships are optional and gradual; shelter, aid, supplies and gratitude never buy affection, ownership or consent. June is a verified adult, Dai has a left forearm prosthesis, and Miguel's interpretations are personal beliefs. The player may stay independent, work, refuse contact or request support without a forced party. Remote groups have no guaranteed allegiance. A sent status packet is not a response. Do not invent completed transport or military operations. Let survivors disagree, rest, maintain relationships and pursue their own goals. End before the player's decision.",
    "tone": "Bleak but humane survival anime: damaged architecture, distant unsettling movement, radio static, quiet community meals, exhausted humor, difficult resource choices and moments of hope. Horror comes from uncertainty rather than constant gore.",
    "narrator_style": "Second person with precise observed details, distinct natural voices and meaningful pauses. Show verified public reports only in their scope. Respect disability, childhood and private histories. Do not automatically escalate ordinary scenes into attacks.",
    "player_role": "A twenty-three-year-old independent traveller who has reached the public Meridian refuge. Choose your own background, degree of cooperation and relationships. No assigned military expertise, immunity or savior role.",
    "cover_art": "assets/covers/scenario15.jpg",
    "opening_suggestions": [
      "Ask June about the refuge",
      "Ask Hana about the public supply desk",
      "Visit the cooperative workshop",
      "Check whether the community has a radio contact desk",
      "Remain independent and explore the public walkway"
    ],
    "lore": [
      {
        "name": "The catastrophe",
        "type": "history",
        "description": "A fictional outbreak disrupted ordinary life eleven months ago. The precise origin is unverified in the opening; no real mechanism or cure is supplied."
      },
      {
        "name": "Observed reanimated behavior",
        "type": "phenomenon",
        "description": "Some reports describe coordinated movement and repeated sounds. A report does not identify a conscious sender or prove a safe route."
      },
      {
        "name": "Meridian refuge",
        "type": "faction",
        "description": "A cooperative public shelter with separate private spaces, limited supplies and supervised child care. Admission is not a loyalty oath."
      },
      {
        "name": "The Faithful",
        "type": "faction",
        "description": "A nearby religious community with voluntary worship and public shared services. Its members hold differing interpretations."
      },
      {
        "name": "Distant factions",
        "type": "politics",
        "description": "Reports describe Purifier checkpoints and Collective settlements. Their conduct and whereabouts require independent confirmation; the camps are not accessible."
      },
      {
        "name": "Radio Hill",
        "type": "technology",
        "description": "The protected local communications shelter has limited reserve units and an abstract status assessment. A sent packet establishes no live reply."
      },
      {
        "name": "Closure records",
        "type": "mystery",
        "description": "The public perimeter holds permitted historical summaries of the facility closure. Their discrepancy does not establish causation or immunity."
      },
      {
        "name": "Exposed courtyard",
        "type": "location",
        "description": "An optional reserve-cache encounter may resolve in a bounded recovery or resource-consuming withdrawal. Sheltered routes bypass it; no full combat or dynamic infection simulation is implemented."
      }
    ],
    "playerSocial": {
      "ageYears": 23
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
      "entryLocationId": "loc:entrance",
      "travelLinks": [
        {
          "from": "loc:entrance",
          "to": "loc:shelter"
        },
        {
          "from": "loc:shelter",
          "to": "loc:entrance"
        },
        {
          "from": "loc:entrance",
          "to": "loc:garage"
        },
        {
          "from": "loc:garage",
          "to": "loc:entrance"
        },
        {
          "from": "loc:entrance",
          "to": "loc:walkway"
        },
        {
          "from": "loc:walkway",
          "to": "loc:entrance"
        },
        {
          "from": "loc:shelter",
          "to": "loc:stores"
        },
        {
          "from": "loc:stores",
          "to": "loc:shelter"
        },
        {
          "from": "loc:shelter",
          "to": "loc:infirmary"
        },
        {
          "from": "loc:infirmary",
          "to": "loc:shelter"
        },
        {
          "from": "loc:stores",
          "to": "loc:garage"
        },
        {
          "from": "loc:garage",
          "to": "loc:stores"
        },
        {
          "from": "loc:infirmary",
          "to": "loc:walkway"
        },
        {
          "from": "loc:walkway",
          "to": "loc:infirmary"
        },
        {
          "from": "loc:garage",
          "to": "loc:walkway"
        },
        {
          "from": "loc:walkway",
          "to": "loc:garage"
        },
        {
          "from": "loc:walkway",
          "to": "loc:radio"
        },
        {
          "from": "loc:radio",
          "to": "loc:walkway"
        },
        {
          "from": "loc:walkway",
          "to": "loc:faithful"
        },
        {
          "from": "loc:faithful",
          "to": "loc:walkway"
        },
        {
          "from": "loc:walkway",
          "to": "loc:meadow"
        },
        {
          "from": "loc:meadow",
          "to": "loc:walkway"
        },
        {
          "from": "loc:radio",
          "to": "loc:checkpoint"
        },
        {
          "from": "loc:checkpoint",
          "to": "loc:radio"
        },
        {
          "from": "loc:faithful",
          "to": "loc:checkpoint"
        },
        {
          "from": "loc:checkpoint",
          "to": "loc:faithful"
        },
        {
          "from": "loc:meadow",
          "to": "loc:perimeter"
        },
        {
          "from": "loc:perimeter",
          "to": "loc:meadow"
        },
        {
          "from": "loc:checkpoint",
          "to": "loc:perimeter"
        },
        {
          "from": "loc:perimeter",
          "to": "loc:checkpoint"
        },
        {
          "from": "loc:checkpoint",
          "to": "loc:overlook"
        },
        {
          "from": "loc:overlook",
          "to": "loc:checkpoint"
        },
        {
          "from": "loc:entrance",
          "to": "loc:courtyard"
        },
        {
          "from": "loc:courtyard",
          "to": "loc:entrance"
        },
        {
          "from": "loc:garage",
          "to": "loc:courtyard"
        },
        {
          "from": "loc:courtyard",
          "to": "loc:garage"
        }
      ]
    },
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:kaori",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:shelter",
              "activity": "rest"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:shelter",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:sergei",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:garage",
              "activity": "work"
            },
            {
              "minuteOfDay": 170,
              "locationId": "loc:walkway",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:checkpoint",
              "activity": "work"
            },
            {
              "minuteOfDay": 630,
              "locationId": "loc:entrance",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:shelter",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:riley",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:radio",
              "activity": "work"
            },
            {
              "minuteOfDay": 320,
              "locationId": "loc:shelter",
              "activity": "rest"
            },
            {
              "minuteOfDay": 500,
              "locationId": "loc:radio",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:shelter",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:miguel",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:faithful",
              "activity": "work"
            },
            {
              "minuteOfDay": 320,
              "locationId": "loc:stores",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:faithful",
              "activity": "work"
            },
            {
              "minuteOfDay": 860,
              "locationId": "loc:faithful",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:june",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:entrance",
              "activity": "converse"
            },
            {
              "minuteOfDay": 65,
              "locationId": "loc:meadow",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:perimeter",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:radio",
              "activity": "converse"
            },
            {
              "minuteOfDay": 840,
              "locationId": "loc:shelter",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:hana",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:entrance",
              "activity": "work"
            },
            {
              "minuteOfDay": 60,
              "locationId": "loc:stores",
              "activity": "work"
            },
            {
              "minuteOfDay": 340,
              "locationId": "loc:garage",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 570,
              "locationId": "loc:shelter",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:shelter",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:dai",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:garage",
              "activity": "work"
            },
            {
              "minuteOfDay": 320,
              "locationId": "loc:infirmary",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:garage",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:shelter",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:yuki",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:stores",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:shelter",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:sora",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:stores",
              "activity": "work"
            },
            {
              "minuteOfDay": 350,
              "locationId": "loc:shelter",
              "activity": "converse"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:radio",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:shelter",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:tetsu",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:garage",
              "activity": "work"
            },
            {
              "minuteOfDay": 350,
              "locationId": "loc:stores",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:garage",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:shelter",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:mika",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:shelter",
              "activity": "idle"
            },
            {
              "minuteOfDay": 240,
              "locationId": "loc:shelter",
              "activity": "rest"
            },
            {
              "minuteOfDay": 500,
              "locationId": "loc:shelter",
              "activity": "idle"
            },
            {
              "minuteOfDay": 800,
              "locationId": "loc:shelter",
              "activity": "rest"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "care",
          "actorId": "npc:kaori",
          "goalId": "public-needs",
          "locationId": "loc:infirmary",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "care-needs": "complete"
          },
          "publicNotice": "Kaori has completed the nonidentifying ordinary care-needs summary."
        },
        {
          "id": "route",
          "actorId": "npc:sergei",
          "goalId": "route-board",
          "locationId": "loc:garage",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "route-summary": "complete"
          },
          "publicNotice": "Sergei has updated the public sheltered-route summary; it is not a guarantee about every distant road."
        },
        {
          "id": "contacts",
          "actorId": "npc:riley",
          "goalId": "contact-index",
          "locationId": "loc:radio",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "contact-index": "complete"
          },
          "publicNotice": "Riley has indexed attributed public message fragments and relay-status reports."
        },
        {
          "id": "terms",
          "actorId": "npc:miguel",
          "goalId": "shelter-terms",
          "locationId": "loc:faithful",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "shelter-terms": "complete"
          },
          "publicNotice": "Miguel has prepared the voluntary shared-service and shelter terms."
        },
        {
          "id": "entrance",
          "actorId": "npc:june",
          "goalId": "entrance-report",
          "locationId": "loc:entrance",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "entrance-report": "complete"
          },
          "publicNotice": "June has recorded the entrance's observed conditions without declaring the whole district safe."
        },
        {
          "id": "parts",
          "actorId": "npc:dai",
          "goalId": "parts-list",
          "locationId": "loc:garage",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "parts-list": "complete"
          },
          "publicNotice": "Dai has checked the approved common equipment-parts tally."
        },
        {
          "id": "supply",
          "actorId": "npc:yuki",
          "goalId": "care-tally",
          "locationId": "loc:infirmary",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "care-tally": "complete"
          },
          "publicNotice": "Yuki has completed the nonidentifying ordinary supply tally."
        },
        {
          "id": "reserve",
          "actorId": "npc:sora",
          "goalId": "reserve-count",
          "locationId": "loc:stores",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "reserve-count": "complete"
          },
          "publicNotice": "Sora has verified the public reserve tally and separated unconfirmed deliveries."
        },
        {
          "id": "bench",
          "actorId": "npc:tetsu",
          "goalId": "bench-status",
          "locationId": "loc:garage",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "bench-status": "complete"
          },
          "publicNotice": "Tetsu has verified the permitted practice-module test conditions."
        }
      ],
      "timedEvents": [
        {
          "id": "reserve-release",
          "dueMinute": 25,
          "facts": {
            "reserve-window": "open"
          },
          "publicNotice": "The public supply desk releases a verified limited reserve offer. Distribution is independent of joining a faction.",
          "witnessLocationId": "loc:stores"
        },
        {
          "id": "workshop-window",
          "dueMinute": 45,
          "facts": {
            "workshop-window": "open"
          },
          "publicNotice": "The cooperative posts its approved low-risk equipment-module assessment. A verified result may support the relay-status check; no whole vehicle is certified.",
          "witnessLocationId": "loc:garage"
        },
        {
          "id": "care-window",
          "dueMinute": 65,
          "facts": {
            "care-window": "open"
          },
          "publicNotice": "The infirmary posts a voluntary one-unit supply contribution to ordinary care. No treatment or personal information is exchanged for donations.",
          "witnessLocationId": "loc:infirmary"
        },
        {
          "id": "contact-release",
          "dueMinute": 90,
          "facts": {
            "contact-window": "open"
          },
          "publicNotice": "The civil contact office releases attributed settlement and route reports. Several distant routes remain unverified, and no group is declared safe or hostile solely from a rumor.",
          "witnessLocationId": "loc:checkpoint"
        },
        {
          "id": "relay-window",
          "dueMinute": 115,
          "facts": {
            "relay-window": "open"
          },
          "publicNotice": "Radio Hill opens its fictional protected relay-status test. An approved module result is required. A functioning local relay does not prove any distant transmission is live.",
          "witnessLocationId": "loc:radio"
        },
        {
          "id": "site-window",
          "dueMinute": 145,
          "facts": {
            "site-window": "open"
          },
          "publicNotice": "The perimeter record shelter releases two permitted historical public summaries of the facility closure. No sealed laboratory material is accessible.",
          "witnessLocationId": "loc:perimeter"
        },
        {
          "id": "priority-window",
          "dueMinute": 175,
          "facts": {
            "priority-window": "open",
            "priority": "unassigned"
          },
          "publicNotice": "The supply desk opens two optional limited reserve commitments: local shelter support or a future civilian-contact assessment. Neither commits anyone to travel.",
          "witnessLocationId": "loc:stores"
        },
        {
          "id": "message-window",
          "dueMinute": 200,
          "facts": {
            "message-window": "open"
          },
          "publicNotice": "The relay desk accepts a verified civilian status packet. Sending it does not establish an answering survivor or an evacuation route.",
          "witnessLocationId": "loc:radio"
        },
        {
          "id": "courtyard-pressure",
          "dueMinute": 70,
          "facts": {
            "yard-pressure": "present"
          },
          "publicNotice": "Beyond the courtyard fence, a reanimated figure repeats a fragment of an old public announcement. More movement is visible beyond the boundary. An optional abstract reserve-cache encounter is available; the sheltered routes remain separate.",
          "witnessLocationId": "loc:courtyard"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "first-shelter",
        "kind": "personal",
        "publicTitle": "A place to recover",
        "priority": 72,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:stores"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:stores"
          }
        ],
        "publicResolution": "The limited personal reserve has been allocated without requiring a faction agreement.",
        "steps": [
          {
            "id": "reserve",
            "publicHint": "Review and collect the verified limited reserve offer if you wish.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:stores"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "reserve-claim",
                "value": "recorded"
              }
            ]
          }
        ]
      },
      {
        "id": "last-light",
        "kind": "discovery",
        "publicTitle": "A signal for the living",
        "priority": 92,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:entrance"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:radio"
          }
        ],
        "publicResolution": "The local relay has passed its fictional assessment and accepted a verified status packet. A response and any future departure remain uncertain.",
        "steps": [
          {
            "id": "module",
            "publicHint": "Assess the permitted cooperative practice module.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:garage"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "module-status",
                "value": "verified"
              }
            ]
          },
          {
            "id": "reports",
            "publicHint": "Read the attributed civilian-contact reports.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:checkpoint"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "contact-reviewed",
                "value": "yes"
              }
            ]
          },
          {
            "id": "relay",
            "publicHint": "Verify the protected local relay test.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:radio"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "relay-status",
                "value": "verified"
              }
            ]
          },
          {
            "id": "packet",
            "publicHint": "Send the verified status packet when the desk opens.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:radio"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "status-packet",
                "value": "sent"
              }
            ]
          }
        ]
      },
      {
        "id": "ordinary-care",
        "kind": "personal",
        "publicTitle": "Keep the refuge running",
        "priority": 66,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:infirmary"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:infirmary"
          }
        ],
        "publicResolution": "A voluntary supply unit has been credited to the ordinary care reserve.",
        "steps": [
          {
            "id": "contribution",
            "publicHint": "Contribute to the public reserve if you choose; nobody owes you affection or testimony.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:infirmary"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "care-contribution",
                "value": "recorded"
              }
            ]
          }
        ]
      },
      {
        "id": "closure",
        "kind": "mystery",
        "publicTitle": "An incomplete departure record",
        "priority": 73,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:perimeter"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:perimeter"
          }
        ],
        "publicResolution": "The dated closure summaries contain a verified discrepancy. Its cause and the origin of the outbreak remain unresolved.",
        "steps": [
          {
            "id": "compare",
            "publicHint": "Compare the two permitted historical summaries when available.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:perimeter"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "site-evidence",
                "value": "verified"
              }
            ]
          }
        ]
      },
      {
        "id": "next-season",
        "kind": "personal",
        "publicTitle": "What should remain?",
        "priority": 64,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:stores"
          },
          {
            "kind": "factEquals",
            "key": "priority-window",
            "value": "open"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:stores"
          }
        ],
        "publicResolution": "A limited voluntary reserve commitment has been recorded; no departure or allegiance has been imposed.",
        "steps": [
          {
            "id": "choose",
            "publicHint": "You may reserve two units for local shelter support, or choose the separate contact-assessment offer.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:stores"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "priority-recorded",
                "value": "yes"
              }
            ]
          }
        ]
      },
      {
        "id": "voices-outside",
        "kind": "conflict",
        "priority": 76,
        "publicTitle": "The voices outside",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:courtyard"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:courtyard"
          }
        ],
        "publicResolution": "The optional encounter has resolved with either a recorded recovery or a withdrawal. The exposed area is not permanently safe.",
        "steps": [
          {
            "id": "encounter",
            "publicHint": "The exposed cache is optional. Attempt its bounded encounter when the pressure notice appears, or leave through the marked return route.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:courtyard"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "yard-encounter",
                "value": "resolved"
              }
            ]
          }
        ]
      }
    ],
    "rpg": {
      "resources": [
        {
          "id": "effort",
          "label": "Work effort",
          "initial": 8,
          "max": 8
        },
        {
          "id": "supplies",
          "label": "Personal supply units",
          "initial": 4,
          "max": 10
        },
        {
          "id": "power",
          "label": "Relay reserve units",
          "initial": 3,
          "max": 6
        }
      ],
      "skills": [
        {
          "id": "procedure",
          "label": "Civilian records and agreements",
          "modifier": 0
        },
        {
          "id": "craft",
          "label": "Fictional equipment assessment",
          "modifier": 2
        },
        {
          "id": "observe",
          "label": "Public observation",
          "modifier": 2
        },
        {
          "id": "records",
          "label": "Document comparison",
          "modifier": 2
        }
      ],
      "items": [
        {
          "id": "ration",
          "label": "Meal and rest",
          "initial": 3,
          "maxQuantity": 5,
          "minutes": 15,
          "effects": {
            "effort": 4
          }
        },
        {
          "id": "cell",
          "label": "Approved relay reserve cell",
          "initial": 1,
          "maxQuantity": 3,
          "minutes": 10,
          "effects": {
            "power": 2
          }
        }
      ],
      "checks": [
        {
          "id": "claim-reserve",
          "label": "Collect the verified limited cooperative reserve",
          "locationId": "loc:stores",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {},
          "requiresFacts": {
            "reserve-window": "open"
          },
          "success": {
            "facts": {
              "reserve-claim": "recorded"
            },
            "text": "The desk allocates two personal supply units and one meal under its posted offer, within your inventory limits. This creates no faction allegiance.",
            "xp": 8,
            "resources": {
              "supplies": 2
            },
            "items": {
              "ration": 1
            }
          },
          "failure": {
            "facts": {},
            "text": "The procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "module-test",
          "label": "Assess the approved practice equipment module",
          "locationId": "loc:garage",
          "skill": "craft",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "effort": 1,
            "supplies": 1
          },
          "requiresFacts": {
            "workshop-window": "open"
          },
          "success": {
            "facts": {
              "module-status": "verified"
            },
            "text": "The fictional protected practice test records a usable module result. No dangerous equipment or vehicle has been repaired.",
            "xp": 15
          },
          "failure": {
            "facts": {
              "module-status": "inconclusive"
            },
            "text": "The approved module test is inconclusive. Its abstract effort and supply costs remain recorded.",
            "xp": 2
          },
          "maxAttempts": 3
        },
        {
          "id": "support-care",
          "label": "Contribute one supply unit to the public care reserve",
          "locationId": "loc:infirmary",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "supplies": 1
          },
          "requiresFacts": {
            "care-window": "open"
          },
          "success": {
            "facts": {
              "care-contribution": "recorded"
            },
            "text": "The desk records one donated supply unit for ordinary care. No medical intervention, information or personal obligation is implied.",
            "xp": 8
          },
          "failure": {
            "facts": {},
            "text": "The procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "review-contact",
          "label": "Review the attributed public civilian-contact reports",
          "locationId": "loc:checkpoint",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "effort": 1
          },
          "requiresFacts": {
            "contact-window": "open"
          },
          "success": {
            "facts": {
              "contact-reviewed": "yes"
            },
            "text": "You record confirmed public entries separately from unverified routes and disputed settlement reports. No distant rescue or safe route is assumed.",
            "xp": 10
          },
          "failure": {
            "facts": {},
            "text": "The procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "relay-test",
          "label": "Run the approved fictional relay-status assessment",
          "locationId": "loc:radio",
          "skill": "craft",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "effort": 1,
            "power": 1
          },
          "requiresFacts": {
            "relay-window": "open",
            "module-status": "verified"
          },
          "success": {
            "facts": {
              "relay-status": "verified"
            },
            "text": "The protected display verifies local relay operation. This is not evidence of a live distant correspondent.",
            "xp": 18
          },
          "failure": {
            "facts": {
              "relay-status": "inconclusive"
            },
            "text": "The protected status test remains inconclusive; the recorded resource cost stands.",
            "xp": 2
          },
          "maxAttempts": 3
        },
        {
          "id": "meadow-observation",
          "label": "Compare the permitted meadow observation entries",
          "locationId": "loc:meadow",
          "skill": "observe",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "effort": 1
          },
          "requiresFacts": {},
          "success": {
            "facts": {
              "meadow-record": "verified"
            },
            "text": "The public entries agree about a limited period of quiet observation. They do not establish a permanently safe or infection-free zone.",
            "xp": 10
          },
          "failure": {
            "facts": {
              "meadow-record": "inconclusive"
            },
            "text": "The observations differ in scope. No safety assurance is established.",
            "xp": 2
          },
          "maxAttempts": 2
        },
        {
          "id": "site-compare",
          "label": "Compare the permitted closure summaries",
          "locationId": "loc:perimeter",
          "skill": "records",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "effort": 1
          },
          "requiresFacts": {
            "site-window": "open"
          },
          "success": {
            "facts": {
              "site-evidence": "verified"
            },
            "text": "The dated summaries disagree about the scope of a closure notice. The record discrepancy warrants review, not a conclusion about outbreak origin, immunity or treatment.",
            "xp": 12
          },
          "failure": {
            "facts": {
              "site-evidence": "inconclusive"
            },
            "text": "The permitted summaries cannot yet be reconciled.",
            "xp": 2
          },
          "maxAttempts": 3
        },
        {
          "id": "overlook-record",
          "label": "Record the attributed public highway observation",
          "locationId": "loc:overlook",
          "skill": "observe",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "effort": 1
          },
          "requiresFacts": {},
          "success": {
            "facts": {
              "highway-record": "verified"
            },
            "text": "The observation annex supplies a limited dated movement report. It establishes neither a clear crossing nor a safe travel method.",
            "xp": 10
          },
          "failure": {
            "facts": {
              "highway-record": "inconclusive"
            },
            "text": "The report is too incomplete to support a route conclusion.",
            "xp": 2
          },
          "maxAttempts": 2
        },
        {
          "id": "reserve-shelter",
          "label": "Commit two supply units to local shelter reserves",
          "locationId": "loc:stores",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "supplies": 2
          },
          "requiresFacts": {
            "priority-window": "open",
            "priority": "unassigned"
          },
          "success": {
            "facts": {
              "priority": "shelter",
              "priority-recorded": "yes"
            },
            "text": "Two units are credited to the local shelter reserve. The contribution does not compel anyone to stay or join your group.",
            "xp": 10
          },
          "failure": {
            "facts": {},
            "text": "The procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "reserve-contact",
          "label": "Commit two supply units to a future contact assessment",
          "locationId": "loc:stores",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "supplies": 2
          },
          "requiresFacts": {
            "priority-window": "open",
            "priority": "unassigned"
          },
          "success": {
            "facts": {
              "priority": "contact",
              "priority-recorded": "yes"
            },
            "text": "Two units are reserved for a future voluntary civilian-contact assessment. No expedition, departure or arrival is recorded.",
            "xp": 10
          },
          "failure": {
            "facts": {},
            "text": "The procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "send-status",
          "label": "Send the verified civilian status packet",
          "locationId": "loc:radio",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "power": 1
          },
          "requiresFacts": {
            "message-window": "open",
            "relay-status": "verified",
            "contact-reviewed": "yes"
          },
          "success": {
            "facts": {
              "status-packet": "sent"
            },
            "text": "The local relay accepts your verified civilian status packet. It requests ordinary contact and records uncertainty. No reply, rescue or evacuation is established.",
            "xp": 20
          },
          "failure": {
            "facts": {},
            "text": "The procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "courtyard-encounter",
          "label": "Attempt the exposed reserve-cache encounter",
          "locationId": "loc:courtyard",
          "skill": "observe",
          "dc": 12,
          "minutes": 15,
          "costs": {
            "effort": 2
          },
          "maxAttempts": 1,
          "requiresFacts": {
            "yard-pressure": "present"
          },
          "success": {
            "facts": {
              "yard-encounter": "resolved",
              "yard-result": "recovered"
            },
            "xp": 18,
            "resources": {
              "supplies": 2
            },
            "items": {
              "cell": 1
            },
            "text": "The encounter resolves successfully. You return from the immediate cache with two supply units and one spare relay cell, within capacity. The figures outside remain a threat; no route is certified safe."
          },
          "failure": {
            "facts": {
              "yard-encounter": "resolved",
              "yard-result": "withdrawn"
            },
            "xp": 4,
            "resources": {
              "effort": -1
            },
            "text": "The encounter becomes untenable. You abandon the cache, expend one additional effort point and withdraw to the courtyard return boundary. No item is recovered; retreat via a recorded route remains available."
          }
        }
      ],
      "xpThresholds": [
        20,
        50,
        90,
        145,
        220
      ]
    },
    "content_rating": "mature",
    "rpg_enabled": true
  }
}''';
