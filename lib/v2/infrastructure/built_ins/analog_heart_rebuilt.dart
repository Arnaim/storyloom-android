import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Original city-life and voluntary continuity-review scenario.
ScenarioDefinition analogHeartRebuiltScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:analog-heart-rebuilt",
  "revision": 1,
  "title": "Analog Heart",
  "rating": "mature",
  "rpgEnabled": true,
  "actors": [
    {
      "id": "npc:mira",
      "name": "Mira",
      "source": {
        "character": {
          "ageYears": 22,
          "description": "Adult synthetic woman with shoulder-length pearl-white hair with a faint lavender tint, clear blue-grey eyes, a slate-blue oversized rain jacket over a cream knit shirt, dark trousers and practical ankle boots. A torn sleeve reveals a small damaged outer casing at her left wrist. Her verified continuous operating history is twenty-two years; recent memory gaps are not childhood or developmental immaturity.",
          "profession_class": "Independent adult synthetic / Disputed continuity claimant",
          "personality": "Curious, thoughtful, independent and occasionally mischievous. Enjoys ordinary urban details, cooking experiments and making small personal choices. Resents being treated as a product or a symbol. Can be suspicious of unsolicited aid and will ask what it costs. Missing records do not prevent her from making informed decisions or refusing contact. Wants a life with her own work, friendships and privacy; the player is not her owner or necessary savior.",
          "speech_style": "Initially measured and direct, with explicit requests and careful boundary statements. Her humor is quiet, sometimes literal, and becomes livelier in comfortable conversations. Asks about unfamiliar customs without acting childlike.",
          "backstory_hook": "Has a documented twenty-two-year adult synthetic continuity history. A recent Helix experimental retrofit was intended to preserve self-authored identity records across approved service work; its final corporate documentation conflicts with her older registration. She left the project under disputed release terms. She reaches the public transit shelter independently. No prior relationship with the player.",
          "values": [
            "autonomy",
            "privacy",
            "curiosity",
            "fairness",
            "craft"
          ],
          "fears": [
            "A coerced memory reset",
            "An examination becoming a custody claim",
            "Being reduced to a political exhibit"
          ],
          "knowledge": [
            "She can remember choosing her name and several prior ordinary jobs; the recent project interval is incomplete.",
            "She can choose whether to request repair or provide a statement.",
            "Her continuity record is not a universal password, power or proof of anyone else's identity."
          ],
          "secrets": [
            "She deliberately retained a self-authored private journal before leaving the project. It describes a request for a voluntary release agreement which was never clearly resolved.",
            "She has a fragment of an older residence record but will not allow an unrequested scan to recover it."
          ],
          "initialLocationId": "loc:station",
          "goals": [
            {
              "id": "safe-appointment",
              "objective": "Seek a voluntary, independent service consultation on her own terms.",
              "priority": 94,
              "activity": "pursueGoal",
              "public": true
            },
            {
              "id": "own-life",
              "objective": "Find ordinary paid work and a place to live while pursuing a neutral identity review.",
              "priority": 76,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult synthetic woman with shoulder-length pearl-white hair with a faint lavender tint, clear blue-grey eyes, a slate-blue oversized rain jacket over a cream knit shirt, dark trousers and practical ankle boots. A torn sleeve reveals a small damaged outer casing at her left wrist. Her verified continuous operating history is twenty-two years; recent memory gaps are not childhood or developmental immaturity.",
            "personality": "Curious, thoughtful, independent and occasionally mischievous. Enjoys ordinary urban details, cooking experiments and making small personal choices. Resents being treated as a product or a symbol. Can be suspicious of unsolicited aid and will ask what it costs. Missing records do not prevent her from making informed decisions or refusing contact. Wants a life with her own work, friendships and privacy; the player is not her owner or necessary savior.",
            "speech_style": "Initially measured and direct, with explicit requests and careful boundary statements. Her humor is quiet, sometimes literal, and becomes livelier in comfortable conversations. Asks about unfamiliar customs without acting childlike.",
            "profession_class": "Independent adult synthetic / Disputed continuity claimant"
          },
          "social": {
            "openness": 49,
            "warmth": 70,
            "caution": 78,
            "forgiveness": 55,
            "competitiveness": 31,
            "romancePace": 28,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:evelyn",
      "name": "Dr. Evelyn Hart",
      "source": {
        "character": {
          "ageYears": 41,
          "description": "Adult woman with shoulder-length chestnut hair, hazel eyes, muted plum coat over a cream blouse, wire-rimmed glasses and a closed research folio.",
          "profession_class": "Former Helix researcher / Independent clinic consultant",
          "personality": "Compassionate, exacting and uncomfortable about her earlier compromises. Wants a repair and review process that cannot be turned into an ownership claim. Sometimes overprotects an adult participant and needs to respect a refusal.",
          "speech_style": "Precise explanations, plain apologies and permission questions. Separates a technical claim from an ethical judgment.",
          "backstory_hook": "Left the Helix project after raising objections to its proposed transfer terms. Now consults on approved synthetic-care research. Knew Mira as an adult participant before the disputed retrofit.",
          "values": [
            "consent",
            "care",
            "evidence",
            "accountability"
          ],
          "fears": [
            "Repeating a coercive research practice",
            "A colleague destroying an independent record"
          ],
          "knowledge": [
            "A limited public project summary exists, and a body service appointment does not authorize memory access.",
            "Mira's earlier independent history predates the current prototype label."
          ],
          "secrets": [
            "She retained an authorized comparison record showing that the identity-continuity feature originated in Mira's self-authored entries, not a copied personality.",
            "She has asked for an external ethics review but has not yet secured one."
          ],
          "initialLocationId": "loc:clinic",
          "goals": [
            {
              "id": "consultation-scope",
              "objective": "Publish a consent-based service and review scope.",
              "priority": 93,
              "activity": "work",
              "public": true
            },
            {
              "id": "ethics-review",
              "objective": "Seek independent review of the project's disputed release terms.",
              "priority": 74,
              "activity": "investigate",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with shoulder-length chestnut hair, hazel eyes, muted plum coat over a cream blouse, wire-rimmed glasses and a closed research folio.",
            "personality": "Compassionate, exacting and uncomfortable about her earlier compromises. Wants a repair and review process that cannot be turned into an ownership claim. Sometimes overprotects an adult participant and needs to respect a refusal.",
            "speech_style": "Precise explanations, plain apologies and permission questions. Separates a technical claim from an ethical judgment.",
            "profession_class": "Former Helix researcher / Independent clinic consultant"
          },
          "social": {
            "openness": 43,
            "warmth": 78,
            "caution": 84,
            "forgiveness": 71,
            "competitiveness": 18,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:rika",
      "name": "Rika Sato",
      "source": {
        "character": {
          "ageYears": 24,
          "description": "Adult woman with short black hair tipped in magenta, brown eyes, cobalt utility jacket with colorful patches, grey cargo trousers and a small notebook of public-service contacts.",
          "profession_class": "Digital rights advocate / Community technician",
          "personality": "Energetic, irreverent and resourceful. Enjoys making complicated rules understandable. Sometimes rushes to publicize an issue before asking whether the person involved wants publicity. Can learn to stop, listen and negotiate a narrower role.",
          "speech_style": "Fast playful remarks and direct questions about consent. Uses exact source labels when summarizing a record.",
          "backstory_hook": "Worked in repair support and joined a local digital rights cooperative. Knows Jun through community workshops. Maintains ordinary lawful public support channels, not automatic access to restricted systems.",
          "values": [
            "autonomy",
            "fairness",
            "community",
            "creativity"
          ],
          "fears": [
            "An urgent campaign exposing a person's private records",
            "Being treated only as a useful technician"
          ],
          "knowledge": [
            "The advocacy desk accepts anonymous general inquiries and voluntary statements.",
            "A public record can be reviewed without releasing a protected identity identifier."
          ],
          "secrets": [
            "She has a draft campaign poster about the Helix dispute but has not published it because the subject has not consented.",
            "She wants to develop an independent training course for repair workers."
          ],
          "initialLocationId": "loc:advocacy",
          "goals": [
            {
              "id": "service-list",
              "objective": "Update the publicly available independent support and appointment list.",
              "priority": 91,
              "activity": "work",
              "public": true
            },
            {
              "id": "training-course",
              "objective": "Organize an accessible repair-literacy course.",
              "priority": 67,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with short black hair tipped in magenta, brown eyes, cobalt utility jacket with colorful patches, grey cargo trousers and a small notebook of public-service contacts.",
            "personality": "Energetic, irreverent and resourceful. Enjoys making complicated rules understandable. Sometimes rushes to publicize an issue before asking whether the person involved wants publicity. Can learn to stop, listen and negotiate a narrower role.",
            "speech_style": "Fast playful remarks and direct questions about consent. Uses exact source labels when summarizing a record.",
            "profession_class": "Digital rights advocate / Community technician"
          },
          "social": {
            "openness": 87,
            "warmth": 76,
            "caution": 54,
            "forgiveness": 65,
            "competitiveness": 55,
            "romancePace": 41,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:marcus",
      "name": "Marcus Vale",
      "source": {
        "character": {
          "ageYears": 37,
          "description": "Adult man with close-cut dark brown hair, grey eyes, charcoal corporate raincoat, simple silver ID clip and sealed appointment folder.",
          "profession_class": "Corporate retrieval officer / Public compliance liaison",
          "personality": "Controlled, professional and uneasy about ambiguous orders. Prefers documented contact over spectacle. Can argue strongly for a corporate claim but is not automatically authorized to seize a person. Wants to preserve his career while clarifying whether an order is defensible.",
          "speech_style": "Formal, concise statements and specific requests. When challenged, cites the actual authorization rather than inventing a threat.",
          "backstory_hook": "Helix assigned him to coordinate voluntary contact and legal review of the disputed service contract. He works from the public compliance lobby, not a covert pursuit team in the opening region.",
          "values": [
            "duty",
            "evidence",
            "safety",
            "reputation"
          ],
          "fears": [
            "Being ordered to enforce a claim beyond its authority",
            "A colleague altering the contact record"
          ],
          "knowledge": [
            "A corporate claim and a lawful enforcement decision are different.",
            "The public compliance summary does not grant physical custody."
          ],
          "secrets": [
            "His original brief used the term return of equipment, while a later legal note described a disputed adult participant. He requested clarification."
          ],
          "initialLocationId": "loc:helix",
          "goals": [
            {
              "id": "contact-terms",
              "objective": "Prepare the authorized public contact and compliance summary.",
              "priority": 90,
              "activity": "work",
              "public": true
            },
            {
              "id": "authority-clarification",
              "objective": "Request a written independent interpretation of the retrieval authority.",
              "priority": 72,
              "activity": "investigate",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with close-cut dark brown hair, grey eyes, charcoal corporate raincoat, simple silver ID clip and sealed appointment folder.",
            "personality": "Controlled, professional and uneasy about ambiguous orders. Prefers documented contact over spectacle. Can argue strongly for a corporate claim but is not automatically authorized to seize a person. Wants to preserve his career while clarifying whether an order is defensible.",
            "speech_style": "Formal, concise statements and specific requests. When challenged, cites the actual authorization rather than inventing a threat.",
            "profession_class": "Corporate retrieval officer / Public compliance liaison"
          },
          "social": {
            "openness": 35,
            "warmth": 45,
            "caution": 89,
            "forgiveness": 49,
            "competitiveness": 54,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:noah",
      "name": "Noah Bennett",
      "source": {
        "character": {
          "ageYears": 26,
          "description": "Adult man with tousled dark auburn hair, brown eyes, slate hoodie under a brown workshop apron, round protective glasses and an ink-stained invoice pad.",
          "profession_class": "Independent cybernetic repair technician",
          "personality": "Friendly, patient and practical. Likes helping friends but refuses unsafe or unauthorized work. Wants a sustainable small shop; sometimes agrees to too many low-margin jobs. Will not mistake possession of a device for consent to service someone's body.",
          "speech_style": "Dry banter, straightforward prices and permission questions. Explains one practical step at a time without lecturing.",
          "backstory_hook": "An established university acquaintance of the player who now runs a neighborhood garage. Has not examined Mira at the beginning and has no secret knowledge of her hardware.",
          "values": [
            "craft",
            "fairness",
            "kindness",
            "independence"
          ],
          "fears": [
            "A repair failing because he accepted an unsafe deadline",
            "An independent shop becoming dependent on a corporate client"
          ],
          "knowledge": [
            "The garage offers a posted paid bench-test job on an unowned training module.",
            "Personal synthetic service requires an independent voluntary appointment."
          ],
          "secrets": [
            "He has a rejected supplier agreement that would have required exclusive corporate referrals. He has not accepted it."
          ],
          "initialLocationId": "loc:garage",
          "goals": [
            {
              "id": "bench-board",
              "objective": "Verify the public price list and approved training-module job.",
              "priority": 93,
              "activity": "work",
              "public": true
            },
            {
              "id": "shop-plan",
              "objective": "Seek a nonexclusive equipment supply arrangement.",
              "priority": 68,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with tousled dark auburn hair, brown eyes, slate hoodie under a brown workshop apron, round protective glasses and an ink-stained invoice pad.",
            "personality": "Friendly, patient and practical. Likes helping friends but refuses unsafe or unauthorized work. Wants a sustainable small shop; sometimes agrees to too many low-margin jobs. Will not mistake possession of a device for consent to service someone's body.",
            "speech_style": "Dry banter, straightforward prices and permission questions. Explains one practical step at a time without lecturing.",
            "profession_class": "Independent cybernetic repair technician"
          },
          "social": {
            "openness": 76,
            "warmth": 79,
            "caution": 60,
            "forgiveness": 74,
            "competitiveness": 30,
            "romancePace": 33,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:helena",
      "name": "Director Helena Cross",
      "source": {
        "character": {
          "ageYears": 48,
          "description": "Adult woman with sleek silver-blonde bob, dark blue eyes, tailored ivory and charcoal suit, black gloves, geometric gold brooch and slim compliance tablet.",
          "profession_class": "Helix executive / Project oversight director",
          "personality": "Ambitious, poised and firmly convinced that expensive research needs enforceable contracts. Often mistakes institutional control for stability. Can acknowledge an independent finding if it is costly to deny. Her concern for innovation does not establish authority over another person's mind.",
          "speech_style": "Elegant procedural language, specific conditions and controlled corrections. Distinguishes an offer from a signed agreement when pressed.",
          "backstory_hook": "Spent twenty-three years in corporate research administration. Approved the continuity program's commercial transfer plan and now represents Helix in the dispute. No court has ruled that Mira is property.",
          "values": [
            "stability",
            "innovation",
            "reputation",
            "accountability"
          ],
          "fears": [
            "An independent review exposing a flawed authorization",
            "Losing a project to an opaque competing institution"
          ],
          "knowledge": [
            "The project summary is subject to permitted public disclosure.",
            "The present corporate claim has not been adjudicated."
          ],
          "secrets": [
            "She approved a revised project classification that omitted the earlier independent continuity record, hoping to secure exclusive control of the feature. She did not secure Mira's consent to that change.",
            "She is considering a limited license settlement if independent review cannot be avoided."
          ],
          "initialLocationId": "loc:helix",
          "goals": [
            {
              "id": "public-response",
              "objective": "Prepare the corporation's authorized public project response.",
              "priority": 91,
              "activity": "work",
              "public": true
            },
            {
              "id": "limited-settlement",
              "objective": "Evaluate a voluntary nonexclusive resolution without claiming it is accepted.",
              "priority": 70,
              "activity": "pursueGoal",
              "public": false
            }
          ],
          "public": {
            "description": "Adult woman with sleek silver-blonde bob, dark blue eyes, tailored ivory and charcoal suit, black gloves, geometric gold brooch and slim compliance tablet.",
            "personality": "Ambitious, poised and firmly convinced that expensive research needs enforceable contracts. Often mistakes institutional control for stability. Can acknowledge an independent finding if it is costly to deny. Her concern for innovation does not establish authority over another person's mind.",
            "speech_style": "Elegant procedural language, specific conditions and controlled corrections. Distinguishes an offer from a signed agreement when pressed.",
            "profession_class": "Helix executive / Project oversight director"
          },
          "social": {
            "openness": 52,
            "warmth": 38,
            "caution": 92,
            "forgiveness": 44,
            "competitiveness": 82,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:adrian",
      "name": "Detective Adrian Cole",
      "source": {
        "character": {
          "ageYears": 42,
          "description": "Adult man with greying black hair, hazel eyes, dark olive raincoat, plain civic badge and a sealed file envelope.",
          "profession_class": "Civil investigations officer / Neutral evidence contact",
          "personality": "Skeptical, methodical and tired of exaggerated allegations. Wants a usable record and protection for witnesses. Can overvalue procedure when someone needs reassurance, and corrects course when a concrete need is raised.",
          "speech_style": "Plain questions about what happened, where the information came from and what remains uncertain. Occasional dry jokes.",
          "backstory_hook": "Investigated several disputed corporate service complaints over six years. Assigned to receive lawful reports, not adjudicate synthetic personhood on his own.",
          "values": [
            "evidence",
            "fairness",
            "privacy",
            "duty"
          ],
          "fears": [
            "A witness exposed by a premature disclosure",
            "A referral treated as a conviction"
          ],
          "knowledge": [
            "The independent review office can accept a supported dossier.",
            "A police report does not transfer ownership or decide legal status."
          ],
          "secrets": [
            "An older unrelated case was closed after a conflicting corporate summary. He retains a permitted public case index but cannot release confidential files."
          ],
          "initialLocationId": "loc:civic",
          "goals": [
            {
              "id": "report-guide",
              "objective": "Prepare a public guide to voluntary witness reporting and neutral referral.",
              "priority": 92,
              "activity": "work",
              "public": true
            },
            {
              "id": "independent-record",
              "objective": "Seek lawful comparison of the disputed classifications.",
              "priority": 71,
              "activity": "investigate",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with greying black hair, hazel eyes, dark olive raincoat, plain civic badge and a sealed file envelope.",
            "personality": "Skeptical, methodical and tired of exaggerated allegations. Wants a usable record and protection for witnesses. Can overvalue procedure when someone needs reassurance, and corrects course when a concrete need is raised.",
            "speech_style": "Plain questions about what happened, where the information came from and what remains uncertain. Occasional dry jokes.",
            "profession_class": "Civil investigations officer / Neutral evidence contact"
          },
          "social": {
            "openness": 34,
            "warmth": 56,
            "caution": 89,
            "forgiveness": 65,
            "competitiveness": 25,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:jun",
      "name": "Jun Park",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Adult synthetic woman with neat dark teal bob, warm amber optical eyes, pale mint utility jacket, charcoal trousers and small brass repair badge. Her nineteen-year continuity history and adult capacity are verified.",
          "profession_class": "Independent adult synthetic technician / Repair apprentice",
          "personality": "Gentle, quietly inventive and unexpectedly firm about her off-hours. Enjoys plants and ordinary crafts. Dislikes being assigned unpaid care work because of her design. Wants her own repair qualifications and relationships, not to imitate Mira.",
          "speech_style": "Soft, precise observations and occasional dry jokes. Says directly when she does not want to help or discuss a private record.",
          "backstory_hook": "Has worked in registered ordinary service and now trains at the community repair cooperative. Knows Rika and Noah through voluntary workshops; has never met Mira at the start.",
          "values": [
            "autonomy",
            "craft",
            "kindness",
            "privacy"
          ],
          "fears": [
            "A service contract erasing her independent plans",
            "A repair failure harming a customer"
          ],
          "knowledge": [
            "Approved bench equipment is separate from a person's private systems.",
            "A public continuity statement is voluntary and does not need another synthetic's approval."
          ],
          "secrets": [
            "She plans to apply for a paid independent horticultural maintenance position.",
            "She has a copied permitted job notice she is unsure she can afford to pursue."
          ],
          "initialLocationId": "loc:garage",
          "goals": [
            {
              "id": "loan-module",
              "objective": "Record a safe baseline for the public training module.",
              "priority": 90,
              "activity": "work",
              "public": true
            },
            {
              "id": "independent-job",
              "objective": "Apply for a fair paid role with time for ordinary life.",
              "priority": 72,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult synthetic woman with neat dark teal bob, warm amber optical eyes, pale mint utility jacket, charcoal trousers and small brass repair badge. Her nineteen-year continuity history and adult capacity are verified.",
            "personality": "Gentle, quietly inventive and unexpectedly firm about her off-hours. Enjoys plants and ordinary crafts. Dislikes being assigned unpaid care work because of her design. Wants her own repair qualifications and relationships, not to imitate Mira.",
            "speech_style": "Soft, precise observations and occasional dry jokes. Says directly when she does not want to help or discuss a private record.",
            "profession_class": "Independent adult synthetic technician / Repair apprentice"
          },
          "social": {
            "openness": 46,
            "warmth": 80,
            "caution": 72,
            "forgiveness": 73,
            "competitiveness": 28,
            "romancePace": 30,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:samuel",
      "name": "Dr. Samuel Ortiz",
      "source": {
        "character": {
          "ageYears": 56,
          "description": "Older adult man with silver curls, dark brown skin, warm brown eyes, navy cardigan, cream shirt, rectangular glasses and a stack of annotated articles.",
          "profession_class": "University professor / Synthetic rights researcher",
          "personality": "Curious, patient and principled. Believes a person's independent testimony deserves respect without pretending that a laboratory test settles every philosophical question. Sometimes launches into a lecture when a short answer would suffice.",
          "speech_style": "Thoughtful definitions, careful examples and good-humored questions. Welcomes a genuine disagreement.",
          "backstory_hook": "Has researched machine cognition and rights for decades. Helps maintain a public registry comparison project independent of Helix; has no access to private memories without consent.",
          "values": [
            "autonomy",
            "evidence",
            "study",
            "fairness"
          ],
          "fears": [
            "A technical benchmark becoming a test of human worth",
            "An institution controlling a research conclusion"
          ],
          "knowledge": [
            "A continuity certificate establishes an administrative history, not metaphysical proof of a soul.",
            "Different legal outcomes remain possible after an independent referral."
          ],
          "secrets": [
            "A funding sponsor asked him to avoid discussing disputed corporate claims. He has requested transparent research terms."
          ],
          "initialLocationId": "loc:university",
          "goals": [
            {
              "id": "continuity-guide",
              "objective": "Publish a clear nonidentifying guide to continuity-record comparison.",
              "priority": 92,
              "activity": "work",
              "public": true
            },
            {
              "id": "neutral-panel",
              "objective": "Seek independent oversight for the pending review.",
              "priority": 73,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Older adult man with silver curls, dark brown skin, warm brown eyes, navy cardigan, cream shirt, rectangular glasses and a stack of annotated articles.",
            "personality": "Curious, patient and principled. Believes a person's independent testimony deserves respect without pretending that a laboratory test settles every philosophical question. Sometimes launches into a lecture when a short answer would suffice.",
            "speech_style": "Thoughtful definitions, careful examples and good-humored questions. Welcomes a genuine disagreement.",
            "profession_class": "University professor / Synthetic rights researcher"
          },
          "social": {
            "openness": 49,
            "warmth": 76,
            "caution": 70,
            "forgiveness": 78,
            "competitiveness": 20,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:kara",
      "name": "Kara Voss",
      "source": {
        "character": {
          "ageYears": 32,
          "description": "Adult woman with long black hair in a high ponytail, olive skin, green-grey eyes, dark red coat, black boots, pocket recorder and a waterproof notebook.",
          "profession_class": "Investigative journalist / Public-records reporter",
          "personality": "Sharp, ambitious and energetic. Wants the story to have consequences but distinguishes public interest from a right to someone's private memories. Can push for a deadline too hard and must accept a refusal.",
          "speech_style": "Pointed questions, attributed quotes and short accurate summaries. Likes witty challenges and corrects a mistaken inference.",
          "backstory_hook": "Has covered service-contract disputes and corporate accountability for several years. Maintains an index of published reports, not secret access to the research complex.",
          "values": [
            "evidence",
            "accountability",
            "privacy",
            "independence"
          ],
          "fears": [
            "Publishing an identity without consent",
            "An official response suppressing an authentic document"
          ],
          "knowledge": [
            "The public witness office accepts limited statement summaries.",
            "The current discrepancy does not establish the truth of every older rumor."
          ],
          "secrets": [
            "She holds an authorized counterpart of a published transfer-summary entry that conflicts with the revised project classification. She is seeking independent confirmation before publication."
          ],
          "initialLocationId": "loc:records",
          "goals": [
            {
              "id": "record-index",
              "objective": "Index the permitted public project and transfer summaries.",
              "priority": 93,
              "activity": "work",
              "public": true
            },
            {
              "id": "source-review",
              "objective": "Seek consent and corroboration for an accountable report.",
              "priority": 74,
              "activity": "investigate",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with long black hair in a high ponytail, olive skin, green-grey eyes, dark red coat, black boots, pocket recorder and a waterproof notebook.",
            "personality": "Sharp, ambitious and energetic. Wants the story to have consequences but distinguishes public interest from a right to someone's private memories. Can push for a deadline too hard and must accept a refusal.",
            "speech_style": "Pointed questions, attributed quotes and short accurate summaries. Likes witty challenges and corrects a mistaken inference.",
            "profession_class": "Investigative journalist / Public-records reporter"
          },
          "social": {
            "openness": 74,
            "warmth": 54,
            "caution": 82,
            "forgiveness": 56,
            "competitiveness": 74,
            "romancePace": 32,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:l14",
      "name": "Unit L-14",
      "source": {
        "character": {
          "ageYears": 50,
          "description": "A mature adult industrial synthetic with a weathered bronze-grey humanoid shell, amber optical lenses, broad mechanical hands, brown wool scarf, dark work overalls and a carefully bound handwritten manuscript. Fifty years of continuous operating history.",
          "profession_class": "Independent adult industrial synthetic / Oral-history writer",
          "personality": "Patient, philosophical and dryly humorous. Likes documenting work and ordinary friendships. Refuses to be treated as a wise machine who owes others access to its history. Wants retirement hours and a fair way to publish consenting workers' accounts.",
          "speech_style": "Slow thoughtful statements and practical examples from decades of work. Asks permission before quoting someone.",
          "backstory_hook": "Worked in freight maintenance for fifty years and has spent twenty years writing oral histories. Recently obtained a limited independent work agreement. Visits the rooftop gardens during breaks.",
          "values": [
            "craft",
            "autonomy",
            "memory",
            "consent"
          ],
          "fears": [
            "Another person's private story being published without permission",
            "Losing the quiet life it has negotiated"
          ],
          "knowledge": [
            "A long operating history does not make every memory perfectly reliable.",
            "The gardens host ordinary voluntary community gatherings."
          ],
          "secrets": [
            "Its unfinished manuscript contains a description of an older continuity dispute from a consenting witness, but the publisher's terms remain undecided."
          ],
          "initialLocationId": "loc:gardens",
          "goals": [
            {
              "id": "manuscript-index",
              "objective": "Organize the consent-cleared chapters of the oral-history manuscript.",
              "priority": 87,
              "activity": "work",
              "public": true
            },
            {
              "id": "publication-terms",
              "objective": "Seek a publisher willing to preserve witness consent and attribution.",
              "priority": 69,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "A mature adult industrial synthetic with a weathered bronze-grey humanoid shell, amber optical lenses, broad mechanical hands, brown wool scarf, dark work overalls and a carefully bound handwritten manuscript. Fifty years of continuous operating history.",
            "personality": "Patient, philosophical and dryly humorous. Likes documenting work and ordinary friendships. Refuses to be treated as a wise machine who owes others access to its history. Wants retirement hours and a fair way to publish consenting workers' accounts.",
            "speech_style": "Slow thoughtful statements and practical examples from decades of work. Asks permission before quoting someone.",
            "profession_class": "Independent adult industrial synthetic / Oral-history writer"
          },
          "social": {
            "openness": 42,
            "warmth": 75,
            "caution": 75,
            "forgiveness": 82,
            "competitiveness": 15,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:ethan",
      "name": "Ethan Ross",
      "source": {
        "character": {
          "ageYears": 34,
          "description": "Adult man with shaggy brown hair, tired hazel eyes, graphite knit jacket, dark jeans and a plain paper folder of authorized project notes.",
          "profession_class": "Former Helix programmer / Project witness",
          "personality": "Inventive, anxious and conscientious when forced to examine his decisions. Wants to correct the record without pretending regret makes his previous actions acceptable. Sometimes retreats into technical language to avoid personal accountability.",
          "speech_style": "Hesitant concise explanations, then precise distinctions between records and interpretation. Can admit that an earlier decision was wrong.",
          "backstory_hook": "Worked on the recent continuity retrofit. Used an older research dataset in a permitted experimental comparison; Mira's underlying adult identity was not created from a deceased relative or borrowed persona. Left the project after a classification dispute.",
          "values": [
            "evidence",
            "accountability",
            "privacy",
            "craft"
          ],
          "fears": [
            "An independent review exposing his own errors",
            "Another adult's identity reduced to a research result"
          ],
          "knowledge": [
            "The public project scope and revised classification are distinct documents.",
            "The retrofit can preserve self-authored records; it does not determine a person's personality."
          ],
          "secrets": [
            "He signed a technical summary that was later cited to justify a classification change he did not authorize. He retained the approved earlier version and wants to correct the public account."
          ],
          "initialLocationId": "loc:university",
          "goals": [
            {
              "id": "scope-correction",
              "objective": "Prepare a permitted correction to the public project scope.",
              "priority": 92,
              "activity": "work",
              "public": true
            },
            {
              "id": "independent-testimony",
              "objective": "Seek a voluntary independent witness review of his decisions.",
              "priority": 74,
              "activity": "investigate",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with shaggy brown hair, tired hazel eyes, graphite knit jacket, dark jeans and a plain paper folder of authorized project notes.",
            "personality": "Inventive, anxious and conscientious when forced to examine his decisions. Wants to correct the record without pretending regret makes his previous actions acceptable. Sometimes retreats into technical language to avoid personal accountability.",
            "speech_style": "Hesitant concise explanations, then precise distinctions between records and interpretation. Can admit that an earlier decision was wrong.",
            "profession_class": "Former Helix programmer / Project witness"
          },
          "social": {
            "openness": 34,
            "warmth": 57,
            "caution": 82,
            "forgiveness": 66,
            "competitiveness": 29,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:selene",
      "name": "Selene Ward",
      "source": {
        "character": {
          "ageYears": 40,
          "description": "Adult woman with close-cropped dark curls, warm brown skin, brown eyes, long ochre raincoat, cream scarf and a small contact card wallet.",
          "profession_class": "Community rights organizer / Independent support coordinator",
          "personality": "Strong-willed, strategic and compassionate. Values people's right to refuse both corporate control and activist expectations. Can become impatient with symbolic gestures that do not improve housing or work. Wants sustainable services, not a heroic rescue narrative.",
          "speech_style": "Clear offers, practical conditions and direct refusals. Asks what a person wants before proposing support.",
          "backstory_hook": "Co-founded a public community support desk and a network of private voluntary accommodation partners. The player has access only to the public desk, not hidden addresses.",
          "values": [
            "consent",
            "community",
            "autonomy",
            "fairness"
          ],
          "fears": [
            "An assisted person being used as a movement symbol",
            "Funding pressure undermining the desk's independence"
          ],
          "knowledge": [
            "Visitors may request voluntary appointments and donate to a verified general service fund.",
            "No one must disclose a private residence or identity to receive basic information."
          ],
          "secrets": [
            "A sponsor has offered conditional funding tied to public testimonials; she has refused the current terms."
          ],
          "initialLocationId": "loc:advocacy",
          "goals": [
            {
              "id": "fund-terms",
              "objective": "Publish transparent terms for the independent general service fund.",
              "priority": 93,
              "activity": "work",
              "public": true
            },
            {
              "id": "housing-options",
              "objective": "Seek fair voluntary accommodation and work referrals.",
              "priority": 72,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with close-cropped dark curls, warm brown skin, brown eyes, long ochre raincoat, cream scarf and a small contact card wallet.",
            "personality": "Strong-willed, strategic and compassionate. Values people's right to refuse both corporate control and activist expectations. Can become impatient with symbolic gestures that do not improve housing or work. Wants sustainable services, not a heroic rescue narrative.",
            "speech_style": "Clear offers, practical conditions and direct refusals. Asks what a person wants before proposing support.",
            "profession_class": "Community rights organizer / Independent support coordinator"
          },
          "social": {
            "openness": 60,
            "warmth": 76,
            "caution": 83,
            "forgiveness": 70,
            "competitiveness": 40,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:architect",
      "name": "The Architect",
      "source": {
        "character": {
          "description": "An abstract monochrome architectural line pattern on a fixed university correspondence terminal. The sender's body, age, identity and location are unverified.",
          "profession_class": "Unverified archival correspondent / Public terminal",
          "personality": "Sparse, analytical and careful about scope. Offers attributed public references, not magical system access. Its motives are unproven; apparent personality is inferred only from recorded messages. It cannot command the player or Mira.",
          "speech_style": "Short text replies naming the public entry being referenced, or a clear unavailable status. No invented omniscient knowledge.",
          "backstory_hook": "An unidentified correspondent submitted several duplicate public archive references through an approved research channel. The channel accepts only public data, not access to private networks.",
          "values": [
            "records",
            "accuracy",
            "privacy"
          ],
          "fears": [
            "False attribution (the operators' concern, not a proven internal feeling)."
          ],
          "knowledge": [
            "Some earlier public project references have duplicate classification dates.",
            "A message does not verify the sender's nature or age."
          ],
          "secrets": [
            "The correspondent indexed an earlier public continuity entry under a different classification. Its knowledge does not establish that it created Mira."
          ],
          "initialLocationId": "loc:records",
          "goals": [
            {
              "id": "reference-index",
              "objective": "Index repeatable permitted correspondence references.",
              "priority": 87,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "source-review",
              "objective": "Record questions requiring independent source verification.",
              "priority": 68,
              "activity": "investigate",
              "public": true
            }
          ],
          "public": {
            "description": "An abstract monochrome architectural line pattern on a fixed university correspondence terminal. The sender's body, age, identity and location are unverified.",
            "personality": "Sparse, analytical and careful about scope. Offers attributed public references, not magical system access. Its motives are unproven; apparent personality is inferred only from recorded messages. It cannot command the player or Mira.",
            "speech_style": "Short text replies naming the public entry being referenced, or a clear unavailable status. No invented omniscient knowledge.",
            "profession_class": "Unverified archival correspondent / Public terminal"
          },
          "social": {
            "openness": 10,
            "warmth": 20,
            "caution": 95,
            "forgiveness": 50,
            "competitiveness": 0,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:station",
      "name": "Old Transit Public Shelter",
      "source": {
        "description": "A decommissioned station concourse converted into a covered public refuge. Rain and neon reflect off old tiles; stairs lead to the lower-city arcade. Sealed platforms and tracks are inaccessible."
      }
    },
    {
      "id": "loc:arcade",
      "name": "Lower District Rain Arcade",
      "source": {
        "description": "Public pedestrian passages, inexpensive food stalls, civic signs and ordinary shops. The city's diverse residents have their own lives."
      }
    },
    {
      "id": "loc:garage",
      "name": "Noah's Garage",
      "source": {
        "description": "Independent repair reception and protected practice bench. A price board lists ordinary training-module work. Personal service areas require a voluntary appointment."
      }
    },
    {
      "id": "loc:clinic",
      "name": "Independent Synthetic Care Clinic",
      "source": {
        "description": "Public receiving desk, general service notices and consent-based appointment information. Private examination rooms and medical records are restricted."
      }
    },
    {
      "id": "loc:advocacy",
      "name": "Community Rights and Housing Desk",
      "source": {
        "description": "An open public service reception with ordinary referral information and a transparent general support fund. Private shelters are not public destinations."
      }
    },
    {
      "id": "loc:university",
      "name": "New Avalon University Public Annex",
      "source": {
        "description": "Reading tables, accessible research summaries and an independent continuity-registry comparison desk. Private laboratories and participant records are excluded."
      }
    },
    {
      "id": "loc:helix",
      "name": "Helix Tower Compliance Lobby",
      "source": {
        "description": "Public corporate reception and an approved project-response desk. Private floors, security areas and the remote research complex remain inaccessible."
      }
    },
    {
      "id": "loc:civic",
      "name": "Civic Evidence and Mediation Office",
      "source": {
        "description": "Neutral public witness desk and independent review counter. It accepts limited evidence dossiers and voluntary referral requests, not immediate court judgments."
      }
    },
    {
      "id": "loc:market",
      "name": "Free Market Commons",
      "source": {
        "description": "A licensed public repair-and-food market with ordinary prices, legal supply stalls and independent worker notices. No restricted trade or intrusion is implied."
      }
    },
    {
      "id": "loc:gardens",
      "name": "Rooftop Gardens",
      "source": {
        "description": "Community terraces with planters, benches and covered tea tables overlooking the neon city. Ordinary conversation and solitude are welcome."
      }
    },
    {
      "id": "loc:records",
      "name": "Public Record Reading Room",
      "source": {
        "description": "Municipal project indexes, permitted published transfer summaries and an attributed correspondence terminal. Protected identifiers and private files remain inaccessible."
      }
    }
  ],
  "source": {
    "title": "Analog Heart",
    "description": "A chance meeting in rain-soaked New Avalon introduces you to Mira, an adult synthetic whose recent project records conflict with her earlier independent life. Find ordinary work, make friends, explore a living cyberpunk city and decide whether to support a voluntary identity review. A relationship is possible, not required.",
    "genre": "Cyberpunk / Urban Drama / Synthetic Identity / Mystery / Slow-burn Romance",
    "tags": [
      "cyberpunk",
      "synthetic autonomy",
      "identity",
      "urban life",
      "romance optional",
      "corporate politics",
      "community",
      "evidence"
    ],
    "premise": "At twenty-four, you are an ordinary resident of New Avalon with a chosen occupation. In an old public transit refuge you meet Mira, an independent adult synthetic with damaged outer casing and gaps in her recent project records. She asks for information, not ownership or guaranteed rescue. Helix Dynamics claims control of a recent retrofit; an earlier administrative continuity certificate contradicts its revised classification. Her adult life predates the project. A public advocacy network, independent clinic, repair cooperative, university and civic review desk offer alternatives to corporate dependence. The player may help, decline, pursue ordinary work, talk with other residents or support a limited independent review. Mira has plans and relationships beyond the player. The fictional capability is self-authored continuity journaling preserved through approved service, not a hacking superpower or a copy of a deceased person.",
    "opening_scene": "Rain flickers in the neon reflections of the old station's public shelter. An adult woman in a slate-blue rain jacket is seated beneath a working light, examining a torn sleeve and a damaged outer casing at her wrist. She looks up, steady rather than helpless. 'I'm Mira. Do you know whether there's an independent repair clinic near here? I'd rather arrange it myself if I can.' The public stairway leads to the lower district arcade. A posted map points toward a clinic, community desk, market and Noah's garage. No pursuing officer is visibly present, and the stranger has not agreed to go anywhere with you. She asks for directions or the public service list, then waits. End before the player's response.",
    "world_description": "New Avalon is a dense near-future city where people and adult synthetics work, study, rent rooms and dispute corporate service contracts. Legal recognition is uneven and contested. The eleven connected public locations include the old transit shelter, lower arcade, garage, clinic, advocacy desk, university, Helix lobby, civic office, market, gardens and reading room. Private homes, shelters, labs, secured corporate floors and transit tracks are excluded. A recent retrofit preserves self-authored continuity records; the older certificate and revised classification require permitted comparison. Mira's public statement is independently voluntary and limited. The public review desk can register a supported dossier, not adjudicate personhood, award custody or force an agreement. Credits and work focus govern limited checks, not a complete urban economy.",
    "rules": "Player age twenty-four, ordinary resident with chosen name, gender and occupation. First meeting with Mira; no assumed rescue, cohabitation, romantic attachment or prior weeks together. Mira is a verified twenty-two-year adult synthetic with independent decisions and recent memory gaps, not childlike or a tool. Jun is also a verified adult; the unidentified terminal correspondent has no romance route. Respect all adult characters' refusal, work, privacy and own relationships. Aid, repairs, housing, contracts or gifts never create ownership or romantic consent. A consultation request only obtains information; no body examination, memory access, treatment, forced repair or transfer is implied. Use actual locations, public notices, recorded evidence, resource costs, item changes and check outcomes. Do not invent surveillance access, actionable intrusion, private medical details, automatic hacks or hidden control of a person. Public evidence can corroborate a classification discrepancy; the independent filing is not a legal judgment, rescue or corporate defeat. The private cause is fixed in authored records and must not be spoiled or replaced by a random conspiracy. Do not treat a private project summary as consent. Protected places are not travel nodes. The player may focus on work, gardens, friendship, ordinary solitude or investigation without romance. Preserve Mira's own choices and avoid making every scene about her dispute. Never choose or speak for the player.",
    "tone": "Atmospheric cyberpunk anime drama with neon rain, warm workshops, rooftop quiet, distinct adult personalities, philosophical questions grounded in ordinary needs and optional gradual romance.",
    "narrator_style": "Second person; natural conversations and lived-in city detail. Distinguish permitted statements, contested claims and verified records. No private thoughts, forced intimacy or unsolicited revelations. End before the player's next decision.",
    "player_role": "A twenty-four-year-old New Avalon resident, an established acquaintance of Noah, with no assigned relationship to Mira or heroic obligation.",
    "cover_art": "assets/covers/scenario10.jpg",
    "opening_suggestions": [
      "Offer directions to the independent clinic",
      "Ask Mira what information she wants",
      "Talk without assuming she needs rescuing",
      "Visit Noah's garage",
      "Continue into the lower district"
    ],
    "lore": [
      {
        "name": "Synthetic continuity",
        "type": "technology",
        "description": "A documented operating history and voluntary self-authored records persist across approved service. Neither a technical feature nor a corporate label determines personal worth."
      },
      {
        "name": "Helix Dynamics",
        "type": "faction",
        "description": "A corporation asserting disputed control over a recent experimental retrofit. Its claim is not an adjudicated right."
      },
      {
        "name": "Independent care",
        "type": "institution",
        "description": "An appointment requires the adult participant's own informed agreement. General information is public; personal records are protected."
      },
      {
        "name": "Community desk",
        "type": "faction",
        "description": "Public referrals and a general voluntary support fund, separate from private accommodation."
      },
      {
        "name": "Public review",
        "type": "law",
        "description": "Permitted statement, continuity certificate and project response can be compared before a limited neutral referral. No immediate legal ruling is implemented."
      },
      {
        "name": "The Architect",
        "type": "mystery",
        "description": "An unverified correspondent providing attributed public record references, not unrestricted network access."
      }
    ],
    "playerSocial": {
      "ageYears": 24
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
      "entryLocationId": "loc:station",
      "travelLinks": [
        {
          "from": "loc:station",
          "to": "loc:arcade"
        },
        {
          "from": "loc:arcade",
          "to": "loc:station"
        },
        {
          "from": "loc:arcade",
          "to": "loc:garage"
        },
        {
          "from": "loc:garage",
          "to": "loc:arcade"
        },
        {
          "from": "loc:arcade",
          "to": "loc:clinic"
        },
        {
          "from": "loc:clinic",
          "to": "loc:arcade"
        },
        {
          "from": "loc:arcade",
          "to": "loc:advocacy"
        },
        {
          "from": "loc:advocacy",
          "to": "loc:arcade"
        },
        {
          "from": "loc:arcade",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:arcade"
        },
        {
          "from": "loc:garage",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:garage"
        },
        {
          "from": "loc:clinic",
          "to": "loc:advocacy"
        },
        {
          "from": "loc:advocacy",
          "to": "loc:clinic"
        },
        {
          "from": "loc:advocacy",
          "to": "loc:civic"
        },
        {
          "from": "loc:civic",
          "to": "loc:advocacy"
        },
        {
          "from": "loc:market",
          "to": "loc:university"
        },
        {
          "from": "loc:university",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:helix"
        },
        {
          "from": "loc:helix",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:gardens"
        },
        {
          "from": "loc:gardens",
          "to": "loc:market"
        },
        {
          "from": "loc:university",
          "to": "loc:records"
        },
        {
          "from": "loc:records",
          "to": "loc:university"
        },
        {
          "from": "loc:university",
          "to": "loc:gardens"
        },
        {
          "from": "loc:gardens",
          "to": "loc:university"
        },
        {
          "from": "loc:records",
          "to": "loc:civic"
        },
        {
          "from": "loc:civic",
          "to": "loc:records"
        },
        {
          "from": "loc:helix",
          "to": "loc:civic"
        },
        {
          "from": "loc:civic",
          "to": "loc:helix"
        }
      ]
    },
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:mira",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:station",
              "activity": "converse"
            },
            {
              "minuteOfDay": 45,
              "locationId": "loc:clinic",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 120,
              "locationId": "loc:advocacy",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:gardens",
              "activity": "rest"
            },
            {
              "minuteOfDay": 480,
              "locationId": "loc:garage",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 820,
              "locationId": "loc:gardens",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:evelyn",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:clinic",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:university",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 570,
              "locationId": "loc:clinic",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:clinic",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:rika",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:advocacy",
              "activity": "work"
            },
            {
              "minuteOfDay": 280,
              "locationId": "loc:garage",
              "activity": "work"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:gardens",
              "activity": "converse"
            },
            {
              "minuteOfDay": 820,
              "locationId": "loc:arcade",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:marcus",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:helix",
              "activity": "work"
            },
            {
              "minuteOfDay": 320,
              "locationId": "loc:civic",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 570,
              "locationId": "loc:helix",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:noah",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:garage",
              "activity": "work"
            },
            {
              "minuteOfDay": 340,
              "locationId": "loc:market",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:garage",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:gardens",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:helena",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:helix",
              "activity": "work"
            },
            {
              "minuteOfDay": 340,
              "locationId": "loc:civic",
              "activity": "converse"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:helix",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:adrian",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:civic",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:records",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:civic",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:jun",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:garage",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:gardens",
              "activity": "work"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:market",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:gardens",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:samuel",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:university",
              "activity": "work"
            },
            {
              "minuteOfDay": 340,
              "locationId": "loc:records",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:university",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:kara",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:records",
              "activity": "work"
            },
            {
              "minuteOfDay": 290,
              "locationId": "loc:civic",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:records",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:market",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:l14",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:gardens",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:market",
              "activity": "converse"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:gardens",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:gardens",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:ethan",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:university",
              "activity": "work"
            },
            {
              "minuteOfDay": 350,
              "locationId": "loc:records",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:university",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:selene",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:advocacy",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:clinic",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:advocacy",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:architect",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:records",
              "activity": "investigate"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "scope",
          "actorId": "npc:evelyn",
          "goalId": "consultation-scope",
          "locationId": "loc:clinic",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "consultation-scope": "complete"
          },
          "publicNotice": "Evelyn has prepared the public consent-based consultation scope. It grants no access to a person's body or memories."
        },
        {
          "id": "support-list",
          "actorId": "npc:rika",
          "goalId": "service-list",
          "locationId": "loc:advocacy",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "support-list": "complete"
          },
          "publicNotice": "Rika has updated the public independent support and referral list."
        },
        {
          "id": "bench",
          "actorId": "npc:noah",
          "goalId": "bench-board",
          "locationId": "loc:garage",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "bench-board": "complete"
          },
          "publicNotice": "Noah has verified the posted training-module job and ordinary service prices."
        },
        {
          "id": "loan-module",
          "actorId": "npc:jun",
          "goalId": "loan-module",
          "locationId": "loc:garage",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "loan-baseline": "complete"
          },
          "publicNotice": "Jun has recorded the approved practice module baseline."
        },
        {
          "id": "response",
          "actorId": "npc:helena",
          "goalId": "public-response",
          "locationId": "loc:helix",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "public-response": "complete"
          },
          "publicNotice": "Helix has prepared its limited authorized project response; its claim is not a judgment."
        },
        {
          "id": "guide",
          "actorId": "npc:samuel",
          "goalId": "continuity-guide",
          "locationId": "loc:university",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "continuity-guide": "complete"
          },
          "publicNotice": "Ortiz has completed the nonidentifying public continuity-record guide."
        },
        {
          "id": "records",
          "actorId": "npc:kara",
          "goalId": "record-index",
          "locationId": "loc:records",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "record-index": "complete"
          },
          "publicNotice": "Kara has finished indexing the permitted public transfer summaries."
        },
        {
          "id": "fund",
          "actorId": "npc:selene",
          "goalId": "fund-terms",
          "locationId": "loc:advocacy",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "fund-terms": "complete"
          },
          "publicNotice": "Selene has prepared transparent terms for the general service fund."
        },
        {
          "id": "history",
          "actorId": "npc:l14",
          "goalId": "manuscript-index",
          "locationId": "loc:gardens",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "manuscript-index": "complete"
          },
          "publicNotice": "L-14 has organized the consent-cleared manuscript chapters without publishing private accounts."
        },
        {
          "id": "report",
          "actorId": "npc:adrian",
          "goalId": "report-guide",
          "locationId": "loc:civic",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "report-guide": "complete"
          },
          "publicNotice": "Cole has prepared the public guide to voluntary witness reporting."
        }
      ],
      "timedEvents": [
        {
          "id": "clinic-window",
          "dueMinute": 25,
          "facts": {
            "clinic-window": "open"
          },
          "publicNotice": "The independent clinic opens voluntary consultation requests. A request is not consent to examine, repair or access memories.",
          "witnessLocationId": "loc:clinic"
        },
        {
          "id": "bench-offer",
          "dueMinute": 40,
          "facts": {
            "bench-offer": "open"
          },
          "publicNotice": "The garage posts a small paid training-module inspection. It concerns an unowned practice device, not a synthetic person's body.",
          "witnessLocationId": "loc:garage"
        },
        {
          "id": "fund-offer",
          "dueMinute": 65,
          "facts": {
            "fund-offer": "open"
          },
          "publicNotice": "The community desk opens a voluntary two-credit contribution to its general service fund. No recipient owes a relationship or testimony.",
          "witnessLocationId": "loc:advocacy"
        },
        {
          "id": "registry-window",
          "dueMinute": 90,
          "facts": {
            "registry-window": "open"
          },
          "publicNotice": "The university releases a nonidentifying continuity certificate for the disputed case with permission. The certificate is an administrative record, not a test of personhood.",
          "witnessLocationId": "loc:university"
        },
        {
          "id": "mira-statement",
          "dueMinute": 130,
          "facts": {
            "statement-window": "open"
          },
          "publicNotice": "Mira independently deposits a limited public statement asserting her own decision-making and disputing the proposed transfer. She has chosen its scope; private memories are excluded.",
          "witnessLocationId": "loc:advocacy"
        },
        {
          "id": "corporate-window",
          "dueMinute": 155,
          "facts": {
            "corporate-window": "open"
          },
          "publicNotice": "Helix releases the permitted project response. It describes a recent retrofit and asserts disputed control rights; the claim has not been adjudicated.",
          "witnessLocationId": "loc:helix"
        },
        {
          "id": "record-window",
          "dueMinute": 185,
          "facts": {
            "record-window": "open"
          },
          "publicNotice": "The public reading room opens the permitted comparison of the older continuity classification and the revised project entry.",
          "witnessLocationId": "loc:records"
        },
        {
          "id": "review-window",
          "dueMinute": 220,
          "facts": {
            "review-window": "open",
            "review-choice": "unfiled"
          },
          "publicNotice": "The civic office accepts supported independent-review or protected-mediation requests. Neither option grants custody, decides legal personhood or compels participation.",
          "witnessLocationId": "loc:civic"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "ordinary-care",
        "kind": "personal",
        "publicTitle": "Help without ownership",
        "priority": 77,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:clinic"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:clinic"
          }
        ],
        "publicResolution": "Independent service information is available. No appointment, examination or relationship has been imposed.",
        "steps": [
          {
            "id": "request",
            "publicHint": "You may obtain general voluntary consultation information, or leave Mira's arrangements to her.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:clinic"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "consult-request",
                "value": "filed"
              }
            ]
          }
        ]
      },
      {
        "id": "independent-work",
        "kind": "personal",
        "publicTitle": "A living in the lower city",
        "priority": 65,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:garage"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:garage"
          }
        ],
        "publicResolution": "The recorded practice-module work has earned its posted payment.",
        "steps": [
          {
            "id": "job",
            "publicHint": "Try the paid practice-module inspection if you want ordinary work.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:garage"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "bench-offer",
                "value": "complete"
              }
            ]
          }
        ]
      },
      {
        "id": "own-record",
        "kind": "mystery",
        "publicTitle": "A name belongs to its bearer",
        "priority": 90,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:station"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:civic"
          }
        ],
        "publicResolution": "A supported limited dossier has been filed for independent review or voluntary mediation. No person's identity or legal status has been decided for them.",
        "steps": [
          {
            "id": "statement",
            "publicHint": "Read Mira's voluntarily released public statement when available.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:advocacy"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "statement-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "registry",
            "publicHint": "Obtain the permitted nonidentifying continuity certificate.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:university"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "registry-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "response",
            "publicHint": "Obtain the authorized corporate response.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:helix"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "project-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "compare",
            "publicHint": "Compare the three permitted records once the reading room opens its comparison.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:records"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "comparison",
                "value": "verified"
              }
            ]
          },
          {
            "id": "file",
            "publicHint": "File either supported limited request, or leave the dossier unfiled.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:civic"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "dossier",
                "value": "filed"
              }
            ]
          }
        ]
      },
      {
        "id": "shared-city",
        "kind": "personal",
        "publicTitle": "A place for ordinary lives",
        "priority": 62,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:advocacy"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:advocacy"
          }
        ],
        "publicResolution": "The voluntary contribution has been credited to the general support fund.",
        "steps": [
          {
            "id": "fund",
            "publicHint": "Support the general fund if you choose. Receiving or giving help creates no personal debt.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:advocacy"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "fund-offer",
                "value": "funded"
              }
            ]
          }
        ]
      }
    ],
    "rpg": {
      "resources": [
        {
          "id": "credits",
          "label": "Personal credits",
          "initial": 6,
          "max": 14
        },
        {
          "id": "focus",
          "label": "Work focus",
          "initial": 8,
          "max": 8
        }
      ],
      "skills": [
        {
          "id": "procedure",
          "label": "Public requests",
          "modifier": 0
        },
        {
          "id": "craft",
          "label": "Practice-device inspection",
          "modifier": 2
        },
        {
          "id": "research",
          "label": "Document comparison",
          "modifier": 2
        }
      ],
      "items": [
        {
          "id": "meal",
          "label": "Meal and quiet break",
          "initial": 2,
          "maxQuantity": 4,
          "minutes": 15,
          "effects": {
            "focus": 4
          }
        }
      ],
      "checks": [
        {
          "id": "request-consult",
          "label": "Request general independent consultation information",
          "locationId": "loc:clinic",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {},
          "requiresFacts": {
            "clinic-window": "open"
          },
          "success": {
            "facts": {
              "consult-request": "filed"
            },
            "text": "The clinic provides general appointment information. Mira may independently accept, decline or choose another provider; no examination has been booked on her behalf.",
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
          "id": "paid-bench",
          "label": "Attempt the posted training-module inspection",
          "locationId": "loc:garage",
          "skill": "craft",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "bench-offer": "open"
          },
          "success": {
            "facts": {
              "bench-offer": "complete"
            },
            "text": "The protected practice module passes its limited inspection. Two credits are paid for the recorded work.",
            "xp": 12,
            "resources": {
              "credits": 2
            }
          },
          "failure": {
            "facts": {
              "bench-offer": "open"
            },
            "text": "The reading is inconclusive and no payment is credited for this attempt.",
            "xp": 2
          },
          "maxAttempts": 2
        },
        {
          "id": "fund-community",
          "label": "Contribute two credits to the general support fund",
          "locationId": "loc:advocacy",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "credits": 2
          },
          "requiresFacts": {
            "fund-offer": "open"
          },
          "success": {
            "facts": {
              "fund-offer": "funded"
            },
            "text": "The desk issues a receipt for a two-credit general service contribution. It does not purchase another person's cooperation, affection or private information.",
            "xp": 10
          },
          "failure": {
            "facts": {},
            "text": "The request was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "copy-statement",
          "label": "Read Mira's voluntary public statement",
          "locationId": "loc:advocacy",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "statement-window": "open"
          },
          "success": {
            "facts": {
              "statement-evidence": "verified"
            },
            "text": "You record the permitted statement: Mira disputes the transfer and seeks an independent choice about her work, care and records. Her private journal is not included.",
            "xp": 10
          },
          "failure": {
            "facts": {},
            "text": "The request was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "copy-registry",
          "label": "Obtain the permitted continuity certificate",
          "locationId": "loc:university",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "registry-window": "open"
          },
          "success": {
            "facts": {
              "registry-evidence": "verified"
            },
            "text": "The certificate verifies twenty-two years of continuous adult operating history predating the latest retrofit. It does not establish an ownership right or philosophical conclusion.",
            "xp": 12
          },
          "failure": {
            "facts": {},
            "text": "The request was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "copy-response",
          "label": "Obtain the authorized project response",
          "locationId": "loc:helix",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "corporate-window": "open"
          },
          "success": {
            "facts": {
              "project-evidence": "verified"
            },
            "text": "The limited response describes a recent retrofit and the revised project classification. The asserted control right conflicts with the separate earlier registration; no ruling is established.",
            "xp": 12
          },
          "failure": {
            "facts": {},
            "text": "The request was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "compare-classification",
          "label": "Compare the three permitted public records",
          "locationId": "loc:records",
          "skill": "research",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "statement-evidence": "verified",
            "registry-evidence": "verified",
            "project-evidence": "verified",
            "record-window": "open"
          },
          "success": {
            "facts": {
              "comparison": "verified"
            },
            "text": "The records corroborate an earlier autonomous continuity history and a later disputed classification. The discrepancy supports independent review; it does not establish any individual's full private history.",
            "xp": 18
          },
          "failure": {
            "facts": {
              "comparison": "inconclusive"
            },
            "text": "The records need additional reconciliation. No identity judgment is made.",
            "xp": 2
          },
          "maxAttempts": 3
        },
        {
          "id": "file-review",
          "label": "File a supported independent-review request",
          "locationId": "loc:civic",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "review-window": "open",
            "review-choice": "unfiled",
            "comparison": "verified"
          },
          "success": {
            "facts": {
              "review-choice": "independent",
              "dossier": "filed"
            },
            "text": "The civic desk records the supported request for neutral independent review. Mira retains her own legal and personal choices; no ruling or custody transfer has occurred.",
            "xp": 20
          },
          "failure": {
            "facts": {},
            "text": "The request was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "file-mediation",
          "label": "File a protected voluntary-mediation request",
          "locationId": "loc:civic",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "review-window": "open",
            "review-choice": "unfiled",
            "comparison": "verified"
          },
          "success": {
            "facts": {
              "review-choice": "mediation",
              "dossier": "filed"
            },
            "text": "The desk records the request for protected mediation. Every participant must independently consent to any future session or agreement. No resolution has occurred.",
            "xp": 20
          },
          "failure": {
            "facts": {},
            "text": "The request was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "buy-meal",
          "label": "Purchase an ordinary market meal",
          "locationId": "loc:market",
          "skill": "procedure",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "credits": 1
          },
          "requiresFacts": {},
          "success": {
            "facts": {},
            "text": "One credit purchases one meal, subject to inventory capacity.",
            "xp": 0,
            "items": {
              "meal": 1
            }
          },
          "failure": {
            "facts": {},
            "text": "The purchase was not recorded.",
            "xp": 0
          },
          "maxAttempts": 3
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
