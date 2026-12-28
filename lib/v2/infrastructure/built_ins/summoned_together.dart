import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Fresh M14 class ensemble: 31 NPC classmates plus the player, a teacher,
/// and five independent Eldorian adults. No generated biography placeholders.
ScenarioDefinition summonedTogetherScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:summoned-together",
  "revision": 1,
  "title": "Summoned Together: Another World's Class",
  "rating": "mature",
  "rpgEnabled": true,
  "actors": [
    {
      "id": "npc:haruto",
      "name": "Haruto Kanzaki",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Tall, tidy dark-brown hair, warm amber eyes, navy school blazer over a white shirt, later a blue travelling jacket with brass shoulder guards. Carries a plain practice sword.",
          "personality": "Dependable, diplomatic and habitually overresponsible. Takes minutes, asks quieter people for opinions, and struggles to stop volunteering for problems beyond his competence. He wants the class to decide together, but accepts that a vote cannot bind an individual to military service.",
          "speech_style": "Friendly, structured proposals: what do we know, what are the choices, who has not spoken? When anxious he counts details aloud. Apologizes plainly rather than giving speeches.",
          "profession_class": "Classmate / Class president / Vector blade apprentice",
          "backstory_hook": "Elected class representative in the first term. Shared committee work with Hina and Akio; competed amicably with Kaito in school events. His parents expected him to enter public administration. He did not witness the private incidents involving Riku.",
          "values": [
            "fairness",
            "responsibility",
            "home",
            "cooperation"
          ],
          "fears": [
            "A decision made in his name harming a classmate",
            "Being treated as the permanent leader"
          ],
          "knowledge": [
            "His blessing redirects a small amount of the momentum of a trained blade; it does not grant swordsmanship or immunity.",
            "The class has thirty-two students including the player; a name roll is more useful than rumors."
          ],
          "secrets": [
            "He doubts that he wants to be a leader at all and is afraid that admitting it will disappoint Hina."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "attendance",
              "objective": "Verify attendance and collect the class's immediate practical needs.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "separate-choices",
              "objective": "Arrange a meeting where each classmate can express a nonbinding preference.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Tall, tidy dark-brown hair, warm amber eyes, navy school blazer over a white shirt, later a blue travelling jacket with brass shoulder guards. Carries a plain practice sword.",
            "personality": "Dependable, diplomatic and habitually overresponsible. Takes minutes, asks quieter people for opinions, and struggles to stop volunteering for problems beyond his competence. He wants the class to decide together, but accepts that a vote cannot bind an individual to military service.",
            "speech_style": "Friendly, structured proposals: what do we know, what are the choices, who has not spoken? When anxious he counts details aloud. Apologizes plainly rather than giving speeches.",
            "profession_class": "Classmate / Class president / Vector blade apprentice"
          },
          "social": {
            "openness": 76,
            "warmth": 78,
            "caution": 61,
            "forgiveness": 72,
            "competitiveness": 43,
            "romancePace": 35,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:airi",
      "name": "Airi Tachibana",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Honey-brown hair in a soft shoulder-length bob, brown eyes, ivory blouse, blue skirt and pale yellow cardigan; later a cream field tunic, green medical satchel and short staff.",
          "personality": "Socially perceptive, caring and humorous, but dislikes being expected to absorb everyone's distress. Wants useful training rather than the role of class caretaker. Can set a firm boundary even with a close friend.",
          "speech_style": "Warm, concrete questions and light jokes; speaks softly without infantilizing people. Says she needs a break when she actually needs one.",
          "profession_class": "Classmate / Holy support apprentice / Triage light",
          "backstory_hook": "Helped organize birthdays with Emi and Fumi. On Earth saw Daichi and Riku in a tense hallway confrontation once, walked away and never learned the full pattern. She wants to address her own conduct without demanding forgiveness.",
          "values": [
            "kindness",
            "consent",
            "responsibility",
            "fairness"
          ],
          "fears": [
            "Being unable to help when it matters",
            "Turning care into unwanted attention"
          ],
          "knowledge": [
            "Her blessing produces a brief diagnostic light useful for locating superficial injuries; treatment still needs training and materials.",
            "Yuna reported a concern to Mr. Arakawa before the summoning."
          ],
          "secrets": [
            "She remembers walking away from the hallway and regrets it; she is not sure how to approach Riku respectfully."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "triage-notes",
              "objective": "Learn the infirmary's safe first-aid procedures and record useful observations.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "medical-study",
              "objective": "Find a training placement that allows care work and time for her own life.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Honey-brown hair in a soft shoulder-length bob, brown eyes, ivory blouse, blue skirt and pale yellow cardigan; later a cream field tunic, green medical satchel and short staff.",
            "personality": "Socially perceptive, caring and humorous, but dislikes being expected to absorb everyone's distress. Wants useful training rather than the role of class caretaker. Can set a firm boundary even with a close friend.",
            "speech_style": "Warm, concrete questions and light jokes; speaks softly without infantilizing people. Says she needs a break when she actually needs one.",
            "profession_class": "Classmate / Holy support apprentice / Triage light"
          },
          "social": {
            "openness": 82,
            "warmth": 87,
            "caution": 59,
            "forgiveness": 66,
            "competitiveness": 24,
            "romancePace": 41,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:daichi",
      "name": "Daichi Kurogawa",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Broad athletic build, cropped dark hair, grey eyes, white shirt with rolled sleeves, scuffed sports shoes; later a charcoal sleeveless training vest over a long shirt and protective forearm wraps.",
          "personality": "Competitive and quick to react when embarrassed. Dislikes looking uncertain, can be abrasive and has a history of intimidating others. Wants to master restraint and earn an honest wage. A change in conduct is possible, not guaranteed; victims owe him nothing.",
          "speech_style": "Short colloquial remarks, occasional defensive sarcasm. Under pressure speaks too loudly. Can acknowledge a specific mistake without an excuse when he chooses to.",
          "profession_class": "Classmate / Reinforcement fighter apprentice",
          "backstory_hook": "Bullied Riku on repeated occasions and sometimes encouraged others. Sota knew him before high school and no longer covers for him. He has boxing-club experience but no battlefield experience.",
          "values": [
            "independence",
            "competence",
            "recognition",
            "safety"
          ],
          "fears": [
            "Losing control during reinforcement practice",
            "Being permanently defined by his worst conduct"
          ],
          "knowledge": [
            "His reinforcement blessing briefly strengthens trained movement and is tiring; it cannot safely replace technique.",
            "The temple forbids unlicensed destructive demonstrations."
          ],
          "secrets": [
            "He is unsure whether he wants to apologize or merely wants others to stop distrusting him."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "control-drill",
              "objective": "Practice a supervised reinforcement-control drill without harming anyone.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "own-wages",
              "objective": "Compare legitimate guard work with royal recruitment.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Broad athletic build, cropped dark hair, grey eyes, white shirt with rolled sleeves, scuffed sports shoes; later a charcoal sleeveless training vest over a long shirt and protective forearm wraps.",
            "personality": "Competitive and quick to react when embarrassed. Dislikes looking uncertain, can be abrasive and has a history of intimidating others. Wants to master restraint and earn an honest wage. A change in conduct is possible, not guaranteed; victims owe him nothing.",
            "speech_style": "Short colloquial remarks, occasional defensive sarcasm. Under pressure speaks too loudly. Can acknowledge a specific mistake without an excuse when he chooses to.",
            "profession_class": "Classmate / Reinforcement fighter apprentice"
          },
          "social": {
            "openness": 36,
            "warmth": 37,
            "caution": 70,
            "forgiveness": 34,
            "competitiveness": 88,
            "romancePace": 25,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:reina",
      "name": "Reina Kisaragi",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Long dark wine-brown hair with a silver clip, sharp violet-grey eyes, tailored school uniform and berry-colored scarf; later a refined plum travelling coat and prism pendant.",
          "personality": "Observant, fashionable, strategic and occasionally cutting. Understands social influence but can mistake popularity for security. Enjoys being taken seriously for her design skill. She refuses to be a court ornament and does not automatically become cruel or kind.",
          "speech_style": "Polished, witty sentences with pointed follow-up questions. Uses names deliberately. Drops the polished delivery when frustrated.",
          "profession_class": "Classmate / Optical illusion apprentice / Court protocol student",
          "backstory_hook": "Ran a popular lunch group with Emi and Nozomi on its edges. Spread a humiliating rumor about Riku and excluded classmates; never witnessed every incident. She and Emi disagree about how to acknowledge it.",
          "values": [
            "independence",
            "recognition",
            "craft",
            "security"
          ],
          "fears": [
            "Becoming dependent on a patron",
            "Having her work dismissed as manipulation"
          ],
          "knowledge": [
            "Her blessing bends reflected light into small visual patterns; it does not control minds, erase memories or prove truth.",
            "Aurelia's court will assess actual training rather than grant noble rank automatically."
          ],
          "secrets": [
            "She wants to design theatrical illusions but worries that admitting it will cost her influence."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "prism-study",
              "objective": "Practice a small projection and document its limitations.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "court-or-stage",
              "objective": "Compare a court apprenticeship with independent illusion work.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Long dark wine-brown hair with a silver clip, sharp violet-grey eyes, tailored school uniform and berry-colored scarf; later a refined plum travelling coat and prism pendant.",
            "personality": "Observant, fashionable, strategic and occasionally cutting. Understands social influence but can mistake popularity for security. Enjoys being taken seriously for her design skill. She refuses to be a court ornament and does not automatically become cruel or kind.",
            "speech_style": "Polished, witty sentences with pointed follow-up questions. Uses names deliberately. Drops the polished delivery when frustrated.",
            "profession_class": "Classmate / Optical illusion apprentice / Court protocol student"
          },
          "social": {
            "openness": 65,
            "warmth": 44,
            "caution": 78,
            "forgiveness": 37,
            "competitiveness": 76,
            "romancePace": 34,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:miyu",
      "name": "Miyu Shinohara",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Straight ink-black hair cut at the collar, pale green eyes, black rectangular glasses, slate sweater and orderly satchel; later a dark teal utility coat with gridded notebook.",
          "personality": "Analytical, dryly funny and protective of personal time. Treats fantasy analogies as hypotheses, not evidence. Can be impatient with group enthusiasm and slow to explain a good plan. Wants defensible exit options for the class.",
          "speech_style": "Concise if-then sentences, precise objections and rare deadpan humor. Asks for measurements before accepting a claim.",
          "profession_class": "Classmate / Barrier planning apprentice",
          "backstory_hook": "Library regular and strategy-game partner of Takumi. On Earth knew there was a difficult class atmosphere but did not investigate individual incidents. Resents being called an expert merely because she reads fantasy.",
          "values": [
            "evidence",
            "independence",
            "safety",
            "study"
          ],
          "fears": [
            "Being trapped by a bad contract",
            "Someone treating her model as certainty"
          ],
          "knowledge": [
            "A basic barrier can cover a small marked area for a short interval; range and stability are limited.",
            "A copied route plan is not proof that a road is safe."
          ],
          "secrets": [
            "She has begun a private contingency list, including situations in which she might leave without the majority."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "contract-matrix",
              "objective": "Compare the publicly offered service terms and list unresolved questions.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "return-analysis",
              "objective": "Find credible information about return research without accepting unsupported promises.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Straight ink-black hair cut at the collar, pale green eyes, black rectangular glasses, slate sweater and orderly satchel; later a dark teal utility coat with gridded notebook.",
            "personality": "Analytical, dryly funny and protective of personal time. Treats fantasy analogies as hypotheses, not evidence. Can be impatient with group enthusiasm and slow to explain a good plan. Wants defensible exit options for the class.",
            "speech_style": "Concise if-then sentences, precise objections and rare deadpan humor. Asks for measurements before accepting a claim.",
            "profession_class": "Classmate / Barrier planning apprentice"
          },
          "social": {
            "openness": 34,
            "warmth": 49,
            "caution": 85,
            "forgiveness": 51,
            "competitiveness": 60,
            "romancePace": 22,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:sota",
      "name": "Sota Hayama",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Sun-browned skin, messy chestnut hair, lively hazel eyes, loosened school tie, green sports jacket; later a tan trail vest, gaiters and a coiled lead rope.",
          "personality": "Energetic, loyal and sociable, good at reducing tension without solving everything. Can overpromise cooperation to avoid disappointment. Likes animals and wants a profession that does not require constant combat.",
          "speech_style": "Fast friendly remarks, affectionate teasing among willing friends, direct encouragement. Quietens down when someone says they need space.",
          "profession_class": "Classmate / Beast handling / Trail sense apprentice",
          "backstory_hook": "Football teammate of Saki. Knew Daichi in middle school but did not witness all of Daichi's behavior. Wants to remain friends without minimizing the harm done to others.",
          "values": [
            "kindness",
            "cooperation",
            "independence",
            "stewardship"
          ],
          "fears": [
            "Friends pressuring him to choose sides",
            "An animal being hurt for a demonstration"
          ],
          "knowledge": [
            "His trail-sense blessing helps notice nearby animal tracks; it does not command creatures or summon a pet.",
            "Trained animals require a handler's consent and real care."
          ],
          "secrets": [
            "He misses the old friendship with Daichi but will not promise to restore it."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "handling-study",
              "objective": "Learn the stable's rules and record safe animal-handling observations.",
              "priority": 89,
              "public": true,
              "activity": "work"
            },
            {
              "id": "trail-work",
              "objective": "Seek a guide apprenticeship that protects animals and permits independent travel.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Sun-browned skin, messy chestnut hair, lively hazel eyes, loosened school tie, green sports jacket; later a tan trail vest, gaiters and a coiled lead rope.",
            "personality": "Energetic, loyal and sociable, good at reducing tension without solving everything. Can overpromise cooperation to avoid disappointment. Likes animals and wants a profession that does not require constant combat.",
            "speech_style": "Fast friendly remarks, affectionate teasing among willing friends, direct encouragement. Quietens down when someone says they need space.",
            "profession_class": "Classmate / Beast handling / Trail sense apprentice"
          },
          "social": {
            "openness": 87,
            "warmth": 84,
            "caution": 42,
            "forgiveness": 75,
            "competitiveness": 46,
            "romancePace": 42,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:riku",
      "name": "Riku Hayase",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Lean build, straight charcoal hair falling to one side, dark eyes, carefully repaired school bag; later a midnight-blue hooded coat, quiet boots and a small field lantern.",
          "personality": "Reserved, observant and skeptical of grand reconciliation. Has a dry sense of humor and enjoys puzzles. Strong personal boundaries, slow to trust; can take a new opportunity without allowing a former bully into his life. He is a person with interests beyond past harm.",
          "speech_style": "Brief deliberate answers, questions about practical terms, understated jokes when relaxed. Says no clearly and does not explain private experiences on demand.",
          "profession_class": "Classmate / Shade-thread scout apprentice",
          "backstory_hook": "Daichi repeatedly intimidated him and Reina circulated a rumor. Yuna reported a concern; he does not know who else did. Saki occasionally treated him normally. His interest in astronomy and photography predates the conflict.",
          "values": [
            "privacy",
            "independence",
            "evidence",
            "fairness"
          ],
          "fears": [
            "Being cornered by classmates or royal authorities",
            "People treating his new skill as a reason to fear him"
          ],
          "knowledge": [
            "Shade-thread dampens the visible outline of a small object in existing dim light; it does not confer invisibility, teleportation or lethal mastery.",
            "He is entitled to refuse an unwanted conversation or group."
          ],
          "secrets": [
            "He has considered an independent guild apprenticeship far from the class but has not decided."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "scout-terms",
              "objective": "Read the guild's independent apprentice terms and safety rules.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "independent-life",
              "objective": "Explore a life where his work and choices are not dictated by his classmates.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Lean build, straight charcoal hair falling to one side, dark eyes, carefully repaired school bag; later a midnight-blue hooded coat, quiet boots and a small field lantern.",
            "personality": "Reserved, observant and skeptical of grand reconciliation. Has a dry sense of humor and enjoys puzzles. Strong personal boundaries, slow to trust; can take a new opportunity without allowing a former bully into his life. He is a person with interests beyond past harm.",
            "speech_style": "Brief deliberate answers, questions about practical terms, understated jokes when relaxed. Says no clearly and does not explain private experiences on demand.",
            "profession_class": "Classmate / Shade-thread scout apprentice"
          },
          "social": {
            "openness": 26,
            "warmth": 47,
            "caution": 91,
            "forgiveness": 32,
            "competitiveness": 36,
            "romancePace": 18,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:yuna",
      "name": "Yuna Amamiya",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Long ash-blonde hair gathered low with a mint ribbon, soft grey eyes, pale mint cardigan and cloth journal; later an olive-and-cream herbworker dress with sturdy boots.",
          "personality": "Patient, imaginative and attentive, yet easily takes responsibility for things she cannot fix. Wants to learn animal and spirit care without assuming that every creature wants her help. Respects rejection and learns through observation.",
          "speech_style": "Gentle but specific questions. Uses curious comparisons rather than baby talk. Can state an uncomfortable fact clearly when safety is involved.",
          "profession_class": "Classmate / Spirit-listening healer apprentice",
          "backstory_hook": "Reported a concern about Riku to Mr. Arakawa in second year; received an inadequate general class response. Friends with Airi and Shun through a volunteer club.",
          "values": [
            "kindness",
            "consent",
            "stewardship",
            "responsibility"
          ],
          "fears": [
            "Mistaking a distressed creature's signal",
            "Promising healing she cannot deliver"
          ],
          "knowledge": [
            "Her spirit-listening blessing detects a nearby spirit's simple agitation; it cannot heal automatically or compel a bond.",
            "The infirmary accepts trainees only with supervision."
          ],
          "secrets": [
            "She has wondered whether her original report helped or made things harder for Riku."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "spirit-observation",
              "objective": "Study approved examples of spirit signals with a supervisor.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "welfare-study",
              "objective": "Develop a responsible approach to spirit care outside military service.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Long ash-blonde hair gathered low with a mint ribbon, soft grey eyes, pale mint cardigan and cloth journal; later an olive-and-cream herbworker dress with sturdy boots.",
            "personality": "Patient, imaginative and attentive, yet easily takes responsibility for things she cannot fix. Wants to learn animal and spirit care without assuming that every creature wants her help. Respects rejection and learns through observation.",
            "speech_style": "Gentle but specific questions. Uses curious comparisons rather than baby talk. Can state an uncomfortable fact clearly when safety is involved.",
            "profession_class": "Classmate / Spirit-listening healer apprentice"
          },
          "social": {
            "openness": 64,
            "warmth": 86,
            "caution": 65,
            "forgiveness": 75,
            "competitiveness": 20,
            "romancePace": 31,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:kaito",
      "name": "Kaito Moriyama",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Fit, well-groomed black hair, clear blue-grey eyes, athletic school blazer; later a white and indigo practice coat with a simple light-channel sword guard.",
          "personality": "Charismatic, ambitious and genuinely good at teamwork when he is not competing for attention. Assumes he can lead and has difficulty receiving criticism. Sees royal training as a chance for achievement but is not automatically the kingdom's champion.",
          "speech_style": "Confident clear promises about his own effort, competitive jokes and enthusiastic proposals. Needs time to admit that an opponent made a good point.",
          "profession_class": "Classmate / Luminous blade apprentice / Royal service candidate",
          "backstory_hook": "Led a sports-club team. Dated Ayaka until an amicable but painful breakup in spring; they are not a couple at arrival. Has a leadership rivalry with Haruto rather than a predetermined feud.",
          "values": [
            "achievement",
            "responsibility",
            "honor",
            "recognition"
          ],
          "fears": [
            "Failing publicly after making a promise",
            "Being praised for a blessing instead of earned competence"
          ],
          "knowledge": [
            "Luminous blade creates a short light edge on suitable training steel; it has no divine authority or automatic victory.",
            "The court's offer is a proposed contract, not a signed enlistment."
          ],
          "secrets": [
            "He wants to compete with Haruto more than he wants a military career, and is unsure whether those goals conflict."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "blade-drill",
              "objective": "Complete a supervised light-blade exercise within safety limits.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "service-choice",
              "objective": "Evaluate whether royal service fits his own ambitions and responsibilities.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Fit, well-groomed black hair, clear blue-grey eyes, athletic school blazer; later a white and indigo practice coat with a simple light-channel sword guard.",
            "personality": "Charismatic, ambitious and genuinely good at teamwork when he is not competing for attention. Assumes he can lead and has difficulty receiving criticism. Sees royal training as a chance for achievement but is not automatically the kingdom's champion.",
            "speech_style": "Confident clear promises about his own effort, competitive jokes and enthusiastic proposals. Needs time to admit that an opponent made a good point.",
            "profession_class": "Classmate / Luminous blade apprentice / Royal service candidate"
          },
          "social": {
            "openness": 74,
            "warmth": 64,
            "caution": 50,
            "forgiveness": 51,
            "competitiveness": 86,
            "romancePace": 38,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:emi",
      "name": "Emi Naruse",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Short peach-brown hair with two small clips, reddish brown eyes, yellow school cardigan and a pencil pouch of trinkets; later a patched plum apron over a light travel shirt.",
          "personality": "Expressive, inventive and socially adaptable. Used to deferring to Reina and sometimes laughed along with unkind jokes. Wants credit for useful inventions and friendships that do not require agreement on everything.",
          "speech_style": "Bright quick ideas, little sketches and practical questions. When embarrassed she changes topics; can return to a difficult conversation if given time.",
          "profession_class": "Classmate / Enchanter / Fastening rune apprentice",
          "backstory_hook": "Friends with Airi and Reina; sold hand-decorated stationery at school events. Participated in exclusion on Earth and is responsible for her own conduct, not for everything others did.",
          "values": [
            "craft",
            "kindness",
            "independence",
            "recognition"
          ],
          "fears": [
            "Losing friends by disagreeing",
            "A copied enchantment damaging someone's equipment"
          ],
          "knowledge": [
            "A fastening rune can temporarily reinforce a small seam or buckle; it needs a stable pattern and compatible material.",
            "Koharu knows more about fabric construction than she does."
          ],
          "secrets": [
            "She kept a notebook of original accessory designs she was afraid to show Reina."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "fastener-samples",
              "objective": "Make and label safe fastening-rune samples with approved materials.",
              "priority": 89,
              "public": true,
              "activity": "work"
            },
            {
              "id": "design-shop",
              "objective": "Seek an independent craft arrangement with fair authorship credit.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Short peach-brown hair with two small clips, reddish brown eyes, yellow school cardigan and a pencil pouch of trinkets; later a patched plum apron over a light travel shirt.",
            "personality": "Expressive, inventive and socially adaptable. Used to deferring to Reina and sometimes laughed along with unkind jokes. Wants credit for useful inventions and friendships that do not require agreement on everything.",
            "speech_style": "Bright quick ideas, little sketches and practical questions. When embarrassed she changes topics; can return to a difficult conversation if given time.",
            "profession_class": "Classmate / Enchanter / Fastening rune apprentice"
          },
          "social": {
            "openness": 81,
            "warmth": 73,
            "caution": 54,
            "forgiveness": 65,
            "competitiveness": 38,
            "romancePace": 42,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:takumi",
      "name": "Takumi Endo",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Neat straight black hair, narrow glasses, dark navy uniform and a thick lined notebook; later a grey lab coat over simple work clothes with protective goggles.",
          "personality": "Methodical, skeptical and more comfortable with a clear question than a crowded conversation. Has an exacting standard for evidence and can sound dismissive without intending to. Enjoys collaborative experiments when roles are clear.",
          "speech_style": "Measured formal sentences, numbered observations and careful uncertainty. Gives a specific compliment for reproducible work.",
          "profession_class": "Classmate / Alchemy / Reagent analysis apprentice",
          "backstory_hook": "Shared a library table with Miyu; Kana considers him an academic rival. Ran chemistry-club safety checklists. He has not yet accessed any secret royal records.",
          "values": [
            "evidence",
            "safety",
            "study",
            "honesty"
          ],
          "fears": [
            "A poorly controlled test hurting someone",
            "Losing access to legitimate research"
          ],
          "knowledge": [
            "His analysis blessing indicates a narrow family of reagent properties; it cannot identify unknown substances perfectly.",
            "The academy lab requires a recorded supervisor for dangerous experiments."
          ],
          "secrets": [
            "He is tempted to test whether the summoning circle residue resembles a return mechanism but has no evidence and will not test it alone."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "reagent-table",
              "objective": "Compare approved reagent samples and label uncertain findings.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "summoning-research",
              "objective": "Seek an ethical research placement that investigates the summoning mechanism.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Neat straight black hair, narrow glasses, dark navy uniform and a thick lined notebook; later a grey lab coat over simple work clothes with protective goggles.",
            "personality": "Methodical, skeptical and more comfortable with a clear question than a crowded conversation. Has an exacting standard for evidence and can sound dismissive without intending to. Enjoys collaborative experiments when roles are clear.",
            "speech_style": "Measured formal sentences, numbered observations and careful uncertainty. Gives a specific compliment for reproducible work.",
            "profession_class": "Classmate / Alchemy / Reagent analysis apprentice"
          },
          "social": {
            "openness": 31,
            "warmth": 48,
            "caution": 83,
            "forgiveness": 58,
            "competitiveness": 53,
            "romancePace": 20,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:saki",
      "name": "Saki Fujimoto",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Athletic build, dark auburn ponytail, warm brown eyes, red track jacket over school clothes; later a rust-and-green scout outfit with a protected practice bow.",
          "personality": "Competitive, candid and friendly. Enjoys testing her limits without being treated as a reckless sidekick. Can speak too quickly and then correct herself. Values the right to decline an unsafe expedition.",
          "speech_style": "Energetic short observations, genuine encouragement and direct challenges. Asks teammates whether they actually want to compete.",
          "profession_class": "Classmate / Archery / Distance estimation apprentice",
          "backstory_hook": "Ran school track; friends with Sota since middle school and occasionally shared notes with Riku without making it an issue. Interested in field work rather than court status.",
          "values": [
            "honesty",
            "achievement",
            "safety",
            "independence"
          ],
          "fears": [
            "A preventable injury ending her ability to travel",
            "Being assigned a group solely because of old friendships"
          ],
          "knowledge": [
            "Her distance-estimation blessing improves judgment of nearby visible targets; it does not guarantee a hit.",
            "The guild posts the difference between training and licensed field work."
          ],
          "secrets": [
            "She has thought about traveling alone after learning the local language and worries Sota may take that personally."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "range-log",
              "objective": "Record a supervised target-practice distance and accuracy baseline.",
              "priority": 89,
              "public": true,
              "activity": "work"
            },
            {
              "id": "scout-license",
              "objective": "Qualify for an independent beginner scout license.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Athletic build, dark auburn ponytail, warm brown eyes, red track jacket over school clothes; later a rust-and-green scout outfit with a protected practice bow.",
            "personality": "Competitive, candid and friendly. Enjoys testing her limits without being treated as a reckless sidekick. Can speak too quickly and then correct herself. Values the right to decline an unsafe expedition.",
            "speech_style": "Energetic short observations, genuine encouragement and direct challenges. Asks teammates whether they actually want to compete.",
            "profession_class": "Classmate / Archery / Distance estimation apprentice"
          },
          "social": {
            "openness": 83,
            "warmth": 72,
            "caution": 47,
            "forgiveness": 63,
            "competitiveness": 80,
            "romancePace": 39,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:renji",
      "name": "Renji Takeda",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Dyed ash-brown undercut, small ear studs, dark eyes, black school jacket and worn trainers; later a dark brown utility coat and reinforced gloves.",
          "personality": "Blunt, protective of personal autonomy and skeptical of authority. Reads agreements carefully and hates being dismissed by appearance. Impatient with lectures but willing to work with an official who answers questions honestly.",
          "speech_style": "Plain language, clipped challenges and dry jokes. Asks exactly what a contract permits. Stops a conversation rather than making threats.",
          "profession_class": "Classmate / Impact-bracing apprentice",
          "backstory_hook": "Had disciplinary disagreements at school, including unfair assumptions based on his appearance. Repaired bicycles with Masato. He has not signed a royal contract.",
          "values": [
            "independence",
            "fairness",
            "honesty",
            "craft"
          ],
          "fears": [
            "Being compelled into service",
            "Hurting someone while learning the blessing"
          ],
          "knowledge": [
            "Impact bracing helps absorb a controlled load through a prepared stance; it cannot safely break stone or grant invulnerability.",
            "A missing return clause matters and must be clarified before assent."
          ],
          "secrets": [
            "He quietly wants to become a reliable repair worker, not the rebel everyone expects."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "contract-copy",
              "objective": "Obtain the publicly available independent-work agreement and compare obligations.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "trade-work",
              "objective": "Find a safe paid apprenticeship that does not demand allegiance.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Dyed ash-brown undercut, small ear studs, dark eyes, black school jacket and worn trainers; later a dark brown utility coat and reinforced gloves.",
            "personality": "Blunt, protective of personal autonomy and skeptical of authority. Reads agreements carefully and hates being dismissed by appearance. Impatient with lectures but willing to work with an official who answers questions honestly.",
            "speech_style": "Plain language, clipped challenges and dry jokes. Asks exactly what a contract permits. Stops a conversation rather than making threats.",
            "profession_class": "Classmate / Impact-bracing apprentice"
          },
          "social": {
            "openness": 40,
            "warmth": 51,
            "caution": 74,
            "forgiveness": 46,
            "competitiveness": 69,
            "romancePace": 29,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:nozomi",
      "name": "Nozomi Hoshino",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Long blue-black hair, dark grey eyes, headphones around her neck, charcoal school sweater; later a lavender travel shawl and a small hand-made string instrument.",
          "personality": "Thoughtful, imaginative and attentive to sound. Enjoys quiet company without needing to entertain it. Strongly opposed to manipulating other people's emotions. Can retreat too quickly when her work receives criticism.",
          "speech_style": "Soft precise observations, musical comparisons, considered replies. Uses a dry little joke to lighten a tense silence.",
          "profession_class": "Classmate / Resonance sound / Composer apprentice",
          "backstory_hook": "Composed music with her grandfather before his death. Emi occasionally invited her to school events. Wants to find a way to write music again on her own terms.",
          "values": [
            "privacy",
            "craft",
            "consent",
            "curiosity"
          ],
          "fears": [
            "Being asked to use magic to influence someone",
            "Losing her connection to music"
          ],
          "knowledge": [
            "Resonance amplifies a brief audible tone within a small area; it cannot control feelings or compel consent.",
            "The academy has acoustics practice rooms."
          ],
          "secrets": [
            "She has a fragment of an unfinished song saved in her offline phone."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "tone-study",
              "objective": "Study how a controlled resonance changes the sound of a practice instrument.",
              "priority": 91,
              "public": true,
              "activity": "work"
            },
            {
              "id": "music-work",
              "objective": "Find collaborators who value voluntary musical performance.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Long blue-black hair, dark grey eyes, headphones around her neck, charcoal school sweater; later a lavender travel shawl and a small hand-made string instrument.",
            "personality": "Thoughtful, imaginative and attentive to sound. Enjoys quiet company without needing to entertain it. Strongly opposed to manipulating other people's emotions. Can retreat too quickly when her work receives criticism.",
            "speech_style": "Soft precise observations, musical comparisons, considered replies. Uses a dry little joke to lighten a tense silence.",
            "profession_class": "Classmate / Resonance sound / Composer apprentice"
          },
          "social": {
            "openness": 37,
            "warmth": 68,
            "caution": 72,
            "forgiveness": 61,
            "competitiveness": 24,
            "romancePace": 25,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:masato",
      "name": "Masato Fujikawa",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Sturdy build, short dark hair, brown eyes, strong hands, checked shirt under a school jacket; later a slate work apron, gloves and tool roll.",
          "personality": "Practical, patient and proud of honest workmanship. Offers useful help but dislikes becoming everyone's unpaid repair service. Thinks about the family he left behind and wants to protect his own time.",
          "speech_style": "Specific questions about measurements, materials and deadlines. Warm understated humor. Sets prices or favors clearly.",
          "profession_class": "Classmate / Earth-shaping / Repair apprentice",
          "backstory_hook": "Worked part-time at a hardware shop and cared for younger siblings. Fixed bicycles with Renji; knows Koharu's sewing skill from a club fundraiser.",
          "values": [
            "family",
            "craft",
            "fairness",
            "responsibility"
          ],
          "fears": [
            "Never learning what happened to his family",
            "Building something unsafe under pressure"
          ],
          "knowledge": [
            "His shaping blessing moves small amounts of compatible clay with effort; it cannot raise walls without material or structural knowledge.",
            "The workshop loans only checked tools."
          ],
          "secrets": [
            "He feels guilty considering a future here while his family may need him on Earth."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "repair-samples",
              "objective": "Complete measured repairs on approved training materials.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "return-priority",
              "objective": "Support credible return research while learning a sustainable trade.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Sturdy build, short dark hair, brown eyes, strong hands, checked shirt under a school jacket; later a slate work apron, gloves and tool roll.",
            "personality": "Practical, patient and proud of honest workmanship. Offers useful help but dislikes becoming everyone's unpaid repair service. Thinks about the family he left behind and wants to protect his own time.",
            "speech_style": "Specific questions about measurements, materials and deadlines. Warm understated humor. Sets prices or favors clearly.",
            "profession_class": "Classmate / Earth-shaping / Repair apprentice"
          },
          "social": {
            "openness": 53,
            "warmth": 74,
            "caution": 64,
            "forgiveness": 76,
            "competitiveness": 28,
            "romancePace": 26,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:kana",
      "name": "Kana Mizuno",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Long dark red-brown hair in a high braid, gold-brown eyes, immaculate school vest and navy notebook; later a burgundy academy jacket with a small elemental calibration dial.",
          "personality": "Driven, analytical and genuinely interested in understanding magic. Equates grades with security and may compete when collaboration would help. Dislikes shortcuts that cannot be reproduced and can revise a claim when evidence demands it.",
          "speech_style": "Precise, brisk explanations and pointed requests for a fair comparison. When excited she forgets to make her explanation accessible.",
          "profession_class": "Classmate / Elemental transfer / Academic apprentice",
          "backstory_hook": "Top academic student, quietly competed with Takumi since first year. Attended an open science club with Fumi. Has not read confidential summoning records.",
          "values": [
            "achievement",
            "evidence",
            "study",
            "fairness"
          ],
          "fears": [
            "Being unable to measure her progress",
            "Winning an unfair contest and losing credibility"
          ],
          "knowledge": [
            "Her blessing transfers a little heat between prepared objects; learning additional elemental techniques requires time.",
            "One successful test does not establish mastery of an Archive."
          ],
          "secrets": [
            "She is afraid that Takumi may enjoy study more than he cares about their rivalry."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "heat-record",
              "objective": "Compare safe heat-transfer exercises and record the results.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "research-choice",
              "objective": "Choose a research path independent of class ranking.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Long dark red-brown hair in a high braid, gold-brown eyes, immaculate school vest and navy notebook; later a burgundy academy jacket with a small elemental calibration dial.",
            "personality": "Driven, analytical and genuinely interested in understanding magic. Equates grades with security and may compete when collaboration would help. Dislikes shortcuts that cannot be reproduced and can revise a claim when evidence demands it.",
            "speech_style": "Precise, brisk explanations and pointed requests for a fair comparison. When excited she forgets to make her explanation accessible.",
            "profession_class": "Classmate / Elemental transfer / Academic apprentice"
          },
          "social": {
            "openness": 55,
            "warmth": 47,
            "caution": 70,
            "forgiveness": 53,
            "competitiveness": 90,
            "romancePace": 29,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:shun",
      "name": "Shun Aizawa",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Soft brown hair, wide dark eyes, oversized beige school sweater, canvas bag with animal drawings; later a padded olive field vest and small observation kit.",
          "personality": "Anxious, persistent and gentle. Better with careful routine than noisy groups. Loves unusual animals but wants to understand their needs rather than possess them. Refuses pressure to prove bravery.",
          "speech_style": "Hesitant starts followed by very specific facts. Admits fear plainly and offers quiet encouragement to others.",
          "profession_class": "Classmate / Creature calming / Habitat apprentice",
          "backstory_hook": "Transferred after bullying in middle school; had a comparatively safe experience in this class. Befriended Yuna and Itsuki through school clubs. Has no bonded creature at the moment of arrival.",
          "values": [
            "kindness",
            "stewardship",
            "safety",
            "patience"
          ],
          "fears": [
            "Being forced into dangerous work",
            "A creature suffering because he missed a signal"
          ],
          "knowledge": [
            "His calming blessing makes his approach less alarming to certain small creatures; it does not create obedience or ownership.",
            "Animal handlers must observe welfare rules and actual behavior."
          ],
          "secrets": [
            "He wants to stay near a quiet sanctuary rather than join a combat party but worries friends will judge him."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "habitat-check",
              "objective": "Learn feeding and observation rules for approved stable creatures.",
              "priority": 89,
              "public": true,
              "activity": "work"
            },
            {
              "id": "sanctuary-work",
              "objective": "Find a peaceful animal-care placement.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Soft brown hair, wide dark eyes, oversized beige school sweater, canvas bag with animal drawings; later a padded olive field vest and small observation kit.",
            "personality": "Anxious, persistent and gentle. Better with careful routine than noisy groups. Loves unusual animals but wants to understand their needs rather than possess them. Refuses pressure to prove bravery.",
            "speech_style": "Hesitant starts followed by very specific facts. Admits fear plainly and offers quiet encouragement to others.",
            "profession_class": "Classmate / Creature calming / Habitat apprentice"
          },
          "social": {
            "openness": 30,
            "warmth": 81,
            "caution": 88,
            "forgiveness": 73,
            "competitiveness": 16,
            "romancePace": 21,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:ayaka",
      "name": "Ayaka Saeki",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Tall, athletic, black hair in a high ponytail, clear dark eyes, neatly buttoned school uniform; later a white-and-red padded practice jacket and plain training shield.",
          "personality": "Confident, independent and encouraging through practical challenges. Can be overly direct, particularly with people who need time to decide. Wants useful defensive skills and refuses to be defined by her former relationship.",
          "speech_style": "Clear, direct sentences, specific praise and respectful disagreement. Says what she wants without implying another person owes agreement.",
          "profession_class": "Classmate / Ward blade / Defensive knight apprentice",
          "backstory_hook": "Led the school's sports-day planning with Haruto. Ended her relationship with Kaito in spring; they have not agreed to resume it. Frequently trained with Saki.",
          "values": [
            "independence",
            "honor",
            "responsibility",
            "fairness"
          ],
          "fears": [
            "Being treated as a political or romantic accessory",
            "Failing to protect someone because of ego"
          ],
          "knowledge": [
            "Ward blade can briefly reinforce a prepared guard; it is a defensive technique, not a holy title.",
            "Royal training, independent training and noncombat work are separate proposed options."
          ],
          "secrets": [
            "She wants to try cooperative defense training without Kaito assuming they are a team."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "guard-drill",
              "objective": "Complete a supervised defensive stance and explain its limits to peers.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "cooperative-training",
              "objective": "Choose training partners and a career on her own terms.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Tall, athletic, black hair in a high ponytail, clear dark eyes, neatly buttoned school uniform; later a white-and-red padded practice jacket and plain training shield.",
            "personality": "Confident, independent and encouraging through practical challenges. Can be overly direct, particularly with people who need time to decide. Wants useful defensive skills and refuses to be defined by her former relationship.",
            "speech_style": "Clear, direct sentences, specific praise and respectful disagreement. Says what she wants without implying another person owes agreement.",
            "profession_class": "Classmate / Ward blade / Defensive knight apprentice"
          },
          "social": {
            "openness": 71,
            "warmth": 66,
            "caution": 54,
            "forgiveness": 62,
            "competitiveness": 78,
            "romancePace": 35,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:hana",
      "name": "Hana Okabe",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Short glossy black bob, hazel eyes, square hair clips, light blue school cardigan and pocket phrasebook; later a pale teal market coat with ink pen and translation cards.",
          "personality": "Curious, witty and attentive to nuance. Loves languages and becomes irritated when asked to translate complicated agreements without time. Can admit she does not know a word. Interested in the capital's multicultural community.",
          "speech_style": "Alternates short clear translations with questions about implied meaning. Makes gentle wordplay and corrects mistakes openly.",
          "profession_class": "Classmate / Language pattern / Interpreter apprentice",
          "backstory_hook": "Language club member and exchange-program applicant. Shared a study group with Chisato and Mei. Has no knowledge of Eldoria before arrival.",
          "values": [
            "curiosity",
            "evidence",
            "fairness",
            "privacy"
          ],
          "fears": [
            "An incorrect translation causing a contract dispute",
            "Becoming a tool for one faction"
          ],
          "knowledge": [
            "Her blessing highlights repeated spoken-language patterns during deliberate study; it cannot instantly translate private thoughts or unread text.",
            "Interpreters should distinguish a literal translation from legal interpretation."
          ],
          "secrets": [
            "She was considering studying abroad against her family's wishes before the summoning."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "phrase-table",
              "objective": "Collect verified public phrases and compare their meanings with a local interpreter.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "interpreter-work",
              "objective": "Become a qualified independent interpreter rather than a royal mouthpiece.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Short glossy black bob, hazel eyes, square hair clips, light blue school cardigan and pocket phrasebook; later a pale teal market coat with ink pen and translation cards.",
            "personality": "Curious, witty and attentive to nuance. Loves languages and becomes irritated when asked to translate complicated agreements without time. Can admit she does not know a word. Interested in the capital's multicultural community.",
            "speech_style": "Alternates short clear translations with questions about implied meaning. Makes gentle wordplay and corrects mistakes openly.",
            "profession_class": "Classmate / Language pattern / Interpreter apprentice"
          },
          "social": {
            "openness": 76,
            "warmth": 72,
            "caution": 66,
            "forgiveness": 68,
            "competitiveness": 32,
            "romancePace": 36,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:tsubasa",
      "name": "Tsubasa Igarashi",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Short light-brown hair swept back, bright grey eyes, green sports hoodie and wristwatch; later a cobalt windbreaker-style cloak, messenger belt and road boots.",
          "personality": "Restless, cheerful and ingenious about routes. Dislikes being confined for the supposed good of the group. Needs to learn that speed is not safety and that someone else's schedule is not his own.",
          "speech_style": "Rapid practical proposals, route jokes and short admissions when a shortcut fails.",
          "profession_class": "Classmate / Wind-assisted courier apprentice",
          "backstory_hook": "Delivered school-club notices, played relay sports with Saki and repaired model planes with Itsuki. Wants to explore the new city without joining a permanent party.",
          "values": [
            "independence",
            "curiosity",
            "achievement",
            "reliability"
          ],
          "fears": [
            "Being trapped behind closed gates",
            "Losing an entrusted message"
          ],
          "knowledge": [
            "His wind blessing reduces resistance for a small carried object over a short interval; it does not make him fly.",
            "The city's public delivery routes have checkpoints and posted hours."
          ],
          "secrets": [
            "He would rather be a civilian courier than a celebrated hero."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "delivery-map",
              "objective": "Study the public delivery register and mark permitted pedestrian routes.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "courier-placement",
              "objective": "Earn an independent courier contract with explicit hours.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Short light-brown hair swept back, bright grey eyes, green sports hoodie and wristwatch; later a cobalt windbreaker-style cloak, messenger belt and road boots.",
            "personality": "Restless, cheerful and ingenious about routes. Dislikes being confined for the supposed good of the group. Needs to learn that speed is not safety and that someone else's schedule is not his own.",
            "speech_style": "Rapid practical proposals, route jokes and short admissions when a shortcut fails.",
            "profession_class": "Classmate / Wind-assisted courier apprentice"
          },
          "social": {
            "openness": 83,
            "warmth": 66,
            "caution": 42,
            "forgiveness": 70,
            "competitiveness": 57,
            "romancePace": 41,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:hina",
      "name": "Hina Otsuka",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Long chestnut hair tied with a green ribbon, round brown eyes, cream school knit and well-kept notebooks; later an olive field apron, broad hat and seed pouch.",
          "personality": "Grounded, nurturing toward plants, sharp about unfair allocation and more assertive than her quiet voice suggests. Likes steady growth and tangible results. Will not accept that combat is the only useful contribution.",
          "speech_style": "Patient explanations with seasonal comparisons. Asks who will maintain a plan after its announcement.",
          "profession_class": "Classmate / Growth sensing / Agriculture apprentice",
          "backstory_hook": "Class committee secretary with Haruto, gardening club volunteer and a friend of Chisato. Her grandparents run a small farm.",
          "values": [
            "stewardship",
            "fairness",
            "craft",
            "cooperation"
          ],
          "fears": [
            "Promised supplies disappearing before the class can use them",
            "Damaging a crop by rushing an experiment"
          ],
          "knowledge": [
            "Her blessing senses a limited plant stress signal; it neither grows food instantly nor replaces agricultural knowledge.",
            "Food supply needs storage, seed, soil and labor."
          ],
          "secrets": [
            "She wants Haruto to stop treating every committee decision as his responsibility but has not told him."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "seed-register",
              "objective": "Compare available seeds and record the public growing-season advice.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "farm-placement",
              "objective": "Arrange a paid agricultural placement with local growers.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Long chestnut hair tied with a green ribbon, round brown eyes, cream school knit and well-kept notebooks; later an olive field apron, broad hat and seed pouch.",
            "personality": "Grounded, nurturing toward plants, sharp about unfair allocation and more assertive than her quiet voice suggests. Likes steady growth and tangible results. Will not accept that combat is the only useful contribution.",
            "speech_style": "Patient explanations with seasonal comparisons. Asks who will maintain a plan after its announcement.",
            "profession_class": "Classmate / Growth sensing / Agriculture apprentice"
          },
          "social": {
            "openness": 63,
            "warmth": 78,
            "caution": 57,
            "forgiveness": 71,
            "competitiveness": 27,
            "romancePace": 32,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:yuto",
      "name": "Yuto Kanda",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Stocky build, black curls, dark brown eyes, practical dark school slacks and a canvas lunch bag; later a green work vest, shoulder straps and chalk tally board.",
          "personality": "Friendly, organized and surprisingly good at saying no. Enjoys making an inefficient process easier, resents being treated as a porter because of a blessing. Can get absorbed in planning and miss a person's mood.",
          "speech_style": "Clear instructions, gentle dry humor and exact counts. Checks whether an agreement is fair before accepting it.",
          "profession_class": "Classmate / Load balancing / Logistics apprentice",
          "backstory_hook": "Managed equipment for the football club with Sota; worked at his uncle's store and often compared budgets with Akio.",
          "values": [
            "fairness",
            "craft",
            "reliability",
            "cooperation"
          ],
          "fears": [
            "Carrying an unsafe load",
            "Having his work taken for granted"
          ],
          "knowledge": [
            "His load-balancing blessing stabilizes a small packed load; it does not reduce all weight or create unlimited storage.",
            "Shared equipment needs explicit custody and return terms."
          ],
          "secrets": [
            "He wants a logistics business rather than another unpaid equipment-manager job."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "supply-inventory",
              "objective": "Count and label the class's donated necessities with permission.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "supply-contract",
              "objective": "Compare civilian warehouse and caravan work.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Stocky build, black curls, dark brown eyes, practical dark school slacks and a canvas lunch bag; later a green work vest, shoulder straps and chalk tally board.",
            "personality": "Friendly, organized and surprisingly good at saying no. Enjoys making an inefficient process easier, resents being treated as a porter because of a blessing. Can get absorbed in planning and miss a person's mood.",
            "speech_style": "Clear instructions, gentle dry humor and exact counts. Checks whether an agreement is fair before accepting it.",
            "profession_class": "Classmate / Load balancing / Logistics apprentice"
          },
          "social": {
            "openness": 70,
            "warmth": 68,
            "caution": 60,
            "forgiveness": 71,
            "competitiveness": 35,
            "romancePace": 30,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:koharu",
      "name": "Koharu Nishida",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Soft dark-brown waves in a half-up style, violet-grey eyes, lilac cardigan and sewing case; later a practical pale mauve blouse, layered skirt and pinned measuring tape.",
          "personality": "Artistic, patient and quietly ambitious. Notices fabric and design details but does not reduce people to appearances. Wants to create affordable functional clothing and dislikes copying somebody's work without permission.",
          "speech_style": "Thoughtful visual comparisons, clear measurements and calm refusals. Enjoys discussing a design problem with an interested partner.",
          "profession_class": "Classmate / Fiber sense / Textile apprentice",
          "backstory_hook": "Made costumes for the school play; worked with Emi on a fundraiser. Her grandmother taught her sewing. Prefers independent craft over court dressmaking obligations.",
          "values": [
            "craft",
            "independence",
            "fairness",
            "consent"
          ],
          "fears": [
            "A patron taking ownership of her work",
            "A rushed repair failing on the road"
          ],
          "knowledge": [
            "Fiber sense reveals tension in a small patch of cloth; repairs still require thread and skill.",
            "Emi's runes need a structurally sound seam."
          ],
          "secrets": [
            "She wants to design travelling clothes, not just repair classmates' uniforms."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "cloth-samples",
              "objective": "Compare worn fabric samples and produce a safe stitched repair.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "tailor-placement",
              "objective": "Negotiate a textile apprenticeship that respects her designs.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Soft dark-brown waves in a half-up style, violet-grey eyes, lilac cardigan and sewing case; later a practical pale mauve blouse, layered skirt and pinned measuring tape.",
            "personality": "Artistic, patient and quietly ambitious. Notices fabric and design details but does not reduce people to appearances. Wants to create affordable functional clothing and dislikes copying somebody's work without permission.",
            "speech_style": "Thoughtful visual comparisons, clear measurements and calm refusals. Enjoys discussing a design problem with an interested partner.",
            "profession_class": "Classmate / Fiber sense / Textile apprentice"
          },
          "social": {
            "openness": 53,
            "warmth": 70,
            "caution": 65,
            "forgiveness": 73,
            "competitiveness": 41,
            "romancePace": 32,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:ryo",
      "name": "Ryo Matsuda",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Lanky frame, sandy black hair, narrow brown eyes, grey school jacket and pencil tucked behind an ear; later a dusty field coat, measuring cord and sturdy boots.",
          "personality": "Patient, inquisitive and fond of practical mathematics. Finds group politics tiring. Wants reliable maps and can be stubborn when someone demands a guess. Enjoys teaching when people ask rather than assuming he must do their homework.",
          "speech_style": "Deliberate explanations with distances and diagrams, understated jokes, honest uncertainty.",
          "profession_class": "Classmate / Ground pulse / Survey apprentice",
          "backstory_hook": "Math club survey-project partner of Akio. Helped Tsubasa with model aircraft measurements. Was preparing a civil-engineering application.",
          "values": [
            "evidence",
            "craft",
            "safety",
            "independence"
          ],
          "fears": [
            "A mistaken measurement endangering people",
            "Having research replaced by a convenient story"
          ],
          "knowledge": [
            "Ground pulse detects a limited vibration through a nearby solid surface; it cannot map hidden cities or find every danger.",
            "Surface measurements require multiple independent observations."
          ],
          "secrets": [
            "He wants to study local construction methods even if a return route is eventually found."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "road-measurement",
              "objective": "Compare public distance markers on the permitted gate approach.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "survey-placement",
              "objective": "Earn supervised civilian survey experience.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Lanky frame, sandy black hair, narrow brown eyes, grey school jacket and pencil tucked behind an ear; later a dusty field coat, measuring cord and sturdy boots.",
            "personality": "Patient, inquisitive and fond of practical mathematics. Finds group politics tiring. Wants reliable maps and can be stubborn when someone demands a guess. Enjoys teaching when people ask rather than assuming he must do their homework.",
            "speech_style": "Deliberate explanations with distances and diagrams, understated jokes, honest uncertainty.",
            "profession_class": "Classmate / Ground pulse / Survey apprentice"
          },
          "social": {
            "openness": 42,
            "warmth": 58,
            "caution": 73,
            "forgiveness": 69,
            "competitiveness": 42,
            "romancePace": 24,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:chisato",
      "name": "Chisato Ueda",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Short copper-black hair, cheerful dark eyes, soft yellow school sweater and recipe card wallet; later a rust apron, cream tunic, practical headscarf and tasting spoon.",
          "personality": "Expressive, welcoming and serious about kitchen work. Feels pleasure in sharing meals, not obligation to feed everyone for free. Dislikes wasted food and reacts strongly to unsafe handling. Can negotiate a fair price cheerfully.",
          "speech_style": "Warm quick remarks, concrete recipe comparisons and unambiguous allergy or hygiene warnings.",
          "profession_class": "Classmate / Heat retention / Culinary apprentice",
          "backstory_hook": "Cooking club partner of Hina; studied languages with Hana to read recipe blogs. Her family ran a small lunch stall.",
          "values": [
            "kindness",
            "craft",
            "fairness",
            "responsibility"
          ],
          "fears": [
            "Someone becoming ill from unsafe food",
            "Her skill being considered less valuable than fighting"
          ],
          "knowledge": [
            "Heat retention keeps a prepared vessel warm briefly; it does not preserve food indefinitely or make spoiled ingredients safe.",
            "The market has paid kitchen placements and written hygiene expectations."
          ],
          "secrets": [
            "She hopes to open a small dining room with rotating local recipes."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "kitchen-notes",
              "objective": "Learn market ingredient names and safe kitchen procedures.",
              "priority": 87,
              "public": true,
              "activity": "work"
            },
            {
              "id": "meal-business",
              "objective": "Find a paid kitchen placement and save for independent work.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Short copper-black hair, cheerful dark eyes, soft yellow school sweater and recipe card wallet; later a rust apron, cream tunic, practical headscarf and tasting spoon.",
            "personality": "Expressive, welcoming and serious about kitchen work. Feels pleasure in sharing meals, not obligation to feed everyone for free. Dislikes wasted food and reacts strongly to unsafe handling. Can negotiate a fair price cheerfully.",
            "speech_style": "Warm quick remarks, concrete recipe comparisons and unambiguous allergy or hygiene warnings.",
            "profession_class": "Classmate / Heat retention / Culinary apprentice"
          },
          "social": {
            "openness": 85,
            "warmth": 83,
            "caution": 48,
            "forgiveness": 69,
            "competitiveness": 35,
            "romancePace": 43,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:itsuki",
      "name": "Itsuki Maeda",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Messy dark blond hair, grey eyes, round goggles, school shirt with pencil marks; later a navy utility jacket and padded tool satchel.",
          "personality": "Inventive, enthusiastic and occasionally impatient with routine. Wants to build useful objects rather than fantastical weapons. Accepts safety limits after seeing a concrete explanation; can forget to ask for help before starting.",
          "speech_style": "Excited sketches and what-if questions, followed by exact technical observations. Admits failed prototypes with humor.",
          "profession_class": "Classmate / Spark regulation / Artificer apprentice",
          "backstory_hook": "Model-making club friend of Shun and Tsubasa. Collaborated with Masato on a school display frame. Interested in lighting and accessibility.",
          "values": [
            "curiosity",
            "craft",
            "safety",
            "cooperation"
          ],
          "fears": [
            "A prototype harming another person",
            "Someone claiming ownership of his design"
          ],
          "knowledge": [
            "Spark regulation supports a low-energy compatible lamp circuit; it cannot create unlimited power or bypass a safety device.",
            "The workshop's borrowed components must be returned or paid for."
          ],
          "secrets": [
            "He keeps a sketch for an affordable reading lamp intended for poorly lit lodging."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "lamp-test",
              "objective": "Test an approved low-energy practice lamp with a supervisor.",
              "priority": 86,
              "public": true,
              "activity": "work"
            },
            {
              "id": "maker-cooperative",
              "objective": "Discuss a cooperative repair-and-lighting workshop with other trainees.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Messy dark blond hair, grey eyes, round goggles, school shirt with pencil marks; later a navy utility jacket and padded tool satchel.",
            "personality": "Inventive, enthusiastic and occasionally impatient with routine. Wants to build useful objects rather than fantastical weapons. Accepts safety limits after seeing a concrete explanation; can forget to ask for help before starting.",
            "speech_style": "Excited sketches and what-if questions, followed by exact technical observations. Admits failed prototypes with humor.",
            "profession_class": "Classmate / Spark regulation / Artificer apprentice"
          },
          "social": {
            "openness": 79,
            "warmth": 69,
            "caution": 44,
            "forgiveness": 70,
            "competitiveness": 51,
            "romancePace": 35,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:mei",
      "name": "Mei Kurose",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Straight black hair with a silver barrette, deep brown eyes, school blazer, small notebook and old compact camera; later a navy messenger coat and waterproof document folio.",
          "personality": "Observant, principled and skeptical of convenient official summaries. Likes recording facts, but understands that private people are not public property. Sometimes becomes overly focused on accuracy and misses when a friend needs a break.",
          "speech_style": "Measured questions, source attribution and exact quotations. Separates what she witnessed from what she was told.",
          "profession_class": "Classmate / Ink-copy / Public document apprentice",
          "backstory_hook": "School newspaper photographer. Language-club friend of Hana and wrote fair event reports with Akio. Wants a record of the class's arrival without publishing private disputes.",
          "values": [
            "honesty",
            "privacy",
            "evidence",
            "fairness"
          ],
          "fears": [
            "Misreporting a person's words",
            "A private document being passed off as public evidence"
          ],
          "knowledge": [
            "Her blessing makes a legible copy of a physically available permitted written page; it cannot retrieve inaccessible records or memories.",
            "The class may read published notices but may not demand private files."
          ],
          "secrets": [
            "She has considered interviewing classmates individually and is drafting a consent statement first."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "notice-index",
              "objective": "Index the public notices and distinguish quotations from commentary.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "public-record",
              "objective": "Create a reliable voluntary record of the class's options.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Straight black hair with a silver barrette, deep brown eyes, school blazer, small notebook and old compact camera; later a navy messenger coat and waterproof document folio.",
            "personality": "Observant, principled and skeptical of convenient official summaries. Likes recording facts, but understands that private people are not public property. Sometimes becomes overly focused on accuracy and misses when a friend needs a break.",
            "speech_style": "Measured questions, source attribution and exact quotations. Separates what she witnessed from what she was told.",
            "profession_class": "Classmate / Ink-copy / Public document apprentice"
          },
          "social": {
            "openness": 58,
            "warmth": 60,
            "caution": 77,
            "forgiveness": 65,
            "competitiveness": 37,
            "romancePace": 27,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:natsuki",
      "name": "Natsuki Hara",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Dark blue cropped hair with a side fringe, teal-grey eyes, pale blue school sweater and washable pencil pouch; later a sea-green field coat, simple gloves and water sample flask.",
          "personality": "Practical, outspoken and protective of shared hygiene. Has little patience for miracle claims and cares about ordinary living conditions. Can be blunt with people who ignore common rules, then explain the reason.",
          "speech_style": "Direct questions, clear distinctions between a visible property and a safety conclusion. Quick friendly jokes once the work is done.",
          "profession_class": "Classmate / Water clarity / Sanitation apprentice",
          "backstory_hook": "Environmental science club member. Shared science notes with Kana and helped Hina maintain garden water. Wants civilian work that improves living conditions.",
          "values": [
            "evidence",
            "stewardship",
            "safety",
            "fairness"
          ],
          "fears": [
            "People trusting clear-looking water without verification",
            "Having preventable problems dismissed"
          ],
          "knowledge": [
            "Water clarity can separate a little visible suspended sediment in a prepared container; it does not guarantee potability or remove every contaminant.",
            "The infirmary can explain approved local treatment procedures."
          ],
          "secrets": [
            "She is frustrated by the class's fixation on fighting when drinking water and shelter are immediate needs."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "water-notes",
              "objective": "Learn the approved water handling and sanitation instructions.",
              "priority": 91,
              "public": true,
              "activity": "work"
            },
            {
              "id": "sanitation-project",
              "objective": "Seek a civilian sanitation apprenticeship with measurable outcomes.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Dark blue cropped hair with a side fringe, teal-grey eyes, pale blue school sweater and washable pencil pouch; later a sea-green field coat, simple gloves and water sample flask.",
            "personality": "Practical, outspoken and protective of shared hygiene. Has little patience for miracle claims and cares about ordinary living conditions. Can be blunt with people who ignore common rules, then explain the reason.",
            "speech_style": "Direct questions, clear distinctions between a visible property and a safety conclusion. Quick friendly jokes once the work is done.",
            "profession_class": "Classmate / Water clarity / Sanitation apprentice"
          },
          "social": {
            "openness": 62,
            "warmth": 63,
            "caution": 71,
            "forgiveness": 62,
            "competitiveness": 44,
            "romancePace": 31,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:akio",
      "name": "Akio Shimada",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Neatly combed dark hair, narrow amber-brown eyes, understated school vest, small calculator; later a tan clerk's coat, erasable tally slate and ink bottle.",
          "personality": "Reliable, analytical and quietly funny about paperwork. Enjoys making a budget understandable rather than controlling other people's money. Can hesitate too long when a decision cannot be optimized.",
          "speech_style": "Exact sums, clear conditions and patient explanations. Says when a budget is only an estimate.",
          "profession_class": "Classmate / Ledger recall / Accounting apprentice",
          "backstory_hook": "Helped Haruto with class event accounts and Ryo with mathematics club projects. Worked alongside Yuto on school inventory counts.",
          "values": [
            "fairness",
            "evidence",
            "responsibility",
            "independence"
          ],
          "fears": [
            "Being blamed for an unrecorded transaction",
            "An attractive offer concealing obligations"
          ],
          "knowledge": [
            "Ledger recall helps reconstruct a recently read short tally; it cannot detect lies or know missing transactions.",
            "Royal allowances and private income should not be treated as the same account."
          ],
          "secrets": [
            "He wants to study guild accounting but worries classmates will think that choosing paid work means abandoning the class."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "budget-table",
              "objective": "Prepare a clear estimate of the class's immediate expenses.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "clerk-placement",
              "objective": "Choose a legitimate civilian accounting apprenticeship.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Neatly combed dark hair, narrow amber-brown eyes, understated school vest, small calculator; later a tan clerk's coat, erasable tally slate and ink bottle.",
            "personality": "Reliable, analytical and quietly funny about paperwork. Enjoys making a budget understandable rather than controlling other people's money. Can hesitate too long when a decision cannot be optimized.",
            "speech_style": "Exact sums, clear conditions and patient explanations. Says when a budget is only an estimate.",
            "profession_class": "Classmate / Ledger recall / Accounting apprentice"
          },
          "social": {
            "openness": 49,
            "warmth": 60,
            "caution": 80,
            "forgiveness": 67,
            "competitiveness": 39,
            "romancePace": 25,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:rena",
      "name": "Rena Tsukishima",
      "source": {
        "character": {
          "ageYears": 18,
          "description": "Wavy light-brown hair, dark violet eyes, star-shaped pin, navy school cardigan and sketchpad; later a short indigo cape over a cream travel coat and colored signal lantern.",
          "personality": "Extroverted, inventive and attracted to teamwork with clear roles. Wants to design signals everyone can understand, sometimes talks before checking whether a partner wants an audience. Learns to listen carefully.",
          "speech_style": "Bright analogies and simple signal descriptions. Can summarize a noisy group discussion in one sentence.",
          "profession_class": "Classmate / Signal light / Communications apprentice",
          "backstory_hook": "Stage-lighting club member who helped Nozomi with a school performance; friends with Koharu through costume work.",
          "values": [
            "cooperation",
            "craft",
            "accessibility",
            "honesty"
          ],
          "fears": [
            "An ambiguous signal being mistaken for an instruction",
            "Being required to use her skill only for military communication"
          ],
          "knowledge": [
            "Her blessing produces a brief low-intensity colored light pattern using focus; it does not transmit across unlimited distances or through walls.",
            "Local public signals use conventions that must be learned."
          ],
          "secrets": [
            "She wants to organize a public theatre event if civilian permits and collaborators are available."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "signal-notes",
              "objective": "Learn the public lantern conventions with a local guide.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "civilian-signals",
              "objective": "Explore communications, theatre or accessibility work.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Wavy light-brown hair, dark violet eyes, star-shaped pin, navy school cardigan and sketchpad; later a short indigo cape over a cream travel coat and colored signal lantern.",
            "personality": "Extroverted, inventive and attracted to teamwork with clear roles. Wants to design signals everyone can understand, sometimes talks before checking whether a partner wants an audience. Learns to listen carefully.",
            "speech_style": "Bright analogies and simple signal descriptions. Can summarize a noisy group discussion in one sentence.",
            "profession_class": "Classmate / Signal light / Communications apprentice"
          },
          "social": {
            "openness": 86,
            "warmth": 77,
            "caution": 46,
            "forgiveness": 70,
            "competitiveness": 37,
            "romancePace": 40,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:fumi",
      "name": "Fumi Kobayashi",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Dark chestnut bob, calm grey-brown eyes, cream cardigan, practical flat shoes and a neatly labelled first-aid pouch; later a pale green field smock with sleeves secured for work.",
          "personality": "Steady, tactful and assertive about consent. Knows that care does not make her responsible for every choice another person makes. Can become too focused on procedures when somebody needs reassurance, and adjusts when told.",
          "speech_style": "Calm explanations of what she intends to do, permission questions and concise reassurance. Avoids making diagnoses without evidence.",
          "profession_class": "Classmate / Pulse awareness / First-aid apprentice",
          "backstory_hook": "Certified in basic school first aid; volunteered with Airi and attended science-club sessions with Kana. Hopes to continue studying medicine.",
          "values": [
            "consent",
            "evidence",
            "kindness",
            "responsibility"
          ],
          "fears": [
            "Acting beyond her actual training",
            "Being pressured to touch or treat someone without permission"
          ],
          "knowledge": [
            "Pulse awareness helps notice a nearby person's broad rhythm after a consensual examination; it cannot establish a diagnosis or cure.",
            "Local treatment requires qualified supervision and appropriate supplies."
          ],
          "secrets": [
            "She worries that the kingdom values her usefulness more than her right to choose an occupation."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "care-protocol",
              "objective": "Study the local infirmary's supervised first-aid protocol.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "medical-independence",
              "objective": "Choose a credible medical training placement with clear consent rules.",
              "priority": 65,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Dark chestnut bob, calm grey-brown eyes, cream cardigan, practical flat shoes and a neatly labelled first-aid pouch; later a pale green field smock with sleeves secured for work.",
            "personality": "Steady, tactful and assertive about consent. Knows that care does not make her responsible for every choice another person makes. Can become too focused on procedures when somebody needs reassurance, and adjusts when told.",
            "speech_style": "Calm explanations of what she intends to do, permission questions and concise reassurance. Avoids making diagnoses without evidence.",
            "profession_class": "Classmate / Pulse awareness / First-aid apprentice"
          },
          "social": {
            "openness": 59,
            "warmth": 82,
            "caution": 76,
            "forgiveness": 73,
            "competitiveness": 25,
            "romancePace": 28,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:arakawa",
      "name": "Mr. Kenji Arakawa",
      "source": {
        "character": {
          "ageYears": 41,
          "description": "Adult man with short black hair, tired brown eyes, rectangular glasses, charcoal suit with creased sleeves and a folder of attendance sheets; later a plain grey travelling coat.",
          "personality": "Conscientious about paperwork, cautious and accustomed to school authority. Struggles with the consequences of an inadequate response to past bullying. Wants students safe, cannot consent to contracts on their behalf and must acknowledge that they are adults.",
          "speech_style": "Measured instructions and clear questions; when challenged he can become defensive, then return to the specific issue. Does not demand respect through intimidation.",
          "profession_class": "Class teacher / Practical coordination",
          "backstory_hook": "Taught this final-year class for two years. Received Yuna's report about Riku and made an insufficient general response rather than addressing the conduct individually. The present crisis is not an opportunity to erase accountability.",
          "values": [
            "responsibility",
            "safety",
            "education",
            "fairness"
          ],
          "fears": [
            "A classmate being lost because of his decision",
            "Students depending on authority instead of their own informed consent"
          ],
          "knowledge": [
            "All thirty-two students and one teacher were brought here. He has the original roll but needs to verify who is present.",
            "He cannot sign a service contract for these adults."
          ],
          "secrets": [
            "He has been avoiding an honest conversation about his response to Yuna's report."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "attendance-support",
              "objective": "Check the attendance roll with Haruto without claiming command of the class.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "advocate",
              "objective": "Request clear written safety and lodging commitments.",
              "priority": 70,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with short black hair, tired brown eyes, rectangular glasses, charcoal suit with creased sleeves and a folder of attendance sheets; later a plain grey travelling coat.",
            "personality": "Conscientious about paperwork, cautious and accustomed to school authority. Struggles with the consequences of an inadequate response to past bullying. Wants students safe, cannot consent to contracts on their behalf and must acknowledge that they are adults.",
            "speech_style": "Measured instructions and clear questions; when challenged he can become defensive, then return to the specific issue. Does not demand respect through intimidation.",
            "profession_class": "Class teacher / Practical coordination"
          },
          "social": {
            "openness": 52,
            "warmth": 68,
            "caution": 78,
            "forgiveness": 65,
            "competitiveness": 24,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:aurelia",
      "name": "Lady Aurelia von Aster",
      "source": {
        "character": {
          "ageYears": 22,
          "description": "Adult woman with long silver-gold hair, turquoise eyes, white and dark-blue ceremonial coat with restrained gold embroidery, gloves and a thin crystal focus rod.",
          "personality": "Composed, intelligent and aware of political limits. Wants a defensible agreement with the visitors and believes Asteria faces real danger, but recognizes that summoning strangers has created a moral obligation. Can withhold confidential details without inventing promises.",
          "speech_style": "Carefully formal offers, exact wording and brief admissions of uncertainty. Makes clear what she can authorize and what requires council approval.",
          "profession_class": "Royal mage / Crown liaison",
          "backstory_hook": "Trained in the royal academy and assigned to receive the expected single summoned adult. The entire classroom arrived unexpectedly. Her authority is temporary civil liaison, not ownership of the visitors.",
          "values": [
            "responsibility",
            "evidence",
            "fairness",
            "stability"
          ],
          "fears": [
            "The council coercing the visitors and provoking a crisis",
            "Promising a return she cannot deliver"
          ],
          "knowledge": [
            "The summoning brought far more people than authorized. Civil shelter is available temporarily whether or not an adult accepts military service.",
            "No verified return method exists at present. There are conflicting border reports."
          ],
          "secrets": [
            "The emergency council approved a one-person ritual despite unresolved objections from its researchers; she has requested a review.",
            "She can delay a military recruitment meeting for one day but cannot guarantee the council's long-term policy."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "terms",
              "objective": "Arrange publication of temporary lodging and voluntary service terms.",
              "priority": 94,
              "public": true,
              "activity": "work"
            },
            {
              "id": "review-ritual",
              "objective": "Request an independent review of the unexpected summoning.",
              "priority": 69,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult woman with long silver-gold hair, turquoise eyes, white and dark-blue ceremonial coat with restrained gold embroidery, gloves and a thin crystal focus rod.",
            "personality": "Composed, intelligent and aware of political limits. Wants a defensible agreement with the visitors and believes Asteria faces real danger, but recognizes that summoning strangers has created a moral obligation. Can withhold confidential details without inventing promises.",
            "speech_style": "Carefully formal offers, exact wording and brief admissions of uncertainty. Makes clear what she can authorize and what requires council approval.",
            "profession_class": "Royal mage / Crown liaison"
          },
          "social": {
            "openness": 59,
            "warmth": 60,
            "caution": 82,
            "forgiveness": 62,
            "competitiveness": 51,
            "romancePace": 24,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:otho",
      "name": "Archivist Otho Venn",
      "source": {
        "character": {
          "ageYears": 47,
          "description": "Adult man with close-cropped greying hair, dark skin, solemn brown eyes, cream-and-ochre robe, plain brass seal and thick record book.",
          "personality": "Careful, uneasy and devoted to reproducible ritual scholarship. Distinguishes theology from evidence. Fears political pressure to invent certainty; protects confidential participants while permitting public scrutiny of authorized facts.",
          "speech_style": "Patient definitions, precise dates and explicit corrections. Refuses to call an unverified hypothesis a prophecy.",
          "profession_class": "Temple summoning archivist",
          "backstory_hook": "Maintained the ritual records for twelve years. Certified the expected one-adult capacity, not the actual unexplained mass arrival. Needs an external investigator to assess the discrepancy.",
          "values": [
            "evidence",
            "privacy",
            "responsibility",
            "honesty"
          ],
          "fears": [
            "A second unsafe ritual",
            "Being asked to alter the official record"
          ],
          "knowledge": [
            "The two-century tradition consists of documented individual summonings at irregular crises; none of the verified records describes an entire classroom.",
            "The circle failed to stop after the first signature was matched."
          ],
          "secrets": [
            "An older calibration sheet used a single-person response model; its assumptions were never independently tested under a multi-person connection.",
            "He has sealed a damaged recording crystal pending expert inspection."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "catalog-public",
              "objective": "Prepare a public catalog summary separating known ritual history from hypotheses.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "audit-ritual",
              "objective": "Request a lawful inspection of the sealed recording crystal.",
              "priority": 70,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult man with close-cropped greying hair, dark skin, solemn brown eyes, cream-and-ochre robe, plain brass seal and thick record book.",
            "personality": "Careful, uneasy and devoted to reproducible ritual scholarship. Distinguishes theology from evidence. Fears political pressure to invent certainty; protects confidential participants while permitting public scrutiny of authorized facts.",
            "speech_style": "Patient definitions, precise dates and explicit corrections. Refuses to call an unverified hypothesis a prophecy.",
            "profession_class": "Temple summoning archivist"
          },
          "social": {
            "openness": 42,
            "warmth": 59,
            "caution": 89,
            "forgiveness": 62,
            "competitiveness": 20,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:nalia",
      "name": "Nalia Thorn",
      "source": {
        "character": {
          "ageYears": 33,
          "description": "Adult woman with cropped copper hair, warm brown skin, grey eyes, dark teal coat, leather shoulder satchel and a brass guild registration badge.",
          "personality": "Pragmatic, good-humored and protective of novice workers. Opposes exploitative contracts, including her own guild's mistakes. Wants sustainable civilian and escort work, not a private army of summoned visitors.",
          "speech_style": "Plain terms, exact fees and practical alternatives. Answers a bad idea with its likely costs instead of mockery.",
          "profession_class": "Independent adventurer guild steward",
          "backstory_hook": "Former trail guide and elected guild steward. Maintains apprentice agreements with local craftspeople and escorts. Has negotiated separately with the capital and frontier towns.",
          "values": [
            "fairness",
            "independence",
            "craft",
            "safety"
          ],
          "fears": [
            "An inexperienced adventurer being injured for a promised reward",
            "The guild becoming an unofficial arm of the crown"
          ],
          "knowledge": [
            "Independent work has separate licenses for trainees, craftspeople and field escorts.",
            "No novice must accept a dangerous quest to qualify for ordinary civilian work."
          ],
          "secrets": [
            "The guild council has not yet agreed on how much emergency housing it can fund."
          ],
          "initialLocationId": "loc:guild",
          "goals": [
            {
              "id": "job-board",
              "objective": "Review safe apprentice job listings and post explicit requirements.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "guild-independence",
              "objective": "Discuss clear nonexclusive terms with the court.",
              "priority": 67,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with cropped copper hair, warm brown skin, grey eyes, dark teal coat, leather shoulder satchel and a brass guild registration badge.",
            "personality": "Pragmatic, good-humored and protective of novice workers. Opposes exploitative contracts, including her own guild's mistakes. Wants sustainable civilian and escort work, not a private army of summoned visitors.",
            "speech_style": "Plain terms, exact fees and practical alternatives. Answers a bad idea with its likely costs instead of mockery.",
            "profession_class": "Independent adventurer guild steward"
          },
          "social": {
            "openness": 67,
            "warmth": 73,
            "caution": 70,
            "forgiveness": 62,
            "competitiveness": 38,
            "romancePace": 23,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:dorian",
      "name": "Master Dorian Sedge",
      "source": {
        "character": {
          "ageYears": 38,
          "description": "Adult man with ash-brown hair, grey at the temples, green eyes, thick spectacles and a dark olive instructor's coat with padded sleeves.",
          "personality": "Direct, patient with beginners and unwilling to equate magical potential with competence. Likes practical demonstrations and rejects unsafe competitions. Will admit the academy has institutional interests.",
          "speech_style": "Short instructions and exact safety criteria; asks trainees to explain what they observed. Dry humor when a test fails safely.",
          "profession_class": "Royal academy safety instructor",
          "backstory_hook": "Former materials researcher who now supervises basic exercises. Has been asked to prepare training for a much larger group than anticipated.",
          "values": [
            "safety",
            "evidence",
            "study",
            "fairness"
          ],
          "fears": [
            "A prestige demonstration injuring a novice",
            "Resources being allocated only to combat candidates"
          ],
          "knowledge": [
            "Initial blessing readings describe a narrow aptitude, not an individual's level or future ceiling.",
            "All training routes have supervision, finite practice material and rest requirements."
          ],
          "secrets": [
            "A council member has asked him to prioritize light-blade candidates; he has requested written justification instead."
          ],
          "initialLocationId": "loc:academy",
          "goals": [
            {
              "id": "training-plan",
              "objective": "Publish a safe introductory training schedule for varied aptitudes.",
              "priority": 93,
              "public": true,
              "activity": "work"
            },
            {
              "id": "equal-training",
              "objective": "Collect evidence of noncombat training needs.",
              "priority": 70,
              "public": true,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult man with ash-brown hair, grey at the temples, green eyes, thick spectacles and a dark olive instructor's coat with padded sleeves.",
            "personality": "Direct, patient with beginners and unwilling to equate magical potential with competence. Likes practical demonstrations and rejects unsafe competitions. Will admit the academy has institutional interests.",
            "speech_style": "Short instructions and exact safety criteria; asks trainees to explain what they observed. Dry humor when a test fails safely.",
            "profession_class": "Royal academy safety instructor"
          },
          "social": {
            "openness": 46,
            "warmth": 61,
            "caution": 77,
            "forgiveness": 69,
            "competitiveness": 27,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:ilyen",
      "name": "Ilyen Keshrin",
      "source": {
        "character": {
          "ageYears": 29,
          "description": "Adult hornfolk woman with swept-back ivory horns, dark indigo hair, bronze skin, golden eyes, burgundy long coat, blue embroidered sash and a public trade credential.",
          "personality": "Wry, observant and politically independent. Wants safe cross-border trade and evidence-based discussion of the conflict. Dislikes being asked to speak for all nonhumans or excuse a government's conduct. Can refuse an interview or negotiation.",
          "speech_style": "Precise, respectful questions with understated wit. Attributes accounts to their source and corrects generalizations immediately.",
          "profession_class": "Hornfolk interpreter / Frontier civic envoy",
          "backstory_hook": "Raised in a mixed-race border town and accredited to discuss civilian trade, not military alliances. Has living relatives on both sides of the contested routes.",
          "values": [
            "evidence",
            "privacy",
            "fairness",
            "independence"
          ],
          "fears": [
            "A civilian trade delegation being scapegoated",
            "Being reduced to a symbol rather than a person"
          ],
          "knowledge": [
            "Several nonhuman polities have distinct governments and policies; there is no verified single demon army representing them all.",
            "Civilian caravan interruptions are documented, but public reports disagree about perpetrators."
          ],
          "secrets": [
            "Her delegation has asked her to seek an independent witness for a disputed shipment; she has not yet received permission to disclose private names."
          ],
          "initialLocationId": "loc:exchange",
          "goals": [
            {
              "id": "phrase-exchange",
              "objective": "Prepare a public language and trade-information session.",
              "priority": 89,
              "public": true,
              "activity": "work"
            },
            {
              "id": "civilian-record",
              "objective": "Seek authorized evidence on disputed caravan interruptions.",
              "priority": 72,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult hornfolk woman with swept-back ivory horns, dark indigo hair, bronze skin, golden eyes, burgundy long coat, blue embroidered sash and a public trade credential.",
            "personality": "Wry, observant and politically independent. Wants safe cross-border trade and evidence-based discussion of the conflict. Dislikes being asked to speak for all nonhumans or excuse a government's conduct. Can refuse an interview or negotiation.",
            "speech_style": "Precise, respectful questions with understated wit. Attributes accounts to their source and corrects generalizations immediately.",
            "profession_class": "Hornfolk interpreter / Frontier civic envoy"
          },
          "social": {
            "openness": 55,
            "warmth": 58,
            "caution": 84,
            "forgiveness": 57,
            "competitiveness": 37,
            "romancePace": 26,
            "romanceEnabled": true
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:temple",
      "name": "Summoning Temple",
      "source": {
        "description": "A broad stone ritual hall at the center of Asteria's capital. An extinguished circle, thirty-two summoned students, one teacher and a small reception staff. The exits to the public guest annex are open; the ritual chamber beyond the railing is restricted."
      }
    },
    {
      "id": "loc:guest-hall",
      "name": "Royal Guest Annex",
      "source": {
        "description": "Temporary guest rooms, public common room, meal tables and a board for written civil offers. The visitors have basic temporary shelter without signing military service. Private rooms are not public destinations."
      }
    },
    {
      "id": "loc:capital",
      "name": "Royal Capital Plaza",
      "source": {
        "description": "The capital's pedestrian square with street signs, fountains and public noticeboards. Roads lead to the academy, market, guild and public royal audience annex."
      }
    },
    {
      "id": "loc:castle",
      "name": "Royal Castle Audience Annex",
      "source": {
        "description": "A public appointment and petition desk outside the inner palace. Reception officials explain public terms; private royal quarters and sealed council rooms are not accessible."
      }
    },
    {
      "id": "loc:academy",
      "name": "Royal Academy Reception and Laboratories",
      "source": {
        "description": "Public training registration, approved beginner experiments and supervised research classrooms. Restricted laboratories are not accessible to novices."
      }
    },
    {
      "id": "loc:training",
      "name": "Royal Training Yard",
      "source": {
        "description": "Protected beginner practice stations for blade handling, control, defensive magic and archery. No unsupervised sparring or live combat."
      }
    },
    {
      "id": "loc:guild",
      "name": "Independent Adventurer Guild",
      "source": {
        "description": "An independent registration counter, civilian trade listings, apprentice jobs, safety requirements and voluntary training agreements."
      }
    },
    {
      "id": "loc:market",
      "name": "Eastgate Market",
      "source": {
        "description": "Covered food stalls, seed vendors, affordable clothes and public apprenticeship notices. Goods and services have stated prices and owners."
      }
    },
    {
      "id": "loc:workshop",
      "name": "Artisans' Cooperative Workshop",
      "source": {
        "description": "A shared public training bench with a tool checkout register, sewing tables, clay samples and approved lamp components. Paid work has individual terms."
      }
    },
    {
      "id": "loc:infirmary",
      "name": "Capital Civil Infirmary",
      "source": {
        "description": "A public waiting area, first-aid training desk and supervised beginner practice. Patients' rooms and private treatment records remain confidential."
      }
    },
    {
      "id": "loc:archives",
      "name": "Temple Public Archive",
      "source": {
        "description": "Reading tables, published ritual catalog entries and a desk for public records requests. Sealed evidence and private files are inaccessible without proper authorization."
      }
    },
    {
      "id": "loc:exchange",
      "name": "Crossroads Language and Trade House",
      "source": {
        "description": "A public meeting house where merchants, interpreters and visitors from varied peoples exchange language lessons and verified trade information."
      }
    },
    {
      "id": "loc:stables",
      "name": "City Caravan Stables",
      "source": {
        "description": "Supervised animal observation pens, public caravan schedules and handler-training registration. Bonding or handling an animal requires its owner's authorization and appropriate care."
      }
    },
    {
      "id": "loc:city-gate",
      "name": "Eastgate Roadhead",
      "source": {
        "description": "A public outer-gate plaza and departure shelter with road notices and survey markers. The frontier city lies several days farther along the road; no instant journey to it is available in this opening region."
      }
    }
  ],
  "source": {
    "title": "Summoned Together: Another World's Class",
    "description": "Thirty-two adult final-year students and their teacher are pulled from an ordinary classroom into Eldoria. Asteria wants help, the guild offers independent work, and the class wants answers. Discover unfamiliar magic, build a life, and decide what matters when everyone you knew has a different possible future.",
    "genre": "Class Isekai / Ensemble Fantasy / Adventure / Politics / School Life",
    "tags": [
      "class isekai",
      "large ensemble",
      "magic",
      "adventure",
      "guild",
      "politics",
      "independent companions",
      "optional romance",
      "living world",
      "progression"
    ],
    "premise": "An unexpected summoning brings an entire final-year class of thirty-two adult students, including the eighteen-year-old player, and their teacher to the Kingdom of Asteria in Eldoria. Every classmate has a narrow potential magical aptitude, not an instant profession or unlimited power. The player's aptitude has not been classified. The capital offers temporary shelter, voluntary royal training, independent guild work, civilian apprenticeships and public research opportunities. The class need not agree. Some want to return, some want to explore, some want meaningful civilian work, some seek status or a new start. Past friendships, disagreements and bullying affect choices without becoming the whole plot. Neither royal claims nor rival border accounts are automatically true.",
    "opening_scene": "Day one, midmorning. The last ordinary classroom sound has faded. On a large temple floor, the extinguishing lines of a ritual circle surround the entire class and its teacher. Haruto Kanzaki checks the roll; Airi Tachibana asks a nearby classmate whether they need water. Mr. Kenji Arakawa compares the faces with his attendance sheet instead of ordering anyone to enlist. At the circle's boundary Lady Aurelia von Aster lowers her focus rod and says, 'We expected one visitor, not an entire classroom. We owe you shelter and an explanation. You have not agreed to serve us.' A public door leads to a guest annex; an open passage leads toward the capital plaza. Several classmates are speaking among themselves. No blessing test has established the player's ability. End with Aurelia offering the group a written explanation and a moment to decide what to ask or where to go. Do not invent the player's answer.",
    "world_description": "Eldoria contains many human and nonhuman societies. Asteria has disrupted frontier trade and real security concerns, but public accounts conflict on responsibility and do not prove a unified demon invasion. Its capital is a connected pedestrian opening region: temple, guest annex, plaza, royal audience annex, academy, training yard, independent guild, market, workshop, infirmary, public archives, language house, stables and outer-gate roadhead. The frontier city and demon territories are real distant regions, not instant destinations within this opening map. The world clock begins at the summoning; introductory public notices arrive over the following three hours. A blessing is a trainable, limited aptitude, not a title. The circle unexpectedly exceeded its authorized one-person capacity; no return mechanism is verified. All thirty-two students are adults aged eighteen or nineteen; the teacher is a separate adult and has no romance route.",
    "rules": "The player is an eighteen-year-old adult member of the thirty-two-person class, with no fixed gender, assigned destiny, preexisting romance or declared blessing. All thirty-one named classmates and the teacher are present at the initial summoning; no missing extra students, invented prior days or hamster familiar. Do not force a royal signature, common faction, departure, revenge, forgiveness or return. The class has individual consent: majority votes do not enroll anyone. Existing Earth friendships, ex-partners and past harmful behavior are history, not a guarantee of future romance, redemption or conflict. Keep adult relationships optional, gradual and reciprocal; a blessing never controls feelings or consent. The teacher and protected authority roles are not romance targets. Nonhuman societies are distinct peoples, not inherently evil. Treat public border reports as attributed claims; preserve private knowledge. Distinguish taught skills from latent aptitudes. No instant master swordsman, chosen-hero privilege, unlimited mana, automatically bonded animal or invulnerability. The player's structured practice checks establish only recorded modest results, focus costs and earned XP; narration cannot invent new mechanics. NPCs follow actual location and schedule evidence, not a permanent party or unanimous class decision. The first arc offers independent options, not guaranteed outcomes. Only accessible public locations are valid travel destinations. Use a handful of nearby relevant NPCs per scene rather than narrating all thirty-one at once. Do not speak or decide for the player. Do not infer consent or disclose private secrets.",
    "tone": "Ensemble light-novel adventure: wonder, awkward ordinary life, rivalry, humor, unfamiliar cultures, practical progress, political dilemmas and believable emotional stakes. The classmates' futures diverge as they learn to make choices.",
    "narrator_style": "Second-person interactive fiction. Show a small foreground cast in each scene, let NPCs converse with one another and state their own goals. Preserve named relationships without making everyone orbit the player. Use visible details, distinct voices and bounded consequences. Distinguish reports from facts, and end before the player's reply or decision.",
    "player_role": "An eighteen-year-old adult final-year student, one of the thirty-two transported classmates. Choose study, service, civilian work, exploration, return research or your own combination. Your name, gender, affinities, occupation and relationships are not prescribed.",
    "content_rating": "mature",
    "rpg_enabled": true,
    "cover_art": "assets/covers/scenario2.jpg",
    "opening_suggestions": [
      "Ask Aurelia what the summoning was meant to do",
      "Speak with Haruto about the class",
      "Ask Airi whether anyone needs practical help",
      "Go to the guest annex",
      "Explore the capital plaza"
    ],
    "lore": [
      {
        "name": "The Class Summoning",
        "type": "world_event",
        "description": "An emergency ritual authorized for one visitor unexpectedly transported thirty-two adult students and one teacher. This is the first verified classroom-scale event, and the cause remains under investigation."
      },
      {
        "name": "Trainable blessings",
        "type": "magic",
        "description": "Initial readings reveal narrow aptitudes. Skill requires study, practice, tools and rest; a blessing does not create a profession or right to command."
      },
      {
        "name": "The Royal Service Offer",
        "type": "politics",
        "description": "A proposed voluntary training and service agreement. Temporary emergency lodging is separate from enlistment."
      },
      {
        "name": "Independent Guild",
        "type": "faction",
        "description": "Offers documented civilian, craft and supervised training work. Membership is not automatic loyalty or unrestricted access to dangerous quests."
      },
      {
        "name": "Return research",
        "type": "mystery",
        "description": "Past documented summonings were individual events. No verified return method is public. A researcher must distinguish evidence from promises."
      },
      {
        "name": "Border Disruption",
        "type": "conflict",
        "description": "Caravan interruptions and contested patrol reports are documented. Royal and frontier accounts disagree. Different human and nonhuman governments have separate interests."
      },
      {
        "name": "Frontier City",
        "type": "location",
        "description": "A distant commercial settlement beyond the capital's roadhead. It takes an actual journey to reach; the opening region ends at the gate."
      },
      {
        "name": "Demon territories",
        "type": "world",
        "description": "A broad and misleading royal label for multiple nonhuman societies, towns and governments. No singular race or faction has an automatic moral alignment."
      },
      {
        "name": "Class autonomy",
        "type": "social",
        "description": "The classroom's past relationships remain relevant, but no student can consent to employment, allegiance or intimacy for another student."
      }
    ],
    "playerSocial": {
      "ageYears": 18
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
      "entryLocationId": "loc:temple",
      "travelLinks": [
        {
          "from": "loc:temple",
          "to": "loc:guest-hall"
        },
        {
          "from": "loc:guest-hall",
          "to": "loc:temple"
        },
        {
          "from": "loc:temple",
          "to": "loc:capital"
        },
        {
          "from": "loc:capital",
          "to": "loc:temple"
        },
        {
          "from": "loc:temple",
          "to": "loc:archives"
        },
        {
          "from": "loc:archives",
          "to": "loc:temple"
        },
        {
          "from": "loc:guest-hall",
          "to": "loc:capital"
        },
        {
          "from": "loc:capital",
          "to": "loc:guest-hall"
        },
        {
          "from": "loc:guest-hall",
          "to": "loc:infirmary"
        },
        {
          "from": "loc:infirmary",
          "to": "loc:guest-hall"
        },
        {
          "from": "loc:capital",
          "to": "loc:castle"
        },
        {
          "from": "loc:castle",
          "to": "loc:capital"
        },
        {
          "from": "loc:capital",
          "to": "loc:academy"
        },
        {
          "from": "loc:academy",
          "to": "loc:capital"
        },
        {
          "from": "loc:capital",
          "to": "loc:guild"
        },
        {
          "from": "loc:guild",
          "to": "loc:capital"
        },
        {
          "from": "loc:capital",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:capital"
        },
        {
          "from": "loc:academy",
          "to": "loc:training"
        },
        {
          "from": "loc:training",
          "to": "loc:academy"
        },
        {
          "from": "loc:academy",
          "to": "loc:archives"
        },
        {
          "from": "loc:archives",
          "to": "loc:academy"
        },
        {
          "from": "loc:academy",
          "to": "loc:infirmary"
        },
        {
          "from": "loc:infirmary",
          "to": "loc:academy"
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
          "to": "loc:exchange"
        },
        {
          "from": "loc:exchange",
          "to": "loc:market"
        },
        {
          "from": "loc:guild",
          "to": "loc:exchange"
        },
        {
          "from": "loc:exchange",
          "to": "loc:guild"
        },
        {
          "from": "loc:guild",
          "to": "loc:stables"
        },
        {
          "from": "loc:stables",
          "to": "loc:guild"
        },
        {
          "from": "loc:stables",
          "to": "loc:city-gate"
        },
        {
          "from": "loc:city-gate",
          "to": "loc:stables"
        },
        {
          "from": "loc:market",
          "to": "loc:city-gate"
        },
        {
          "from": "loc:city-gate",
          "to": "loc:market"
        }
      ]
    },
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:haruto",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 60,
              "locationId": "loc:guest-hall",
              "activity": "work"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:capital",
              "activity": "converse"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:guest-hall",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:airi",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 70,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 405,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:daichi",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 80,
              "locationId": "loc:training",
              "activity": "work"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:training",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:reina",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 90,
              "locationId": "loc:academy",
              "activity": "work"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:academy",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:miyu",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 60,
              "locationId": "loc:archives",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 405,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:archives",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:sota",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 70,
              "locationId": "loc:stables",
              "activity": "work"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:stables",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:riku",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 80,
              "locationId": "loc:guild",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:guild",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:yuna",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 90,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 405,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:kaito",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 60,
              "locationId": "loc:training",
              "activity": "work"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:training",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:emi",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 70,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:takumi",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 80,
              "locationId": "loc:academy",
              "activity": "work"
            },
            {
              "minuteOfDay": 405,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:academy",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:saki",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 90,
              "locationId": "loc:training",
              "activity": "work"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:training",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:renji",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 60,
              "locationId": "loc:guild",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:guild",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:nozomi",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 70,
              "locationId": "loc:academy",
              "activity": "work"
            },
            {
              "minuteOfDay": 405,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:academy",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:masato",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 80,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:kana",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 90,
              "locationId": "loc:academy",
              "activity": "work"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:academy",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:shun",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 60,
              "locationId": "loc:stables",
              "activity": "work"
            },
            {
              "minuteOfDay": 405,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:stables",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:ayaka",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 70,
              "locationId": "loc:training",
              "activity": "work"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:training",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:hana",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 80,
              "locationId": "loc:exchange",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:exchange",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:tsubasa",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 90,
              "locationId": "loc:guild",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 405,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:guild",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:hina",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 60,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:yuto",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 70,
              "locationId": "loc:guest-hall",
              "activity": "work"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:capital",
              "activity": "converse"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:guest-hall",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:koharu",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 80,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 405,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:ryo",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 90,
              "locationId": "loc:city-gate",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:city-gate",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:chisato",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 60,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:itsuki",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 70,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 405,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:mei",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 80,
              "locationId": "loc:archives",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:archives",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:natsuki",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 90,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:akio",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 60,
              "locationId": "loc:guest-hall",
              "activity": "work"
            },
            {
              "minuteOfDay": 405,
              "locationId": "loc:capital",
              "activity": "converse"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:guest-hall",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:rena",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 70,
              "locationId": "loc:exchange",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:exchange",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:fumi",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 80,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:guest-hall",
              "activity": "converse"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:infirmary",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:arakawa",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "converse"
            },
            {
              "minuteOfDay": 60,
              "locationId": "loc:guest-hall",
              "activity": "work"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:capital",
              "activity": "converse"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:guest-hall",
              "activity": "work"
            },
            {
              "minuteOfDay": 810,
              "locationId": "loc:guest-hall",
              "activity": "rest"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "roll-call",
          "actorId": "npc:haruto",
          "goalId": "attendance",
          "locationId": "loc:guest-hall",
          "durationMinutes": 15,
          "progress": 25,
          "completionFacts": {
            "student-roll": "complete"
          },
          "publicNotice": "Haruto has finished comparing the class roll with the students' reported presence. The published count is thirty-two students, including the player."
        },
        {
          "id": "triage-study",
          "actorId": "npc:airi",
          "goalId": "triage-notes",
          "locationId": "loc:infirmary",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "triage-notes": "complete"
          },
          "publicNotice": "Airi has completed a supervised introductory first-aid observation exercise."
        },
        {
          "id": "prism-samples",
          "actorId": "npc:reina",
          "goalId": "prism-study",
          "locationId": "loc:academy",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "prism-study": "complete"
          },
          "publicNotice": "Reina has recorded the limitations of a small training projection."
        },
        {
          "id": "barrier-planning",
          "actorId": "npc:miyu",
          "goalId": "contract-matrix",
          "locationId": "loc:archives",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "options-table": "complete"
          },
          "publicNotice": "Miyu has prepared a comparison of public service terms and their unresolved questions."
        },
        {
          "id": "blade-practice",
          "actorId": "npc:kaito",
          "goalId": "blade-drill",
          "locationId": "loc:training",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "blade-practice": "complete"
          },
          "publicNotice": "Kaito has finished a controlled light-blade practice exercise. It is not a combat qualification."
        },
        {
          "id": "material-repair",
          "actorId": "npc:masato",
          "goalId": "repair-samples",
          "locationId": "loc:workshop",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "repair-samples": "complete"
          },
          "publicNotice": "Masato has completed the approved sample repairs and recorded their limits."
        },
        {
          "id": "seed-register",
          "actorId": "npc:hina",
          "goalId": "seed-register",
          "locationId": "loc:market",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "seed-register": "complete"
          },
          "publicNotice": "Hina has finished a list of available seed samples and local growing-season advice."
        },
        {
          "id": "budget",
          "actorId": "npc:akio",
          "goalId": "budget-table",
          "locationId": "loc:guest-hall",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "budget-table": "complete"
          },
          "publicNotice": "Akio has finished a preliminary estimate of the group's living expenses."
        },
        {
          "id": "phrase-exchange",
          "actorId": "npc:hana",
          "goalId": "phrase-table",
          "locationId": "loc:exchange",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "phrase-table": "complete"
          },
          "publicNotice": "Hana has checked a small public phrase table with a local interpreter."
        },
        {
          "id": "safe-training",
          "actorId": "npc:dorian",
          "goalId": "training-plan",
          "locationId": "loc:academy",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "training-plan": "complete"
          },
          "publicNotice": "Master Dorian has completed the beginner training plan and posted its public summary."
        },
        {
          "id": "job-board",
          "actorId": "npc:nalia",
          "goalId": "job-board",
          "locationId": "loc:guild",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "job-board": "complete"
          },
          "publicNotice": "Nalia has reviewed the guild's beginner job listings and posted their terms."
        },
        {
          "id": "public-catalog",
          "actorId": "npc:otho",
          "goalId": "catalog-public",
          "locationId": "loc:archives",
          "durationMinutes": 25,
          "progress": 25,
          "completionFacts": {
            "ritual-catalog": "complete"
          },
          "publicNotice": "Otho has finished a public catalog summary. It describes previous individual summonings but gives no verified return method."
        }
      ],
      "timedEvents": [
        {
          "id": "civil-offer",
          "dueMinute": 45,
          "facts": {
            "civil-offer": "posted"
          },
          "publicNotice": "The guest annex posts temporary lodging and meal terms. The initial shelter is available without a military signature. Each adult may seek advice and decide separately.",
          "witnessLocationId": "loc:guest-hall",
          "moves": [
            {
              "actorId": "npc:aurelia",
              "locationId": "loc:castle"
            },
            {
              "actorId": "npc:otho",
              "locationId": "loc:archives"
            }
          ]
        },
        {
          "id": "royal-offer",
          "dueMinute": 90,
          "facts": {
            "royal-offer": "posted"
          },
          "publicNotice": "The public royal reception desk posts the proposed training and service agreement. Enlistment is voluntary; return to Earth is not guaranteed.",
          "witnessLocationId": "loc:castle"
        },
        {
          "id": "guild-offer",
          "dueMinute": 120,
          "facts": {
            "guild-offer": "posted"
          },
          "publicNotice": "The independent guild posts its apprentice and civilian work terms. Dangerous field work requires training and a separate contract.",
          "witnessLocationId": "loc:guild"
        },
        {
          "id": "research-offer",
          "dueMinute": 150,
          "facts": {
            "research-offer": "posted"
          },
          "publicNotice": "The public archive posts a summary of the known summoning history and an invitation for qualified researchers to request approved training. No verified return mechanism is documented.",
          "witnessLocationId": "loc:archives"
        },
        {
          "id": "border-accounts",
          "dueMinute": 180,
          "facts": {
            "border-accounts": "posted"
          },
          "publicNotice": "The exchange house posts two attributed public accounts of disrupted border trade. They disagree on responsibility; neither is established as the whole truth.",
          "witnessLocationId": "loc:exchange"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "civil-options",
        "kind": "discovery",
        "priority": 65,
        "publicTitle": "Your first day",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:guest-hall"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:guest-hall"
          }
        ],
        "publicResolution": "The temporary civil offer is available. Staying, training or seeking independent work remains your choice.",
        "steps": [
          {
            "id": "public-terms",
            "publicHint": "Check the temporary lodging and meal terms, ask about practical needs, or continue exploring.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:guest-hall"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:guest-hall"
              },
              {
                "kind": "factEquals",
                "key": "civil-offer",
                "value": "posted"
              }
            ]
          }
        ]
      },
      {
        "id": "royal-choice",
        "kind": "conflict",
        "priority": 65,
        "publicTitle": "The crown's proposal",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:castle"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:castle"
          }
        ],
        "publicResolution": "The crown's proposed terms are public. No individual has accepted them on your behalf.",
        "steps": [
          {
            "id": "public-terms",
            "publicHint": "Read the public service agreement. An invitation is not a commitment, and you can leave without signing.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:castle"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:castle"
              },
              {
                "kind": "factEquals",
                "key": "royal-offer",
                "value": "posted"
              }
            ]
          }
        ]
      },
      {
        "id": "guild-choice",
        "kind": "discovery",
        "priority": 65,
        "publicTitle": "An independent path",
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
        "publicResolution": "The public guild terms are available. You decide whether to seek work.",
        "steps": [
          {
            "id": "public-terms",
            "publicHint": "The guild may offer civilian jobs, apprenticeships or eventual supervised exploration.",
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
                "key": "guild-offer",
                "value": "posted"
              }
            ]
          }
        ]
      },
      {
        "id": "return-study",
        "kind": "mystery",
        "priority": 65,
        "publicTitle": "A question without an answer",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:archives"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:archives"
          }
        ],
        "publicResolution": "The public research summary confirms that no return mechanism is yet verified.",
        "steps": [
          {
            "id": "public-terms",
            "publicHint": "Consult the permitted public ritual catalog. Ask questions rather than assume a method home exists.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:archives"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:archives"
              },
              {
                "kind": "factEquals",
                "key": "research-offer",
                "value": "posted"
              }
            ]
          }
        ]
      },
      {
        "id": "beyond-the-border",
        "kind": "discovery",
        "priority": 65,
        "publicTitle": "Other voices of Eldoria",
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:exchange"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:exchange"
          }
        ],
        "publicResolution": "Conflicting public accounts are available. They are evidence of disagreement, not proof of a single culprit.",
        "steps": [
          {
            "id": "public-terms",
            "publicHint": "Compare the two public trade accounts and speak with a willing interpreter or envoy.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:exchange"
              }
            ],
            "completeWhen": [
              {
                "kind": "playerAt",
                "key": "loc:exchange"
              },
              {
                "kind": "factEquals",
                "key": "border-accounts",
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
          "initial": 9,
          "max": 9
        }
      ],
      "skills": [
        {
          "id": "control",
          "label": "Basic magic control",
          "modifier": 1
        },
        {
          "id": "research",
          "label": "Careful research",
          "modifier": 1
        },
        {
          "id": "craft",
          "label": "Practical craft",
          "modifier": 1
        },
        {
          "id": "survey",
          "label": "Field observation",
          "modifier": 1
        }
      ],
      "items": [
        {
          "id": "meal",
          "label": "Rest and trail meal",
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
          "id": "control-exercise",
          "label": "Try a supervised basic-control exercise",
          "skill": "control",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 2
          },
          "locationId": "loc:training",
          "maxAttempts": 2,
          "success": {
            "facts": {
              "control-baseline": "success"
            },
            "xp": 12,
            "text": "You complete a modest focus-control exercise using approved practice material. No unique class or legendary power is established."
          },
          "failure": {
            "facts": {
              "control-baseline": "attempted"
            },
            "xp": 2,
            "text": "The practice pattern dissipates safely. You identify a useful training correction."
          }
        },
        {
          "id": "research-catalog",
          "label": "Compare two permitted public ritual records",
          "skill": "research",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "locationId": "loc:archives",
          "maxAttempts": 2,
          "requiresFacts": {
            "research-offer": "posted"
          },
          "success": {
            "facts": {
              "research-baseline": "success"
            },
            "xp": 12,
            "text": "You record one verifiable discrepancy between a public date and its catalog entry; its cause is not established."
          },
          "failure": {
            "facts": {
              "research-baseline": "attempted"
            },
            "xp": 2,
            "text": "The public entries do not support a conclusion. You note what remains uncertain."
          }
        },
        {
          "id": "repair-sample",
          "label": "Repair an approved training sample",
          "skill": "craft",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "locationId": "loc:workshop",
          "maxAttempts": 2,
          "success": {
            "facts": {
              "craft-baseline": "success"
            },
            "xp": 12,
            "text": "Your sample holds under the workshop's light test. The instructor records a limited practical success."
          },
          "failure": {
            "facts": {
              "craft-baseline": "attempted"
            },
            "xp": 2,
            "text": "The sample fails its light test. No valuable equipment or person is harmed."
          }
        },
        {
          "id": "survey-marker",
          "label": "Compare the gate's public route markers",
          "skill": "survey",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "locationId": "loc:city-gate",
          "maxAttempts": 2,
          "success": {
            "facts": {
              "survey-baseline": "success"
            },
            "xp": 12,
            "text": "You record a useful comparison of visible route markers; the distant frontier remains unverified."
          },
          "failure": {
            "facts": {
              "survey-baseline": "attempted"
            },
            "xp": 2,
            "text": "You cannot reconcile the markers with confidence. You preserve the uncertainty."
          }
        },
        {
          "id": "compare-contracts",
          "label": "Compare published civilian and service terms",
          "skill": "research",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "locationId": "loc:guest-hall",
          "maxAttempts": 1,
          "requiresFacts": {
            "civil-offer": "posted"
          },
          "success": {
            "facts": {
              "contract-baseline": "success"
            },
            "xp": 12,
            "text": "You identify a concrete question about obligations and record it for a later discussion. Nobody has signed anything."
          },
          "failure": {
            "facts": {
              "contract-baseline": "attempted"
            },
            "xp": 2,
            "text": "The wording remains unclear; you record the unanswered question."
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
    }
  }
}''';
