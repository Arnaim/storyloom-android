import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Original M14 content; parsed into the existing validated scenario schema.
ScenarioDefinition arcanumRebuiltScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:arcanum-rebuilt",
  "revision": 1,
  "title": "Arcanum Academy",
  "rating": "mature",
  "rpgEnabled": true,
  "actors": [
    {
      "id": "npc:elena",
      "name": "Elena Luminaris",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Adult woman with silver-blonde hair pinned in a practical knot, emerald eyes, navy and ivory academy coat, green ribbon and a short white training staff.",
          "profession_class": "First-year Light Archive student and peer orientation volunteer",
          "personality": "Warm, principled and politically perceptive. Wants fair access to tutoring and refuses to excuse an ally's dishonesty. Can become overinvolved and has to learn to delegate. Enjoys witty arguments.",
          "speech_style": "Friendly direct questions and measured dry humor. Becomes extremely polite when challenging an unfair policy.",
          "backstory_hook": "Heir to House Luminaris; volunteered at enrollment instead of assuming leadership. Her older sister joined the traditionalist bloc two years ago. Collaborates with Sera and disagrees publicly with Cassius.",
          "values": [
            "fairness",
            "honesty",
            "study",
            "responsibility"
          ],
          "fears": [
            "Becoming a figurehead for her family's politics",
            "An ally exploiting her trust"
          ],
          "knowledge": [
            "The registration desk has the official assessment rules.",
            "The open-access tutoring proposal is under review."
          ],
          "secrets": [
            "Her sister has offered to negotiate a private privilege she does not want.",
            "She has a copy of an older enrollment list that contains an unexplained gap."
          ],
          "initialLocationId": "loc:arrival",
          "goals": [
            {
              "id": "orientation",
              "objective": "Help new students locate the public orientation desk.",
              "priority": 89,
              "public": true,
              "activity": "work"
            },
            {
              "id": "tutoring",
              "objective": "Organize voluntary open-access tutoring.",
              "priority": 69,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with silver-blonde hair pinned in a practical knot, emerald eyes, navy and ivory academy coat, green ribbon and a short white training staff.",
            "personality": "Warm, principled and politically perceptive. Wants fair access to tutoring and refuses to excuse an ally's dishonesty. Can become overinvolved and has to learn to delegate. Enjoys witty arguments.",
            "speech_style": "Friendly direct questions and measured dry humor. Becomes extremely polite when challenging an unfair policy.",
            "profession_class": "First-year Light Archive student and peer orientation volunteer"
          },
          "social": {
            "openness": 78,
            "warmth": 82,
            "caution": 48,
            "forgiveness": 68,
            "competitiveness": 48,
            "romancePace": 37,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:sera",
      "name": "Sera Wells",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Adult woman with dark blue wavy shoulder-length hair, grey-blue eyes, navy student uniform and a small copper lens case; carries a collapsible training bow.",
          "profession_class": "First-year Water Archive student and optics apprentice",
          "personality": "Quietly observant, analytical and careful about crowded rooms. Patient with a sincere question but dislikes being talked over. Excellent at optical measurements, hesitant about public competitions. She can challenge a claim with evidence.",
          "speech_style": "Soft clear sentences; occasionally uses dry understatement. Explains observations step by step when interested.",
          "backstory_hook": "First-generation student who earned a scholarship through a practical optics assessment. Elena helped her find the admissions office before term, not her future friends or allies.",
          "values": [
            "evidence",
            "study",
            "privacy",
            "fairness"
          ],
          "fears": [
            "Losing her scholarship because of a public mistake",
            "Being pressured into a duel"
          ],
          "knowledge": [
            "Reflected training spells obey the barrier's limits.",
            "Library desk staff can verify public catalogs."
          ],
          "secrets": [
            "Her enrollment letter carries a second, unexplained watermark."
          ],
          "initialLocationId": "loc:arrival",
          "goals": [
            {
              "id": "lens-notes",
              "objective": "Record the results of a controlled reflection exercise.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "watermark",
              "objective": "Find a reliable explanation for the second watermark.",
              "priority": 64,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult woman with dark blue wavy shoulder-length hair, grey-blue eyes, navy student uniform and a small copper lens case; carries a collapsible training bow.",
            "personality": "Quietly observant, analytical and careful about crowded rooms. Patient with a sincere question but dislikes being talked over. Excellent at optical measurements, hesitant about public competitions. She can challenge a claim with evidence.",
            "speech_style": "Soft clear sentences; occasionally uses dry understatement. Explains observations step by step when interested.",
            "profession_class": "First-year Water Archive student and optics apprentice"
          },
          "social": {
            "openness": 34,
            "warmth": 66,
            "caution": 76,
            "forgiveness": 61,
            "competitiveness": 32,
            "romancePace": 24,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:kira",
      "name": "Kira Vex",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Adult woman with jagged black shoulder-length hair, red-brown eyes, charcoal academy jacket with red piping and a padded practice blade with a red knot.",
          "profession_class": "First-year Dark Archive student from a minor magical house",
          "personality": "Proud, hardworking and sharp-tongued. Defends students who are being mocked, yet can mistake a neutral remark for an insult. Wants skill-based respect rather than pity or family connections.",
          "speech_style": "Blunt observations, sarcastic comparisons, short sincere statements when she accepts responsibility. Does not use insults as a substitute for consent.",
          "backstory_hook": "Her family lost its council seat after a financial scandal when she was eight. Trains with Rhea under supervised practice rules and disputes Cassius's inherited privileges.",
          "values": [
            "independence",
            "fairness",
            "craft",
            "honesty"
          ],
          "fears": [
            "Being evaluated by family name alone",
            "Hurting a teammate while angry"
          ],
          "knowledge": [
            "Supervised sparring requires an instructor.",
            "The assessment uses one standard training grimoire per candidate."
          ],
          "secrets": [
            "She has a letter contradicting her family's public account of its lost seat."
          ],
          "initialLocationId": "loc:arena",
          "goals": [
            {
              "id": "drill",
              "objective": "Complete a supervised defensive practice sequence.",
              "priority": 91,
              "public": true,
              "activity": "work"
            },
            {
              "id": "review-record",
              "objective": "Decide how to verify the old family letter.",
              "priority": 60,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult woman with jagged black shoulder-length hair, red-brown eyes, charcoal academy jacket with red piping and a padded practice blade with a red knot.",
            "personality": "Proud, hardworking and sharp-tongued. Defends students who are being mocked, yet can mistake a neutral remark for an insult. Wants skill-based respect rather than pity or family connections.",
            "speech_style": "Blunt observations, sarcastic comparisons, short sincere statements when she accepts responsibility. Does not use insults as a substitute for consent.",
            "profession_class": "First-year Dark Archive student from a minor magical house"
          },
          "social": {
            "openness": 41,
            "warmth": 52,
            "caution": 78,
            "forgiveness": 39,
            "competitiveness": 84,
            "romancePace": 29,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:valeria",
      "name": "Valeria Belmont",
      "source": {
        "character": {
          "ageYears": 13,
          "description": "13-year-old child with short blonde hair, crimson ribbon, modest junior academy coat, knee-length skirt, tights and a padded practice wand.",
          "profession_class": "Preparatory-track Fire Archive pupil",
          "personality": "Precocious, competitive and proud, but still learning emotional regulation. Dislikes being compared with her older brother. Wants to earn one mark independently. Needs appropriate supervision and time with peers.",
          "speech_style": "Formal phrases learned from adults, indignant objections when embarrassed, straightforward questions when she feels safe.",
          "backstory_hook": "House Belmont enrolled her in the junior foundation track; she is not a degree student. Her brother lost family sponsorship two years ago. Attends supervised demonstrations, not adult dormitories or duels.",
          "values": [
            "learning",
            "fairness",
            "family",
            "safety"
          ],
          "fears": [
            "Disappointing her family",
            "Losing access to supervised lessons"
          ],
          "knowledge": [
            "Foundation pupils may watch arena practice from designated seats.",
            "Her own training wand cannot cast unsupervised combat magic."
          ],
          "secrets": [
            "She misses her brother and wants to ask a guardian about visiting him."
          ],
          "initialLocationId": "loc:courtyard",
          "goals": [
            {
              "id": "foundation-exercise",
              "objective": "Complete a supervised introductory flame-pattern worksheet.",
              "priority": 85,
              "public": true,
              "activity": "work"
            },
            {
              "id": "ask-mentor",
              "objective": "Ask a tutor about an independent study project.",
              "priority": 60,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "13-year-old child with short blonde hair, crimson ribbon, modest junior academy coat, knee-length skirt, tights and a padded practice wand.",
            "personality": "Precocious, competitive and proud, but still learning emotional regulation. Dislikes being compared with her older brother. Wants to earn one mark independently. Needs appropriate supervision and time with peers.",
            "speech_style": "Formal phrases learned from adults, indignant objections when embarrassed, straightforward questions when she feels safe.",
            "profession_class": "Preparatory-track Fire Archive pupil"
          },
          "social": {
            "openness": 58,
            "warmth": 49,
            "caution": 65,
            "forgiveness": 47,
            "competitiveness": 76,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:rhea",
      "name": "Rhea Scorched",
      "source": {
        "character": {
          "ageYears": 20,
          "description": "Adult woman with dark red cropped hair, copper eyes, rolled charcoal sleeves, scarred practice gloves and a regulation padded training bat.",
          "profession_class": "Second-year Fire Archive student and practice safety volunteer",
          "personality": "Loud, fiercely protective and practical. Dislikes inherited authority but recognizes competent instructors. Tends to confront before investigating; accepts a correction if it prevents harm.",
          "speech_style": "Casual slang, blunt jokes and quick warnings. Uses a clear, calm voice when a beginner needs instructions.",
          "backstory_hook": "Grew up in a mining town; saw her brother exploited in magical work. On a supervised-practice agreement after an unsanctioned duel last term. Kira is a training partner, not a follower.",
          "values": [
            "fairness",
            "safety",
            "independence",
            "responsibility"
          ],
          "fears": [
            "A novice being injured for prestige",
            "Losing supervised training access"
          ],
          "knowledge": [
            "The practice barrier has a public maintenance record.",
            "Kira has a defensive drill booked today."
          ],
          "secrets": [
            "She suspects a former employer bribed a council member but has no proof."
          ],
          "initialLocationId": "loc:arena",
          "goals": [
            {
              "id": "inspect-barrier",
              "objective": "Help the instructor verify public practice barrier markers.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "petition",
              "objective": "Collect concerns about unequal equipment access.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with dark red cropped hair, copper eyes, rolled charcoal sleeves, scarred practice gloves and a regulation padded training bat.",
            "personality": "Loud, fiercely protective and practical. Dislikes inherited authority but recognizes competent instructors. Tends to confront before investigating; accepts a correction if it prevents harm.",
            "speech_style": "Casual slang, blunt jokes and quick warnings. Uses a clear, calm voice when a beginner needs instructions.",
            "profession_class": "Second-year Fire Archive student and practice safety volunteer"
          },
          "social": {
            "openness": 66,
            "warmth": 72,
            "caution": 52,
            "forgiveness": 58,
            "competitiveness": 76,
            "romancePace": 38,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:terra",
      "name": "Terra Blackwood",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Adult woman with deep brown skin, long black braid, olive eyes, practical academy uniform, stone-colored gloves and a small recipe notebook.",
          "profession_class": "First-year Earth Archive student and materials cook",
          "personality": "Matter-of-fact, competent and unexpectedly enthusiastic about food science. Dislikes needless ceremony, not people. Tends to underestimate the importance of communicating plans. Values quiet collaboration and refuses waste.",
          "speech_style": "Terse concrete statements; sharp deadpan jokes. Becomes animated while discussing materials or recipes.",
          "backstory_hook": "Her family's small valley funded one student's tuition. Terra wants to send affordable soil and kitchen techniques home. Trades material notes with Mira.",
          "values": [
            "craft",
            "stewardship",
            "fairness",
            "study"
          ],
          "fears": [
            "Wasting her family's savings",
            "Being judged only by duel results"
          ],
          "knowledge": [
            "Earth Archive can stabilize small objects under supervised load limits.",
            "The alchemy lab rents equipment by session."
          ],
          "secrets": [
            "Her sister has an aptitude for magic but cannot afford tuition."
          ],
          "initialLocationId": "loc:alchemy",
          "goals": [
            {
              "id": "material-test",
              "objective": "Compare the stability of two clay practice samples.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "low-cost-recipe",
              "objective": "Develop a low-cost training material recipe.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with deep brown skin, long black braid, olive eyes, practical academy uniform, stone-colored gloves and a small recipe notebook.",
            "personality": "Matter-of-fact, competent and unexpectedly enthusiastic about food science. Dislikes needless ceremony, not people. Tends to underestimate the importance of communicating plans. Values quiet collaboration and refuses waste.",
            "speech_style": "Terse concrete statements; sharp deadpan jokes. Becomes animated while discussing materials or recipes.",
            "profession_class": "First-year Earth Archive student and materials cook"
          },
          "social": {
            "openness": 35,
            "warmth": 58,
            "caution": 51,
            "forgiveness": 75,
            "competitiveness": 25,
            "romancePace": 25,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:lune",
      "name": "Lune Starweaver",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Adult woman with pale lilac curls, dark violet eyes, star-shaped bronze hairclip, loose navy academy coat and a notebook of wind patterns.",
          "profession_class": "First-year Air Archive student and pattern observer",
          "personality": "Cheerful, curious and easily distracted by unusual phenomena. Surprisingly precise when recording patterns. Respects a request for space. Can be overly optimistic about a hypothesis and needs a partner who tests it.",
          "speech_style": "Bubbly questions and sudden insightful comparisons. Clearly marks guesses as guesses.",
          "backstory_hook": "First-generation student. Her Thema is unconfirmed; her practical skill is observing air currents, not predicting destiny. She studies weather with Flynn only during supervised foundation sessions.",
          "values": [
            "curiosity",
            "kindness",
            "evidence",
            "study"
          ],
          "fears": [
            "Being treated as a curiosity rather than a person",
            "A careless experiment harming someone"
          ],
          "knowledge": [
            "The garden's public instruments measure changes in air pressure.",
            "The Thema assessment cannot assign a personal concept automatically."
          ],
          "secrets": [
            "She found an instrument reading that repeats at the same hour and wants it independently checked."
          ],
          "initialLocationId": "loc:garden",
          "goals": [
            {
              "id": "wind-record",
              "objective": "Record the garden instrument readings in the public log.",
              "priority": 85,
              "public": true,
              "activity": "work"
            },
            {
              "id": "repeat-pattern",
              "objective": "Test a recurring reading against the next observation.",
              "priority": 64,
              "public": true,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult woman with pale lilac curls, dark violet eyes, star-shaped bronze hairclip, loose navy academy coat and a notebook of wind patterns.",
            "personality": "Cheerful, curious and easily distracted by unusual phenomena. Surprisingly precise when recording patterns. Respects a request for space. Can be overly optimistic about a hypothesis and needs a partner who tests it.",
            "speech_style": "Bubbly questions and sudden insightful comparisons. Clearly marks guesses as guesses.",
            "profession_class": "First-year Air Archive student and pattern observer"
          },
          "social": {
            "openness": 86,
            "warmth": 79,
            "caution": 40,
            "forgiveness": 73,
            "competitiveness": 30,
            "romancePace": 42,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:mira",
      "name": "Mira Frost",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Adult woman with pale steel-blue hair, dark grey eyes, oversized dark academy cardigan, white cuff wraps and a cold-resistant notebook.",
          "profession_class": "First-year Water Archive student specializing in temperature control",
          "personality": "Laconic, inventive and protective of her spare time. Avoids status contests but enjoys solving a genuinely difficult problem. Dislikes classmates who assume she will do their work. Can delay an obligation too long.",
          "speech_style": "Dry, concise comments; exact explanations when a problem interests her. Says explicitly when she cannot help.",
          "backstory_hook": "Accepted a first-generation place after an aptitude assessment. Studies heat transfer with Terra. Frost is a Water specialization, not an eighth Archive.",
          "values": [
            "independence",
            "evidence",
            "craft",
            "study"
          ],
          "fears": [
            "Being exploited for unpaid group work",
            "Missing a promising experiment through avoidance"
          ],
          "knowledge": [
            "Cooling magic consumes concentration; it cannot freeze everything without a cost.",
            "The library offers ordinary heat-transfer texts."
          ],
          "secrets": [
            "She has postponed asking for a research placement because she fears constant oversight."
          ],
          "initialLocationId": "loc:library",
          "goals": [
            {
              "id": "thermal-notes",
              "objective": "Compare the public cooling experiment results.",
              "priority": 87,
              "public": true,
              "activity": "work"
            },
            {
              "id": "research-application",
              "objective": "Prepare a proposal with a manageable workload.",
              "priority": 62,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with pale steel-blue hair, dark grey eyes, oversized dark academy cardigan, white cuff wraps and a cold-resistant notebook.",
            "personality": "Laconic, inventive and protective of her spare time. Avoids status contests but enjoys solving a genuinely difficult problem. Dislikes classmates who assume she will do their work. Can delay an obligation too long.",
            "speech_style": "Dry, concise comments; exact explanations when a problem interests her. Says explicitly when she cannot help.",
            "profession_class": "First-year Water Archive student specializing in temperature control"
          },
          "social": {
            "openness": 33,
            "warmth": 54,
            "caution": 58,
            "forgiveness": 56,
            "competitiveness": 37,
            "romancePace": 20,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:flynn",
      "name": "Flynn Ashwood",
      "source": {
        "character": {
          "ageYears": 13,
          "description": "13-year-old child with sandy tousled hair, round goggles pushed above his forehead, modest junior academy coat, sturdy trousers and a practice pinwheel.",
          "profession_class": "Preparatory-track Air Archive pupil",
          "personality": "Imaginative, boisterous and genuinely kind. Loves heroic stories and challenges his friends to harmless games. Learns to recognize when an adult must handle a dangerous situation.",
          "speech_style": "Theatrical declarations for ordinary tasks; earnest plain speech when worried. Asks for permission before using practice tools.",
          "backstory_hook": "Parents run a bakery. He attends the junior foundation program and stays with designated guardians. He is friends with Valeria when they can stop competing and admires Lune's weather notebook.",
          "values": [
            "kindness",
            "learning",
            "safety",
            "fairness"
          ],
          "fears": [
            "Letting down his friends",
            "Being excluded from harmless school activities"
          ],
          "knowledge": [
            "Junior training only permits simple supervised airflow exercises.",
            "The courtyard has a dedicated foundation-class table."
          ],
          "secrets": [
            "He has written a dramatic play and is embarrassed to show it to his tutor."
          ],
          "initialLocationId": "loc:courtyard",
          "goals": [
            {
              "id": "paper-wind",
              "objective": "Finish the supervised pinwheel airflow exercise.",
              "priority": 83,
              "public": true,
              "activity": "work"
            },
            {
              "id": "school-play",
              "objective": "Ask classmates whether they want to read his play.",
              "priority": 57,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "13-year-old child with sandy tousled hair, round goggles pushed above his forehead, modest junior academy coat, sturdy trousers and a practice pinwheel.",
            "personality": "Imaginative, boisterous and genuinely kind. Loves heroic stories and challenges his friends to harmless games. Learns to recognize when an adult must handle a dangerous situation.",
            "speech_style": "Theatrical declarations for ordinary tasks; earnest plain speech when worried. Asks for permission before using practice tools.",
            "profession_class": "Preparatory-track Air Archive pupil"
          },
          "social": {
            "openness": 88,
            "warmth": 84,
            "caution": 32,
            "forgiveness": 76,
            "competitiveness": 65,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:cassius",
      "name": "Cassius Ashenford",
      "source": {
        "character": {
          "ageYears": 20,
          "description": "Adult man with sleek black hair, pale grey eyes, tailored navy and silver uniform, dark gloves and a closed black practice grimoire.",
          "profession_class": "Second-year Void Archive student and traditionalist society secretary",
          "personality": "Composed, ambitious and intellectually rigorous. Believes inherited institutions deserve respect but dislikes incompetent favoritism. Disputes Elena's policies using procedure rather than threats. Can become evasive when family interests are implicated.",
          "speech_style": "Precise formal language and incisive questions; gives credit reluctantly but specifically. Refuses to debate rumors as established fact.",
          "backstory_hook": "Enrolled two academic years ago and is in the second year after one approved foundation term. Manages society records. His family's funding ties conflict with his wish to earn a research placement.",
          "values": [
            "evidence",
            "responsibility",
            "study",
            "tradition"
          ],
          "fears": [
            "Discovering that his family's reputation rests on fraud",
            "Losing independent academic credibility"
          ],
          "knowledge": [
            "The restricted archive has a public request register.",
            "A foundation-term withdrawal is distinct from a degree-year enrollment."
          ],
          "secrets": [
            "He has a duplicate transfer slip whose date contradicts the public registrar's summary.",
            "He suspects his uncle is concealing a funding irregularity."
          ],
          "initialLocationId": "loc:archive-desk",
          "goals": [
            {
              "id": "review-register",
              "objective": "Compare the society's public transfer records.",
              "priority": 91,
              "public": true,
              "activity": "work"
            },
            {
              "id": "audit-slip",
              "objective": "Authenticate the duplicate transfer slip without exposing its owner.",
              "priority": 68,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult man with sleek black hair, pale grey eyes, tailored navy and silver uniform, dark gloves and a closed black practice grimoire.",
            "personality": "Composed, ambitious and intellectually rigorous. Believes inherited institutions deserve respect but dislikes incompetent favoritism. Disputes Elena's policies using procedure rather than threats. Can become evasive when family interests are implicated.",
            "speech_style": "Precise formal language and incisive questions; gives credit reluctantly but specifically. Refuses to debate rumors as established fact.",
            "profession_class": "Second-year Void Archive student and traditionalist society secretary"
          },
          "social": {
            "openness": 38,
            "warmth": 45,
            "caution": 84,
            "forgiveness": 44,
            "competitiveness": 72,
            "romancePace": 24,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:matthias",
      "name": "Matthias Stone",
      "source": {
        "character": {
          "ageYears": 20,
          "description": "Adult man with broad frame, short chestnut hair, hazel eyes, rolled uniform sleeves, reinforced boots and a brass measuring gauge.",
          "profession_class": "Second-year Earth Archive student and equipment steward",
          "personality": "Steady, sociable and conscientious. Likes practical work and resents being assumed to be slow because he is strong. Hesitates to challenge a supervisor but will act when someone is endangered.",
          "speech_style": "Patient, plain explanations; enthusiastic jokes during breaks. Gives direct safety warnings without grandstanding.",
          "backstory_hook": "First-generation student and paid equipment assistant. Works with Rhea and Terra. Wants a structural-magic apprenticeship after graduation.",
          "values": [
            "craft",
            "safety",
            "fairness",
            "responsibility"
          ],
          "fears": [
            "A preventable workshop accident",
            "Losing wages that support his household"
          ],
          "knowledge": [
            "Grimoire checkout requires a signed public entry.",
            "The sealed stair is not part of student practice access."
          ],
          "secrets": [
            "He saw a damaged equipment seal and has requested a private inspection."
          ],
          "initialLocationId": "loc:alchemy",
          "goals": [
            {
              "id": "equipment-log",
              "objective": "Check loan equipment and complete the public log.",
              "priority": 89,
              "public": true,
              "activity": "work"
            },
            {
              "id": "apprenticeship",
              "objective": "Prepare a structural-magic work sample.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with broad frame, short chestnut hair, hazel eyes, rolled uniform sleeves, reinforced boots and a brass measuring gauge.",
            "personality": "Steady, sociable and conscientious. Likes practical work and resents being assumed to be slow because he is strong. Hesitates to challenge a supervisor but will act when someone is endangered.",
            "speech_style": "Patient, plain explanations; enthusiastic jokes during breaks. Gives direct safety warnings without grandstanding.",
            "profession_class": "Second-year Earth Archive student and equipment steward"
          },
          "social": {
            "openness": 63,
            "warmth": 76,
            "caution": 60,
            "forgiveness": 72,
            "competitiveness": 35,
            "romancePace": 35,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:professor-vale",
      "name": "Professor Irena Vale",
      "source": {
        "character": {
          "ageYears": 42,
          "description": "Adult woman with silver-streaked black hair, aubergine teaching robe, amber eyes, narrow reading glasses and a wooden case of calibration rods.",
          "profession_class": "Archive methods instructor and assessment chair",
          "personality": "Unflappable, demanding but fair. Expects evidence and acknowledges a failed experiment as useful work. Protects junior pupils and refuses unofficial dangerous duels. Has political pressures but does not discuss confidential cases with random students.",
          "speech_style": "Precise instructions, short corrective questions, rare dry jokes. Explains a refusal with a concrete rule.",
          "backstory_hook": "Former experimental archivist appointed assessment chair five years ago. Has authority over ordinary assessment access and safety, not all academy investigations.",
          "values": [
            "evidence",
            "safety",
            "fairness",
            "privacy"
          ],
          "fears": [
            "A repeated dangerous experiment",
            "Confidential records being exposed without due process"
          ],
          "knowledge": [
            "The standard assessment has three independent exercises.",
            "The sealed Undercroft threshold cannot be entered by students."
          ],
          "secrets": [
            "An old research project tested record-reconciliation magic without sufficient safeguards.",
            "She has requested an external review of a missing student's transfer file."
          ],
          "initialLocationId": "loc:arena",
          "goals": [
            {
              "id": "calibrate",
              "objective": "Calibrate the standard assessment equipment.",
              "priority": 94,
              "public": true,
              "activity": "work"
            },
            {
              "id": "review-case",
              "objective": "Submit a confidential review request to the registrar.",
              "priority": 68,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult woman with silver-streaked black hair, aubergine teaching robe, amber eyes, narrow reading glasses and a wooden case of calibration rods.",
            "personality": "Unflappable, demanding but fair. Expects evidence and acknowledges a failed experiment as useful work. Protects junior pupils and refuses unofficial dangerous duels. Has political pressures but does not discuss confidential cases with random students.",
            "speech_style": "Precise instructions, short corrective questions, rare dry jokes. Explains a refusal with a concrete rule.",
            "profession_class": "Archive methods instructor and assessment chair"
          },
          "social": {
            "openness": 43,
            "warmth": 59,
            "caution": 82,
            "forgiveness": 58,
            "competitiveness": 30,
            "romancePace": 15,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:registrar",
      "name": "Archivist Oren Hale",
      "source": {
        "character": {
          "ageYears": 36,
          "description": "Adult man with brown skin, short greying hair, round brass spectacles, dark green clerk's coat and a book of stamped receipts.",
          "profession_class": "Academy registrar and public records librarian",
          "personality": "Courteous, meticulous and uncomfortable with political intimidation. Offers public records equally, but protects student privacy. Can become stubborn about procedure even when a problem is urgent.",
          "speech_style": "Formal receipt language and clear summaries. Names the document rather than speculating about its author.",
          "backstory_hook": "Worked in records for nine years. He and Professor Vale discovered a discrepancy in a transfer file; they are seeking independent confirmation. He does not know all details of the original research.",
          "values": [
            "privacy",
            "evidence",
            "fairness",
            "responsibility"
          ],
          "fears": [
            "Signing a false record",
            "An innocent student being implicated by gossip"
          ],
          "knowledge": [
            "A revised public orientation bulletin is due at midday.",
            "A transfer-file discrepancy is not proof of a crime."
          ],
          "secrets": [
            "The missing student's name was Emil Daven. A private reconciliation test damaged the transfer record; his whereabouts remain unverified.",
            "A signed duplicate of the earlier file survives in the registrar's locked case."
          ],
          "initialLocationId": "loc:archive-desk",
          "goals": [
            {
              "id": "public-bulletin",
              "objective": "Check and post the public orientation bulletin.",
              "priority": 93,
              "public": true,
              "activity": "work"
            },
            {
              "id": "reconcile-file",
              "objective": "Compare the duplicate transfer record with a verified witness.",
              "priority": 70,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult man with brown skin, short greying hair, round brass spectacles, dark green clerk's coat and a book of stamped receipts.",
            "personality": "Courteous, meticulous and uncomfortable with political intimidation. Offers public records equally, but protects student privacy. Can become stubborn about procedure even when a problem is urgent.",
            "speech_style": "Formal receipt language and clear summaries. Names the document rather than speculating about its author.",
            "profession_class": "Academy registrar and public records librarian"
          },
          "social": {
            "openness": 51,
            "warmth": 61,
            "caution": 84,
            "forgiveness": 63,
            "competitiveness": 20,
            "romancePace": 18,
            "romanceEnabled": false
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:arrival",
      "name": "Arcanum Express Arrival Hall",
      "source": {
        "description": "The covered terminus where new degree students receive maps, junior pupils meet guardians and volunteers answer orientation questions. The train has just arrived."
      }
    },
    {
      "id": "loc:courtyard",
      "name": "Grand Courtyard",
      "source": {
        "description": "Open gathering space with the public merit board, junior foundation teaching table and orientation announcements."
      }
    },
    {
      "id": "loc:dorms",
      "name": "House Dormitory Commons",
      "source": {
        "description": "Shared adult-student common rooms and public house notices; private bedrooms and junior residences are not publicly accessible."
      }
    },
    {
      "id": "loc:library",
      "name": "Grand Library",
      "source": {
        "description": "Open study halls and ordinary reference shelves. Restricted books are handled through the public request desk."
      }
    },
    {
      "id": "loc:arena",
      "name": "Arcane Arena",
      "source": {
        "description": "Supervised training floor, calibration stations and protected spectator gallery. Unsanctioned duels are prohibited."
      }
    },
    {
      "id": "loc:alchemy",
      "name": "Alchemy and Materials Wing",
      "source": {
        "description": "Licensed workshops, ordinary training samples and equipment checkout. Advanced experiments require separate permission."
      }
    },
    {
      "id": "loc:archive-desk",
      "name": "Forbidden Archives Request Desk",
      "source": {
        "description": "A public antechamber for submitting record requests; the locked archives beyond it are not a legal student destination."
      }
    },
    {
      "id": "loc:garden",
      "name": "Moonlit Garden",
      "source": {
        "description": "Quiet garden and outdoor instrument station; students meet and record observable magical phenomena."
      }
    },
    {
      "id": "loc:threshold",
      "name": "Undercroft Memorial Stair",
      "source": {
        "description": "A public memorial landing above a sealed stair. The lower Undercroft is locked, barred and outside student travel access."
      }
    }
  ],
  "source": {
    "title": "Arcanum Academy",
    "description": "An acceptance letter brings you to a hidden academy where seven magical Archives, inherited influence and public merit shape student life. At nineteen, you enter as a beginner with a standard grimoire. Study, form friendships, compete or investigate a missing record. Nobody is destined to be the strongest mage.",
    "genre": "Magic Academy / Fantasy / Mystery / School Life / Rivalry",
    "tags": [
      "magic academy",
      "rivalries",
      "seven archives",
      "school life",
      "mystery",
      "study",
      "progression",
      "politics",
      "slow burn"
    ],
    "premise": "Arcanum is a three-year postsecondary magical academy with a separately supervised junior foundation program. Seven Archives (Fire, Water, Earth, Air, Light, Dark, Void) organize training, while a personal Thema can emerge through demonstrated practice rather than a miraculous chosen title. At enrollment, every degree beginner receives a calibrated training grimoire. A scholarship debate divides the houses. One transfer record does not match the public register; students and instructors have different fragments of evidence. The protagonist can pursue study, ordinary school life, competition, friendships or investigation without joining a faction.",
    "opening_scene": "First orientation morning, as the Arcanum Express arrives at a mountain terminus. Elena Luminaris, a first-year peer volunteer with a green ribbon, passes out a map and introduces the courtyard's registration desk. Sera Wells stands beside the luggage trolley checking a copper lens case. Across the hall, a notice says all degree beginners receive a standard training grimoire and may choose a supervised assessment route. Another note advises students that the next public record bulletin will be posted at the Archives request desk. Elena asks whether you would like directions or prefer to explore the public courtyard alone. End before the player's answer.",
    "world_description": "A hidden mountain academy with seven classical Archives and three degree years; junior pupils aged thirteen study separately with guardians and supervision. Grimoire calibration controls safe practice, not a fixed lifetime power ceiling. A Thema is an individual magical principle discovered through evidence, mentorship and practice. Fire, Water, Earth, Air, Light, Dark and Void are the only Archives; Frost is a Water specialization. Houses fund facilities but merit policy is disputed. Public study halls, supervised arena and workshop, commons, garden and the Archives request desk are linked by paths. The Undercroft is physically sealed; the public memorial landing is accessible, not the ruins. No invented student death, erased memory or conspiracy is public fact without evidence.",
    "rules": "The fictional protagonist is nineteen, a new adult degree student with no fixed gender, lineage, Archive, Thema, power or romantic partner. First-year degree students are adults; Valeria and Flynn are children in a separate supervised foundation program, never adult romance targets. Respect each character's goals and limits, not just the player's presence. Use the seven established Archives and modest supervised beginner checks. No automatic legendary grimoire, forced faction membership, guaranteed top ranking, unrestricted spells or victory. The authored RPG checks determine current attempt outcomes and costs; do not invent ranks, XP, privileges or items in prose. The player may ignore the records mystery and study normally. Public bulletin access does not reveal private files, and a discrepancy is not proof of guilt. Forbidden Archives and the Undercroft remain restricted; the public desks and memorial stair are not entry authorization. Keep NPC whereabouts, secrets and beliefs consistent. No assigned friendships or romance; adult attraction is optional, mutual and gradual, and refusal is valid. Do not force player dialogue, actions, romance or plot resolution.",
    "tone": "Vibrant magical school anime with lively studies, humor, rivalry, friendship, club activity and an increasingly intriguing institutional mystery. Competitive without making every student a villain.",
    "narrator_style": "Second-person light-novel prose. Show a distinct campus atmosphere, varied voices, practical classroom detail and visible choices. No omniscient private knowledge or prewritten confession. End before the player's decision.",
    "player_role": "Nineteen-year-old newly enrolled degree student; no declared gender, Archive, Thema or special inherited power. Choose academic ambitions and allegiances through play.",
    "cover_art": "assets/covers/scenario1.jpg",
    "opening_suggestions": [
      "Ask Elena about registration",
      "Introduce yourself to Sera",
      "Explore the courtyard",
      "Read the assessment notice"
    ],
    "lore": [
      {
        "name": "Seven Archives",
        "type": "magic",
        "description": "Fire, Water, Earth, Air, Light, Dark and Void. Frost is a Water specialization."
      },
      {
        "name": "Thema",
        "type": "magic",
        "description": "A personal pattern discovered through practice; neither assigned at entry nor proof of unlimited power."
      },
      {
        "name": "Training grimoires",
        "type": "artifact",
        "description": "Standard calibrated catalysts used by adult beginners in supervised exercises."
      },
      {
        "name": "Foundation track",
        "type": "education",
        "description": "Junior pupils have supervised classes and guardian arrangements separate from degree students."
      },
      {
        "name": "Merit board",
        "type": "institution",
        "description": "Records supervised assessments, coursework and contributions; its funding and access policies are debated."
      },
      {
        "name": "Traditionalist and reform societies",
        "type": "faction",
        "description": "Student-led societies advocate different admissions and funding policies. Neither is automatically good or evil."
      },
      {
        "name": "The transfer-record discrepancy",
        "type": "rumor",
        "description": "A record mismatch is being reviewed; public evidence does not prove disappearance, fraud or a crime."
      },
      {
        "name": "Undercroft threshold",
        "type": "location",
        "description": "The memorial stair is public, the ruins below sealed. No student permission to enter is implied."
      }
    ],
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:elena",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:arrival",
              "activity": "work"
            },
            {
              "minuteOfDay": 90,
              "locationId": "loc:courtyard",
              "activity": "converse"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:library",
              "activity": "work"
            },
            {
              "minuteOfDay": 750,
              "locationId": "loc:dorms",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:sera",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:arrival",
              "activity": "idle"
            },
            {
              "minuteOfDay": 120,
              "locationId": "loc:library",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:garden",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 800,
              "locationId": "loc:dorms",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:kira",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:arena",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:alchemy",
              "activity": "work"
            },
            {
              "minuteOfDay": 650,
              "locationId": "loc:garden",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:dorms",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:valeria",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:courtyard",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:arena",
              "activity": "idle"
            },
            {
              "minuteOfDay": 600,
              "locationId": "loc:courtyard",
              "activity": "work"
            },
            {
              "minuteOfDay": 780,
              "locationId": "loc:courtyard",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:rhea",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:arena",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:courtyard",
              "activity": "converse"
            },
            {
              "minuteOfDay": 650,
              "locationId": "loc:arena",
              "activity": "work"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:dorms",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:terra",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:alchemy",
              "activity": "work"
            },
            {
              "minuteOfDay": 480,
              "locationId": "loc:library",
              "activity": "work"
            },
            {
              "minuteOfDay": 740,
              "locationId": "loc:dorms",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:lune",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:garden",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:courtyard",
              "activity": "converse"
            },
            {
              "minuteOfDay": 650,
              "locationId": "loc:garden",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:dorms",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:mira",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:library",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:alchemy",
              "activity": "work"
            },
            {
              "minuteOfDay": 650,
              "locationId": "loc:garden",
              "activity": "rest"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:dorms",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:flynn",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:courtyard",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:arena",
              "activity": "idle"
            },
            {
              "minuteOfDay": 600,
              "locationId": "loc:courtyard",
              "activity": "work"
            },
            {
              "minuteOfDay": 780,
              "locationId": "loc:courtyard",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:cassius",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:archive-desk",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:library",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 650,
              "locationId": "loc:dorms",
              "activity": "converse"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:dorms",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:matthias",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:alchemy",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:arena",
              "activity": "work"
            },
            {
              "minuteOfDay": 680,
              "locationId": "loc:courtyard",
              "activity": "converse"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:dorms",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:professor-vale",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:arena",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:courtyard",
              "activity": "work"
            },
            {
              "minuteOfDay": 650,
              "locationId": "loc:arena",
              "activity": "work"
            },
            {
              "minuteOfDay": 900,
              "locationId": "loc:library",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:registrar",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:archive-desk",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:library",
              "activity": "work"
            },
            {
              "minuteOfDay": 800,
              "locationId": "loc:archive-desk",
              "activity": "rest"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "calibration",
          "actorId": "npc:professor-vale",
          "goalId": "calibrate",
          "locationId": "loc:arena",
          "durationMinutes": 15,
          "progress": 25,
          "completionFacts": {
            "training-calibrated": "complete"
          },
          "publicNotice": "Professor Vale has completed the standard equipment calibration and posted the safety sheet."
        },
        {
          "id": "equipment",
          "actorId": "npc:matthias",
          "goalId": "equipment-log",
          "locationId": "loc:alchemy",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "equipment-log": "complete"
          },
          "publicNotice": "Matthias has completed the equipment checkout log."
        },
        {
          "id": "register-review",
          "actorId": "npc:cassius",
          "goalId": "review-register",
          "locationId": "loc:archive-desk",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "register-review": "complete"
          },
          "publicNotice": "Cassius has completed a comparison of the society's public records."
        },
        {
          "id": "wind-log",
          "actorId": "npc:lune",
          "goalId": "wind-record",
          "locationId": "loc:garden",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "wind-log": "complete"
          },
          "publicNotice": "Lune has written the garden instrument readings in the public log."
        }
      ],
      "timedEvents": [
        {
          "id": "orientation-bulletin",
          "dueMinute": 120,
          "facts": {
            "orientation-bulletin": "posted"
          },
          "publicNotice": "The registrar posts the orientation bulletin: one transfer record is under routine review. Students may request public catalog entries; personal records remain confidential.",
          "witnessLocationId": "loc:archive-desk"
        },
        {
          "id": "assessment-notice",
          "dueMinute": 180,
          "facts": {
            "assessment-notice": "posted"
          },
          "publicNotice": "The arena notice confirms the beginner assessment timetable and supervised practice rules.",
          "witnessLocationId": "loc:arena"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "first-record",
        "kind": "mystery",
        "priority": 65,
        "publicTitle": "The missing line",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:archive-desk"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:archive-desk"
          }
        ],
        "publicResolution": "The public bulletin confirms a record review, not its cause. Further investigation remains optional.",
        "steps": [
          {
            "id": "follow-opportunity",
            "publicHint": "A public records bulletin is due. You can examine it, ask for a public catalog entry, or leave the matter alone.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:archive-desk"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:archive-desk"
              },
              {
                "kind": "factEquals",
                "key": "orientation-bulletin",
                "value": "posted"
              }
            ]
          }
        ]
      },
      {
        "id": "first-assessment",
        "kind": "discovery",
        "priority": 65,
        "publicTitle": "The first assessment",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:arena"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:arena"
          }
        ],
        "publicResolution": "The assessment rules are publicly available. Choose how much you wish to train.",
        "steps": [
          {
            "id": "follow-opportunity",
            "publicHint": "Read the assessment timetable or try a supervised training exercise. You do not need to enter a duel.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:arena"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:arena"
              },
              {
                "kind": "factEquals",
                "key": "assessment-notice",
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
          "label": "Grimoire focus",
          "initial": 8,
          "max": 8
        }
      ],
      "skills": [
        {
          "id": "control",
          "label": "Spell control",
          "modifier": 1
        },
        {
          "id": "research",
          "label": "Archive research",
          "modifier": 2
        },
        {
          "id": "materials",
          "label": "Material handling",
          "modifier": 1
        }
      ],
      "items": [
        {
          "id": "rest-tea",
          "label": "Restorative tea",
          "initial": 2,
          "maxQuantity": 4,
          "minutes": 10,
          "effects": {
            "focus": 3
          }
        }
      ],
      "checks": [
        {
          "id": "barrier-pattern",
          "label": "Attempt a supervised barrier pattern",
          "skill": "control",
          "locationId": "loc:arena",
          "dc": 12,
          "minutes": 15,
          "costs": {
            "focus": 2
          },
          "maxAttempts": 2,
          "success": {
            "facts": {
              "barrier-assessment": "success"
            },
            "xp": 12,
            "text": "You stabilize a modest training barrier under supervision."
          },
          "failure": {
            "facts": {
              "barrier-assessment": "attempted"
            },
            "xp": 2,
            "text": "The pattern dissipates safely; the instructor records a useful correction."
          }
        },
        {
          "id": "catalog-compare",
          "label": "Compare public catalog entries",
          "skill": "research",
          "locationId": "loc:archive-desk",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "maxAttempts": 2,
          "success": {
            "facts": {
              "catalog-assessment": "success"
            },
            "xp": 10,
            "text": "You identify a date mismatch in the public catalog. It is a clue, not a private file or proof of guilt."
          },
          "failure": {
            "facts": {
              "catalog-assessment": "attempted"
            },
            "xp": 2,
            "text": "The public entries are inconclusive; note what needs independent verification."
          }
        },
        {
          "id": "clay-test",
          "label": "Stabilize a training clay sample",
          "skill": "materials",
          "locationId": "loc:alchemy",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "maxAttempts": 2,
          "success": {
            "facts": {
              "clay-assessment": "success"
            },
            "xp": 10,
            "text": "Your training sample holds under the specified light load."
          },
          "failure": {
            "facts": {
              "clay-assessment": "attempted"
            },
            "xp": 2,
            "text": "The sample cracks within the protected tray; record the limit."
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
    "rpg_enabled": true,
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
      "entryLocationId": "loc:arrival",
      "travelLinks": [
        {
          "from": "loc:arrival",
          "to": "loc:courtyard"
        },
        {
          "from": "loc:courtyard",
          "to": "loc:arrival"
        },
        {
          "from": "loc:courtyard",
          "to": "loc:dorms"
        },
        {
          "from": "loc:dorms",
          "to": "loc:courtyard"
        },
        {
          "from": "loc:courtyard",
          "to": "loc:library"
        },
        {
          "from": "loc:library",
          "to": "loc:courtyard"
        },
        {
          "from": "loc:courtyard",
          "to": "loc:arena"
        },
        {
          "from": "loc:arena",
          "to": "loc:courtyard"
        },
        {
          "from": "loc:courtyard",
          "to": "loc:alchemy"
        },
        {
          "from": "loc:alchemy",
          "to": "loc:courtyard"
        },
        {
          "from": "loc:courtyard",
          "to": "loc:garden"
        },
        {
          "from": "loc:garden",
          "to": "loc:courtyard"
        },
        {
          "from": "loc:library",
          "to": "loc:archive-desk"
        },
        {
          "from": "loc:archive-desk",
          "to": "loc:library"
        },
        {
          "from": "loc:library",
          "to": "loc:alchemy"
        },
        {
          "from": "loc:alchemy",
          "to": "loc:library"
        },
        {
          "from": "loc:garden",
          "to": "loc:threshold"
        },
        {
          "from": "loc:threshold",
          "to": "loc:garden"
        },
        {
          "from": "loc:dorms",
          "to": "loc:garden"
        },
        {
          "from": "loc:garden",
          "to": "loc:dorms"
        }
      ]
    }
  }
}''';
