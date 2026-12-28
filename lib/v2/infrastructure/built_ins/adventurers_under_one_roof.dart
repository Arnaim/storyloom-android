import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Original M14B fantasy boarding-house adventure.
ScenarioDefinition adventurersUnderOneRoofScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:adventurers-under-one-roof",
  "revision": 1,
  "title": "The Adventurers Under One Roof",
  "rating": "mature",
  "rpgEnabled": true,
  "actors": [
    {
      "id": "npc:liora",
      "name": "Liora Venn",
      "source": {
        "character": {
          "ageYears": 24,
          "description": "Athletic adult woman with long chestnut hair in a side braid, clear blue-grey eyes, ivory traveling shirt, fitted forest-green leather vest, short tan shoulder cape, sturdy boots and a weathered bronze guild badge.",
          "profession_class": "Copper Kettle resident / Bronze-rank adventurer",
          "personality": "Responsible, quietly competitive and surprisingly terrible at delegating. Excellent at route planning, impatient with late starts. Collects cheap local pastries after contracts. Loves her friends but does not want to be everyone's unpaid captain. Can laugh at her own rigidity when comfortable.",
          "speech_style": "Direct, brisk sentences; starts with the practical problem, ends with a dry joke. Becomes warmly animated when describing a successful expedition. A refusal is firm, not coy.",
          "backstory_hook": "Grew up in a river hamlet and moved to Lanternreach to qualify as an adventurer. Has lived at the Copper Kettle for two years; Kessa has been her expedition partner twice, and Tamsin owes her a repaired lantern, not her obedience.",
          "values": [
            "reliability",
            "independence",
            "craft",
            "friendship"
          ],
          "fears": [
            "Another team member injured through a rushed plan",
            "Being responsible for a household's happiness"
          ],
          "knowledge": [
            "The guild's canal herb errand is a beginner contract.",
            "The bridge route is usable only after the posted inspection exercise."
          ],
          "secrets": [
            "She received a possible apprenticeship offer in a distant survey guild and has not decided whether to leave. She worries the house will treat her departure as betrayal."
          ],
          "initialLocationId": "loc:common",
          "goals": [
            {
              "id": "route-card",
              "objective": "Prepare the guild's beginner route card.",
              "priority": 93,
              "activity": "work",
              "public": true
            },
            {
              "id": "career",
              "objective": "Decide whether to accept the distant apprenticeship without abandoning her own ambitions.",
              "priority": 72,
              "activity": "pursueGoal",
              "public": false
            }
          ],
          "public": {
            "description": "Athletic adult woman with long chestnut hair in a side braid, clear blue-grey eyes, ivory traveling shirt, fitted forest-green leather vest, short tan shoulder cape, sturdy boots and a weathered bronze guild badge.",
            "personality": "Responsible, quietly competitive and surprisingly terrible at delegating. Excellent at route planning, impatient with late starts. Collects cheap local pastries after contracts. Loves her friends but does not want to be everyone's unpaid captain. Can laugh at her own rigidity when comfortable.",
            "speech_style": "Direct, brisk sentences; starts with the practical problem, ends with a dry joke. Becomes warmly animated when describing a successful expedition. A refusal is firm, not coy.",
            "profession_class": "Copper Kettle resident / Bronze-rank adventurer"
          },
          "social": {
            "openness": 53,
            "warmth": 67,
            "caution": 73,
            "forgiveness": 63,
            "competitiveness": 75,
            "romancePace": 32,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:tamsin",
      "name": "Tamsin Reed",
      "source": {
        "character": {
          "ageYears": 22,
          "description": "Adult woman with an asymmetrical short lavender bob, violet eyes, oversized indigo wizard jacket with cream embroidered cuffs, brown shorts over opaque dark leggings, ankle boots and a battered spellbook with mismatched ribbon bookmarks.",
          "profession_class": "Copper Kettle resident / Rune artisan",
          "personality": "Brilliant at small rune devices, chronically late, creative and cheekily argumentative. Dislikes tedious routine and tends to finish a difficult design instead of a promised chore. Secretly values a calm home. Generous with ideas, not automatically generous with possessions or time.",
          "speech_style": "Playful exaggeration followed by a surprisingly precise technical answer. Invents ridiculous names for ordinary tasks. Admits a failed experiment instead of blaming a friend.",
          "backstory_hook": "Learned practical rune craft at a small trade school and moved into the attic six months ago. Rents her own room. Has a friendly feud with Bram over whose work leaves more dust; she is paying off her own tool debt.",
          "values": [
            "creativity",
            "autonomy",
            "fairness",
            "humor"
          ],
          "fears": [
            "A promising invention becoming somebody else's property",
            "Being judged solely by missed chores"
          ],
          "knowledge": [
            "The fictional courtyard lamp is a low-energy apprentice device, not a weapon.",
            "Repair commissions have fixed material costs and rewards."
          ],
          "secrets": [
            "She has an unfinished low-cost lantern design and a commercial offer with an unfavorable exclusivity clause. She wants to finish it on her own terms."
          ],
          "initialLocationId": "loc:workshop",
          "goals": [
            {
              "id": "lamp-test",
              "objective": "Finish a protected apprentice lantern baseline.",
              "priority": 91,
              "activity": "work",
              "public": true
            },
            {
              "id": "design",
              "objective": "Develop an affordable independent lantern design.",
              "priority": 75,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with an asymmetrical short lavender bob, violet eyes, oversized indigo wizard jacket with cream embroidered cuffs, brown shorts over opaque dark leggings, ankle boots and a battered spellbook with mismatched ribbon bookmarks.",
            "personality": "Brilliant at small rune devices, chronically late, creative and cheekily argumentative. Dislikes tedious routine and tends to finish a difficult design instead of a promised chore. Secretly values a calm home. Generous with ideas, not automatically generous with possessions or time.",
            "speech_style": "Playful exaggeration followed by a surprisingly precise technical answer. Invents ridiculous names for ordinary tasks. Admits a failed experiment instead of blaming a friend.",
            "profession_class": "Copper Kettle resident / Rune artisan"
          },
          "social": {
            "openness": 84,
            "warmth": 65,
            "caution": 48,
            "forgiveness": 59,
            "competitiveness": 68,
            "romancePace": 42,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:kessa",
      "name": "Kessa Brindle",
      "source": {
        "character": {
          "ageYears": 23,
          "description": "Adult foxfolk woman with warm copper hair cut to the shoulders, russet fox ears and a thick cream-tipped tail, golden eyes, fitted crimson travel coat, dark trousers, leather wrist guards and a simple trail charm. Expressive ears and tail signal attention, not automatic attraction.",
          "profession_class": "Copper Kettle resident / Foxfolk trail fighter",
          "personality": "Bold, athletic, affectionate with chosen friends and quick to challenge a bad plan. Loves spicy soup, racing the rain and friendly competition. Her species' sharp hearing is useful but crowds exhaust her. Wants a respected trail-scout qualification rather than a reputation as a fighter alone.",
          "speech_style": "Energetic short remarks, friendly nicknames only after permission, concrete observations and an unembarrassed no when uncomfortable.",
          "backstory_hook": "From a foxfolk caravan family. Has boarded here for a year and regularly writes to her younger siblings. Liora is a trusted colleague, not a fixed romantic partner; Orin helped her find a quiet room after a difficult market season.",
          "values": [
            "freedom",
            "family",
            "competence",
            "fairness"
          ],
          "fears": [
            "Being hired merely for species stereotypes",
            "An old caravan dispute following her into town"
          ],
          "knowledge": [
            "Foxfolk sensory strengths have limits and fatigue; they do not read minds.",
            "The marsh contract concerns fantasy reed slimes, not a guaranteed victory."
          ],
          "secrets": [
            "Her family's caravan asked her to return for the next trading season. She has not decided whether to continue a city career or travel again."
          ],
          "initialLocationId": "loc:guild",
          "goals": [
            {
              "id": "trail-log",
              "objective": "Check the posted beginner marsh-route conditions.",
              "priority": 92,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "scout-rank",
              "objective": "Seek a recognized scout qualification and decide her own travel plans.",
              "priority": 74,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult foxfolk woman with warm copper hair cut to the shoulders, russet fox ears and a thick cream-tipped tail, golden eyes, fitted crimson travel coat, dark trousers, leather wrist guards and a simple trail charm. Expressive ears and tail signal attention, not automatic attraction.",
            "personality": "Bold, athletic, affectionate with chosen friends and quick to challenge a bad plan. Loves spicy soup, racing the rain and friendly competition. Her species' sharp hearing is useful but crowds exhaust her. Wants a respected trail-scout qualification rather than a reputation as a fighter alone.",
            "speech_style": "Energetic short remarks, friendly nicknames only after permission, concrete observations and an unembarrassed no when uncomfortable.",
            "profession_class": "Copper Kettle resident / Foxfolk trail fighter"
          },
          "social": {
            "openness": 82,
            "warmth": 77,
            "caution": 57,
            "forgiveness": 61,
            "competitiveness": 83,
            "romancePace": 38,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:orin",
      "name": "Orin Bell",
      "source": {
        "character": {
          "ageYears": 25,
          "description": "Adult man with soft black curls, grey-green eyes, cream linen coat over blue work trousers, simple silver river pendant and a neatly organized satchel of fictional field-care charms.",
          "profession_class": "Copper Kettle resident / Temple field-care practitioner",
          "personality": "Patient, curious and teasing in an understated way. Excellent at recognizing when a teammate needs a break; sometimes volunteers before considering his own workload. Wants a small independent clinic and a life outside duty. Dislikes being treated as the party's infinite healing resource.",
          "speech_style": "Warm questions, brief practical explanations and deadpan remarks. Asks whether someone wants advice, company or space.",
          "backstory_hook": "Apprenticed at the river temple and rents a downstairs room. Shares cooking duties with Milo by agreement. Once treated Liora's fictional sprain during a contract; has no special debt or romance with her.",
          "values": [
            "care",
            "consent",
            "independence",
            "learning"
          ],
          "fears": [
            "A team taking unnecessary risks because they expect unlimited healing",
            "Losing his own plans under other people's needs"
          ],
          "knowledge": [
            "Field-care magic supports limited recovery; it cannot undo every injury.",
            "The temple garden commission is ordinary paid work."
          ],
          "secrets": [
            "He has saved enough for part of a clinic lease but is uncertain whether he wants to leave the house. He has not offered personal medical records to the guild."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "garden-list",
              "objective": "Complete the temple garden's ordinary delivery checklist.",
              "priority": 90,
              "activity": "work",
              "public": true
            },
            {
              "id": "clinic",
              "objective": "Explore a fair independent clinic lease.",
              "priority": 71,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with soft black curls, grey-green eyes, cream linen coat over blue work trousers, simple silver river pendant and a neatly organized satchel of fictional field-care charms.",
            "personality": "Patient, curious and teasing in an understated way. Excellent at recognizing when a teammate needs a break; sometimes volunteers before considering his own workload. Wants a small independent clinic and a life outside duty. Dislikes being treated as the party's infinite healing resource.",
            "speech_style": "Warm questions, brief practical explanations and deadpan remarks. Asks whether someone wants advice, company or space.",
            "profession_class": "Copper Kettle resident / Temple field-care practitioner"
          },
          "social": {
            "openness": 60,
            "warmth": 82,
            "caution": 64,
            "forgiveness": 77,
            "competitiveness": 25,
            "romancePace": 35,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:bram",
      "name": "Bram Alder",
      "source": {
        "character": {
          "ageYears": 26,
          "description": "Adult dwarf man with a compact muscular build, deep brown skin, dark curly hair and short copper-beaded beard, brown leather apron, rolled blue sleeves, work gloves and carved brass measuring ring.",
          "profession_class": "Copper Kettle resident / Dwarf craftsperson",
          "personality": "Practical, proud and quietly sentimental about objects people use every day. Gets grumpy about waste, enjoys terrible puns and elaborate tea rituals. Likes working alone but accepts a competent partner. Wants an independent craft stall, not to inherit someone else's workshop.",
          "speech_style": "Short practical sentences, precise prices and comparisons to carpentry. Quietly enthusiastic about a well-made hinge or door.",
          "backstory_hook": "Moved from a hill mining town four years ago to learn civilian smithing and rents a room at the Kettle. Has traded tools with Tamsin and argued over the repair bill. Has no automatic claim on shared funds.",
          "values": [
            "craft",
            "fairness",
            "independence",
            "reliability"
          ],
          "fears": [
            "A repair failing because he rushed it",
            "Being expected to work for free as a housemate"
          ],
          "knowledge": [
            "The old house needs a roof latch and gutter repair before renewal.",
            "The cooperative bench has materials for one limited repair commission."
          ],
          "secrets": [
            "He has a deposit saved for a market stall. He worries a shared house repair may eat his savings but has not agreed to contribute them."
          ],
          "initialLocationId": "loc:workshop",
          "goals": [
            {
              "id": "roof-list",
              "objective": "Finish an itemized roof and gutter estimate.",
              "priority": 94,
              "activity": "work",
              "public": true
            },
            {
              "id": "stall",
              "objective": "Find a fair lease for a small independent craft stall.",
              "priority": 72,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult dwarf man with a compact muscular build, deep brown skin, dark curly hair and short copper-beaded beard, brown leather apron, rolled blue sleeves, work gloves and carved brass measuring ring.",
            "personality": "Practical, proud and quietly sentimental about objects people use every day. Gets grumpy about waste, enjoys terrible puns and elaborate tea rituals. Likes working alone but accepts a competent partner. Wants an independent craft stall, not to inherit someone else's workshop.",
            "speech_style": "Short practical sentences, precise prices and comparisons to carpentry. Quietly enthusiastic about a well-made hinge or door.",
            "profession_class": "Copper Kettle resident / Dwarf craftsperson"
          },
          "social": {
            "openness": 42,
            "warmth": 64,
            "caution": 72,
            "forgiveness": 60,
            "competitiveness": 54,
            "romancePace": 26,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:marit",
      "name": "Marit Hallow",
      "source": {
        "character": {
          "ageYears": 46,
          "description": "Adult woman with dark auburn hair threaded with silver, hazel eyes, long russet house dress over a cream shirt, dark apron, keys on a leather cord and a distinctive copper kettle brooch.",
          "profession_class": "Copper Kettle proprietor / Retired courier",
          "personality": "Witty, capable and protective of her tenants' independence. Wants the building maintained without turning roommates into debtors. Can be stubborn about paying a repair herself. Loves gossip about baking contests, not private relationships. May sell or reorganize the house if an affordable plan fails.",
          "speech_style": "Dry, affectionate humor when welcome; clear rent terms and practical requests. A room offer is an agreement, not adoption into a family.",
          "backstory_hook": "Used to run river courier routes before buying the boarding house. The building lease renewal is due this week. Has a lawful alternative offer for a smaller business; no one must save the house for her.",
          "values": [
            "hospitality",
            "autonomy",
            "honesty",
            "fairness"
          ],
          "fears": [
            "Tenants taking on unaffordable obligations",
            "Losing the house because she delayed a needed repair"
          ],
          "knowledge": [
            "A vacant private room costs two coins for the opening stay; the market inn is also available.",
            "The roof repair reserve is a separate optional three-coin commitment after the estimate and materials check."
          ],
          "secrets": [
            "A buyer offered to purchase the lease and keep the tenants through the current term, but future terms are uncertain. She is considering a smaller inn if renewal is not affordable."
          ],
          "initialLocationId": "loc:common",
          "goals": [
            {
              "id": "lease-board",
              "objective": "Publish clear opening-stay and roof-fund terms.",
              "priority": 95,
              "activity": "work",
              "public": true
            },
            {
              "id": "renewal",
              "objective": "Evaluate renewal, sale or downsizing without pressuring tenants.",
              "priority": 76,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with dark auburn hair threaded with silver, hazel eyes, long russet house dress over a cream shirt, dark apron, keys on a leather cord and a distinctive copper kettle brooch.",
            "personality": "Witty, capable and protective of her tenants' independence. Wants the building maintained without turning roommates into debtors. Can be stubborn about paying a repair herself. Loves gossip about baking contests, not private relationships. May sell or reorganize the house if an affordable plan fails.",
            "speech_style": "Dry, affectionate humor when welcome; clear rent terms and practical requests. A room offer is an agreement, not adoption into a family.",
            "profession_class": "Copper Kettle proprietor / Retired courier"
          },
          "social": {
            "openness": 70,
            "warmth": 78,
            "caution": 70,
            "forgiveness": 72,
            "competitiveness": 39,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:saffron",
      "name": "Saffron Keel",
      "source": {
        "character": {
          "ageYears": 27,
          "description": "Adult woman with dark teal curls, tan skin, bright amber eyes, sand-colored traveling cloak, dark blue coat and a tube of rolled maps decorated with colored cords.",
          "profession_class": "Traveling cartographer / Temporary boarder",
          "personality": "Adventurous, observant and free-spirited, yet exact about dates and routes. Likes drawing people in everyday scenes with their permission. Can grow restless when a job lasts too long. Enjoys shared company but may leave for another region on her own schedule.",
          "speech_style": "Lively anecdotes with clear distinctions between memory and current observation. Asks what others want to see rather than promising to guide them forever.",
          "backstory_hook": "Arrived last week on a short mapping commission. Rents a separate room until her next contract. Knows Vexa through prior guild work but is not bound to her party.",
          "values": [
            "curiosity",
            "freedom",
            "craft",
            "privacy"
          ],
          "fears": [
            "A misleading old map endangering someone",
            "A temporary friendship being treated as a permanent obligation"
          ],
          "knowledge": [
            "The canal and marsh are distinct routes.",
            "The old ferry contract uses a posted map and approved inspection exercise."
          ],
          "secrets": [
            "A coastal guild invited her to map a new route. She may leave after completing the city commission regardless of the player's preferences."
          ],
          "initialLocationId": "loc:bridge",
          "goals": [
            {
              "id": "crossing-map",
              "objective": "Complete the permitted crossing map with current dates.",
              "priority": 90,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "coast",
              "objective": "Decide whether to take the coastal survey commission.",
              "priority": 68,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with dark teal curls, tan skin, bright amber eyes, sand-colored traveling cloak, dark blue coat and a tube of rolled maps decorated with colored cords.",
            "personality": "Adventurous, observant and free-spirited, yet exact about dates and routes. Likes drawing people in everyday scenes with their permission. Can grow restless when a job lasts too long. Enjoys shared company but may leave for another region on her own schedule.",
            "speech_style": "Lively anecdotes with clear distinctions between memory and current observation. Asks what others want to see rather than promising to guide them forever.",
            "profession_class": "Traveling cartographer / Temporary boarder"
          },
          "social": {
            "openness": 79,
            "warmth": 67,
            "caution": 61,
            "forgiveness": 67,
            "competitiveness": 45,
            "romancePace": 39,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:edrin",
      "name": "Edrin Pike",
      "source": {
        "character": {
          "ageYears": 31,
          "description": "Adult man with neat sandy-blond hair, green eyes, navy waistcoat, cream sleeves, brass guild badge and a bundle of stamped contract cards.",
          "profession_class": "Lanternreach guild registrar / Contract clerk",
          "personality": "Unflappable, exact and amused by the heroic boasts at his counter. Wants beginners to understand costs and risks before accepting work. Sometimes overestimates how much newcomers know about paperwork. Has his own ambitions to modernize the contract board.",
          "speech_style": "Concise, matter-of-fact clauses and wry comments about the difference between a contract and a legend.",
          "backstory_hook": "Worked as a caravan dispatcher before entering the guild. Manages posted beginner commissions and qualification records. No private allegiance to a local party.",
          "values": [
            "fairness",
            "accuracy",
            "safety",
            "craft"
          ],
          "fears": [
            "A misleading job card resulting in preventable injury",
            "Guild prestige overriding transparent contracts"
          ],
          "knowledge": [
            "The herb-delivery and reed-slime jobs have distinct prerequisites and rewards.",
            "Passing a beginner assessment records a qualification, not veteran combat mastery."
          ],
          "secrets": [
            "A senior member wants to reserve jobs for established parties. Edrin is preparing a proposal for fair independent applications."
          ],
          "initialLocationId": "loc:guild",
          "goals": [
            {
              "id": "contract-board",
              "objective": "Verify the posted beginner commission costs and rewards.",
              "priority": 94,
              "activity": "work",
              "public": true
            },
            {
              "id": "fair-intake",
              "objective": "Seek a fair independent contract application policy.",
              "priority": 72,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with neat sandy-blond hair, green eyes, navy waistcoat, cream sleeves, brass guild badge and a bundle of stamped contract cards.",
            "personality": "Unflappable, exact and amused by the heroic boasts at his counter. Wants beginners to understand costs and risks before accepting work. Sometimes overestimates how much newcomers know about paperwork. Has his own ambitions to modernize the contract board.",
            "speech_style": "Concise, matter-of-fact clauses and wry comments about the difference between a contract and a legend.",
            "profession_class": "Lanternreach guild registrar / Contract clerk"
          },
          "social": {
            "openness": 58,
            "warmth": 55,
            "caution": 77,
            "forgiveness": 65,
            "competitiveness": 43,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:vexa",
      "name": "Vexa Dain",
      "source": {
        "character": {
          "ageYears": 28,
          "description": "Adult woman with long black hair in a high ponytail, pale gold eyes, navy-and-copper light armor, a cream expedition sash and a silver guild insignia.",
          "profession_class": "Silver-rank party captain / Independent competitor",
          "personality": "Confident, theatrical and genuinely competent. Loves a fair challenge and a good story. Sometimes treats someone else's modest ambition as lack of courage. Takes her team's decisions seriously and will walk away from an unfair offer. Wants her own guild-sponsored route beyond the city.",
          "speech_style": "Elegant teasing, bold offers and precise objections to bad terms. Gives sincere praise for earned skill.",
          "backstory_hook": "Leads a small established independent party, presently hiring short-term route assistance. Has competed with Liora before; their rivalry is professional and sometimes friendly.",
          "values": [
            "achievement",
            "freedom",
            "honor",
            "fairness"
          ],
          "fears": [
            "A dramatic success hiding an avoidable mistake",
            "Her party becoming dependent on one sponsor"
          ],
          "knowledge": [
            "A fantasy marsh encounter can be attempted by a qualified beginner within the published terms.",
            "A contract result does not automatically add anyone to her party."
          ],
          "secrets": [
            "She turned down a lucrative exclusive sponsor because it would restrict her teammates' independent work. She has not told them every detail of the negotiation."
          ],
          "initialLocationId": "loc:guild",
          "goals": [
            {
              "id": "marsh-report",
              "objective": "Check the latest posted reed-slime sighting report.",
              "priority": 89,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "party-route",
              "objective": "Find a fair commission for her established party.",
              "priority": 73,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with long black hair in a high ponytail, pale gold eyes, navy-and-copper light armor, a cream expedition sash and a silver guild insignia.",
            "personality": "Confident, theatrical and genuinely competent. Loves a fair challenge and a good story. Sometimes treats someone else's modest ambition as lack of courage. Takes her team's decisions seriously and will walk away from an unfair offer. Wants her own guild-sponsored route beyond the city.",
            "speech_style": "Elegant teasing, bold offers and precise objections to bad terms. Gives sincere praise for earned skill.",
            "profession_class": "Silver-rank party captain / Independent competitor"
          },
          "social": {
            "openness": 76,
            "warmth": 58,
            "caution": 65,
            "forgiveness": 57,
            "competitiveness": 88,
            "romancePace": 32,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:milo",
      "name": "Milo Finch",
      "source": {
        "character": {
          "ageYears": 20,
          "description": "Adult man with tousled honey-brown hair, freckles, warm green eyes, orange scarf, cream shirt, rolled dark trousers and a flour-dusted apron.",
          "profession_class": "Copper Kettle resident / Cook apprentice",
          "personality": "Cheerful, resourceful and unabashedly enthusiastic about food. Wants to be taken seriously as a cook, not merely the youngest housemate. Can get embarrassed when a recipe fails and will fiercely defend his off-duty time. Likes ordinary conversations more than heroic boasting.",
          "speech_style": "Fast friendly questions, food comparisons and sincere compliments about specific work. Speaks plainly when someone crosses a boundary.",
          "backstory_hook": "Moved to the city for a culinary apprenticeship and rents a tiny separate room. Shares occasional meals with Orin and Tamsin by arrangement. Wants to enter the city's river festival food contest.",
          "values": [
            "creativity",
            "kindness",
            "independence",
            "community"
          ],
          "fears": [
            "A failed apprenticeship forcing him to leave",
            "Cooking becoming an unpaid household obligation"
          ],
          "knowledge": [
            "The market posts ordinary food prices.",
            "The common supper is voluntary and separate from rent."
          ],
          "secrets": [
            "He has a trial recipe for the festival but is reluctant to show it until he has tested the ingredients himself."
          ],
          "initialLocationId": "loc:kitchen",
          "goals": [
            {
              "id": "supper-list",
              "objective": "Prepare a voluntary common-supper menu and ingredient estimate.",
              "priority": 90,
              "activity": "work",
              "public": true
            },
            {
              "id": "festival",
              "objective": "Develop an original festival recipe and seek a fair stall.",
              "priority": 70,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with tousled honey-brown hair, freckles, warm green eyes, orange scarf, cream shirt, rolled dark trousers and a flour-dusted apron.",
            "personality": "Cheerful, resourceful and unabashedly enthusiastic about food. Wants to be taken seriously as a cook, not merely the youngest housemate. Can get embarrassed when a recipe fails and will fiercely defend his off-duty time. Likes ordinary conversations more than heroic boasting.",
            "speech_style": "Fast friendly questions, food comparisons and sincere compliments about specific work. Speaks plainly when someone crosses a boundary.",
            "profession_class": "Copper Kettle resident / Cook apprentice"
          },
          "social": {
            "openness": 85,
            "warmth": 84,
            "caution": 50,
            "forgiveness": 75,
            "competitiveness": 40,
            "romancePace": 41,
            "romanceEnabled": true
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:common",
      "name": "Copper Kettle Common Room",
      "source": {
        "description": "Warm timber boarding house with separate room doors, shared table, fireplace and posted rental terms. Private rooms are not freely accessible."
      }
    },
    {
      "id": "loc:kitchen",
      "name": "Copper Kettle Kitchen",
      "source": {
        "description": "Shared kitchen and separate labelled pantry spaces; ordinary voluntary meals and chores. No food or labor is automatically owed."
      }
    },
    {
      "id": "loc:room",
      "name": "Vacant Private Room",
      "source": {
        "description": "A viewable, presently empty rental room with its own door and a small window. The room is not assigned to the player until the recorded rental agreement."
      }
    },
    {
      "id": "loc:workshop",
      "name": "Cooperative Workshop",
      "source": {
        "description": "Covered craft benches and a protected rune-device station. House repair materials and paid craft commissions have separate tallies."
      }
    },
    {
      "id": "loc:guild",
      "name": "Lanternreach Adventurers' Guild",
      "source": {
        "description": "Busy hall with bronze badges, ordinary job cards and independently negotiated party terms."
      }
    },
    {
      "id": "loc:market",
      "name": "River Market",
      "source": {
        "description": "Colorful stalls, crafts, fruit, supplies and a public meal counter. Riverfolk, dwarves, humans and foxfolk have independent trades."
      }
    },
    {
      "id": "loc:temple",
      "name": "River Temple Garden",
      "source": {
        "description": "Public herb garden and civilian care reception with a beginner delivery board."
      }
    },
    {
      "id": "loc:canal",
      "name": "Old Canal Walk",
      "source": {
        "description": "A maintained riverside route and marked herb collection/delivery station."
      }
    },
    {
      "id": "loc:bridge",
      "name": "Lantern Bridge Survey Point",
      "source": {
        "description": "An old stone crossing, inspected from a marked public approach; the exercise checks route conditions, not access to distant regions."
      }
    },
    {
      "id": "loc:marsh",
      "name": "Reed Marsh Contract Area",
      "source": {
        "description": "A bounded fantasy encounter site where small reed slimes obstruct a marked collection route. Retreat remains available; no automatic party accompanies the player."
      }
    },
    {
      "id": "loc:inn",
      "name": "Blue Heron Inn Reception",
      "source": {
        "description": "An alternative public lodging desk with a posted two-coin opening stay. It is independent of the Copper Kettle."
      }
    }
  ],
  "source": {
    "title": "The Adventurers Under One Roof",
    "description": "A vacant room in the Copper Kettle brings an aspiring adventurer into Lanternreach's wonderfully chaotic boarding house. Earn your rent through guild work, explore river routes, share meals with wildly different roommates and build a life that is yours.",
    "genre": "Fantasy / Slice of Life / Adventure / Comedy / Optional Romance",
    "tags": [
      "fantasy roommates",
      "guild",
      "adventurers",
      "cozy",
      "comedy",
      "found family",
      "romance",
      "craft",
      "exploration"
    ],
    "premise": "At twenty-three you arrive in Lanternreach, a lively river city where adventurers, artisans and travelers rent rooms. Marit offers a private opening stay at the Copper Kettle, a boarding house already occupied by independent adults. Liora, Tamsin, Kessa, Orin, Bram and Milo have distinct ambitions and established household disagreements; Saffron is a temporary boarder, Edrin a guild clerk, Vexa a competing captain. The proprietor faces a lease renewal and modest roof repair, but the player need not save the building or even rent there. Begin with ordinary jobs, paid craft, a bronze learner badge and a bounded fantasy marsh encounter. Earn coins, choose your companions, make friends or pursue consensual adult romance. Everyone has a life outside the player's story.",
    "opening_scene": "A brass bell jingles above the Copper Kettle's door. Inside, Liora is trying to organize three guild cards while Marit argues with a kettle that whistles too soon. A notice advertises a vacant private room and an upcoming lease renewal. Marit smiles: 'Looking for a room, a job, or just a dry chair? You'll find all three in Lanternreach, though I only own two of them.' Liora moves her map so you can read the city's guild and market directions. Neither assumes you're joining her party. A warm smell of soup drifts from the kitchen. End before the player answers or accepts a room.",
    "world_description": "Lanternreach is a river trade city with humans, foxfolk, dwarves and travelers of other fantasy peoples. River law protects guests, independent contracts and resident trade. The Copper Kettle is a boarding house, not an adventurer guild. Eleven linked public or viewable places include the common room, shared kitchen, vacant room, workshop, guild, market, temple, canal, bridge, marsh and alternate inn. Foxfolk hearing and dwarf craft traditions are cultural or physical traits, not fixed moral personalities. Practical magic is limited; apprentice devices and fantasy encounters have finite costs. The opening lease problem concerns a recorded limited repair reserve, not a guaranteed long-term property transfer. NPCs have separate routines and personal work.",
    "rules": "The protagonist is twenty-three, an aspiring adventurer or ordinary worker with chosen name, gender and background. The first room offer is optional; a vacant room is viewable but not your private property before payment. Do not enter occupied bedrooms or assume shared beds, household membership, party following or romance. All named characters are adults. Each may decline, flirt, become friends, pursue other people, work independently or leave the city in later narrative when appropriate; do not invent a completed move outside the map. Romantic relationships require mutual interest and boundaries; multiple relationships need everyone's informed agreement, never an automatic harem. Use recorded coin, stamina, mana, items, checks, facts and schedules. No free payment, unrecorded certification or guaranteed combat victory. The marsh encounter is fictional and bounded, not a full tactical combat system. The guild can award a bronze learner badge; no instant legendary power. House repairs and rent are separate; funding a repair does not buy control of a home or another person. The player may pursue civilian work, explore, stay at the inn or decline the house plot. The house lease has no automatic deadline failure in this opening edition. Avoid forced misunderstanding or affection; let humor arise from actual personalities. End before choosing the player's action.",
    "tone": "Warm, polished fantasy anime slice of life with guild comedy, colorful river markets, small magical adventures, shared dinners and occasional genuine stakes. Friendships are as valuable as romance.",
    "narrator_style": "Second-person interactive light novel. Distinct natural voices, specific cozy details, earned progress and lively exchanges among roommates. Never decide the player's dialogue, affection, commitments or emotions.",
    "player_role": "A twenty-three-year-old newcomer to Lanternreach who may choose adventuring, civilian work, residence and relationships independently.",
    "opening_suggestions": [
      "Ask Marit about the room",
      "Ask Liora about guild jobs",
      "Look around the common room",
      "Visit the kitchen",
      "Explore the market instead"
    ],
    "lore": [
      {
        "name": "Copper Kettle",
        "type": "location",
        "description": "A privately run boarding house with separate rooms, ordinary rents and voluntary shared meals."
      },
      {
        "name": "Lanternreach guild",
        "type": "faction",
        "description": "Publishes independent contracts and limited beginner qualifications. Joining a party is separate from registration."
      },
      {
        "name": "River folk",
        "type": "culture",
        "description": "The river city has diverse communities, trades and traditions. Species does not dictate personality."
      },
      {
        "name": "Reed slimes",
        "type": "creature",
        "description": "Small fictional marsh creatures obstruct a posted beginner route. The bounded contract permits retreat."
      },
      {
        "name": "Renewal",
        "type": "economy",
        "description": "Marit faces a lease decision and limited repair estimate. A recorded contribution does not guarantee ownership or renewal."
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
      "entryLocationId": "loc:common",
      "travelLinks": [
        {
          "from": "loc:common",
          "to": "loc:kitchen"
        },
        {
          "from": "loc:kitchen",
          "to": "loc:common"
        },
        {
          "from": "loc:common",
          "to": "loc:room"
        },
        {
          "from": "loc:room",
          "to": "loc:common"
        },
        {
          "from": "loc:common",
          "to": "loc:workshop"
        },
        {
          "from": "loc:workshop",
          "to": "loc:common"
        },
        {
          "from": "loc:common",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:common"
        },
        {
          "from": "loc:market",
          "to": "loc:guild"
        },
        {
          "from": "loc:guild",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:temple"
        },
        {
          "from": "loc:temple",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:inn"
        },
        {
          "from": "loc:inn",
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
          "from": "loc:temple",
          "to": "loc:canal"
        },
        {
          "from": "loc:canal",
          "to": "loc:temple"
        },
        {
          "from": "loc:canal",
          "to": "loc:bridge"
        },
        {
          "from": "loc:bridge",
          "to": "loc:canal"
        },
        {
          "from": "loc:bridge",
          "to": "loc:marsh"
        },
        {
          "from": "loc:marsh",
          "to": "loc:bridge"
        },
        {
          "from": "loc:guild",
          "to": "loc:bridge"
        },
        {
          "from": "loc:bridge",
          "to": "loc:guild"
        }
      ]
    },
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:liora",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:common",
              "activity": "converse"
            },
            {
              "minuteOfDay": 45,
              "locationId": "loc:guild",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:bridge",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 570,
              "locationId": "loc:common",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:tamsin",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 200,
              "locationId": "loc:market",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:kitchen",
              "activity": "converse"
            },
            {
              "minuteOfDay": 800,
              "locationId": "loc:workshop",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:kessa",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:guild",
              "activity": "work"
            },
            {
              "minuteOfDay": 240,
              "locationId": "loc:bridge",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:common",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:common",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:orin",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:kitchen",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:temple",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:common",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:bram",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:workshop",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:common",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:marit",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:common",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:market",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:kitchen",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:common",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:saffron",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:bridge",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:guild",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:common",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:common",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:edrin",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:guild",
              "activity": "work"
            },
            {
              "minuteOfDay": 420,
              "locationId": "loc:market",
              "activity": "rest"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:guild",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:vexa",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:guild",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:bridge",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 560,
              "locationId": "loc:inn",
              "activity": "converse"
            }
          ]
        },
        {
          "actorId": "npc:milo",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:kitchen",
              "activity": "work"
            },
            {
              "minuteOfDay": 240,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 500,
              "locationId": "loc:kitchen",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:common",
              "activity": "rest"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "route",
          "actorId": "npc:liora",
          "goalId": "route-card",
          "locationId": "loc:guild",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "route-card": "complete"
          },
          "publicNotice": "Liora has prepared the beginner route card."
        },
        {
          "id": "lamp",
          "actorId": "npc:tamsin",
          "goalId": "lamp-test",
          "locationId": "loc:workshop",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "lamp-baseline": "complete"
          },
          "publicNotice": "Tamsin has recorded her apprentice lantern baseline."
        },
        {
          "id": "trail",
          "actorId": "npc:kessa",
          "goalId": "trail-log",
          "locationId": "loc:guild",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "trail-log": "complete"
          },
          "publicNotice": "Kessa has checked the posted marsh route."
        },
        {
          "id": "garden",
          "actorId": "npc:orin",
          "goalId": "garden-list",
          "locationId": "loc:temple",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "garden-list": "complete"
          },
          "publicNotice": "Orin has checked the temple delivery list."
        },
        {
          "id": "estimate",
          "actorId": "npc:bram",
          "goalId": "roof-list",
          "locationId": "loc:workshop",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "roof-estimate": "complete"
          },
          "publicNotice": "Bram has finished the itemized roof repair estimate."
        },
        {
          "id": "terms",
          "actorId": "npc:marit",
          "goalId": "lease-board",
          "locationId": "loc:common",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "house-terms": "complete"
          },
          "publicNotice": "Marit has published the opening-stay and repair-fund terms."
        },
        {
          "id": "map",
          "actorId": "npc:saffron",
          "goalId": "crossing-map",
          "locationId": "loc:bridge",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "crossing-map": "complete"
          },
          "publicNotice": "Saffron has dated the crossing map."
        },
        {
          "id": "jobs",
          "actorId": "npc:edrin",
          "goalId": "contract-board",
          "locationId": "loc:guild",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "job-board": "complete"
          },
          "publicNotice": "Edrin has checked the beginner contract board."
        },
        {
          "id": "supper",
          "actorId": "npc:milo",
          "goalId": "supper-list",
          "locationId": "loc:kitchen",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "supper-list": "complete"
          },
          "publicNotice": "Milo has prepared the voluntary common supper menu."
        }
      ],
      "timedEvents": [
        {
          "id": "rooms",
          "dueMinute": 15,
          "facts": {
            "lodging": "unassigned",
            "room-offer": "open"
          },
          "publicNotice": "Marit posts the two-coin private-room offer. The Blue Heron has a separate two-coin stay. Neither option requires joining a party.",
          "witnessLocationId": "loc:common"
        },
        {
          "id": "jobs",
          "dueMinute": 30,
          "facts": {
            "guild-offer": "open",
            "grade": "visitor"
          },
          "publicNotice": "The guild opens free bronze learner registration and the beginner practice contracts.",
          "witnessLocationId": "loc:guild"
        },
        {
          "id": "herbs",
          "dueMinute": 45,
          "facts": {
            "herb-job": "open"
          },
          "publicNotice": "The temple posts a two-coin herb delivery contract along the marked canal route.",
          "witnessLocationId": "loc:temple"
        },
        {
          "id": "bench",
          "dueMinute": 60,
          "facts": {
            "bench-job": "open",
            "roof-materials": "available",
            "roof-inspection-state": "open"
          },
          "publicNotice": "The workshop posts a paid lantern repair and the roof material estimate. House funds and personal jobs are separate.",
          "witnessLocationId": "loc:workshop"
        },
        {
          "id": "bridge",
          "dueMinute": 80,
          "facts": {
            "bridge-job": "open"
          },
          "publicNotice": "The bridge assessment opens; bronze learners who pass may try the posted marsh contract.",
          "witnessLocationId": "loc:bridge"
        },
        {
          "id": "marsh",
          "dueMinute": 100,
          "facts": {
            "marsh-job": "open"
          },
          "publicNotice": "The guild reports reed slimes at the marked marsh contract site. A failed attempt permits withdrawal; no partner is assigned.",
          "witnessLocationId": "loc:marsh"
        },
        {
          "id": "supper",
          "dueMinute": 130,
          "facts": {
            "supper": "open"
          },
          "publicNotice": "The optional common supper is posted. One coin covers a shared meal; nobody owes intimacy or household labor.",
          "witnessLocationId": "loc:kitchen"
        },
        {
          "id": "repair",
          "dueMinute": 160,
          "facts": {
            "roof-fund": "open"
          },
          "publicNotice": "The proprietor opens the optional roof reserve commitment. A three-coin allocation plus the recorded inspection can fund the limited repair plan; lease renewal itself is not yet guaranteed.",
          "witnessLocationId": "loc:common"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "room",
        "kind": "personal",
        "publicTitle": "A room of your own",
        "priority": 86,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:common"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:common"
          }
        ],
        "publicResolution": "Your chosen opening stay is recorded. Housing and party membership are independent decisions.",
        "steps": [
          {
            "id": "rent",
            "publicHint": "Choose the private Kettle room if you want to live here, or use the alternative inn.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:common"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "lodging-recorded",
                "value": "yes"
              }
            ]
          }
        ]
      },
      {
        "id": "first-contract",
        "kind": "discovery",
        "publicTitle": "A little work, a little coin",
        "priority": 68,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:temple"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:canal"
          }
        ],
        "publicResolution": "The beginner herb delivery is complete and its payment recorded.",
        "steps": [
          {
            "id": "delivery",
            "publicHint": "Take the marked canal delivery when posted.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:canal"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "herb-job",
                "value": "complete"
              }
            ]
          }
        ]
      },
      {
        "id": "adventurer",
        "kind": "conflict",
        "publicTitle": "Reeds at the crossing",
        "priority": 85,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:guild"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:marsh"
          }
        ],
        "publicResolution": "The beginner bridge and reed-slime contract results are recorded. Further expeditions and relationships remain your choice.",
        "steps": [
          {
            "id": "badge",
            "publicHint": "Register for a free bronze learner badge.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:guild"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "grade",
                "value": "bronze"
              }
            ]
          },
          {
            "id": "bridge",
            "publicHint": "Pass the marked bridge assessment.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:bridge"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "bridge-job",
                "value": "passed"
              }
            ]
          },
          {
            "id": "marsh",
            "publicHint": "Attempt the optional reed-slime contract; retreat and retries have costs.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:marsh"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "marsh-job",
                "value": "complete"
              }
            ]
          }
        ]
      },
      {
        "id": "house",
        "kind": "personal",
        "publicTitle": "Keep the kettle warm",
        "priority": 79,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:common"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:common"
          }
        ],
        "publicResolution": "The limited roof repair plan has been funded. Marit still decides how to handle the lease, and tenants retain their choices.",
        "steps": [
          {
            "id": "materials",
            "publicHint": "Check the roof repair sample at the workshop.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:workshop"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "roof-inspected",
                "value": "yes"
              }
            ]
          },
          {
            "id": "fund",
            "publicHint": "Contribute to the repair reserve if you choose; this is not a condition of tenancy.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:common"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "roof-fund",
                "value": "committed"
              }
            ]
          }
        ]
      },
      {
        "id": "supper",
        "kind": "personal",
        "publicTitle": "One table, many lives",
        "priority": 65,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:kitchen"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:kitchen"
          }
        ],
        "publicResolution": "The optional common supper is paid for. Other residents can attend or decline independently.",
        "steps": [
          {
            "id": "meal",
            "publicHint": "Join the supper by paying its posted share if desired.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:kitchen"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "supper",
                "value": "paid"
              }
            ]
          }
        ]
      }
    ],
    "rpg": {
      "resources": [
        {
          "id": "coins",
          "label": "Personal coins",
          "initial": 6,
          "max": 30
        },
        {
          "id": "stamina",
          "label": "Stamina",
          "initial": 10,
          "max": 10
        },
        {
          "id": "mana",
          "label": "Practice mana",
          "initial": 6,
          "max": 6
        }
      ],
      "skills": [
        {
          "id": "terms",
          "label": "Ordinary agreements",
          "modifier": 0
        },
        {
          "id": "craft",
          "label": "Practical rune craft",
          "modifier": 2
        },
        {
          "id": "trail",
          "label": "Trail and balance",
          "modifier": 2
        },
        {
          "id": "combat",
          "label": "Beginner fantasy combat",
          "modifier": 2
        }
      ],
      "items": [
        {
          "id": "meal",
          "label": "Meal",
          "initial": 2,
          "maxQuantity": 5,
          "minutes": 10,
          "effects": {
            "stamina": 4,
            "mana": 3
          }
        }
      ],
      "checks": [
        {
          "id": "rent-room",
          "label": "Rent the Copper Kettle private room",
          "locationId": "loc:common",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "coins": 2
          },
          "requiresFacts": {
            "lodging": "unassigned",
            "room-offer": "open"
          },
          "success": {
            "facts": {
              "lodging": "kettle",
              "lodging-recorded": "yes"
            },
            "text": "You pay two coins for the opening private stay. Your room and boundaries remain your own; this does not establish a romance or party.",
            "xp": 0
          },
          "failure": {
            "facts": {},
            "text": "The agreement was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "rent-inn",
          "label": "Rent a private stay at the Blue Heron",
          "locationId": "loc:inn",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "coins": 2
          },
          "requiresFacts": {
            "lodging": "unassigned",
            "room-offer": "open"
          },
          "success": {
            "facts": {
              "lodging": "inn",
              "lodging-recorded": "yes"
            },
            "text": "You pay two coins for an independent inn stay. Visits to the Copper Kettle remain optional.",
            "xp": 0
          },
          "failure": {
            "facts": {},
            "text": "The agreement was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "register",
          "label": "Take the free bronze learner badge",
          "locationId": "loc:guild",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {},
          "requiresFacts": {
            "guild-offer": "open",
            "grade": "visitor"
          },
          "success": {
            "facts": {
              "grade": "bronze"
            },
            "text": "The guild records a bronze learner badge. This does not make you a skilled veteran.",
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
          "id": "herb-delivery",
          "label": "Complete the canal herb delivery",
          "locationId": "loc:canal",
          "skill": "trail",
          "dc": 9,
          "minutes": 15,
          "costs": {
            "stamina": 1
          },
          "requiresFacts": {
            "herb-job": "open"
          },
          "success": {
            "facts": {
              "herb-job": "complete"
            },
            "text": "You deliver the marked garden parcel and earn two coins.",
            "xp": 10,
            "resources": {
              "coins": 2
            }
          },
          "failure": {
            "facts": {
              "herb-job": "open"
            },
            "text": "The delivery is delayed and earns no payment this attempt.",
            "xp": 2
          },
          "maxAttempts": 2
        },
        {
          "id": "lantern-repair",
          "label": "Complete the apprentice lantern commission",
          "locationId": "loc:workshop",
          "skill": "craft",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "mana": 1
          },
          "requiresFacts": {
            "bench-job": "open"
          },
          "success": {
            "facts": {
              "bench-job": "complete"
            },
            "text": "The protected rune device passes its test and the commission pays three coins.",
            "xp": 12,
            "resources": {
              "coins": 3
            }
          },
          "failure": {
            "facts": {
              "bench-job": "open"
            },
            "text": "The lantern remains unverified. No payment is credited.",
            "xp": 2
          },
          "maxAttempts": 3
        },
        {
          "id": "bridge-test",
          "label": "Pass the beginner bridge assessment",
          "locationId": "loc:bridge",
          "skill": "trail",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "stamina": 2
          },
          "requiresFacts": {
            "grade": "bronze",
            "bridge-job": "open"
          },
          "success": {
            "facts": {
              "bridge-job": "passed"
            },
            "text": "You complete the marked crossing assessment. The guild records the prerequisite for the marsh job.",
            "xp": 15
          },
          "failure": {
            "facts": {
              "bridge-job": "open"
            },
            "text": "You withdraw from the exercise. It costs stamina but does not exclude you from ordinary city life.",
            "xp": 3
          },
          "maxAttempts": 3
        },
        {
          "id": "marsh-encounter",
          "label": "Resolve the reed-slime contract",
          "locationId": "loc:marsh",
          "skill": "combat",
          "dc": 12,
          "minutes": 15,
          "costs": {
            "stamina": 2,
            "mana": 1
          },
          "requiresFacts": {
            "marsh-job": "open",
            "bridge-job": "passed"
          },
          "success": {
            "facts": {
              "marsh-job": "complete"
            },
            "text": "You drive the fantasy reed slimes from the marked route and recover the contract token. The guild credits five coins; no permanent party is formed.",
            "xp": 25,
            "resources": {
              "coins": 5
            }
          },
          "failure": {
            "facts": {
              "marsh-job": "open"
            },
            "text": "The encounter forces a retreat to the marked approach. No reward is credited.",
            "xp": 4,
            "resources": {
              "stamina": -1
            }
          },
          "maxAttempts": 3
        },
        {
          "id": "roof-inspect",
          "label": "Check the roof repair sample",
          "locationId": "loc:workshop",
          "skill": "craft",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "stamina": 1,
            "mana": 1
          },
          "requiresFacts": {
            "roof-materials": "available",
            "roof-inspection-state": "open"
          },
          "success": {
            "facts": {
              "roof-inspected": "yes",
              "roof-inspection-state": "closed"
            },
            "text": "You verify the sample latch and materials fit the limited repair estimate.",
            "xp": 12
          },
          "failure": {
            "facts": {
              "roof-inspected": "inconclusive",
              "roof-inspection-state": "open"
            },
            "text": "The sample needs another check. No repair is certified.",
            "xp": 2
          },
          "maxAttempts": 3
        },
        {
          "id": "fund-roof",
          "label": "Commit three coins to the limited roof repair",
          "locationId": "loc:common",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "coins": 3
          },
          "requiresFacts": {
            "roof-fund": "open",
            "roof-inspected": "yes"
          },
          "success": {
            "facts": {
              "roof-fund": "committed"
            },
            "text": "Your three coins are allocated to the verified limited repair plan. Marit records the contribution separately from rent. The wider lease decision remains hers.",
            "xp": 12
          },
          "failure": {
            "facts": {},
            "text": "The agreement was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "join-supper",
          "label": "Pay for the voluntary common supper",
          "locationId": "loc:kitchen",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "coins": 1
          },
          "requiresFacts": {
            "supper": "open"
          },
          "success": {
            "facts": {
              "supper": "paid"
            },
            "text": "The cook credits your meal contribution and issues one meal. Company and conversation remain voluntary.",
            "xp": 5,
            "items": {
              "meal": 1
            }
          },
          "failure": {
            "facts": {},
            "text": "The agreement was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "buy-meal",
          "label": "Buy a market meal",
          "locationId": "loc:market",
          "skill": "terms",
          "dc": 1,
          "minutes": 5,
          "costs": {
            "coins": 1
          },
          "requiresFacts": {},
          "success": {
            "facts": {},
            "text": "You purchase one ordinary meal, within inventory limits.",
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
