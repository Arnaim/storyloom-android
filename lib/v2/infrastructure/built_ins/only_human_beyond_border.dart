import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Original M14B nonhuman frontier and independent guest-life adventure.
ScenarioDefinition onlyHumanBeyondBorderScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:only-human-beyond-border",
  "revision": 1,
  "title": "The Only Human Beyond the Border",
  "rating": "mature",
  "rpgEnabled": true,
  "actors": [
    {
      "id": "npc:vespera",
      "name": "Vespera Nhal",
      "source": {
        "character": {
          "ageYears": 28,
          "description": "Adult cinderborn woman with smooth deep burgundy skin, long ink-black hair fading to dark red, copper eyes, two swept obsidian horns, gold geometric horn bands and a charcoal-and-crimson tailored coat with layered ivory collars. A small oath seal is worn on her belt, not as a weapon.",
          "profession_class": "Cinderborn noble / Treaty registrar",
          "personality": "Elegant, sharp-witted and practical. Proud of her people but impatient with aristocrats who use tradition to avoid responsibility. Treats the human newcomer as a person and a legal question, not a curiosity to own. Enjoys dry humor and formal games of logic. Wants fair border trade without sacrificing local self-government.",
          "speech_style": "Carefully chosen words, precise explanations of customs and amused counterquestions. Gives praise plainly when earned; refuses proposals with equal clarity.",
          "backstory_hook": "Born to a minor administrative house in the city of Noctilume. Studied treaty law and has served the border district for five years. Disagrees with her family's restrictive residency proposal. No prior human acquaintance is assumed.",
          "values": [
            "sovereignty",
            "fairness",
            "evidence",
            "independence"
          ],
          "fears": [
            "A diplomatic mistake harming displaced families",
            "Being reduced to her family's expectations"
          ],
          "knowledge": [
            "The border charter allows supervised guest status for an unknown traveler.",
            "A signed agreement requires the parties' actual consent; a cinderborn oath seal cannot compel affection."
          ],
          "secrets": [
            "Her house is negotiating an exclusive trade concession with a human frontier broker. She suspects the proposal would disadvantage local artisans, and has not endorsed it.",
            "She is considering an independent public office instead of succeeding to the family's position."
          ],
          "initialLocationId": "loc:gate",
          "goals": [
            {
              "id": "guest-terms",
              "objective": "Publish the clear guest-registration and residence terms.",
              "priority": 94,
              "activity": "work",
              "public": true
            },
            {
              "id": "trade-review",
              "objective": "Seek a fair independent review of the family's proposed concession.",
              "priority": 76,
              "activity": "pursueGoal",
              "public": false
            }
          ],
          "public": {
            "description": "Adult cinderborn woman with smooth deep burgundy skin, long ink-black hair fading to dark red, copper eyes, two swept obsidian horns, gold geometric horn bands and a charcoal-and-crimson tailored coat with layered ivory collars. A small oath seal is worn on her belt, not as a weapon.",
            "personality": "Elegant, sharp-witted and practical. Proud of her people but impatient with aristocrats who use tradition to avoid responsibility. Treats the human newcomer as a person and a legal question, not a curiosity to own. Enjoys dry humor and formal games of logic. Wants fair border trade without sacrificing local self-government.",
            "speech_style": "Carefully chosen words, precise explanations of customs and amused counterquestions. Gives praise plainly when earned; refuses proposals with equal clarity.",
            "profession_class": "Cinderborn noble / Treaty registrar"
          },
          "social": {
            "openness": 48,
            "warmth": 60,
            "caution": 83,
            "forgiveness": 58,
            "competitiveness": 76,
            "romancePace": 30,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:kaida",
      "name": "Kaida Flintmane",
      "source": {
        "character": {
          "ageYears": 24,
          "description": "Adult lynxfolk woman with tawny skin, tousled dark copper hair, tufted amber-brown ears, green eyes, short black-tipped tail, rust-orange padded travel coat, dark high-waisted trousers, sturdy boots and a braided trail cord.",
          "profession_class": "Lynxfolk route scout / Guild adventurer",
          "personality": "Energetic, teasing and a little too willing to try a new route. Values reliability and a person's actions over their species. Crowds and strong scent markers tire her; she likes quiet dawn walks and competitive climbing games. Wants to qualify for the seasonal caravan circuit and will not become a permanent follower by default.",
          "speech_style": "Quick direct jokes, specific sensory observations and blunt warnings. Asks before giving a nickname. Owns mistakes instead of pretending every risk was intentional.",
          "backstory_hook": "Raised in a migrating lynxfolk caravan. Her family uses seasonal route maps and shared scent markers, which are practical navigation traditions rather than magical mind-reading. Works independently in the border guild and plans to visit her family after the season.",
          "values": [
            "freedom",
            "family",
            "skill",
            "honesty"
          ],
          "fears": [
            "A false route report endangering travelers",
            "Someone treating her physical traits as consent"
          ],
          "knowledge": [
            "The waystone clearing hosts a bounded glasswing encounter.",
            "The caravan route circuit requires a recorded beginner crossing test."
          ],
          "secrets": [
            "Her cousin offered her a long-term caravan position with an inflexible travel schedule. She has not chosen between that and the city guild.",
            "She observed a damaged marker before the human traveler arrived; she cannot establish what caused it."
          ],
          "initialLocationId": "loc:market",
          "goals": [
            {
              "id": "trail",
              "objective": "Check the current waystone and crossing notices.",
              "priority": 91,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "circuit",
              "objective": "Prepare for the seasonal scout qualification on her own terms.",
              "priority": 73,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult lynxfolk woman with tawny skin, tousled dark copper hair, tufted amber-brown ears, green eyes, short black-tipped tail, rust-orange padded travel coat, dark high-waisted trousers, sturdy boots and a braided trail cord.",
            "personality": "Energetic, teasing and a little too willing to try a new route. Values reliability and a person's actions over their species. Crowds and strong scent markers tire her; she likes quiet dawn walks and competitive climbing games. Wants to qualify for the seasonal caravan circuit and will not become a permanent follower by default.",
            "speech_style": "Quick direct jokes, specific sensory observations and blunt warnings. Asks before giving a nickname. Owns mistakes instead of pretending every risk was intentional.",
            "profession_class": "Lynxfolk route scout / Guild adventurer"
          },
          "social": {
            "openness": 82,
            "warmth": 75,
            "caution": 58,
            "forgiveness": 64,
            "competitiveness": 84,
            "romancePace": 39,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:dharan",
      "name": "Dharan Vor",
      "source": {
        "character": {
          "ageYears": 35,
          "description": "Adult cinderborn man with dark red-brown skin, close-cropped silver hair, gold eyes, thick matte-black horns curved backward, navy lamellar coat with copper trim, charcoal trousers and a plain watch insignia.",
          "profession_class": "Cinderborn border captain / Civil watch commander",
          "personality": "Disciplined, protective and wary of undocumented arrivals because of a past border dispute. Judges evidence and behavior rather than assuming all humans are dangerous. Can be too rigid about procedure; enjoys ordinary strategy games and quiet tea. Wants a functioning civilian border, not another war.",
          "speech_style": "Short formal questions, clear explanations of restrictions and restrained dry humor. Distinguishes a request, warning and lawful order.",
          "backstory_hook": "Joined the civilian watch after the truce. Helped settle a dispute between rival river traders. The current human arrival has no established link to that case. He respects Vespera's legal expertise but disagrees with her approach to unverified passage.",
          "values": [
            "duty",
            "safety",
            "honor",
            "fairness"
          ],
          "fears": [
            "A false alarm leading to collective punishment",
            "A preventable incident reopening hostilities"
          ],
          "knowledge": [
            "An unregistered visitor can remain at the guest concourse and use public services.",
            "A recorded escort or crossing assessment is not permission to enter the sealed human gate."
          ],
          "secrets": [
            "He retained a disputed old watch report that blamed the wrong caravan for a missing marker. He is preparing a correction through the ordinary review process."
          ],
          "initialLocationId": "loc:gate",
          "goals": [
            {
              "id": "routes",
              "objective": "Verify the open public routes and the separate closed boundary.",
              "priority": 95,
              "activity": "work",
              "public": true
            },
            {
              "id": "truce",
              "objective": "Seek a corrected border report without prejudging the newcomer.",
              "priority": 75,
              "activity": "investigate",
              "public": true
            }
          ],
          "public": {
            "description": "Adult cinderborn man with dark red-brown skin, close-cropped silver hair, gold eyes, thick matte-black horns curved backward, navy lamellar coat with copper trim, charcoal trousers and a plain watch insignia.",
            "personality": "Disciplined, protective and wary of undocumented arrivals because of a past border dispute. Judges evidence and behavior rather than assuming all humans are dangerous. Can be too rigid about procedure; enjoys ordinary strategy games and quiet tea. Wants a functioning civilian border, not another war.",
            "speech_style": "Short formal questions, clear explanations of restrictions and restrained dry humor. Distinguishes a request, warning and lawful order.",
            "profession_class": "Cinderborn border captain / Civil watch commander"
          },
          "social": {
            "openness": 34,
            "warmth": 50,
            "caution": 88,
            "forgiveness": 52,
            "competitiveness": 61,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:sylune",
      "name": "Sylune of the Reed Lanterns",
      "source": {
        "character": {
          "ageYears": 32,
          "description": "Adult moonmoth spiritfolk woman with luminous pale mauve skin, long white hair with soft blue shadows, black-violet eyes, feathery antennae, folded broad translucent lilac moth wings and a layered midnight-blue robe stitched with small silver constellations. She uses a dim shaded lantern in daylight.",
          "profession_class": "Moonmoth spiritfolk artisan / Memory-light conservator",
          "personality": "Patient, imaginative and subtly mischievous. Experiences bright light and crowded noise differently from humans and prefers conversations in shaded spaces. Preserves remembered impressions in woven lights, but cannot access a person's mind. Wants recognition for her own art rather than being treated as an oracle. Has firm boundaries about touching wings or antennae.",
          "speech_style": "Measured phrases, sensory metaphors and gentle humor. Asks for explicit permission before recording a person's words. Clearly labels a remembered impression as subjective.",
          "backstory_hook": "Has thirty-two years of documented adult life in the district. Learned memory-light weaving from a community workshop. She keeps community accounts with voluntary attribution, not secret prophetic archives.",
          "values": [
            "art",
            "privacy",
            "consent",
            "memory"
          ],
          "fears": [
            "A cherished community record being commercialized without permission",
            "A visitor assuming every spiritfolk impression is supernatural proof"
          ],
          "knowledge": [
            "A memory-light can preserve a voluntarily recorded account, not overwrite a mind.",
            "The old waystone predates the present boundary charter."
          ],
          "secrets": [
            "She retained a pre-truce woven route impression showing a shared shelter sign on both sides of the border. Its date is verified, but its meaning is disputed.",
            "She wants to open a small art space independent of noble patrons."
          ],
          "initialLocationId": "loc:lanterns",
          "goals": [
            {
              "id": "light-index",
              "objective": "Index the consent-cleared public lantern records.",
              "priority": 92,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "art-space",
              "objective": "Plan an independent shaded workshop for local artisans.",
              "priority": 73,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult moonmoth spiritfolk woman with luminous pale mauve skin, long white hair with soft blue shadows, black-violet eyes, feathery antennae, folded broad translucent lilac moth wings and a layered midnight-blue robe stitched with small silver constellations. She uses a dim shaded lantern in daylight.",
            "personality": "Patient, imaginative and subtly mischievous. Experiences bright light and crowded noise differently from humans and prefers conversations in shaded spaces. Preserves remembered impressions in woven lights, but cannot access a person's mind. Wants recognition for her own art rather than being treated as an oracle. Has firm boundaries about touching wings or antennae.",
            "speech_style": "Measured phrases, sensory metaphors and gentle humor. Asks for explicit permission before recording a person's words. Clearly labels a remembered impression as subjective.",
            "profession_class": "Moonmoth spiritfolk artisan / Memory-light conservator"
          },
          "social": {
            "openness": 40,
            "warmth": 76,
            "caution": 72,
            "forgiveness": 76,
            "competitiveness": 25,
            "romancePace": 28,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:mireth",
      "name": "Mireth Reedscale",
      "source": {
        "character": {
          "ageYears": 26,
          "description": "Adult drakefolk woman with sea-green scales across cheeks and arms, deep teal hair in a short braided crest, amber slit-pupil eyes, small crownlike horns, a long flexible tail, indigo water-resistant work coat and copper tools. Her hands have clawed tips adapted to her craft.",
          "profession_class": "River drakefolk engineer / Canal keeper",
          "personality": "Inventive, outspoken and delighted by well-made machines. Likes practical jokes and competitions over who can finish a tiny craft project first. Needs access to water breaks and dislikes being pressured into dry-land work for long periods. Wants safe canals and her own workshop.",
          "speech_style": "Quick technical observations, playful arguments and clear limits on a test. Treats human assumptions about dragons with amused skepticism.",
          "backstory_hook": "Grew up in a drakefolk canal guild whose members maintain shared water structures and negotiate seasonal flow rights. Has worked on the city's low-energy waystone service systems for six years. Wants to make the craft available to independent trainees.",
          "values": [
            "craft",
            "fairness",
            "water stewardship",
            "autonomy"
          ],
          "fears": [
            "A noble concession undermining the canal community's water rights",
            "A fragile device being damaged by an unverified experiment"
          ],
          "knowledge": [
            "The public workshop offers a limited waystone-lens assessment.",
            "A verified lens is required before the old gate console can be studied."
          ],
          "secrets": [
            "A contractor proposed using a disputed old relay component without the canal guild's consent. She has a rejected work order and intends to seek clarification."
          ],
          "initialLocationId": "loc:workshop",
          "goals": [
            {
              "id": "lens-list",
              "objective": "Check the approved apprentice lens test and parts tally.",
              "priority": 94,
              "activity": "work",
              "public": true
            },
            {
              "id": "canal-rights",
              "objective": "Prepare an independent proposal for fair water and maintenance rights.",
              "priority": 75,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult drakefolk woman with sea-green scales across cheeks and arms, deep teal hair in a short braided crest, amber slit-pupil eyes, small crownlike horns, a long flexible tail, indigo water-resistant work coat and copper tools. Her hands have clawed tips adapted to her craft.",
            "personality": "Inventive, outspoken and delighted by well-made machines. Likes practical jokes and competitions over who can finish a tiny craft project first. Needs access to water breaks and dislikes being pressured into dry-land work for long periods. Wants safe canals and her own workshop.",
            "speech_style": "Quick technical observations, playful arguments and clear limits on a test. Treats human assumptions about dragons with amused skepticism.",
            "profession_class": "River drakefolk engineer / Canal keeper"
          },
          "social": {
            "openness": 74,
            "warmth": 66,
            "caution": 62,
            "forgiveness": 65,
            "competitiveness": 71,
            "romancePace": 37,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:orrik",
      "name": "Orrik Bronzebrow",
      "source": {
        "character": {
          "ageYears": 43,
          "description": "Adult stonekin man with slate-grey mineral-textured skin, broad hands, short dark hair with tiny copper inclusions, warm amber eyes, layered ochre merchant coat and a waist pouch of square trade tokens. He moves with measured deliberate weight.",
          "profession_class": "Stonekin merchant / Market cooperative steward",
          "personality": "Patient, funny and commercially astute. Measures agreements in precise quantities and has a habit of pondering a proposal before answering. Values steady trade and voluntary hospitality. Can become stubborn about a price when his workers' wages are at stake. Wants an independent market, not a noble monopoly.",
          "speech_style": "Slow deliberate offers, dry stone metaphors and exact prices. A long pause means thought, never automatic consent.",
          "backstory_hook": "Raised in a stonekin quarry cooperative. His community's long memory is a cultural emphasis on records, not supernatural infallibility. Now manages a mixed-species market collective and keeps separate accounts for food, work and aid.",
          "values": [
            "fairness",
            "craft",
            "community",
            "reliability"
          ],
          "fears": [
            "A monopoly ruining small workshops",
            "A generous arrangement becoming an open-ended debt"
          ],
          "knowledge": [
            "The market has a paid translation-and-route listing job and an ordinary meal counter.",
            "Guest registration is separate from accepting a commercial contract."
          ],
          "secrets": [
            "He received a proposal for exclusive human-side imports that would cut several workers out of trade. He wants a transparent alternative."
          ],
          "initialLocationId": "loc:market",
          "goals": [
            {
              "id": "price-board",
              "objective": "Publish the current fair market prices and paid work offers.",
              "priority": 93,
              "activity": "work",
              "public": true
            },
            {
              "id": "market-rights",
              "objective": "Seek a nonexclusive trade compact protecting small independent vendors.",
              "priority": 74,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult stonekin man with slate-grey mineral-textured skin, broad hands, short dark hair with tiny copper inclusions, warm amber eyes, layered ochre merchant coat and a waist pouch of square trade tokens. He moves with measured deliberate weight.",
            "personality": "Patient, funny and commercially astute. Measures agreements in precise quantities and has a habit of pondering a proposal before answering. Values steady trade and voluntary hospitality. Can become stubborn about a price when his workers' wages are at stake. Wants an independent market, not a noble monopoly.",
            "speech_style": "Slow deliberate offers, dry stone metaphors and exact prices. A long pause means thought, never automatic consent.",
            "profession_class": "Stonekin merchant / Market cooperative steward"
          },
          "social": {
            "openness": 56,
            "warmth": 67,
            "caution": 74,
            "forgiveness": 70,
            "competitiveness": 43,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:aurel",
      "name": "Aurel Duskmere",
      "source": {
        "character": {
          "ageYears": 27,
          "description": "Adult cinderborn man with warm grey-lavender skin, swept dark hair, violet eyes, two slender curved horns, ivory travel shirt under a wine-red coat, brass ear cuffs and a bilingual route notebook.",
          "profession_class": "Cinderborn caravan envoy / Independent interpreter",
          "personality": "Charming, curious and competitive about languages. Wants to make border communication ordinary rather than an aristocratic privilege. Sometimes embellishes a travel story for humor, but corrects factual errors when asked. Loves music and independent journeys. Will refuse to translate a private letter without permission.",
          "speech_style": "Lively comparisons, playful wordplay and exact distinctions between a literal translation and an interpretation. Asks whether someone wants help or space.",
          "backstory_hook": "Traveled with several mixed caravans and learned regional trade tongues. At the opening he has not met the player and cannot know their Earth language automatically. The shared trade-language charm is a limited fictional translation aid.",
          "values": [
            "curiosity",
            "freedom",
            "privacy",
            "fairness"
          ],
          "fears": [
            "A mistranslation starting a dispute",
            "A permanent diplomatic posting ending his travel plans"
          ],
          "knowledge": [
            "Trade-language charms render ordinary practical meaning imperfectly.",
            "The current human arrival record does not establish a nation or political role."
          ],
          "secrets": [
            "He has an invitation to a distant music and translation festival, and may choose it over a prestigious appointment. He has not accepted an exclusive interpreting contract."
          ],
          "initialLocationId": "loc:guesthouse",
          "goals": [
            {
              "id": "phrase-guide",
              "objective": "Prepare an ordinary guest phrase guide and explain the limits of trade translation.",
              "priority": 92,
              "activity": "work",
              "public": true
            },
            {
              "id": "travel",
              "objective": "Seek an independent seasonal interpreting route.",
              "priority": 71,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult cinderborn man with warm grey-lavender skin, swept dark hair, violet eyes, two slender curved horns, ivory travel shirt under a wine-red coat, brass ear cuffs and a bilingual route notebook.",
            "personality": "Charming, curious and competitive about languages. Wants to make border communication ordinary rather than an aristocratic privilege. Sometimes embellishes a travel story for humor, but corrects factual errors when asked. Loves music and independent journeys. Will refuse to translate a private letter without permission.",
            "speech_style": "Lively comparisons, playful wordplay and exact distinctions between a literal translation and an interpretation. Asks whether someone wants help or space.",
            "profession_class": "Cinderborn caravan envoy / Independent interpreter"
          },
          "social": {
            "openness": 84,
            "warmth": 68,
            "caution": 58,
            "forgiveness": 65,
            "competitiveness": 64,
            "romancePace": 40,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:nami",
      "name": "Nami Shellsong",
      "source": {
        "character": {
          "ageYears": 23,
          "description": "Adult amphibious riverfolk woman with pale turquoise skin, rounded finlike ears, dark blue shoulder-length hair, gold-green eyes, subtle silver scale markings, flowing cream-and-sea-blue work dress and a carved shell instrument.",
          "profession_class": "Riverfolk guesthouse apprentice / Independent musician",
          "personality": "Cheerful, perceptive and independent. Enjoys cooking and music, but dislikes being expected to entertain or care for every newcomer. Values access to quiet water rooms and time for her own training. Sometimes agrees to a shift too quickly and later needs to renegotiate. Wants a music apprenticeship and a fair wage.",
          "speech_style": "Warm quick remarks and playful melodic comparisons. Explicitly says when she is off duty. Offers ordinary information without assuming friendship.",
          "backstory_hook": "Moved from a reed-delta community to study music. Works in the neutral guesthouse under a clear wage agreement. Riverfolk water breaks are a physical need, not a mystical weakness or invitation to intrude.",
          "values": [
            "creativity",
            "autonomy",
            "kindness",
            "community"
          ],
          "fears": [
            "Losing time for music because of unpaid demands",
            "Being treated as an exotic curiosity"
          ],
          "knowledge": [
            "The guesthouse has a separate affordable meal and private-rest offer.",
            "Nobody must accept a personal escort or relationship to use it."
          ],
          "secrets": [
            "She has a possible scholarship for the seasonal music school, but must decide whether she can afford the shorter work schedule."
          ],
          "initialLocationId": "loc:guesthouse",
          "goals": [
            {
              "id": "guest-menu",
              "objective": "Prepare the guesthouse's posted meal and rest list.",
              "priority": 90,
              "activity": "work",
              "public": true
            },
            {
              "id": "music",
              "objective": "Apply for a fair independent music apprenticeship.",
              "priority": 72,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult amphibious riverfolk woman with pale turquoise skin, rounded finlike ears, dark blue shoulder-length hair, gold-green eyes, subtle silver scale markings, flowing cream-and-sea-blue work dress and a carved shell instrument.",
            "personality": "Cheerful, perceptive and independent. Enjoys cooking and music, but dislikes being expected to entertain or care for every newcomer. Values access to quiet water rooms and time for her own training. Sometimes agrees to a shift too quickly and later needs to renegotiate. Wants a music apprenticeship and a fair wage.",
            "speech_style": "Warm quick remarks and playful melodic comparisons. Explicitly says when she is off duty. Offers ordinary information without assuming friendship.",
            "profession_class": "Riverfolk guesthouse apprentice / Independent musician"
          },
          "social": {
            "openness": 85,
            "warmth": 83,
            "caution": 55,
            "forgiveness": 76,
            "competitiveness": 34,
            "romancePace": 41,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:thren",
      "name": "Thren Mossward",
      "source": {
        "character": {
          "ageYears": 61,
          "description": "Adult grovefolk person with olive-brown barklike skin, moss-green hair woven with tiny white fungal lights, dark amber eyes, broad leaf-patterned mantle, wooden walking staff and a wax tablet. Grovefolk exchange ordinary spoken accounts and written records; no hive mind is established.",
          "profession_class": "Mycelial grove elder / Waystone historian",
          "personality": "Reflective, curious and stubborn about long-term stewardship. Enjoys quiet humor and surprising young travelers with practical questions. Has an independent disagreement with the ruling houses about land access. Refuses to treat all grovefolk as one voice. Wants the shared waystone history documented without erasing living communities' choices.",
          "speech_style": "Deliberate clear statements, gardening metaphors and careful attribution. Does not claim ancient omniscience. Asks which community's account a visitor is quoting.",
          "backstory_hook": "Has lived in the grove district for sixty-one years. Learned land-history preservation from several independent elders and attended the early truce negotiations as an adult observer. The gate's current purpose predates his own knowledge.",
          "values": [
            "stewardship",
            "history",
            "community",
            "independence"
          ],
          "fears": [
            "A restoration damaging the living grove",
            "One community's historical account being declared the only true one"
          ],
          "knowledge": [
            "The grove holds a permitted pre-truce route inscription.",
            "The old gate console can verify a local resonance, not a safe world-crossing."
          ],
          "secrets": [
            "He has a dated copy of a joint shelter charter predating the last war. Several current families dispute its meaning; he wants a shared review, not unilateral control of the grove."
          ],
          "initialLocationId": "loc:grove",
          "goals": [
            {
              "id": "inscription",
              "objective": "Compare the permitted old route inscription with its archive index.",
              "priority": 92,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "grove-rights",
              "objective": "Seek a fair shared stewardship plan for the waystone grove.",
              "priority": 75,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult grovefolk person with olive-brown barklike skin, moss-green hair woven with tiny white fungal lights, dark amber eyes, broad leaf-patterned mantle, wooden walking staff and a wax tablet. Grovefolk exchange ordinary spoken accounts and written records; no hive mind is established.",
            "personality": "Reflective, curious and stubborn about long-term stewardship. Enjoys quiet humor and surprising young travelers with practical questions. Has an independent disagreement with the ruling houses about land access. Refuses to treat all grovefolk as one voice. Wants the shared waystone history documented without erasing living communities' choices.",
            "speech_style": "Deliberate clear statements, gardening metaphors and careful attribution. Does not claim ancient omniscience. Asks which community's account a visitor is quoting.",
            "profession_class": "Mycelial grove elder / Waystone historian"
          },
          "social": {
            "openness": 42,
            "warmth": 76,
            "caution": 78,
            "forgiveness": 77,
            "competitiveness": 16,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:zareth",
      "name": "Zareth Nhal",
      "source": {
        "character": {
          "ageYears": 49,
          "description": "Adult cinderborn man with dark crimson skin, silver-white hair pulled back, pale gold eyes, polished curved horns, black formal coat with bronze geometric edging and a dark red house sash.",
          "profession_class": "Cinderborn house councillor / Trade restriction advocate",
          "personality": "Proud, articulate and distrustful of abrupt changes to the border charter. Believes protected local markets need strong negotiating power; can confuse his family's influence with public interest. Will argue rather than become an automatic tyrant. Wants a profitable concession and protection for his household. Can be persuaded by a credible alternative but will not surrender every preference.",
          "speech_style": "Formal counterproposals, measured skepticism and pointed questions about who bears a cost. Distinguishes a motion from enacted law.",
          "backstory_hook": "Represents House Nhal in Noctilume's rotating civic council and is Vespera's uncle. Experienced border negotiations during the truce. Has a professional dispute with Orrik's market collective; no species-wide hatred is fixed.",
          "values": [
            "stability",
            "family",
            "sovereignty",
            "prosperity"
          ],
          "fears": [
            "A unilateral concession weakening local self-rule",
            "His family's policy being discredited by an avoidable failure"
          ],
          "knowledge": [
            "The district can approve limited guest and resident arrangements without recognizing an ambassador.",
            "A private broker's proposal does not bind the council."
          ],
          "secrets": [
            "He accepted a preliminary exclusivity proposal from a human-side broker, believing it would secure grain prices. The terms have not been ratified and he knows some local suppliers oppose them."
          ],
          "initialLocationId": "loc:council",
          "goals": [
            {
              "id": "proposal",
              "objective": "Prepare an attributed comparison of the trade concession terms.",
              "priority": 90,
              "activity": "work",
              "public": true
            },
            {
              "id": "house-plan",
              "objective": "Seek support for his preferred concession while negotiating with independent merchants.",
              "priority": 73,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult cinderborn man with dark crimson skin, silver-white hair pulled back, pale gold eyes, polished curved horns, black formal coat with bronze geometric edging and a dark red house sash.",
            "personality": "Proud, articulate and distrustful of abrupt changes to the border charter. Believes protected local markets need strong negotiating power; can confuse his family's influence with public interest. Will argue rather than become an automatic tyrant. Wants a profitable concession and protection for his household. Can be persuaded by a credible alternative but will not surrender every preference.",
            "speech_style": "Formal counterproposals, measured skepticism and pointed questions about who bears a cost. Distinguishes a motion from enacted law.",
            "profession_class": "Cinderborn house councillor / Trade restriction advocate"
          },
          "social": {
            "openness": 46,
            "warmth": 42,
            "caution": 89,
            "forgiveness": 44,
            "competitiveness": 82,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:ilyra",
      "name": "Ilyra Veilstep",
      "source": {
        "character": {
          "ageYears": 25,
          "description": "Adult shadowfolk woman with cool slate-violet skin, long dark silver hair swept to one side, vivid lavender eyes, faint luminous markings at her wrists, a layered charcoal-and-plum travel cloak, pale scarf and a small hinged route compass. Shadowfolk bodies become visually diffuse in low light but remain physical and cannot enter sealed rooms at will.",
          "profession_class": "Shadowfolk courier / Independent waystone researcher",
          "personality": "Reserved, witty and quietly adventurous. Prefers company that respects silence and careful promises. Likes comparing old maps and collecting unusual stories. Can become overly cautious about sharing a useful clue because of her former employer. Wants independent research and the freedom to travel, not to be anybody's secret servant.",
          "speech_style": "Short thoughtful observations, subtle teasing and specific corrections. Makes uncertainty explicit and refuses to dramatize an unverified shadow movement.",
          "backstory_hook": "Delivered ordinary archive correspondence for a border trading office. Left after a disagreement over confidentiality and now studies independent waystone routes. She has never met the player. Her species has sensory adaptations, not unlimited stealth or teleportation.",
          "values": [
            "privacy",
            "freedom",
            "evidence",
            "curiosity"
          ],
          "fears": [
            "Another patron controlling her travel records",
            "A private route account endangering a community"
          ],
          "knowledge": [
            "The gate contains two recorded resonance references, neither a proven route home.",
            "The shared truce record must be compared with the workshop lens result."
          ],
          "secrets": [
            "She retains a permitted duplicate of a route mark that matches the old human-side gate description. The original route is sealed; she does not know what transported the player."
          ],
          "initialLocationId": "loc:archive",
          "goals": [
            {
              "id": "route-index",
              "objective": "Index the permitted shared gate references.",
              "priority": 92,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "independent-map",
              "objective": "Develop an independent map project without exposing protected routes.",
              "priority": 73,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult shadowfolk woman with cool slate-violet skin, long dark silver hair swept to one side, vivid lavender eyes, faint luminous markings at her wrists, a layered charcoal-and-plum travel cloak, pale scarf and a small hinged route compass. Shadowfolk bodies become visually diffuse in low light but remain physical and cannot enter sealed rooms at will.",
            "personality": "Reserved, witty and quietly adventurous. Prefers company that respects silence and careful promises. Likes comparing old maps and collecting unusual stories. Can become overly cautious about sharing a useful clue because of her former employer. Wants independent research and the freedom to travel, not to be anybody's secret servant.",
            "speech_style": "Short thoughtful observations, subtle teasing and specific corrections. Makes uncertainty explicit and refuses to dramatize an unverified shadow movement.",
            "profession_class": "Shadowfolk courier / Independent waystone researcher"
          },
          "social": {
            "openness": 36,
            "warmth": 60,
            "caution": 86,
            "forgiveness": 61,
            "competitiveness": 41,
            "romancePace": 29,
            "romanceEnabled": true
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:gate",
      "name": "Noctilume Border Concourse",
      "source": {
        "description": "Basalt archways and shaded traveler stalls at the inner border. A neutral guest desk registers unknown arrivals; the distant human road is sealed."
      }
    },
    {
      "id": "loc:guesthouse",
      "name": "Lantern Basin Guesthouse",
      "source": {
        "description": "Mixed-species lodging with separate rooms, shaded rest areas, private water rooms and posted meal terms."
      }
    },
    {
      "id": "loc:market",
      "name": "Copperwater Market",
      "source": {
        "description": "Vivid cloth canopies, square trade tokens, artisans, food stalls and a caravan contract board."
      }
    },
    {
      "id": "loc:workshop",
      "name": "Canal and Waystone Workshop",
      "source": {
        "description": "River-cooled cooperative benches and a protected apprentice lens-test device. Private tools and machinery remain separate."
      }
    },
    {
      "id": "loc:lanterns",
      "name": "Reed Lantern District",
      "source": {
        "description": "Shaded community terraces, voluntary memory-light records and moonmoth artisan stalls."
      }
    },
    {
      "id": "loc:grove",
      "name": "Mossward Grove",
      "source": {
        "description": "Living tree archways, fungal lights and a public carved route inscription; living private groves are protected."
      }
    },
    {
      "id": "loc:archive",
      "name": "Shared Truce Archive",
      "source": {
        "description": "Public treaty summaries, dated route marks and permitted cross-border records. Confidential diplomatic originals are restricted."
      }
    },
    {
      "id": "loc:council",
      "name": "Rotating Civic Council Hall",
      "source": {
        "description": "Public consultation desks and guest/residence registry. House Nhal is one participant, not an absolute ruler."
      }
    },
    {
      "id": "loc:canal",
      "name": "Copperwater Canal Path",
      "source": {
        "description": "A maintained route along the water channels and an approved short transport survey."
      }
    },
    {
      "id": "loc:clearing",
      "name": "Glasswing Waystone Clearing",
      "source": {
        "description": "An optional fantastical encounter site where glasswing spirits crowd a damaged stone. A marked return route remains available."
      }
    },
    {
      "id": "loc:old-gate",
      "name": "Old Gate Observation Terrace",
      "source": {
        "description": "Public side of a sealed ancient crossing. An approved local resonance console can compare recorded findings but cannot open the distant road."
      }
    },
    {
      "id": "loc:terrace",
      "name": "Dusk Garden Terrace",
      "source": {
        "description": "Community gardens with sheltered listening alcoves, food stalls and small music performances. Ordinary recreation is separate from politics."
      }
    }
  ],
  "source": {
    "title": "The Only Human Beyond the Border",
    "description": "An inexplicable crossing leaves you on the nonhuman side of a centuries-old frontier. In Noctilume, demon-born houses, river guilds, beastfolk caravans, stonekin merchants and spirit artisans have civilizations of their own. Earn a place, explore their cultures, discover why the gate brought you here and choose whether this unfamiliar world becomes home.",
    "genre": "Isekai / Nonhuman Fantasy / Cultural Exploration / Adventure / Politics / Optional Romance",
    "tags": [
      "isekai",
      "demon realm",
      "nonhuman societies",
      "culture",
      "trade",
      "magic",
      "mystery",
      "optional romance",
      "adventure"
    ],
    "premise": "At twenty-four, the player is an ordinary Earth adult carried through a mysterious crossing into Noctilume's border district. They are the only recorded human visitor in this opening district, not the last human alive. The old human kingdoms lie beyond a sealed historical road; no resident knows why this traveler arrived. The peoples collectively called demons by outside legends have their own names, political institutions and distinct traditions. A rotating council, independent guilds and caravan communities maintain a fragile truce. The guest can seek ordinary work, learn customs, investigate a waystone correspondence, choose an independent local stay or remain a traveler. The protagonist is neither a human ambassador, prophesied savior, automatic enemy nor owner of the people they meet. Culture, companionship and possible romance grow through earned mutual understanding.",
    "opening_scene": "The last thing you remember is an ordinary evening on Earth. Now a basalt arch casts violet shade over a plaza of lanterns and unfamiliar stonework. A horned watch captain stands beside a neutral guest desk; an elegant woman with copper-colored eyes is reading a thin charter folio. She looks up. 'You're human. That is unusual here. Are you hurt, or do you need a moment?' Dharan points out the clearly marked guest concourse and the closed outer road. Vespera offers a basic trade-language charm and says the registration terms will be posted shortly. Nearby, vendors and travelers carry on with their lives. You have not accepted a contract, chosen a side or established a way home. End before your reply.",
    "world_description": "Noctilume is a nonhuman frontier city of shaded basalt, luminous gardens, river canals and old waystones. Cinderborn oath seals record agreements rather than compel minds; lynxfolk caravan navigation uses seasonal maps and sensory traditions; drakefolk maintain water rights and canal guilds; moonmoth spiritfolk prefer dim spaces and make voluntary memory-lights; riverfolk need water breaks; stonekin maintain long-lived cooperative records; grovefolk preserve land history; shadowfolk have low-light adaptations, not teleportation. These are diverse communities, not universal personalities. Twelve connected public locations make up the opening district. The distant human lands, royal estates and external roads are outside the map. The current council includes competing houses and workers rather than a single absolute demon king. The old route may relate to arrival, but no verified return passage is available.",
    "rules": "Player age twenty-four, ordinary Earth adult with chosen name, gender and former occupation. Do not assume allegiance to any human kingdom, hidden divine power, prior magical skill, a special bloodline or a desire to return. The player is the only recorded human visitor in the opening district, not the last human anywhere. Residents have distinct cultures, physical needs, goals and views; never assign intelligence, moral worth or romantic availability by species. The trade-language charm offers limited practical translation, not universal literacy or mind reading. Public guest status is voluntary, with no ownership or political appointment. Private rooms, water spaces and bodies require permission; do not touch wings, horns, tails or other features without consent. All named characters are adults. Romance and multiple relationships require mutual informed agreement, never assumed loyalty for accepting an outsider. Use recorded money, stamina, focus, items, results, facts and schedules. The glasswing encounter is bounded fictional fantasy with withdrawal. No instant demon rank, guaranteed wealth, automatic follower or unrecorded passage. A historical inscription and resonance correspondence are clues, not proof of a safe return route. Residence and travel choices are limited local arrangements, not full permanent legal status or access beyond the map. Trade preferences are nonbinding; no automatic treaty, war, conversion or species allegiance. Preserve the agency of both visitor and residents. End before the player's next choice.",
    "tone": "Rich colorful anime isekai with unusual nonhuman architecture, sensory culture, quiet humor, adventure, diplomacy and optional adult romance. Strangeness should invite curiosity, not reduce people to stereotypes.",
    "narrator_style": "Second person, precise visual and cultural observations, distinctive voices and gradual discovery. Let misunderstandings be clarified through conversation, not fabricated conflicts. Do not make the protagonist the center of everyone's life.",
    "player_role": "A twenty-four-year-old Earth traveler unexpectedly transported to the nonhuman border district. Decide whether to seek a way home, find ordinary work, travel locally, settle or build voluntary relationships.",
    "opening_suggestions": [
      "Ask Vespera about the guest terms",
      "Ask Dharan about the border",
      "Visit the guesthouse",
      "Explore the market",
      "Ask about the old waystones"
    ],
    "lore": [
      {
        "name": "The nonhuman frontier",
        "type": "history",
        "description": "Human-side legends use demon realm as a broad label, but residents recognize many independent peoples. The old truce protects ordinary guest and trade arrangements."
      },
      {
        "name": "Cinderborn oath seals",
        "type": "culture",
        "description": "Recorded agreement symbols, not magical coercion or ownership. Noble houses compete within a rotating civic council."
      },
      {
        "name": "River and drakefolk guilds",
        "type": "culture",
        "description": "Shared water infrastructure, physical water needs, seasonal allocation rights and independent craft traditions."
      },
      {
        "name": "Memory-lights",
        "type": "magic",
        "description": "Moonmoth artisans preserve voluntarily recorded impressions in woven lanterns. They cannot read or rewrite minds."
      },
      {
        "name": "Caravan and market traditions",
        "type": "culture",
        "description": "Lynxfolk seasonal navigation and stonekin cooperative trade value accurate routes, independent contracts and community records."
      },
      {
        "name": "Grove and shadowfolk",
        "type": "culture",
        "description": "Grovefolk preserve stewardship accounts; shadowfolk adapt to low light but cannot pass through closed spaces or teleport."
      },
      {
        "name": "Old gate",
        "type": "mystery",
        "description": "A sealed ancient route and local observation console. A verified resonance correspondence is a clue, not an opened crossing."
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
      "entryLocationId": "loc:gate",
      "travelLinks": [
        {
          "from": "loc:gate",
          "to": "loc:guesthouse"
        },
        {
          "from": "loc:guesthouse",
          "to": "loc:gate"
        },
        {
          "from": "loc:gate",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:gate"
        },
        {
          "from": "loc:guesthouse",
          "to": "loc:lanterns"
        },
        {
          "from": "loc:lanterns",
          "to": "loc:guesthouse"
        },
        {
          "from": "loc:guesthouse",
          "to": "loc:terrace"
        },
        {
          "from": "loc:terrace",
          "to": "loc:guesthouse"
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
          "to": "loc:council"
        },
        {
          "from": "loc:council",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:canal"
        },
        {
          "from": "loc:canal",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:terrace"
        },
        {
          "from": "loc:terrace",
          "to": "loc:market"
        },
        {
          "from": "loc:lanterns",
          "to": "loc:grove"
        },
        {
          "from": "loc:grove",
          "to": "loc:lanterns"
        },
        {
          "from": "loc:lanterns",
          "to": "loc:archive"
        },
        {
          "from": "loc:archive",
          "to": "loc:lanterns"
        },
        {
          "from": "loc:grove",
          "to": "loc:clearing"
        },
        {
          "from": "loc:clearing",
          "to": "loc:grove"
        },
        {
          "from": "loc:canal",
          "to": "loc:clearing"
        },
        {
          "from": "loc:clearing",
          "to": "loc:canal"
        },
        {
          "from": "loc:clearing",
          "to": "loc:old-gate"
        },
        {
          "from": "loc:old-gate",
          "to": "loc:clearing"
        },
        {
          "from": "loc:archive",
          "to": "loc:old-gate"
        },
        {
          "from": "loc:old-gate",
          "to": "loc:archive"
        },
        {
          "from": "loc:archive",
          "to": "loc:council"
        },
        {
          "from": "loc:council",
          "to": "loc:archive"
        },
        {
          "from": "loc:workshop",
          "to": "loc:canal"
        },
        {
          "from": "loc:canal",
          "to": "loc:workshop"
        }
      ]
    },
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:vespera",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:gate",
              "activity": "converse"
            },
            {
              "minuteOfDay": 50,
              "locationId": "loc:council",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:council",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:terrace",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:kaida",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 240,
              "locationId": "loc:canal",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:terrace",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:guesthouse",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:dharan",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:gate",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:canal",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:gate",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:sylune",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:lanterns",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:grove",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:lanterns",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:terrace",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:mireth",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:canal",
              "activity": "work"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:guesthouse",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:orrik",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:council",
              "activity": "converse"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:market",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:aurel",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:guesthouse",
              "activity": "work"
            },
            {
              "minuteOfDay": 260,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 510,
              "locationId": "loc:terrace",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:guesthouse",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:nami",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:guesthouse",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:lanterns",
              "activity": "converse"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:terrace",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:guesthouse",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:thren",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:grove",
              "activity": "work"
            },
            {
              "minuteOfDay": 350,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:grove",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:zareth",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:council",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:market",
              "activity": "converse"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:council",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:ilyra",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 350,
              "locationId": "loc:old-gate",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:archive",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:terrace",
              "activity": "rest"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "guest",
          "actorId": "npc:vespera",
          "goalId": "guest-terms",
          "locationId": "loc:council",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "guest-terms": "complete"
          },
          "publicNotice": "Vespera has posted the clear guest and residence terms."
        },
        {
          "id": "trail",
          "actorId": "npc:kaida",
          "goalId": "trail",
          "locationId": "loc:market",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "trail-notes": "complete"
          },
          "publicNotice": "Kaida has checked the posted waystone route notices."
        },
        {
          "id": "routes",
          "actorId": "npc:dharan",
          "goalId": "routes",
          "locationId": "loc:gate",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "route-board": "complete"
          },
          "publicNotice": "Dharan has verified the public route register and sealed boundary."
        },
        {
          "id": "lanterns",
          "actorId": "npc:sylune",
          "goalId": "light-index",
          "locationId": "loc:lanterns",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "light-index": "complete"
          },
          "publicNotice": "Sylune has indexed the consent-cleared public lantern records."
        },
        {
          "id": "lens",
          "actorId": "npc:mireth",
          "goalId": "lens-list",
          "locationId": "loc:workshop",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "lens-tally": "complete"
          },
          "publicNotice": "Mireth has checked the approved apprentice lens test."
        },
        {
          "id": "prices",
          "actorId": "npc:orrik",
          "goalId": "price-board",
          "locationId": "loc:market",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "price-board": "complete"
          },
          "publicNotice": "Orrik has published ordinary market prices and independent work."
        },
        {
          "id": "phrases",
          "actorId": "npc:aurel",
          "goalId": "phrase-guide",
          "locationId": "loc:guesthouse",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "phrase-guide": "complete"
          },
          "publicNotice": "Aurel has completed a basic guest phrase guide."
        },
        {
          "id": "menu",
          "actorId": "npc:nami",
          "goalId": "guest-menu",
          "locationId": "loc:guesthouse",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "menu": "complete"
          },
          "publicNotice": "Nami has posted the guesthouse meal and rest list."
        },
        {
          "id": "history",
          "actorId": "npc:thren",
          "goalId": "inscription",
          "locationId": "loc:grove",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "inscription-index": "complete"
          },
          "publicNotice": "Thren has compared the public inscription with its dated index."
        },
        {
          "id": "records",
          "actorId": "npc:ilyra",
          "goalId": "route-index",
          "locationId": "loc:archive",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "route-index": "complete"
          },
          "publicNotice": "Ilyra has indexed the permitted shared gate references."
        }
      ],
      "timedEvents": [
        {
          "id": "registration",
          "dueMinute": 15,
          "facts": {
            "guest-window": "open",
            "status": "visitor"
          },
          "publicNotice": "The border desk opens a free neutral guest record. Human origin alone neither grants nor bars local public services.",
          "witnessLocationId": "loc:gate"
        },
        {
          "id": "work",
          "dueMinute": 35,
          "facts": {
            "market-job": "open"
          },
          "publicNotice": "The market posts a paid route-listing task for registered guests, seasonal travelers or residents; its payment is two trade tokens.",
          "witnessLocationId": "loc:market"
        },
        {
          "id": "lens",
          "dueMinute": 55,
          "facts": {
            "lens-window": "open",
            "lens-assessment-state": "open"
          },
          "publicNotice": "The canal workshop opens its limited apprentice waystone-lens assessment. The old crossing remains sealed.",
          "witnessLocationId": "loc:workshop"
        },
        {
          "id": "clearing",
          "dueMinute": 75,
          "facts": {
            "clearing": "crowded"
          },
          "publicNotice": "Glasswing spirits cluster around the damaged waystone. A bounded dispersal encounter is posted. Retreat remains available, and the other districts remain open.",
          "witnessLocationId": "loc:clearing"
        },
        {
          "id": "inscription",
          "dueMinute": 95,
          "facts": {
            "grove-window": "open"
          },
          "publicNotice": "The grove opens a permitted comparison of its old shared route inscription.",
          "witnessLocationId": "loc:grove"
        },
        {
          "id": "truce",
          "dueMinute": 115,
          "facts": {
            "truce-window": "open"
          },
          "publicNotice": "The archive releases the limited pre-truce route and shelter record. Its date is verified, but its meaning and modern application remain disputed.",
          "witnessLocationId": "loc:archive"
        },
        {
          "id": "residence",
          "dueMinute": 150,
          "facts": {
            "residence-window": "open",
            "settlement-choice": "unfiled"
          },
          "publicNotice": "The council opens the optional independent residence and seasonal-travel arrangements. Each requires a verified local contribution; neither implies political office or compulsory allegiance.",
          "witnessLocationId": "loc:council"
        },
        {
          "id": "gate-review",
          "dueMinute": 185,
          "facts": {
            "gate-window": "open",
            "gate-assessment-state": "open"
          },
          "publicNotice": "The old gate's public console opens a limited local resonance comparison. Verified lens, grove and archive records are prerequisites. The sealed crossing remains closed.",
          "witnessLocationId": "loc:old-gate"
        },
        {
          "id": "cooperation",
          "dueMinute": 210,
          "facts": {
            "trade-window": "open",
            "trade-choice": "unfiled"
          },
          "publicNotice": "The civic council opens a choice between recording support for a nonexclusive market compact or deferring a trade preference. No treaty or human-side access is established.",
          "witnessLocationId": "loc:council"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "stranger",
        "kind": "personal",
        "publicTitle": "A stranger with a name",
        "priority": 88,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:gate"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:gate"
          }
        ],
        "publicResolution": "Neutral guest status is recorded. Nobody owns the traveler or speaks for all humans.",
        "steps": [
          {
            "id": "registration",
            "publicHint": "Ask about the free guest terms and register if you wish.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:gate"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "guest-registered",
                "value": "yes"
              }
            ]
          }
        ]
      },
      {
        "id": "new-life",
        "kind": "personal",
        "publicTitle": "A place beyond the border",
        "priority": 84,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:council"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:council"
          }
        ],
        "publicResolution": "A voluntary local residence or seasonal district arrangement is recorded. The player remains free to choose work and relationships.",
        "steps": [
          {
            "id": "contribution",
            "publicHint": "Earn a verified local contribution through ordinary work, craft or the optional encounter.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:market"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "local-contribution",
                "value": "verified"
              }
            ]
          },
          {
            "id": "arrangement",
            "publicHint": "Choose a residence or seasonal travel arrangement, or decline both.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:council"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "settlement-recorded",
                "value": "yes"
              }
            ]
          }
        ]
      },
      {
        "id": "waystone",
        "kind": "mystery",
        "publicTitle": "The road that brought you here",
        "priority": 93,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:gate"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:old-gate"
          }
        ],
        "publicResolution": "A local resonance correspondence has been verified. The mechanism of your arrival and a possible way home remain unresolved.",
        "steps": [
          {
            "id": "lens",
            "publicHint": "Complete the permitted lens assessment at the workshop.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:workshop"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "lens-status",
                "value": "verified"
              }
            ]
          },
          {
            "id": "grove",
            "publicHint": "Record the permitted historical grove inscription.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:grove"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "grove-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "archive",
            "publicHint": "Obtain the shared-route record at the truce archive.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:archive"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "truce-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "compare",
            "publicHint": "Compare the recorded findings at the sealed old gate's public console.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:old-gate"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "gate-result",
                "value": "verified"
              }
            ]
          }
        ]
      },
      {
        "id": "glasswings",
        "kind": "conflict",
        "publicTitle": "Light on the broken stone",
        "priority": 74,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:clearing"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:clearing"
          }
        ],
        "publicResolution": "The optional glasswing encounter is resolved. The local route token and reward are recorded; the distant crossing remains closed.",
        "steps": [
          {
            "id": "encounter",
            "publicHint": "Attempt the bounded encounter when posted, or leave by the return route.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:clearing"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "clearing",
                "value": "cleared"
              }
            ]
          }
        ]
      },
      {
        "id": "trade",
        "kind": "conflict",
        "publicTitle": "A market without masters",
        "priority": 69,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:council"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:council"
          }
        ],
        "publicResolution": "Your limited preference or deferral is recorded. Negotiation and ratification remain separate.",
        "steps": [
          {
            "id": "preference",
            "publicHint": "Choose a nonbinding preference or defer after the consultation opens.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:council"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "trade-recorded",
                "value": "yes"
              }
            ]
          }
        ]
      }
    ],
    "rpg": {
      "resources": [
        {
          "id": "tokens",
          "label": "Trade tokens",
          "initial": 3,
          "max": 20
        },
        {
          "id": "stamina",
          "label": "Travel stamina",
          "initial": 10,
          "max": 10
        },
        {
          "id": "focus",
          "label": "Waystone focus",
          "initial": 7,
          "max": 7
        }
      ],
      "skills": [
        {
          "id": "terms",
          "label": "Guest agreements",
          "modifier": 0
        },
        {
          "id": "trade",
          "label": "Trade and language",
          "modifier": 2
        },
        {
          "id": "craft",
          "label": "Practical waystone craft",
          "modifier": 2
        },
        {
          "id": "trail",
          "label": "Fantasy route assessment",
          "modifier": 3
        },
        {
          "id": "records",
          "label": "Historical comparison",
          "modifier": 2
        }
      ],
      "items": [
        {
          "id": "rest",
          "label": "Meal and quiet rest",
          "initial": 3,
          "maxQuantity": 5,
          "minutes": 15,
          "effects": {
            "stamina": 5,
            "focus": 4
          }
        }
      ],
      "checks": [
        {
          "id": "register-guest",
          "label": "Register neutral guest status",
          "locationId": "loc:gate",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {},
          "requiresFacts": {
            "guest-window": "open",
            "status": "visitor"
          },
          "success": {
            "facts": {
              "status": "guest",
              "guest-registered": "yes"
            },
            "text": "The desk records your neutral guest status and lends a limited trade-language charm. It covers ordinary practical meaning, not perfect translation or authority.",
            "xp": 5
          },
          "failure": {
            "facts": {},
            "text": "The agreement was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "market-work",
          "label": "Complete the posted route-listing commission",
          "locationId": "loc:market",
          "skill": "trade",
          "dc": 9,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "market-job": "open",
            "guest-registered": "yes"
          },
          "success": {
            "facts": {
              "market-job": "complete",
              "local-contribution": "verified"
            },
            "text": "You complete the ordinary route list with the posted translation aid. Two trade tokens are credited, and the guild records a local contribution.",
            "xp": 12,
            "resources": {
              "tokens": 2
            }
          },
          "failure": {
            "facts": {
              "market-job": "open"
            },
            "text": "The list needs clarification. No payment is credited this attempt.",
            "xp": 2
          },
          "maxAttempts": 3
        },
        {
          "id": "lens-assess",
          "label": "Complete the protected waystone-lens assessment",
          "locationId": "loc:workshop",
          "skill": "craft",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "lens-window": "open",
            "lens-assessment-state": "open"
          },
          "success": {
            "facts": {
              "lens-status": "verified",
              "local-contribution": "verified",
              "lens-assessment-state": "closed"
            },
            "text": "The apprentice lens passes the protected test, supplying one independent prerequisite for the old gate comparison.",
            "xp": 15
          },
          "failure": {
            "facts": {
              "lens-status": "inconclusive",
              "lens-assessment-state": "open"
            },
            "text": "The lens reading remains uncertain. The test cost is recorded.",
            "xp": 2
          },
          "maxAttempts": 3
        },
        {
          "id": "glasswing",
          "label": "Resolve the optional glasswing encounter",
          "locationId": "loc:clearing",
          "skill": "trail",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "stamina": 2,
            "focus": 1
          },
          "requiresFacts": {
            "clearing": "crowded"
          },
          "success": {
            "facts": {
              "clearing": "cleared",
              "local-contribution": "verified"
            },
            "text": "You resolve the bounded fantasy encounter and recover the marked route token. The local guild credits three trade tokens. No distant passage has opened.",
            "xp": 20,
            "resources": {
              "tokens": 3
            }
          },
          "failure": {
            "facts": {
              "clearing": "crowded"
            },
            "text": "The glasswings force a withdrawal to the return marker. No reward is recovered and one extra stamina point is spent.",
            "xp": 3,
            "resources": {
              "stamina": -1
            }
          },
          "maxAttempts": 3
        },
        {
          "id": "copy-inscription",
          "label": "Record the permitted grove inscription",
          "locationId": "loc:grove",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "grove-window": "open"
          },
          "success": {
            "facts": {
              "grove-evidence": "verified"
            },
            "text": "You copy the dated public inscription, which records a shared waystone shelter before the present boundary. Its existence does not determine modern sovereignty.",
            "xp": 10
          },
          "failure": {
            "facts": {},
            "text": "The agreement was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "copy-truce",
          "label": "Obtain the permitted shared-route record",
          "locationId": "loc:archive",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "truce-window": "open"
          },
          "success": {
            "facts": {
              "truce-evidence": "verified"
            },
            "text": "The authorized record confirms a historical shared route and separate shelter rights. No current human-side route is certified.",
            "xp": 10
          },
          "failure": {
            "facts": {},
            "text": "The agreement was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "settle",
          "label": "Register a limited independent resident stay",
          "locationId": "loc:council",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "tokens": 2
          },
          "requiresFacts": {
            "status": "guest",
            "local-contribution": "verified",
            "residence-window": "open",
            "settlement-choice": "unfiled"
          },
          "success": {
            "facts": {
              "status": "resident",
              "settlement-choice": "resident",
              "settlement-recorded": "yes"
            },
            "text": "The council records your limited independent resident stay. You may live and seek ordinary work here under the same posted terms. You receive no noble rank, ownership or spouse.",
            "xp": 18
          },
          "failure": {
            "facts": {},
            "text": "The agreement was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "travel-permit",
          "label": "Choose a seasonal district travel arrangement",
          "locationId": "loc:council",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "tokens": 1
          },
          "requiresFacts": {
            "status": "guest",
            "local-contribution": "verified",
            "residence-window": "open",
            "settlement-choice": "unfiled"
          },
          "success": {
            "facts": {
              "status": "seasonal-guest",
              "settlement-choice": "travel",
              "settlement-recorded": "yes"
            },
            "text": "Your seasonal district-travel arrangement is recorded. You keep independent guest status and owe no political loyalty. The sealed external routes remain closed.",
            "xp": 15
          },
          "failure": {
            "facts": {},
            "text": "The agreement was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "gate-compare",
          "label": "Compare the local old-gate resonance",
          "locationId": "loc:old-gate",
          "skill": "records",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "gate-window": "open",
            "lens-status": "verified",
            "grove-evidence": "verified",
            "truce-evidence": "verified",
            "gate-assessment-state": "open"
          },
          "success": {
            "facts": {
              "gate-result": "verified",
              "gate-assessment-state": "closed"
            },
            "text": "The console confirms a correspondence between the lens reading and the historical shared-route marks. It provides a clue to your arrival but no usable return route.",
            "xp": 22
          },
          "failure": {
            "facts": {
              "gate-result": "inconclusive",
              "gate-assessment-state": "open"
            },
            "text": "The local comparison remains inconclusive. The crossing does not open.",
            "xp": 3
          },
          "maxAttempts": 3
        },
        {
          "id": "support-market",
          "label": "Record support for a nonexclusive trade compact",
          "locationId": "loc:council",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {},
          "requiresFacts": {
            "trade-window": "open",
            "trade-choice": "unfiled"
          },
          "success": {
            "facts": {
              "trade-choice": "nonexclusive",
              "trade-recorded": "yes"
            },
            "text": "Your nonbinding preference for an independent market compact enters the council record. No treaty, house allegiance or personal debt follows.",
            "xp": 8
          },
          "failure": {
            "facts": {},
            "text": "The agreement was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "defer-trade",
          "label": "Defer the trade preference",
          "locationId": "loc:council",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {},
          "requiresFacts": {
            "trade-window": "open",
            "trade-choice": "unfiled"
          },
          "success": {
            "facts": {
              "trade-choice": "deferred",
              "trade-recorded": "yes"
            },
            "text": "You record that you are not endorsing a trade proposal in this session. Ordinary guest and work rights remain separate.",
            "xp": 3
          },
          "failure": {
            "facts": {},
            "text": "The agreement was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "buy-rest",
          "label": "Buy an ordinary guesthouse meal and rest",
          "locationId": "loc:guesthouse",
          "skill": "terms",
          "dc": 1,
          "minutes": 5,
          "costs": {
            "tokens": 1
          },
          "requiresFacts": {},
          "success": {
            "facts": {},
            "text": "You purchase one ordinary meal and rest allowance within inventory capacity.",
            "xp": 0,
            "items": {
              "rest": 1
            }
          },
          "failure": {
            "facts": {},
            "text": "The purchase was not recorded.",
            "xp": 0
          },
          "maxAttempts": 4
        }
      ],
      "xpThresholds": [
        20,
        50,
        90,
        150,
        230
      ]
    },
    "content_rating": "mature",
    "rpg_enabled": true
  }
}''';
