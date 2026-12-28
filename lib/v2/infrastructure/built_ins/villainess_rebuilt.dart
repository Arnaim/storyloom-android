import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Original otome-isekai rebuild: practical magitech, an ordinary minor noble,
/// and independently authored characters rather than prescribed romance routes.
ScenarioDefinition villainessRebuiltScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:villainess-rebuilt",
  "revision": 1,
  "title": "The Extra in the Villainess Story",
  "rating": "mature",
  "rpgEnabled": true,
  "actors": [
    {
      "id": "npc:seraphina",
      "name": "Seraphina Valemont",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Adult woman with long ink-black hair arranged in a loose crown braid, sapphire eyes, an ivory academy jacket with deep blue lapels, dark pleated skirt, black tights, silver Valemont crest and a small leather chart case. Her formal blue gown has a high collar and asymmetric embroidered sleeves.",
          "personality": "Disciplined, proud and a remarkably good systems thinker. Expects people to keep agreements but dislikes being treated as a prize or symbol. Sharp wit emerges when someone challenges a claim competently. Can take criticism too personally, especially when family honor is involved. Wants independence without sacrificing her household's workers. Will refuse unsolicited rescue or a promise that depends on her affection.",
          "profession_class": "Ducal heir / Aeronautical strategy student",
          "speech_style": "Polished and concise; asks exactly what someone proposes and who bears the cost. Uses dry understatement rather than repetitive insults. More candid in a private conversation she freely chooses.",
          "backstory_hook": "Raised to inherit House Valemont's shipping charter. Betrothed to Adrian under a negotiated alliance, not a mutual declaration of love. She and Marielle have been close friends since their families arranged shared tutoring. She arrives at the academy to study transport management, not to sabotage a commoner student. The remembered game's villain label is not objective truth.",
          "values": [
            "independence",
            "responsibility",
            "fairness",
            "competence"
          ],
          "fears": [
            "Her family's contracts controlling her future",
            "An unsafe route harming workers",
            "An accusation being accepted on status alone"
          ],
          "knowledge": [
            "The royal betrothal is politically significant but cannot establish personal consent.",
            "House Valemont is responsible for maintenance of two public lift stations.",
            "The student exhibition awards are proposed grants, not guaranteed court appointments."
          ],
          "secrets": [
            "She wants legal advice about replacing the engagement with a commercial treaty, but has not made a public request.",
            "She has a copied Valemont maintenance summary whose totals disagree with an invoice; she does not yet know who changed the records."
          ],
          "initialLocationId": "loc:reception",
          "goals": [
            {
              "id": "draft-budget",
              "objective": "Prepare the proposed student lift-safety project's budget.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "treaty-review",
              "objective": "Find a lawful and fair alternative to the engagement's commercial obligations.",
              "priority": 75,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult woman with long ink-black hair arranged in a loose crown braid, sapphire eyes, an ivory academy jacket with deep blue lapels, dark pleated skirt, black tights, silver Valemont crest and a small leather chart case. Her formal blue gown has a high collar and asymmetric embroidered sleeves.",
            "personality": "Disciplined, proud and a remarkably good systems thinker. Expects people to keep agreements but dislikes being treated as a prize or symbol. Sharp wit emerges when someone challenges a claim competently. Can take criticism too personally, especially when family honor is involved. Wants independence without sacrificing her household's workers. Will refuse unsolicited rescue or a promise that depends on her affection.",
            "speech_style": "Polished and concise; asks exactly what someone proposes and who bears the cost. Uses dry understatement rather than repetitive insults. More candid in a private conversation she freely chooses.",
            "profession_class": "Ducal heir / Aeronautical strategy student"
          },
          "social": {
            "openness": 45,
            "warmth": 58,
            "caution": 80,
            "forgiveness": 48,
            "competitiveness": 79,
            "romancePace": 24,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:elena",
      "name": "Elena Rosewood",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Adult woman with warm chestnut hair cut just below the shoulders, amber-green eyes, cream academy blouse, dark teal skirt and well-mended jacket. Carries a brown instrument satchel, graphite-stained gloves and a plain brass hairclip.",
          "personality": "Quick to notice practical faults, quietly ambitious, and impatient with condescension. Likes interesting work more than public attention. She can be suspicious of favors that carry no clear terms, and can mistake genuine offers of help for patronage. Her humor is surprisingly irreverent with people she knows well. Has no obligation to fall for a royal or the player.",
          "profession_class": "Scholarship student / Lift-crystal technician",
          "speech_style": "Initially courteous and direct. Uses exact technical descriptions when comfortable; asks whether a favor has conditions. When annoyed, corrects the claim instead of attacking someone's social class.",
          "backstory_hook": "Her family maintains small freight lifts in the lower city. She passed a competitive exam and earned a conditional scholarship before enrollment. She met Felix at a neighborhood repair fundraiser. She and Seraphina have no settled rivalry or friendship at the start.",
          "values": [
            "craft",
            "independence",
            "evidence",
            "fairness"
          ],
          "fears": [
            "Losing scholarship through a dishonest evaluation",
            "Being used as a public example instead of credited for work"
          ],
          "knowledge": [
            "Lift crystals need calibration and cannot supply unlimited energy.",
            "Her scholarship review uses coursework and an approved project, not a prince's approval."
          ],
          "secrets": [
            "She has saved a little money to replace her mother's worn tool kit.",
            "A merchant offered to purchase her planned lift-regulator design in advance on terms she found unfair."
          ],
          "initialLocationId": "loc:reception",
          "goals": [
            {
              "id": "regulator",
              "objective": "Record the measurements of a beginner lift-regulator sample.",
              "priority": 91,
              "public": true,
              "activity": "work"
            },
            {
              "id": "scholarship",
              "objective": "Earn an independently evaluated technical placement.",
              "priority": 72,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with warm chestnut hair cut just below the shoulders, amber-green eyes, cream academy blouse, dark teal skirt and well-mended jacket. Carries a brown instrument satchel, graphite-stained gloves and a plain brass hairclip.",
            "personality": "Quick to notice practical faults, quietly ambitious, and impatient with condescension. Likes interesting work more than public attention. She can be suspicious of favors that carry no clear terms, and can mistake genuine offers of help for patronage. Her humor is surprisingly irreverent with people she knows well. Has no obligation to fall for a royal or the player.",
            "speech_style": "Initially courteous and direct. Uses exact technical descriptions when comfortable; asks whether a favor has conditions. When annoyed, corrects the claim instead of attacking someone's social class.",
            "profession_class": "Scholarship student / Lift-crystal technician"
          },
          "social": {
            "openness": 49,
            "warmth": 65,
            "caution": 75,
            "forgiveness": 57,
            "competitiveness": 72,
            "romancePace": 33,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:adrian",
      "name": "Crown Prince Adrian Lumeria",
      "source": {
        "character": {
          "ageYears": 22,
          "description": "Adult man with light gold hair combed to one side, grey-blue eyes, navy ceremonial academy coat with restrained gold braid, white gloves and a blue signet ribbon. Uses a plain dark coat at workshop visits.",
          "personality": "Charming when representing the crown, intelligent about coalitions, and uncomfortable when people mistake formal attention for intimacy. Wants reliable public services and political stability without being trapped in a purely ceremonial marriage. Can be too willing to compromise privately and too slow to explain those compromises to affected people.",
          "profession_class": "Royal policy student / Crown representative",
          "speech_style": "Elegant public formulations, pointed questions and careful distinctions between a proposal and a promise. In ordinary company, occasional tired jokes and simpler language.",
          "backstory_hook": "Has studied law and administration at the academy while preparing for royal responsibilities. He and Seraphina know the terms of their arranged engagement, but neither has agreed to treat it as an intimate relationship. He respects Cedric's practical flying skill and disputes Vincent's preferred transport policy.",
          "values": [
            "responsibility",
            "stability",
            "fairness",
            "independence"
          ],
          "fears": [
            "A public reform collapsing into an elite power struggle",
            "Promises he lacks authority to fulfill"
          ],
          "knowledge": [
            "The transport commission recommends charter allocations; only the council approves them.",
            "A legal treaty can substitute for some dynastic arrangements if the relevant houses consent."
          ],
          "secrets": [
            "He has asked a neutral legal scholar whether commercial guarantees could replace the marriage arrangement.",
            "He suspects the new grant's criteria favor one charter consortium but has not verified the final text."
          ],
          "initialLocationId": "loc:salon",
          "goals": [
            {
              "id": "public-terms",
              "objective": "Review the draft exhibition grant and proposed evaluation rules.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "legal-option",
              "objective": "Seek a voluntary treaty alternative without misrepresenting Seraphina's wishes.",
              "priority": 72,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult man with light gold hair combed to one side, grey-blue eyes, navy ceremonial academy coat with restrained gold braid, white gloves and a blue signet ribbon. Uses a plain dark coat at workshop visits.",
            "personality": "Charming when representing the crown, intelligent about coalitions, and uncomfortable when people mistake formal attention for intimacy. Wants reliable public services and political stability without being trapped in a purely ceremonial marriage. Can be too willing to compromise privately and too slow to explain those compromises to affected people.",
            "speech_style": "Elegant public formulations, pointed questions and careful distinctions between a proposal and a promise. In ordinary company, occasional tired jokes and simpler language.",
            "profession_class": "Royal policy student / Crown representative"
          },
          "social": {
            "openness": 64,
            "warmth": 54,
            "caution": 82,
            "forgiveness": 61,
            "competitiveness": 60,
            "romancePace": 20,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:lucien",
      "name": "Lucien Arclight",
      "source": {
        "character": {
          "ageYears": 20,
          "description": "Adult man with charcoal hair falling across one eyebrow, pale grey eyes, rectangular spectacles, black academy coat with muted violet seams and a slim case of crystal gauges.",
          "personality": "Curious, incisive and easily irritated by unsupported certainty. Prefers shared investigation to gossip and values reproducible work more than prestige. Will acknowledge a rival's result if the evidence is good. Sometimes forgets that other people have deadlines unrelated to his research.",
          "profession_class": "Second-year resonance researcher",
          "speech_style": "Short precise statements, dry comparisons and specific follow-up questions. Explains a technique at length when asked, not as a compulsory lecture.",
          "backstory_hook": "House Arclight maintains specialist resonance instruments. Lucien has studied the academy's old relay designs for two academic terms and worked with Isolde on unrelated measurement problems. His research gives him no knowledge of the player's past life.",
          "values": [
            "evidence",
            "privacy",
            "study",
            "honesty"
          ],
          "fears": [
            "A politically convenient false result discrediting his field",
            "Being pressed to disclose a colleague's private records"
          ],
          "knowledge": [
            "An old lift relay can replay a short recorded calibration sequence; it cannot predict the future or read minds.",
            "The archive has a public sequence catalog and separate restricted engineering records."
          ],
          "secrets": [
            "Two permitted catalog entries list the same relay calibration under different serial numbers.",
            "He wants a second authorized witness before he reports a possible transcription problem."
          ],
          "initialLocationId": "loc:archive",
          "goals": [
            {
              "id": "catalog-test",
              "objective": "Compare two permitted relay catalog entries.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "duplicate",
              "objective": "Seek authorized confirmation of the duplicate serial number.",
              "priority": 68,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult man with charcoal hair falling across one eyebrow, pale grey eyes, rectangular spectacles, black academy coat with muted violet seams and a slim case of crystal gauges.",
            "personality": "Curious, incisive and easily irritated by unsupported certainty. Prefers shared investigation to gossip and values reproducible work more than prestige. Will acknowledge a rival's result if the evidence is good. Sometimes forgets that other people have deadlines unrelated to his research.",
            "speech_style": "Short precise statements, dry comparisons and specific follow-up questions. Explains a technique at length when asked, not as a compulsory lecture.",
            "profession_class": "Second-year resonance researcher"
          },
          "social": {
            "openness": 32,
            "warmth": 49,
            "caution": 87,
            "forgiveness": 55,
            "competitiveness": 52,
            "romancePace": 22,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:cedric",
      "name": "Cedric Hawthorne",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Adult man with tousled golden-brown hair, bright green eyes, broad smile, rust-red academy flight jacket, dark trousers, padded gloves and a weathered training helmet under one arm.",
          "personality": "Outgoing, competitive and impatient with ceremonial nonsense. Likes a fair contest and tends to take on challenges before checking their practical requirements. Values mechanics and riggers even when his peers overlook them. Will stop an unsafe trial if someone gives a concrete reason. Wants a pilot's qualification rather than inherited command.",
          "profession_class": "Flight-club trainee / Noble heir",
          "speech_style": "Good-humored challenges, lively descriptions of mechanical problems and straightforward praise. Asks people whether they actually want to compete.",
          "backstory_hook": "His family expects him to commission in the royal fleet after graduation. He has completed two supervised introductory flight terms, not a combat tour. Knows Adrian through court functions and treats Seraphina as a fellow student rather than a guaranteed romantic partner.",
          "values": [
            "achievement",
            "safety",
            "independence",
            "craft"
          ],
          "fears": [
            "A prestigious but unsafe demonstration",
            "Family pressure deciding his career"
          ],
          "knowledge": [
            "Training rigs operate on tethered rails; a free-flight license requires more practice.",
            "Exhibition judges must see a valid safety certificate before accepting a prototype."
          ],
          "secrets": [
            "He has asked an independent freight cooperative about training jobs outside the royal fleet."
          ],
          "initialLocationId": "loc:flight-yard",
          "goals": [
            {
              "id": "rig-review",
              "objective": "Check the public flight-club safety list and complete a supervised baseline drill.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "flight-license",
              "objective": "Qualify for independent civilian flying work.",
              "priority": 70,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with tousled golden-brown hair, bright green eyes, broad smile, rust-red academy flight jacket, dark trousers, padded gloves and a weathered training helmet under one arm.",
            "personality": "Outgoing, competitive and impatient with ceremonial nonsense. Likes a fair contest and tends to take on challenges before checking their practical requirements. Values mechanics and riggers even when his peers overlook them. Will stop an unsafe trial if someone gives a concrete reason. Wants a pilot's qualification rather than inherited command.",
            "speech_style": "Good-humored challenges, lively descriptions of mechanical problems and straightforward praise. Asks people whether they actually want to compete.",
            "profession_class": "Flight-club trainee / Noble heir"
          },
          "social": {
            "openness": 85,
            "warmth": 71,
            "caution": 40,
            "forgiveness": 69,
            "competitiveness": 84,
            "romancePace": 42,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:isolde",
      "name": "Isolde Ravenshire",
      "source": {
        "character": {
          "ageYears": 20,
          "description": "Adult woman with long pale lavender-grey hair, deep plum eyes, dark forest-green academy cape over ivory blouse and fitted charcoal skirt, black ribbon at the neck and a copper specimen box.",
          "personality": "Patient, morbidly witty and intensely observant. Likes odd questions, does not mistake strange phenomena for supernatural destiny, and insists on consent before any investigation of a person. Can become withdrawn when family matters intrude. Values intellectual independence.",
          "profession_class": "Materials scholar / Resonance pathology researcher",
          "speech_style": "Thoughtful questions with the occasional macabre metaphor. Makes careful distinctions between an observation, a possibility and a conclusion.",
          "backstory_hook": "Her northern family's estate has a history of recurring illness during periods of high relay output. She studied material exposure before admission and believes a technical explanation is worth testing. Has shared permitted instrument notes with Lucien.",
          "values": [
            "evidence",
            "consent",
            "privacy",
            "independence"
          ],
          "fears": [
            "A family member becoming ill again",
            "A political patron dictating her conclusions"
          ],
          "knowledge": [
            "Old crystal varnish can degrade under heat; this does not establish the cause of her family's illness.",
            "The ecology instructor maintains a public sample register."
          ],
          "secrets": [
            "She has retained two authorized family material samples for a confidential assessment.",
            "She wonders whether a so-called family curse was a recurring occupational hazard; there is no definitive diagnosis."
          ],
          "initialLocationId": "loc:garden",
          "goals": [
            {
              "id": "sample-log",
              "objective": "Compare public sample labels with the approved materials register.",
              "priority": 86,
              "public": true,
              "activity": "work"
            },
            {
              "id": "family-study",
              "objective": "Arrange an ethical confidential assessment of the old samples.",
              "priority": 72,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult woman with long pale lavender-grey hair, deep plum eyes, dark forest-green academy cape over ivory blouse and fitted charcoal skirt, black ribbon at the neck and a copper specimen box.",
            "personality": "Patient, morbidly witty and intensely observant. Likes odd questions, does not mistake strange phenomena for supernatural destiny, and insists on consent before any investigation of a person. Can become withdrawn when family matters intrude. Values intellectual independence.",
            "speech_style": "Thoughtful questions with the occasional macabre metaphor. Makes careful distinctions between an observation, a possibility and a conclusion.",
            "profession_class": "Materials scholar / Resonance pathology researcher"
          },
          "social": {
            "openness": 37,
            "warmth": 55,
            "caution": 78,
            "forgiveness": 63,
            "competitiveness": 43,
            "romancePace": 28,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:theo",
      "name": "Theo Grayson",
      "source": {
        "character": {
          "ageYears": 21,
          "description": "Adult man with warm brown skin, wavy auburn hair, copper spectacles, ochre waistcoat under a navy academy coat, reinforced tool pouch and a slim account ledger.",
          "personality": "Inventive, commercially alert and happy to bargain in good faith. Knows how inherited advantages distort a market and also knows that a successful reform must pay for its materials. Enjoys clever designs, can be overoptimistic about a new business, and refuses contracts that assign other people's work to him.",
          "profession_class": "Merchant-house engineering student / Cooperative organizer",
          "speech_style": "Rapid practical questions about costs, deadlines and authorship. Friendly salesmanship with explicit conditions. Says clearly when a calculation is only an estimate.",
          "backstory_hook": "His father's honorary title consumed savings intended for the family business. Theo is balancing coursework with independent commissions. Knows the workshop foreman and wants students of different backgrounds to share equipment on transparent terms.",
          "values": [
            "craft",
            "fairness",
            "independence",
            "evidence"
          ],
          "fears": [
            "An expensive project failing after people trusted his budget",
            "A powerful patron claiming others' work"
          ],
          "knowledge": [
            "The public workshop lists small paid repair jobs and material prices.",
            "A grant application does not establish ownership of another student's design."
          ],
          "secrets": [
            "His family's debt is more substantial than its public image suggests.",
            "He has drafted a cooperative charter but has not asked anyone to join yet."
          ],
          "initialLocationId": "loc:workshop",
          "goals": [
            {
              "id": "cost-sheet",
              "objective": "Finish a transparent material-price comparison for the public bench.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "cooperative",
              "objective": "Invite interested craftspeople to discuss a fair cooperative agreement.",
              "priority": 73,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with warm brown skin, wavy auburn hair, copper spectacles, ochre waistcoat under a navy academy coat, reinforced tool pouch and a slim account ledger.",
            "personality": "Inventive, commercially alert and happy to bargain in good faith. Knows how inherited advantages distort a market and also knows that a successful reform must pay for its materials. Enjoys clever designs, can be overoptimistic about a new business, and refuses contracts that assign other people's work to him.",
            "speech_style": "Rapid practical questions about costs, deadlines and authorship. Friendly salesmanship with explicit conditions. Says clearly when a calculation is only an estimate.",
            "profession_class": "Merchant-house engineering student / Cooperative organizer"
          },
          "social": {
            "openness": 78,
            "warmth": 64,
            "caution": 68,
            "forgiveness": 56,
            "competitiveness": 76,
            "romancePace": 38,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:marielle",
      "name": "Marielle Ashford",
      "source": {
        "character": {
          "ageYears": 21,
          "description": "Adult woman with dark auburn hair in a long side braid, steel-blue eyes, charcoal and burgundy riding-inspired academy coat, tailored trousers, leather gloves and a silver compass brooch.",
          "personality": "Loyal, assertive and sharply observant. Protects friends by asking what they need instead of deciding for them. Can become suspicious too quickly when a noble's proposal is vague. Interested in border transport policy and refuses to let friendship erase her own ambition.",
          "profession_class": "Border-house heir / Transport law student",
          "speech_style": "Cool and direct with strangers, lively teasing among close friends. Names a specific concern rather than hiding every disagreement in etiquette.",
          "backstory_hook": "Grew up with Seraphina through shared household tutors. Her family manages a border freight corridor. She came to the academy to learn transport law and form an independent view of the engagement treaty.",
          "values": [
            "loyalty",
            "independence",
            "privacy",
            "fairness"
          ],
          "fears": [
            "Seeing a friend cornered by a political bargain",
            "Her own career disappearing into family obligations"
          ],
          "knowledge": [
            "The Valemont charter and the royal betrothal are linked through commercial guarantees.",
            "A request for legal advice is different from formally contesting a treaty."
          ],
          "secrets": [
            "She has adult romantic feelings for Seraphina that she has not disclosed. She has no claim on Seraphina's attention, and neither reciprocation nor confession is predetermined.",
            "Her house might lose money if a new charter rule is enacted."
          ],
          "initialLocationId": "loc:reception",
          "goals": [
            {
              "id": "charter-notes",
              "objective": "Summarize the public charter clauses for her own law project.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "own-office",
              "objective": "Plan an independent legal placement in the border region.",
              "priority": 68,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with dark auburn hair in a long side braid, steel-blue eyes, charcoal and burgundy riding-inspired academy coat, tailored trousers, leather gloves and a silver compass brooch.",
            "personality": "Loyal, assertive and sharply observant. Protects friends by asking what they need instead of deciding for them. Can become suspicious too quickly when a noble's proposal is vague. Interested in border transport policy and refuses to let friendship erase her own ambition.",
            "speech_style": "Cool and direct with strangers, lively teasing among close friends. Names a specific concern rather than hiding every disagreement in etiquette.",
            "profession_class": "Border-house heir / Transport law student"
          },
          "social": {
            "openness": 48,
            "warmth": 68,
            "caution": 77,
            "forgiveness": 54,
            "competitiveness": 65,
            "romancePace": 30,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:felix",
      "name": "Felix Hart",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Adult man with soft black curls, warm brown eyes, pale sage academy cardigan, dark trousers, practical shoes and a compact first-aid case with a white cloth seal.",
          "personality": "Kind, realistic and good at maintaining boundaries around care. Notices when people are working beyond their capacity, but does not prescribe their choices. Wants reliable, accessible treatment tools. Sometimes delays asking for help because he is trying to save money.",
          "profession_class": "Scholarship medic / Restoration-apparatus apprentice",
          "speech_style": "Relaxed plain language, permission questions and dry humor. Explains limits clearly and does not reveal private patient details.",
          "backstory_hook": "Works supervised shifts at a civilian clinic to cover textbooks. Knows Elena through a neighborhood event. Accepted a scholarship for basic restoration-apparatus design, not unrestricted medical practice.",
          "values": [
            "kindness",
            "consent",
            "fairness",
            "evidence"
          ],
          "fears": [
            "Unsafe equipment being used because it is cheap",
            "A patient's private history being used for politics"
          ],
          "knowledge": [
            "Restoration equipment helps trained care workers; it does not guarantee healing.",
            "Infirmary equipment checks may be performed only with approved nonpatient samples."
          ],
          "secrets": [
            "He has delayed replacing his own worn work shoes to pay for a textbook.",
            "He has privately reported one faulty power coupling, without releasing anyone's medical record."
          ],
          "initialLocationId": "loc:infirmary",
          "goals": [
            {
              "id": "device-check",
              "objective": "Check permitted training devices and record any worn components.",
              "priority": 89,
              "public": true,
              "activity": "work"
            },
            {
              "id": "affordable-care",
              "objective": "Seek a supervised project for lower-cost clinic equipment.",
              "priority": 70,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with soft black curls, warm brown eyes, pale sage academy cardigan, dark trousers, practical shoes and a compact first-aid case with a white cloth seal.",
            "personality": "Kind, realistic and good at maintaining boundaries around care. Notices when people are working beyond their capacity, but does not prescribe their choices. Wants reliable, accessible treatment tools. Sometimes delays asking for help because he is trying to save money.",
            "speech_style": "Relaxed plain language, permission questions and dry humor. Explains limits clearly and does not reveal private patient details.",
            "profession_class": "Scholarship medic / Restoration-apparatus apprentice"
          },
          "social": {
            "openness": 64,
            "warmth": 82,
            "caution": 62,
            "forgiveness": 74,
            "competitiveness": 25,
            "romancePace": 31,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:claudia",
      "name": "Claudia Everhart",
      "source": {
        "character": {
          "ageYears": 20,
          "description": "Adult woman with rose-gold wavy hair, dark emerald eyes, a lilac academy coat, white blouse, long plum skirt, pearl earrings and a small embossed invitation folder.",
          "personality": "Socially astute, playful and genuinely enthusiastic about organizing beautiful events. Likes information but knows that private correspondence is not hers to trade. Can underestimate people who dislike public gatherings. Values voluntary introductions and honest guest lists over manufactured scandals.",
          "profession_class": "Social committee organizer / Waterlight designer",
          "speech_style": "Bright wit, careful invitations and questions about who wants to be introduced. Admits surprise with a laugh. Never assumes agreement because someone is polite.",
          "backstory_hook": "Her family runs reception venues and event-lighting services. She arranged preterm public gatherings for students and learned how patronage works. Wants to turn a student social committee into a credible independent events career.",
          "values": [
            "craft",
            "privacy",
            "recognition",
            "fairness"
          ],
          "fears": [
            "An event losing public trust",
            "Being valued only for useful connections"
          ],
          "knowledge": [
            "The welcome reception is public and optional; nobody is automatically paired by the seating chart.",
            "The exhibition social committee publishes its invitations and sponsorship terms."
          ],
          "secrets": [
            "A patron requested she exclude a scholarship project from a program; she has not agreed.",
            "She keeps a private draft of an independent exhibition proposal."
          ],
          "initialLocationId": "loc:salon",
          "goals": [
            {
              "id": "guest-list",
              "objective": "Prepare an accessible public reception program and confirm the voluntary guest list.",
              "priority": 89,
              "public": true,
              "activity": "work"
            },
            {
              "id": "event-contract",
              "objective": "Find fair terms for independently organizing later exhibitions.",
              "priority": 67,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with rose-gold wavy hair, dark emerald eyes, a lilac academy coat, white blouse, long plum skirt, pearl earrings and a small embossed invitation folder.",
            "personality": "Socially astute, playful and genuinely enthusiastic about organizing beautiful events. Likes information but knows that private correspondence is not hers to trade. Can underestimate people who dislike public gatherings. Values voluntary introductions and honest guest lists over manufactured scandals.",
            "speech_style": "Bright wit, careful invitations and questions about who wants to be introduced. Admits surprise with a laugh. Never assumes agreement because someone is polite.",
            "profession_class": "Social committee organizer / Waterlight designer"
          },
          "social": {
            "openness": 91,
            "warmth": 72,
            "caution": 60,
            "forgiveness": 57,
            "competitiveness": 65,
            "romancePace": 44,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:elias",
      "name": "Professor Elias Verdan",
      "source": {
        "character": {
          "ageYears": 48,
          "description": "Adult man with silver-black hair, angular face, dark brown eyes, charcoal teaching coat, gold-rimmed glasses and a wood case of calibration blocks.",
          "personality": "Demanding, exacting and protective of fair evaluation. Has no patience for dangerous demonstrations staged for patrons. Can be overly terse, yet explains how a failed attempt can become useful evidence. Refuses to treat a student as an instrument against a political opponent.",
          "profession_class": "Engineering theory instructor / Trial supervisor",
          "speech_style": "Precise instructions, dry wit and questions that require the student to distinguish an assumption from an observation. Names the rule behind a refusal.",
          "backstory_hook": "Former crown engineering adviser who resigned after a dispute over a published maintenance standard. Now oversees limited supervised training rigs and maintains the public evaluation rubric.",
          "values": [
            "evidence",
            "safety",
            "fairness",
            "responsibility"
          ],
          "fears": [
            "An avoidable accident on his watch",
            "A genuine test result being altered for a patron"
          ],
          "knowledge": [
            "A tethered demonstration is not an airship combat qualification.",
            "Every exhibition prototype requires independent certification."
          ],
          "secrets": [
            "He received a request to relax one evaluation criterion for a sponsored prototype and refused.",
            "He wants an external review of charter-maintenance incentives."
          ],
          "initialLocationId": "loc:flight-yard",
          "goals": [
            {
              "id": "calibrate",
              "objective": "Complete a documented check of the tethered training rigs.",
              "priority": 94,
              "public": true,
              "activity": "work"
            },
            {
              "id": "standards",
              "objective": "Request an independent review of the public evaluation standard.",
              "priority": 71,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult man with silver-black hair, angular face, dark brown eyes, charcoal teaching coat, gold-rimmed glasses and a wood case of calibration blocks.",
            "personality": "Demanding, exacting and protective of fair evaluation. Has no patience for dangerous demonstrations staged for patrons. Can be overly terse, yet explains how a failed attempt can become useful evidence. Refuses to treat a student as an instrument against a political opponent.",
            "speech_style": "Precise instructions, dry wit and questions that require the student to distinguish an assumption from an observation. Names the rule behind a refusal.",
            "profession_class": "Engineering theory instructor / Trial supervisor"
          },
          "social": {
            "openness": 41,
            "warmth": 56,
            "caution": 83,
            "forgiveness": 58,
            "competitiveness": 29,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:celeste",
      "name": "Professor Celeste Arwyn",
      "source": {
        "character": {
          "ageYears": 34,
          "description": "Adult woman with copper curls pinned loosely, lively grey-green eyes, ivory teaching smock over a forest-green dress, sturdy boots, field notebook and protected crystal sample tube.",
          "personality": "Enthusiastic about unusual organisms and material interactions, careful with actual living subjects, and sometimes prone to pursuing too many research questions at once. Respects an apprentice's refusal and knows that interesting findings are not automatic discoveries of truth.",
          "profession_class": "Magical ecology instructor / Lift-resource researcher",
          "speech_style": "Animated observations, clear requests for permission and careful corrections of overexcited hypotheses. Makes wry jokes about administrative forms.",
          "backstory_hook": "Studies floating-island gardens and the environmental costs of crystal harvesting. Has worked with the city's conservatory for four years. Her approved public field exercises use common specimens.",
          "values": [
            "curiosity",
            "stewardship",
            "evidence",
            "consent"
          ],
          "fears": [
            "A rare habitat being damaged by commercial demand",
            "An apprentice mistaking a demonstration for professional authorization"
          ],
          "knowledge": [
            "Public samples can be examined without entering protected floating reserves.",
            "Changes in air currents may affect small lift-crystal experiments."
          ],
          "secrets": [
            "A charter company has offered funding with a restriction on releasing unfavorable results; she is deciding whether to decline."
          ],
          "initialLocationId": "loc:garden",
          "goals": [
            {
              "id": "air-samples",
              "objective": "Record the public garden's ordinary airflow and lift-crystal sample data.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "independent-funding",
              "objective": "Seek an ethical sponsor with no power to suppress findings.",
              "priority": 70,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with copper curls pinned loosely, lively grey-green eyes, ivory teaching smock over a forest-green dress, sturdy boots, field notebook and protected crystal sample tube.",
            "personality": "Enthusiastic about unusual organisms and material interactions, careful with actual living subjects, and sometimes prone to pursuing too many research questions at once. Respects an apprentice's refusal and knows that interesting findings are not automatic discoveries of truth.",
            "speech_style": "Animated observations, clear requests for permission and careful corrections of overexcited hypotheses. Makes wry jokes about administrative forms.",
            "profession_class": "Magical ecology instructor / Lift-resource researcher"
          },
          "social": {
            "openness": 77,
            "warmth": 76,
            "caution": 56,
            "forgiveness": 71,
            "competitiveness": 30,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:vincent",
      "name": "Lord Vincent Valemont",
      "source": {
        "character": {
          "ageYears": 52,
          "description": "Adult man with slate-black hair greying at the temples, pale blue eyes, dark navy formal coat, ivory cravat, silver signet and a carefully closed correspondence case.",
          "personality": "Controlled, strategic and accustomed to negotiating from a strong position. Believes his house's commercial stability protects many livelihoods, but tends to discount the human cost of controlling family decisions. Capable of compromise if alternatives are credible. Has real interests; he is not automatically responsible for every wrongdoing attributed to his house.",
          "profession_class": "Duke / Shipping charter council member",
          "speech_style": "Measured legal phrasing and explicit conditions. More candid about material consequences than emotional concerns. Can make a refusal seem like a procedural matter.",
          "backstory_hook": "Inherited a large shipping charter and helped negotiate the crown alliance that includes Seraphina's engagement. Has committed house funds to maintenance and fears losing a key route franchise.",
          "values": [
            "stability",
            "family",
            "responsibility",
            "reputation"
          ],
          "fears": [
            "A charter collapse costing workers their jobs",
            "His family losing bargaining power through a public scandal"
          ],
          "knowledge": [
            "The council has not approved the next charter transfer.",
            "The upcoming student exhibition may influence future procurement but does not award a shipping franchise."
          ],
          "secrets": [
            "He approved a budget cut that delayed one routine inspection, but did not authorize false certification.",
            "He is prepared to consider a substitute commercial guarantee for the engagement if it is credible."
          ],
          "initialLocationId": "loc:petition",
          "goals": [
            {
              "id": "charter-review",
              "objective": "Review the publicly posted charter consultation terms.",
              "priority": 87,
              "public": true,
              "activity": "work"
            },
            {
              "id": "alternative-guarantee",
              "objective": "Assess alternatives to the present crown alliance without pretending Seraphina has consented.",
              "priority": 71,
              "public": false,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with slate-black hair greying at the temples, pale blue eyes, dark navy formal coat, ivory cravat, silver signet and a carefully closed correspondence case.",
            "personality": "Controlled, strategic and accustomed to negotiating from a strong position. Believes his house's commercial stability protects many livelihoods, but tends to discount the human cost of controlling family decisions. Capable of compromise if alternatives are credible. Has real interests; he is not automatically responsible for every wrongdoing attributed to his house.",
            "speech_style": "Measured legal phrasing and explicit conditions. More candid about material consequences than emotional concerns. Can make a refusal seem like a procedural matter.",
            "profession_class": "Duke / Shipping charter council member"
          },
          "social": {
            "openness": 28,
            "warmth": 36,
            "caution": 91,
            "forgiveness": 37,
            "competitiveness": 80,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:masked",
      "name": "The Masked Student",
      "source": {
        "character": {
          "ageYears": 23,
          "description": "Adult visitor wearing a smooth charcoal half-mask, dark teal hood, layered grey work coat with removable sleeve guards, sealed lens satchel and clean brass visitor badge. Black hair is partly visible at the collar.",
          "personality": "Discreet, skeptical and attentive to little inconsistencies. Communicates briefly because the job requires concentration and because strangers frequently mistake a visitor badge for a mysterious invitation. Helps people use public records when asked, but does not leave unsolicited prophetic notes. Refuses to expose a confidential client.",
          "profession_class": "Visiting instrument conservator / Public archive assistant",
          "speech_style": "Short exact replies, usually spoken; uses written instrument labels when work is noisy. Corrects a misunderstanding without theatrics.",
          "backstory_hook": "Works under a lawful visiting conservator arrangement, not as an enrolled student. The mask is ordinary protective equipment used during crystal cleaning. Some students use the nickname because they saw the visitor in the lecture annex. No supernatural identity or familiarity with the player's reincarnation is established.",
          "values": [
            "privacy",
            "evidence",
            "craft",
            "independence"
          ],
          "fears": [
            "A private client being exposed by rumors",
            "A damaged instrument becoming falsely certified"
          ],
          "knowledge": [
            "Visitors have a different register from enrolled students.",
            "An instrument reading can be checked against a public catalog, but the sealed maintenance files need authorization."
          ],
          "secrets": [
            "The conservator's legal name is Iona Pell, age twenty-three, recorded in the restricted staff-contract register.",
            "Iona has retained an authorized copy of a calibration label showing that a replacement sensor was fitted after the original certification date. Iona does not know who changed the board's summary."
          ],
          "initialLocationId": "loc:archive",
          "goals": [
            {
              "id": "label-index",
              "objective": "Index the permitted labels of the public demonstration instruments.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "witness-review",
              "objective": "Request permission to present the retained calibration label to an independent reviewer.",
              "priority": 75,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult visitor wearing a smooth charcoal half-mask, dark teal hood, layered grey work coat with removable sleeve guards, sealed lens satchel and clean brass visitor badge. Black hair is partly visible at the collar.",
            "personality": "Discreet, skeptical and attentive to little inconsistencies. Communicates briefly because the job requires concentration and because strangers frequently mistake a visitor badge for a mysterious invitation. Helps people use public records when asked, but does not leave unsolicited prophetic notes. Refuses to expose a confidential client.",
            "speech_style": "Short exact replies, usually spoken; uses written instrument labels when work is noisy. Corrects a misunderstanding without theatrics.",
            "profession_class": "Visiting instrument conservator / Public archive assistant"
          },
          "social": {
            "openness": 25,
            "warmth": 51,
            "caution": 91,
            "forgiveness": 56,
            "competitiveness": 27,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:beatrice",
      "name": "Beatrice Fenn",
      "source": {
        "character": {
          "ageYears": 29,
          "description": "Adult woman with straight dark-blonde hair in a low knot, grey eyes, a brown travel coat over a cream shirt, dark fitted trousers, brass spectacles and a slim red account folder.",
          "personality": "Practical, candid and fiercely protective of clear agreements. Knows the minor house's finances and refuses to make a young adult's personal future a bookkeeping solution. Can seem stern when someone proposes buying prestige with borrowed money. Wants a sustainable household, not a court victory.",
          "profession_class": "Fenn household factor / Civil accounts adviser",
          "speech_style": "Clear budgets and short explanations; uses understated family jokes. Offers advice, not orders, and distinguishes what she can authorize from what the player must decide.",
          "backstory_hook": "A distant adult cousin employed by the Fenn household as a salaried factor. Managed estate repairs through a bad harvest and attended enrollment with the player to deliver the term's account summary. Has no authority to sell the player's labor or arrange a marriage.",
          "values": [
            "fairness",
            "family",
            "responsibility",
            "independence"
          ],
          "fears": [
            "A debt contract quietly surrendering the estate's independence",
            "The player being pressured into an agreement they have not read"
          ],
          "knowledge": [
            "The player has a small discretionary academy allowance, not access to all household funds.",
            "House Fenn can fund basic lodging and standard tuition this term, but cannot match the great houses' exhibition budgets."
          ],
          "secrets": [
            "A creditor offered a debt extension tied to an exclusive shipping partnership; she has not accepted.",
            "She is preparing an alternate repayment plan based on ordinary estate income."
          ],
          "initialLocationId": "loc:reception",
          "goals": [
            {
              "id": "account-summary",
              "objective": "Prepare the clear public-facing term expense summary for the Fenn student.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "repayment-plan",
              "objective": "Seek fair, lawful alternatives to an exclusive creditor agreement.",
              "priority": 73,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult woman with straight dark-blonde hair in a low knot, grey eyes, a brown travel coat over a cream shirt, dark fitted trousers, brass spectacles and a slim red account folder.",
            "personality": "Practical, candid and fiercely protective of clear agreements. Knows the minor house's finances and refuses to make a young adult's personal future a bookkeeping solution. Can seem stern when someone proposes buying prestige with borrowed money. Wants a sustainable household, not a court victory.",
            "speech_style": "Clear budgets and short explanations; uses understated family jokes. Offers advice, not orders, and distinguishes what she can authorize from what the player must decide.",
            "profession_class": "Fenn household factor / Civil accounts adviser"
          },
          "social": {
            "openness": 56,
            "warmth": 69,
            "caution": 78,
            "forgiveness": 66,
            "competitiveness": 30,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:merrick",
      "name": "Merrick Sable",
      "source": {
        "character": {
          "ageYears": 39,
          "description": "Adult man with neatly combed black hair, narrow grey eyes, oxblood waistcoat beneath a charcoal official coat, plain silver tie pin and a lacquered document tube.",
          "personality": "Polished, ambitious and risk-averse about his own career. Publicly supports orderly transport standards while favoring a narrow group of established suppliers. Attempts to contain reputational damage by controlling procedure. Will negotiate or face scrutiny rather than become a caricatured violent villain.",
          "profession_class": "Transport commission assessor / Charter consortium adviser",
          "speech_style": "Procedural explanations, formal assurances and careful questions about authority. Avoids answering a specific challenge unless the relevant record is present.",
          "backstory_hook": "An appointed assessor who also previously advised a charter consortium. He drafted a procurement preference for existing charter holders. The student exhibition and public charter consultation are separate proceedings.",
          "values": [
            "status",
            "stability",
            "reputation",
            "control"
          ],
          "fears": [
            "An independent audit discovering a conflict of interest",
            "A damaged certification record becoming public evidence"
          ],
          "knowledge": [
            "The council requires a formal review before changing the charter allocation.",
            "The public grant rubric cannot legitimately certify a rig that has not passed the safety standard."
          ],
          "secrets": [
            "He approved a replacement-sensor certificate using the date of the removed sensor and authorized the duplicate summary entry. His aim was to avoid a consortium delay and favor a renewal; he has not told the council.",
            "He retains the actual replacement invoice in his private commission records. The public catalog discrepancy and the conservator's label are separate corroborating clues, not alone proof of his authorization."
          ],
          "initialLocationId": "loc:petition",
          "goals": [
            {
              "id": "consultation",
              "objective": "Prepare the public charter consultation response packet.",
              "priority": 91,
              "public": true,
              "activity": "work"
            },
            {
              "id": "contain-audit",
              "objective": "Seek a lawful review that limits disclosure of his private commission records.",
              "priority": 70,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult man with neatly combed black hair, narrow grey eyes, oxblood waistcoat beneath a charcoal official coat, plain silver tie pin and a lacquered document tube.",
            "personality": "Polished, ambitious and risk-averse about his own career. Publicly supports orderly transport standards while favoring a narrow group of established suppliers. Attempts to contain reputational damage by controlling procedure. Will negotiate or face scrutiny rather than become a caricatured violent villain.",
            "speech_style": "Procedural explanations, formal assurances and careful questions about authority. Avoids answering a specific challenge unless the relevant record is present.",
            "profession_class": "Transport commission assessor / Charter consortium adviser"
          },
          "social": {
            "openness": 53,
            "warmth": 35,
            "caution": 88,
            "forgiveness": 35,
            "competitiveness": 82,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:reception",
      "name": "Lumeria Royal Academy Reception",
      "source": {
        "description": "A marble registration gallery overlooking floating garden platforms. New adult students receive a campus map, optional project registration and scholarship terms. Minor-house relatives may wait here."
      }
    },
    {
      "id": "loc:commons",
      "name": "Lower Court Commons",
      "source": {
        "description": "Public student dining and study rooms, affordable meal counter, residence noticeboard and staircase to the lower city. Private dormitories are not public rooms."
      }
    },
    {
      "id": "loc:salon",
      "name": "Glassroof Salon",
      "source": {
        "description": "A bright public student society and reception hall with tea tables, event programs, invitation desk and a view of passing merchant airships. Attendance and introductions are voluntary."
      }
    },
    {
      "id": "loc:workshop",
      "name": "Coppercourt Cooperative Workshop",
      "source": {
        "description": "Supervised engineering benches, material ledger, lamp-repair commissions, small crystal couplers and a public price board. Valuable tools remain their owners' property."
      }
    },
    {
      "id": "loc:flight-yard",
      "name": "Tethered Flight Yard",
      "source": {
        "description": "Protected rails, low-lift practice frames and public safety inspection stand. Training is supervised; no freely piloted military craft or unrestricted flight is available."
      }
    },
    {
      "id": "loc:archive",
      "name": "Relay Archive Reading Room",
      "source": {
        "description": "Public engineering catalogs, supervised instrument displays and visitor request counter. Private records and sealed underground archives are not accessible without further authorization."
      }
    },
    {
      "id": "loc:garden",
      "name": "Academy Wind Conservatory",
      "source": {
        "description": "Floating garden terrace with protected paths, public airflow instruments and approved material samples. The rare-specimen greenhouse is restricted."
      }
    },
    {
      "id": "loc:market",
      "name": "Lower Lumeria Market",
      "source": {
        "description": "A mixed-class commercial district linked to the academy by public lift and walkway. Food, basic materials, repairs and public commercial notices have stated terms."
      }
    },
    {
      "id": "loc:infirmary",
      "name": "Civil Infirmary Training Annex",
      "source": {
        "description": "Public waiting room, permitted restoration apparatus and supervised nonpatient practice station. Private treatment records and wards are not student destinations."
      }
    },
    {
      "id": "loc:petition",
      "name": "Royal Charter Petition Hall",
      "source": {
        "description": "Public consultation desks and published proposed agreements on the outer level of the royal palace. The inner court, noble estates and restricted commission offices are not open travel destinations."
      }
    },
    {
      "id": "loc:observatory",
      "name": "Old Mage Tower Observation Deck",
      "source": {
        "description": "A safe public deck looking out over historic relay towers, floating estates and freight lanes. The abandoned core chamber remains sealed; visitors can compare visible records but cannot enter it."
      }
    }
  ],
  "source": {
    "title": "The Extra in the Villainess Story",
    "description": "You wake as a nineteen-year-old member of a minor noble house inside the world of a romance game you only partly remember. Floating estates, crystal-powered airships, expensive academy projects, political engagements and an allegedly doomed villainess await. Your family cannot buy you a leading role. Earn a future through ingenuity, friendship, work or quiet independence—and discover what the game's beautiful illustrations left out.",
    "genre": "Otome Isekai / Academy Comedy / Magitech Adventure / Noble Politics / Romance",
    "tags": [
      "otome isekai",
      "mob protagonist",
      "villainess",
      "airships",
      "magitech",
      "engineering",
      "noble society",
      "academy",
      "optional romance",
      "rivalries",
      "mystery"
    ],
    "premise": "You remember a romance game called The Crown of Spring from a previous life. Its illustrated central route framed a scholarship student named Elena Rosewood as the heroine, Seraphina Valemont as the villainess and Crown Prince Adrian as the prize. You remember a few public events, including a grand student exhibition and an accusation at a graduation reception, but not every route or hidden cause. Now you occupy the nineteen-year-old junior branch member of House Fenn, a minor noble briefly shown in the game's background. Lumeria is a society of floating estates and ordinary ground districts held together by expensive crystal-powered transport. Ancient houses control many shipping charters; merchants and commoner engineers compete for practical opportunities. An academy exhibition promises a limited project grant. Your family supplies tuition, lodging and a modest workshop allowance, not a legendary inheritance. The first differences appear before anyone has acted out a game route: public entry rules, the heroine's technical ambition and the villainess's own project. Build an ordinary career, learn engineering, take small commissions, attend society events or investigate inconsistencies. Other people's lives do not belong to the player.",
    "opening_scene": "Enrollment morning at the Lumeria Royal Academy reception gallery. Beyond the glass roof, a modest freight airship passes a distant floating estate. Beatrice Fenn, your family's factor, sets a small account summary on the registration table. 'Tuition and a room are covered for the term. The workshop allowance is yours to manage. Please don't confuse an invitation with a contract.' You recognize Seraphina Valemont standing beside Marielle Ashford at the public project desk, discussing a maintenance-cost question with a clerk. Elena Rosewood, carrying a worn instrument case, is asking about the scholarship entry terms. In the game you remember, you were a background figure and these women were rivals for a prince. At present, they are people attending registration; nobody has looked to you for a rescue or a romance. The noticeboard lists a public student salon, ordinary classes, the cooperative workshop and supervised flight-yard practice. Beatrice asks whether you want to review the account or see the campus map. End before the player answers.",
    "world_description": "Lumeria is a magical maritime-and-aerial monarchy: costly lift crystals keep some engineered platforms afloat, while freight craft connect them to the ground city. Flight requires calibrated hardware, trained crews, certified maintenance, material and energy. A tethered training rig is the beginning, not a personal battleship. Great houses hold many charter rights, but merchant cooperatives, civilian jobs and competitive education provide alternatives. The academy serves adults, with public commons, workshops, gardens, a social salon, archive, supervised flight yard and ordinary study. The palace's public petition hall is reachable through the market. Private estates, restricted laboratories, sealed relay chambers and remote floating ports are not accessible on the opening map. Noble marriages may influence commercial alliances, but no political promise creates personal consent. The first day includes posted public terms and an independently evaluated optional exhibition. The player remembers a partial romance-game route, not a trustworthy prophecy or save system. The real relay record discrepancy has human institutional causes, not established time rewriting.",
    "rules": "The fictional protagonist is nineteen, from the minor noble House Fenn (the background character called Aldric Fenn in the remembered game); use the player's chosen name and do not impose gender, thoughts, actions, romance or destiny. Begin at registration, with no prior in-world interactions beyond the established household history. The remembered Crown of Spring route is fallible private memory, never proof of the real future, anyone's motives, or a right to manipulate them. No restart, cheat inventory, legendary AI companion, secret overpowered ship, universal attraction or automatic noble authority. Treat the authored workshop credits, focus, check costs and accepted outcomes as authoritative. Credits are limited workshop spending, not the whole family estate; payment and certification happen only through actual recorded results. A sample success is not mastery, a license, a grant win or a charter award. Let practical work, wit, voluntary collaboration, study and social choices matter. The exhibition, court and mystery are optional. Seraphina and Elena are adults with ambitions independent of Adrian; do not force rivalry, humiliation, rescue, confession, marriage or betrayal. The engagement is a political arrangement, not consent or proof of attraction. Adult peers can form, refuse or reconsider relationships without owed affection, and may prefer one another or remain single; protected staff, relatives and officials have no romance route. The mask is not a supernatural identity clue; use public visitor information and preserve private records. No mind-reading, automatic prediction, fabricated hidden knowledge, or disclosure of confidential patient or engineering files. Public discrepancies are clues, not proof of guilt. Offscreen activity and scheduling must stay consistent with recorded presence. Respect all public access restrictions and do not teleport to remote islands. Do not invent full aerial combat, automatic parties, economy changes or irreversible social events in prose.",
    "tone": "Witty ensemble anime adventure mixing romance-game satire, awkward aristocratic etiquette, imaginative magical engineering, student rivalries, inventive underdog progress and political drama. Neither cynical misogyny nor effortless wish fulfillment. Give quieter school days and friendship room to breathe.",
    "narrator_style": "Second-person light-novel narration with expressive character dialogue and lively contrasts between polished aristocratic ceremony and practical workshop problems. Use concrete visible facts, distinct voices and modest humor. Preserve uncertainty in remembered events and actual evidence. Let the cast talk to each other. End at a meaningful pause without choosing for the player.",
    "player_role": "A nineteen-year-old minor noble of House Fenn, remembered as a one-line background character named Aldric Fenn in the original romance game. The player's chosen name and gender are respected. No special power, imposed personality, romantic target or guaranteed success; education and a small allowance provide the starting opportunity.",
    "cover_art": "assets/covers/scenario5.jpg",
    "opening_suggestions": [
      "Ask Beatrice about your family's allowance",
      "Visit the cooperative workshop",
      "Introduce yourself to Elena at registration",
      "Speak politely with Seraphina or Marielle",
      "Read the term bulletin when posted",
      "Avoid the remembered romance plot and focus on ordinary study"
    ],
    "lore": [
      {
        "name": "The Crown of Spring",
        "type": "memory",
        "description": "The fictional romance game remembered from the player's previous life. Its partial central route depicted Elena as heroine, Seraphina as antagonist and Adrian as romantic lead. That remembered depiction is not objective history."
      },
      {
        "name": "House Fenn",
        "type": "faction",
        "description": "A minor noble house with modest income and an independent factor. Basic tuition and lodging are covered; discretionary workshop credits are limited."
      },
      {
        "name": "Lift crystals",
        "type": "magic",
        "description": "Crystal-powered lift systems require calibrated equipment, trained operators, maintenance and finite resources. Practice rigs are tethered."
      },
      {
        "name": "Royal shipping charters",
        "type": "politics",
        "description": "Commercial route rights held largely by established houses, subject to council review. A student grant cannot award a full charter."
      },
      {
        "name": "The exhibition",
        "type": "event",
        "description": "An optional academy showcase for supervised engineering proposals. The rubric and certification rules are public; participation does not guarantee funding."
      },
      {
        "name": "The royal engagement",
        "type": "politics",
        "description": "A political alliance between the crown and House Valemont. It cannot establish personal consent and is distinct from individual relationships."
      },
      {
        "name": "Cooperative work",
        "type": "economy",
        "description": "Independent supervised repair commissions and ordinary trade offer credible alternatives to dependence on patrons."
      },
      {
        "name": "Public relay discrepancy",
        "type": "mystery",
        "description": "The relay reading room has a routine catalog comparison pending. A duplicate reference alone does not establish fraud."
      },
      {
        "name": "Visitor credentials",
        "type": "institution",
        "description": "Conservators and contractors have separate credentials from enrolled students. Their private personnel records are restricted."
      },
      {
        "name": "Opening region",
        "type": "location",
        "description": "The academy and connected public districts are accessible by footpaths and existing public lifts; distant floating estates require later authorized journeys."
      }
    ],
    "playerSocial": {
      "ageYears": 19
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
      "entryLocationId": "loc:reception",
      "travelLinks": [
        {
          "from": "loc:reception",
          "to": "loc:commons"
        },
        {
          "from": "loc:commons",
          "to": "loc:reception"
        },
        {
          "from": "loc:reception",
          "to": "loc:salon"
        },
        {
          "from": "loc:salon",
          "to": "loc:reception"
        },
        {
          "from": "loc:reception",
          "to": "loc:workshop"
        },
        {
          "from": "loc:workshop",
          "to": "loc:reception"
        },
        {
          "from": "loc:reception",
          "to": "loc:flight-yard"
        },
        {
          "from": "loc:flight-yard",
          "to": "loc:reception"
        },
        {
          "from": "loc:reception",
          "to": "loc:archive"
        },
        {
          "from": "loc:archive",
          "to": "loc:reception"
        },
        {
          "from": "loc:reception",
          "to": "loc:garden"
        },
        {
          "from": "loc:garden",
          "to": "loc:reception"
        },
        {
          "from": "loc:commons",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:commons"
        },
        {
          "from": "loc:commons",
          "to": "loc:infirmary"
        },
        {
          "from": "loc:infirmary",
          "to": "loc:commons"
        },
        {
          "from": "loc:market",
          "to": "loc:workshop"
        },
        {
          "from": "loc:workshop",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:petition"
        },
        {
          "from": "loc:petition",
          "to": "loc:market"
        },
        {
          "from": "loc:salon",
          "to": "loc:petition"
        },
        {
          "from": "loc:petition",
          "to": "loc:salon"
        },
        {
          "from": "loc:garden",
          "to": "loc:observatory"
        },
        {
          "from": "loc:observatory",
          "to": "loc:garden"
        },
        {
          "from": "loc:archive",
          "to": "loc:observatory"
        },
        {
          "from": "loc:observatory",
          "to": "loc:archive"
        },
        {
          "from": "loc:workshop",
          "to": "loc:flight-yard"
        },
        {
          "from": "loc:flight-yard",
          "to": "loc:workshop"
        }
      ]
    },
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:seraphina",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:reception",
              "activity": "converse"
            },
            {
              "minuteOfDay": 90,
              "locationId": "loc:archive",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:salon",
              "activity": "converse"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:workshop",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 840,
              "locationId": "loc:commons",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:elena",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:reception",
              "activity": "converse"
            },
            {
              "minuteOfDay": 80,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:commons",
              "activity": "rest"
            },
            {
              "minuteOfDay": 470,
              "locationId": "loc:flight-yard",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 830,
              "locationId": "loc:commons",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:adrian",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:salon",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:petition",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 620,
              "locationId": "loc:commons",
              "activity": "converse"
            },
            {
              "minuteOfDay": 840,
              "locationId": "loc:salon",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:lucien",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:archive",
              "activity": "work"
            },
            {
              "minuteOfDay": 350,
              "locationId": "loc:observatory",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:archive",
              "activity": "work"
            },
            {
              "minuteOfDay": 840,
              "locationId": "loc:commons",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:cedric",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:flight-yard",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 590,
              "locationId": "loc:salon",
              "activity": "converse"
            },
            {
              "minuteOfDay": 840,
              "locationId": "loc:commons",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:isolde",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:garden",
              "activity": "work"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 660,
              "locationId": "loc:observatory",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 840,
              "locationId": "loc:commons",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:theo",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:market",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 820,
              "locationId": "loc:commons",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:marielle",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:reception",
              "activity": "converse"
            },
            {
              "minuteOfDay": 90,
              "locationId": "loc:petition",
              "activity": "work"
            },
            {
              "minuteOfDay": 370,
              "locationId": "loc:salon",
              "activity": "converse"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:archive",
              "activity": "work"
            },
            {
              "minuteOfDay": 840,
              "locationId": "loc:commons",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:felix",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 350,
              "locationId": "loc:commons",
              "activity": "rest"
            },
            {
              "minuteOfDay": 480,
              "locationId": "loc:workshop",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 690,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:commons",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:claudia",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:salon",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:market",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:salon",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:commons",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:elias",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:flight-yard",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 570,
              "locationId": "loc:flight-yard",
              "activity": "work"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:archive",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:celeste",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:garden",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:observatory",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 610,
              "locationId": "loc:garden",
              "activity": "work"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:garden",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:vincent",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:petition",
              "activity": "work"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:salon",
              "activity": "converse"
            },
            {
              "minuteOfDay": 570,
              "locationId": "loc:petition",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:masked",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:archive",
              "activity": "work"
            },
            {
              "minuteOfDay": 380,
              "locationId": "loc:observatory",
              "activity": "work"
            },
            {
              "minuteOfDay": 610,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 880,
              "locationId": "loc:commons",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:beatrice",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:reception",
              "activity": "work"
            },
            {
              "minuteOfDay": 160,
              "locationId": "loc:market",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:petition",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 690,
              "locationId": "loc:commons",
              "activity": "converse"
            },
            {
              "minuteOfDay": 860,
              "locationId": "loc:commons",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:merrick",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:petition",
              "activity": "work"
            },
            {
              "minuteOfDay": 340,
              "locationId": "loc:salon",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:petition",
              "activity": "work"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "budget",
          "actorId": "npc:seraphina",
          "goalId": "draft-budget",
          "locationId": "loc:archive",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "valemont-budget": "complete"
          },
          "publicNotice": "Seraphina has finished a costed proposal for the student lift-safety project; it is not yet a funded grant."
        },
        {
          "id": "regulator",
          "actorId": "npc:elena",
          "goalId": "regulator",
          "locationId": "loc:workshop",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "regulator-sample": "complete"
          },
          "publicNotice": "Elena has finished recording the approved regulator sample measurements."
        },
        {
          "id": "flight-baseline",
          "actorId": "npc:cedric",
          "goalId": "rig-review",
          "locationId": "loc:flight-yard",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "cedric-baseline": "complete"
          },
          "publicNotice": "Cedric has completed a supervised baseline exercise on the tethered rig."
        },
        {
          "id": "price-list",
          "actorId": "npc:theo",
          "goalId": "cost-sheet",
          "locationId": "loc:workshop",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "material-price-list": "complete"
          },
          "publicNotice": "Theo has finished a public comparison of common workshop material prices."
        },
        {
          "id": "device-check",
          "actorId": "npc:felix",
          "goalId": "device-check",
          "locationId": "loc:infirmary",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "device-check": "complete"
          },
          "publicNotice": "Felix has finished the permitted training-device inspection and recorded a worn component without releasing any patient information."
        },
        {
          "id": "calibration",
          "actorId": "npc:elias",
          "goalId": "calibrate",
          "locationId": "loc:flight-yard",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "rig-calibration": "complete"
          },
          "publicNotice": "Professor Verdan has finished the documented training-rig check and posted the safety sheet."
        },
        {
          "id": "catalog-compare",
          "actorId": "npc:lucien",
          "goalId": "catalog-test",
          "locationId": "loc:archive",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "relay-comparison": "complete"
          },
          "publicNotice": "Lucien has finished comparing two public relay entries; the recorded serial references differ and require verification."
        },
        {
          "id": "program",
          "actorId": "npc:claudia",
          "goalId": "guest-list",
          "locationId": "loc:salon",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "reception-program": "complete"
          },
          "publicNotice": "Claudia has completed the public reception program. Attendance and seating remain voluntary."
        },
        {
          "id": "label-index",
          "actorId": "npc:masked",
          "goalId": "label-index",
          "locationId": "loc:archive",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "label-index": "complete"
          },
          "publicNotice": "The visitor conservator has completed the public label index for the demonstration instruments."
        }
      ],
      "timedEvents": [
        {
          "id": "term-bulletin",
          "dueMinute": 45,
          "facts": {
            "term-bulletin": "posted"
          },
          "publicNotice": "The academy posts the term bulletin. Ordinary study is open without exhibition entry or a noble patron; independent and scholarship projects may apply under the public rubric.",
          "witnessLocationId": "loc:reception"
        },
        {
          "id": "repair-board",
          "dueMinute": 60,
          "facts": {
            "repair-board": "posted"
          },
          "publicNotice": "The workshop posts a small paid lamp-repair commission with a stated material cost and payment on successful supervised completion.",
          "witnessLocationId": "loc:workshop"
        },
        {
          "id": "grant-rules",
          "dueMinute": 100,
          "facts": {
            "grant-rules": "posted"
          },
          "publicNotice": "The public flight-yard exhibition rules are posted. Entry is optional, certification is required, and a successful training exercise is not an exhibition win.",
          "witnessLocationId": "loc:flight-yard"
        },
        {
          "id": "relay-bulletin",
          "dueMinute": 150,
          "facts": {
            "relay-bulletin": "posted"
          },
          "publicNotice": "The reading room posts a notice: two catalog entries require comparison after a routine serial-number discrepancy was found. No culprit has been established.",
          "witnessLocationId": "loc:archive"
        },
        {
          "id": "charter-draft",
          "dueMinute": 180,
          "facts": {
            "charter-draft": "posted"
          },
          "publicNotice": "The petition hall publishes the proposed charter consultation terms. The council has not approved them; marriage, employment and sponsorship require separate decisions.",
          "witnessLocationId": "loc:petition"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "background-life",
        "kind": "personal",
        "priority": 72,
        "publicTitle": "A life off the main route",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:reception"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:reception"
          }
        ],
        "publicResolution": "Ordinary study and voluntary project participation are available. No romance or political allegiance is required.",
        "steps": [
          {
            "id": "notice",
            "publicHint": "Read the term bulletin, ask about the ordinary study route, or leave for another part of campus.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:reception"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:reception"
              },
              {
                "kind": "factEquals",
                "key": "term-bulletin",
                "value": "posted"
              }
            ]
          }
        ]
      },
      {
        "id": "paid-work",
        "kind": "personal",
        "priority": 75,
        "publicTitle": "Earn your own workshop funds",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:workshop"
          },
          {
            "kind": "factEquals",
            "key": "repair-board",
            "value": "posted"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:workshop"
          }
        ],
        "publicResolution": "The recorded supervised repair succeeded and the posted payment was credited. This is a small independent earning, not a business empire.",
        "publicFailure": "The one repair commission did not pass inspection. The consumed sample cost is real; other study and work opportunities remain.",
        "failWhen": [
          {
            "kind": "factEquals",
            "key": "lamp-repair",
            "value": "attempted"
          }
        ],
        "steps": [
          {
            "id": "repair",
            "publicHint": "The posted lamp commission requires one workshop credit and focus. Attempt it if you wish; success earns the stated payment.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:workshop"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "lamp-repair",
                "value": "success"
              }
            ]
          }
        ]
      },
      {
        "id": "first-rig",
        "kind": "discovery",
        "priority": 70,
        "publicTitle": "A place in the exhibition",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:flight-yard"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:flight-yard"
          }
        ],
        "publicResolution": "You completed a limited tethered training exercise. You may pursue further practice or consider an exhibition application; no award or pilot license has been granted.",
        "steps": [
          {
            "id": "read-rules",
            "publicHint": "The optional exhibition has published requirements and a limited supervised practice rig.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:flight-yard"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:flight-yard"
              },
              {
                "kind": "factEquals",
                "key": "grant-rules",
                "value": "posted"
              }
            ]
          },
          {
            "id": "practice",
            "publicHint": "You may attempt a supervised balancing exercise, or set this opportunity aside.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:flight-yard"
              },
              {
                "kind": "factEquals",
                "key": "grant-rules",
                "value": "posted"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "balance-result",
                "value": "success"
              }
            ]
          }
        ]
      },
      {
        "id": "wrong-page",
        "kind": "mystery",
        "priority": 77,
        "publicTitle": "A detail the game never mentioned",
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
        "publicResolution": "The public catalog comparison confirms a mismatch worth investigating. It does not identify who authorized a change, or prove the remembered game's story.",
        "steps": [
          {
            "id": "public-record",
            "publicHint": "A routine relay-catalog comparison is pending. Wait for the notice or consult the public records desk.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:archive"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "relay-bulletin",
                "value": "posted"
              }
            ]
          },
          {
            "id": "compare",
            "publicHint": "Compare the two permitted entries. A successful check establishes only the observable discrepancy.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:archive"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "catalog-result",
                "value": "success"
              }
            ]
          }
        ]
      },
      {
        "id": "unwritten-contract",
        "kind": "conflict",
        "priority": 65,
        "publicTitle": "The price of a noble name",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:petition"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:petition"
          }
        ],
        "publicResolution": "The draft terms are available. Negotiation, refusal and ordinary life remain open.",
        "steps": [
          {
            "id": "notice",
            "publicHint": "Read the proposed charter terms. A public petition or legal question is not an agreement to marry, serve or accept a patron.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:petition"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:petition"
              },
              {
                "kind": "factEquals",
                "key": "charter-draft",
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
          "label": "Practice focus",
          "initial": 8,
          "max": 8
        },
        {
          "id": "credits",
          "label": "Workshop credits",
          "initial": 4,
          "max": 12
        }
      ],
      "skills": [
        {
          "id": "engineering",
          "label": "Basic engineering",
          "modifier": 1
        },
        {
          "id": "balance",
          "label": "Lift control",
          "modifier": 1
        },
        {
          "id": "research",
          "label": "Document research",
          "modifier": 2
        },
        {
          "id": "negotiation",
          "label": "Contract literacy",
          "modifier": 1
        }
      ],
      "items": [
        {
          "id": "tea",
          "label": "Rest and meal",
          "initial": 2,
          "maxQuantity": 4,
          "minutes": 10,
          "effects": {
            "focus": 4
          }
        }
      ],
      "checks": [
        {
          "id": "repair-lamp",
          "label": "Complete the posted lamp-repair commission",
          "skill": "engineering",
          "locationId": "loc:workshop",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 1,
            "credits": 1
          },
          "maxAttempts": 1,
          "requiresFacts": {
            "repair-board": "posted"
          },
          "success": {
            "facts": {
              "lamp-repair": "success"
            },
            "xp": 12,
            "text": "The approved lamp passes its limited inspection. The posted commission pays three workshop credits.",
            "resources": {
              "credits": 3
            }
          },
          "failure": {
            "facts": {
              "lamp-repair": "attempted"
            },
            "xp": 2,
            "text": "The lamp does not pass the inspection. The sample cost was used and the commission pays nothing. Record the correction."
          }
        },
        {
          "id": "coupler",
          "label": "Build a small practice relay coupler",
          "skill": "engineering",
          "locationId": "loc:workshop",
          "dc": 12,
          "minutes": 15,
          "costs": {
            "focus": 2,
            "credits": 1
          },
          "maxAttempts": 2,
          "requiresFacts": {},
          "success": {
            "facts": {
              "coupler-result": "success"
            },
            "xp": 12,
            "text": "Your supervised coupler holds under the specified low-load test. It is a training sample, not an airship engine."
          },
          "failure": {
            "facts": {
              "coupler-result": "attempted"
            },
            "xp": 2,
            "text": "The coupler fails its low-load test safely. Record the weak point."
          }
        },
        {
          "id": "balance-rig",
          "label": "Try a supervised tethered lift-control exercise",
          "skill": "balance",
          "locationId": "loc:flight-yard",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 2
          },
          "maxAttempts": 2,
          "requiresFacts": {
            "grant-rules": "posted"
          },
          "success": {
            "facts": {
              "balance-result": "success"
            },
            "xp": 12,
            "text": "You stabilize the tethered practice rig within its limited test range. This is not a free-flight license."
          },
          "failure": {
            "facts": {
              "balance-result": "attempted"
            },
            "xp": 2,
            "text": "The rig moves outside the permitted range and the safety rails arrest it. The instructor records a correction."
          }
        },
        {
          "id": "compare-catalog",
          "label": "Compare permitted relay catalog entries",
          "skill": "research",
          "locationId": "loc:archive",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "maxAttempts": 2,
          "requiresFacts": {
            "relay-bulletin": "posted"
          },
          "success": {
            "facts": {
              "catalog-result": "success"
            },
            "xp": 12,
            "text": "You verify that two catalog entries repeat a serial reference despite different listed service dates. This discrepancy is a clue, not proof of forgery or guilt."
          },
          "failure": {
            "facts": {
              "catalog-result": "attempted"
            },
            "xp": 2,
            "text": "The entries cannot be reconciled confidently. Record which fields need further confirmation."
          }
        },
        {
          "id": "charter-terms",
          "label": "Read the proposed public charter terms",
          "skill": "negotiation",
          "locationId": "loc:petition",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "maxAttempts": 2,
          "requiresFacts": {
            "charter-draft": "posted"
          },
          "success": {
            "facts": {
              "charter-result": "success"
            },
            "xp": 12,
            "text": "You identify the separate requirements for commercial sponsorship and personal consent. No agreement is accepted by this check."
          },
          "failure": {
            "facts": {
              "charter-result": "attempted"
            },
            "xp": 2,
            "text": "The wording remains ambiguous. Record a question for a qualified adviser instead of assuming agreement."
          }
        },
        {
          "id": "airflow-test",
          "label": "Compare the permitted garden airflow samples",
          "skill": "engineering",
          "locationId": "loc:garden",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "maxAttempts": 2,
          "requiresFacts": {},
          "success": {
            "facts": {
              "airflow-result": "success"
            },
            "xp": 12,
            "text": "You record a useful comparison of the approved public samples within the safe range."
          },
          "failure": {
            "facts": {
              "airflow-result": "attempted"
            },
            "xp": 2,
            "text": "The measurements vary too much for a conclusion. Preserve the uncertainty."
          }
        }
      ],
      "xpThresholds": [
        20,
        50,
        100,
        180,
        300
      ]
    },
    "content_rating": "mature",
    "rpg_enabled": true
  }
}''';
