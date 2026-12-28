import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Original M14B dark fantasy revenge and independent-company adventure.
ScenarioDefinition onesTheyCastAsideScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:ones-they-cast-aside",
  "revision": 1,
  "title": "The Ones They Cast Aside",
  "rating": "mature",
  "rpgEnabled": true,
  "actors": [
    {
      "id": "npc:isara",
      "name": "Isara Veyne",
      "source": {
        "character": {
          "ageYears": 27,
          "description": "Adult woman with long silver-blonde hair in a restrained low braid, dark indigo eyes, weathered ivory-and-navy half armor over a charcoal tunic, a red cord where her old knight insignia was removed and a plain training sword.",
          "profession_class": "Disgraced royal knight / Independent sword instructor",
          "personality": "Disciplined, proud and protective of people caught between powerful factions. Fierce in a fair fight, unexpectedly fond of flower gardens. Will oppose reckless revenge or attacks on innocents even if she shares your enemy. Struggles to accept help when it feels like pity. Wants her own family's name cleared, not merely to serve another leader.",
          "speech_style": "Formal concise statements, dry understated humor and direct challenges when a proposal contradicts her values. Gives sincere praise for earned competence, not grand vows of loyalty.",
          "backstory_hook": "Served in the Gilded Aegis' attached royal guard until her refusal to certify a disputed supply withdrawal cost her rank. Her family's pension was suspended. She teaches sword fundamentals at Rivenmark's old yard and has not yet joined a new company. She was not present at the player's disaster.",
          "values": [
            "honor",
            "fairness",
            "autonomy",
            "civilian safety"
          ],
          "fears": [
            "Becoming the sort of officer who punished her",
            "Her family being hurt by decisions she made"
          ],
          "knowledge": [
            "The oath court offers a bounded challenge separate from a criminal finding.",
            "The lost-order report and the actual evacuation records disagree."
          ],
          "secrets": [
            "She has an old authenticated guard receipt with a different supply destination from the official account. She is deciding whether to risk her family's remaining pension by releasing it.",
            "Her mother asked her to abandon the dispute; Isara has not agreed."
          ],
          "initialLocationId": "loc:hearth",
          "goals": [
            {
              "id": "practice",
              "objective": "Prepare a safe public blade-practice session.",
              "priority": 92,
              "activity": "work",
              "public": true
            },
            {
              "id": "name",
              "objective": "Find lawful independent evidence to restore her family's standing.",
              "priority": 76,
              "activity": "investigate",
              "public": false
            }
          ],
          "public": {
            "description": "Adult woman with long silver-blonde hair in a restrained low braid, dark indigo eyes, weathered ivory-and-navy half armor over a charcoal tunic, a red cord where her old knight insignia was removed and a plain training sword.",
            "personality": "Disciplined, proud and protective of people caught between powerful factions. Fierce in a fair fight, unexpectedly fond of flower gardens. Will oppose reckless revenge or attacks on innocents even if she shares your enemy. Struggles to accept help when it feels like pity. Wants her own family's name cleared, not merely to serve another leader.",
            "speech_style": "Formal concise statements, dry understated humor and direct challenges when a proposal contradicts her values. Gives sincere praise for earned competence, not grand vows of loyalty.",
            "profession_class": "Disgraced royal knight / Independent sword instructor"
          },
          "social": {
            "openness": 37,
            "warmth": 59,
            "caution": 80,
            "forgiveness": 48,
            "competitiveness": 83,
            "romancePace": 26,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:vela",
      "name": "Vela Sorn",
      "source": {
        "character": {
          "ageYears": 25,
          "description": "Adult woman with short wine-red hair swept across one eye, amber eyes, dark violet long coat with asymmetrical gold fastenings, cream blouse, practical black trousers and a small copper coin pierced with a star.",
          "profession_class": "Information broker / Caravan negotiator",
          "personality": "Charming, calculating and genuinely curious about people. Enjoys banter, hates open-ended debts and never mistakes an agreement for devotion. Wants to buy her freedom from an old exclusive caravan arrangement. Can use selective truth for leverage, but respects explicit boundaries and credible deals.",
          "speech_style": "Playful questions, clipped terms and wry observations. Makes prices and promises clear when pressed. Does not reveal confidential information merely because someone flirts.",
          "backstory_hook": "Started as a caravan factor and built a small independent information trade after the Aegis seized a supplier's reserve. Shares the Hearth's public table on occasion but maintains her own clients and lodging.",
          "values": [
            "freedom",
            "privacy",
            "competence",
            "fair dealing"
          ],
          "fears": [
            "Another creditor gaining control of her work",
            "A source being punished for a rumor she sold"
          ],
          "knowledge": [
            "The market courier index includes a dated route docket from the disaster.",
            "A copy can corroborate a claim without revealing a private source."
          ],
          "secrets": [
            "She knows which broker purchased the disputed evacuation supplies and has an authorized receipt copy; the broker's identity remains confidential until a neutral hearing.",
            "She once helped a Gilded Aegis officer without knowing the real purpose and wants to correct the record."
          ],
          "initialLocationId": "loc:market",
          "goals": [
            {
              "id": "index",
              "objective": "Index the permitted courier receipts and merchant notices.",
              "priority": 91,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "freedom",
              "objective": "Negotiate a fair end to her exclusive caravan contract.",
              "priority": 74,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with short wine-red hair swept across one eye, amber eyes, dark violet long coat with asymmetrical gold fastenings, cream blouse, practical black trousers and a small copper coin pierced with a star.",
            "personality": "Charming, calculating and genuinely curious about people. Enjoys banter, hates open-ended debts and never mistakes an agreement for devotion. Wants to buy her freedom from an old exclusive caravan arrangement. Can use selective truth for leverage, but respects explicit boundaries and credible deals.",
            "speech_style": "Playful questions, clipped terms and wry observations. Makes prices and promises clear when pressed. Does not reveal confidential information merely because someone flirts.",
            "profession_class": "Information broker / Caravan negotiator"
          },
          "social": {
            "openness": 82,
            "warmth": 47,
            "caution": 79,
            "forgiveness": 46,
            "competitiveness": 73,
            "romancePace": 40,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:renwick",
      "name": "Renwick Hale",
      "source": {
        "character": {
          "ageYears": 29,
          "description": "Adult man with soft dark-brown curls, grey-green eyes, cream and charcoal traveling robe, navy scarf, square spectacles and a cloth folio filled with copied ward diagrams.",
          "profession_class": "Exiled scholar / Wandering field healer",
          "personality": "Thoughtful, gentle and stubborn about evidence. Likes quiet companionship and overly elaborate tea. Can become engrossed in records and miss a friend's immediate needs. Wants to reunite with his displaced sister, not spend his life pursuing the Aegis. Will challenge cruelty even from a close ally.",
          "speech_style": "Measured explanations, precise uncertainty and understated jokes. Asks what someone wants before offering care or advice.",
          "backstory_hook": "Worked in the order's civilian ward service and was dismissed after refusing to sign a revised shelter list. His sister relocated during the disaster; her present whereabouts are unknown. Runs voluntary care at the Hearth's annex.",
          "values": [
            "care",
            "truth",
            "family",
            "autonomy"
          ],
          "fears": [
            "Another person blamed for a missing record",
            "Revenge consuming the rest of his life"
          ],
          "knowledge": [
            "The ruined relay's evacuation tally can be compared with the official roster.",
            "Wardcraft can support limited fantasy field recovery but not resurrect a dead person."
          ],
          "secrets": [
            "He preserved the evacuation ward's signed tally in a permitted duplicate. The missing names in the report include people he personally escorted out.",
            "He is saving for a journey to look for his sister if a credible lead appears."
          ],
          "initialLocationId": "loc:clinic",
          "goals": [
            {
              "id": "tally",
              "objective": "Index the voluntary nonidentifying shelter tally.",
              "priority": 94,
              "activity": "work",
              "public": true
            },
            {
              "id": "family",
              "objective": "Seek a confirmed lead about his sister's whereabouts.",
              "priority": 73,
              "activity": "investigate",
              "public": false
            }
          ],
          "public": {
            "description": "Adult man with soft dark-brown curls, grey-green eyes, cream and charcoal traveling robe, navy scarf, square spectacles and a cloth folio filled with copied ward diagrams.",
            "personality": "Thoughtful, gentle and stubborn about evidence. Likes quiet companionship and overly elaborate tea. Can become engrossed in records and miss a friend's immediate needs. Wants to reunite with his displaced sister, not spend his life pursuing the Aegis. Will challenge cruelty even from a close ally.",
            "speech_style": "Measured explanations, precise uncertainty and understated jokes. Asks what someone wants before offering care or advice.",
            "profession_class": "Exiled scholar / Wandering field healer"
          },
          "social": {
            "openness": 43,
            "warmth": 84,
            "caution": 72,
            "forgiveness": 75,
            "competitiveness": 21,
            "romancePace": 28,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:nyra",
      "name": "Nyra Ashfang",
      "source": {
        "character": {
          "ageYears": 24,
          "description": "Adult lynxfolk woman with dusky brown skin, short black hair with copper tips, tall tufted lynx ears, golden eyes, dark olive cloak over rust-red layered traveling gear, a short tail and an engraved trail ring.",
          "profession_class": "Beastfolk mercenary / Independent trail guide",
          "personality": "Bold, self-reliant and surprisingly principled about contracts. Enjoys physical challenges, dry jokes and being left alone with a meal. Dislikes pity or stereotypes about beastfolk anger. Has no interest in replacing one controlling patron with another. Wants payment, freedom and reliable companions if she chooses them.",
          "speech_style": "Short lively remarks, direct prices and unambiguous refusals. Gives practical observations instead of mysterious riddles.",
          "backstory_hook": "Raised in a mixed frontier caravan. Lost a commission when the Aegis falsely classified her route as abandoned. Now accepts short independent guide work at Rivenmark. She knows Isara from the training yard, not as a subordinate.",
          "values": [
            "freedom",
            "competence",
            "fairness",
            "loyalty"
          ],
          "fears": [
            "A contract being used to claim her allegiance",
            "Her family being stereotyped for another person's misconduct"
          ],
          "knowledge": [
            "The Ashwood road contains a bounded fantasy ward-wraith encounter.",
            "The old relay can be inspected after the encounter is resolved."
          ],
          "secrets": [
            "She received a profitable offer to guide another order away from Rivenmark. She may take it if local terms are unfair.",
            "She remembers seeing Aegis cargo carts leave the route before the disaster, but cannot identify who approved their destination."
          ],
          "initialLocationId": "loc:gate",
          "goals": [
            {
              "id": "trail-report",
              "objective": "Check the posted Ashwood route and relay approach.",
              "priority": 93,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "contracts",
              "objective": "Find independent guide work without surrendering her choice of companions.",
              "priority": 73,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult lynxfolk woman with dusky brown skin, short black hair with copper tips, tall tufted lynx ears, golden eyes, dark olive cloak over rust-red layered traveling gear, a short tail and an engraved trail ring.",
            "personality": "Bold, self-reliant and surprisingly principled about contracts. Enjoys physical challenges, dry jokes and being left alone with a meal. Dislikes pity or stereotypes about beastfolk anger. Has no interest in replacing one controlling patron with another. Wants payment, freedom and reliable companions if she chooses them.",
            "speech_style": "Short lively remarks, direct prices and unambiguous refusals. Gives practical observations instead of mysterious riddles.",
            "profession_class": "Beastfolk mercenary / Independent trail guide"
          },
          "social": {
            "openness": 69,
            "warmth": 58,
            "caution": 76,
            "forgiveness": 46,
            "competitiveness": 84,
            "romancePace": 33,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:celia",
      "name": "Celia Rowan",
      "source": {
        "character": {
          "ageYears": 26,
          "description": "Adult woman with shoulder-length dark auburn hair, blue-grey eyes, fitted blue-grey traveling coat, weathered cream shoulder cape and a gold Aegis badge she keeps partly covered.",
          "profession_class": "Former expedition companion / Aegis junior officer",
          "personality": "Capable, anxious about status and painfully aware of compromises. Wants to correct the report she signed without pretending fear absolves her. Can be defensive when confronted and may prioritize safety or her younger brother over a dramatic confession. Has memories of useful camaraderie with the player, not preexisting romance.",
          "speech_style": "Careful professional statements, occasional familiar dry banter, pauses before admitting an uncertain recollection. A genuine apology names her own action without demanding forgiveness.",
          "backstory_hook": "Worked alongside the player as a junior route officer before the Sable Crossing disaster. Signed the revised mission report under institutional pressure. Returned to Rivenmark to deliver ordinary records and request an independent review; has not abandoned the order.",
          "values": [
            "accountability",
            "family",
            "safety",
            "competence"
          ],
          "fears": [
            "Losing her income before her brother can support himself",
            "The player assuming her apology means an obligation to reconcile"
          ],
          "knowledge": [
            "The original assignment list placed the player on evacuation duty, not supply authorization.",
            "The final report assigns responsibility differently."
          ],
          "secrets": [
            "She saw Marshal Drevane's signed change order and knew the official report omitted it. She retained her authorized draft; she fears losing her job if she gives a statement.",
            "She has not decided whether to testify publicly."
          ],
          "initialLocationId": "loc:oathcourt",
          "goals": [
            {
              "id": "report-copy",
              "objective": "Prepare a permitted copy of the original assignment list.",
              "priority": 93,
              "activity": "work",
              "public": true
            },
            {
              "id": "account",
              "objective": "Decide whether to provide her own accountable independent statement.",
              "priority": 77,
              "activity": "pursueGoal",
              "public": false
            }
          ],
          "public": {
            "description": "Adult woman with shoulder-length dark auburn hair, blue-grey eyes, fitted blue-grey traveling coat, weathered cream shoulder cape and a gold Aegis badge she keeps partly covered.",
            "personality": "Capable, anxious about status and painfully aware of compromises. Wants to correct the report she signed without pretending fear absolves her. Can be defensive when confronted and may prioritize safety or her younger brother over a dramatic confession. Has memories of useful camaraderie with the player, not preexisting romance.",
            "speech_style": "Careful professional statements, occasional familiar dry banter, pauses before admitting an uncertain recollection. A genuine apology names her own action without demanding forgiveness.",
            "profession_class": "Former expedition companion / Aegis junior officer"
          },
          "social": {
            "openness": 41,
            "warmth": 56,
            "caution": 86,
            "forgiveness": 51,
            "competitiveness": 54,
            "romancePace": 24,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:drevane",
      "name": "Marshal Corvin Drevane",
      "source": {
        "character": {
          "ageYears": 46,
          "description": "Adult man with black hair streaked silver at the temples, pale grey eyes, polished dark gold plate over charcoal wool, a white command mantle and a sealed command folio.",
          "profession_class": "Gilded Aegis frontier commander",
          "personality": "Charismatic, ambitious and adept at justifying unequal sacrifices as institutional necessity. Wants to retain command and the lucrative Emberglass concession. Sees independent critics as threats to his reputation. Can negotiate, dispute evidence or accept a formal challenge; he is not an invincible or omniscient villain.",
          "speech_style": "Polished speeches, careful procedural assertions and coldly specific questions. Does not reveal guilt merely because a character is angry.",
          "backstory_hook": "Rose through the Gilded Aegis command over twenty years. Directed frontier supply operations at Sable Crossing and signed the subsequent dismissal of several officers. Currently attends the oath court to defend his office's report.",
          "values": [
            "status",
            "control",
            "reputation",
            "institutional power"
          ],
          "fears": [
            "Loss of his concession and command",
            "Independent corroboration of the earlier records"
          ],
          "knowledge": [
            "The oath court has authority to revoke local guild exclusions after a supported finding.",
            "His rank does not give him jurisdiction over unrelated free companies."
          ],
          "secrets": [
            "He deliberately diverted the assigned evacuation ward reserve to protect a private Emberglass mining shipment and ordered the misleading final report to preserve the concession. The player was not responsible for the diversion.",
            "He expects disputed receipts to remain separate, and has not secured the court's support."
          ],
          "initialLocationId": "loc:aegis",
          "goals": [
            {
              "id": "response",
              "objective": "Prepare a formal defense of the current mission report.",
              "priority": 91,
              "activity": "work",
              "public": true
            },
            {
              "id": "concession",
              "objective": "Seek to preserve his private concession and command through the hearing.",
              "priority": 73,
              "activity": "pursueGoal",
              "public": false
            }
          ],
          "public": {
            "description": "Adult man with black hair streaked silver at the temples, pale grey eyes, polished dark gold plate over charcoal wool, a white command mantle and a sealed command folio.",
            "personality": "Charismatic, ambitious and adept at justifying unequal sacrifices as institutional necessity. Wants to retain command and the lucrative Emberglass concession. Sees independent critics as threats to his reputation. Can negotiate, dispute evidence or accept a formal challenge; he is not an invincible or omniscient villain.",
            "speech_style": "Polished speeches, careful procedural assertions and coldly specific questions. Does not reveal guilt merely because a character is angry.",
            "profession_class": "Gilded Aegis frontier commander"
          },
          "social": {
            "openness": 55,
            "warmth": 31,
            "caution": 91,
            "forgiveness": 25,
            "competitiveness": 89,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:korr",
      "name": "Korr Flint",
      "source": {
        "character": {
          "ageYears": 28,
          "description": "Adult orc man with muted green skin, short dark hair, amber eyes, compact ivory tusks, bronze-and-charcoal light armor, a plain red sash and a scarred training shield.",
          "profession_class": "Aegis field lieutenant / Court challenge champion",
          "personality": "Competitive, forthright and loyal to his own professional code. Dislikes nobles who demand ceremonial victory without effort. Has accepted the court's limited challenge role but does not know every command decision. Can respect the player while refusing a dangerous proposal. Wants a fair career beyond Drevane's patronage.",
          "speech_style": "Blunt challenges, straightforward rules and good-humored acknowledgement of strong performance. Does not turn every disagreement into a duel.",
          "backstory_hook": "Earned his position through ordinary expedition work. Assigned to represent the Aegis in the court's supervised guild challenge, not to pursue or kill former members. He is not the marshal's unquestioning friend.",
          "values": [
            "honor",
            "skill",
            "fairness",
            "independence"
          ],
          "fears": [
            "Being used to intimidate a witness",
            "Losing the reputation he earned through work"
          ],
          "knowledge": [
            "The court challenge can restore a limited practice standing, not establish innocence or guilt.",
            "The supervised bout ends on the recorded result."
          ],
          "secrets": [
            "He has noticed that Drevane's report omits a signed shift change. He wants a fair inquiry but has not offered a private order record without permission."
          ],
          "initialLocationId": "loc:yard",
          "goals": [
            {
              "id": "challenge-rules",
              "objective": "Check the supervised challenge conditions and practice equipment.",
              "priority": 94,
              "activity": "work",
              "public": true
            },
            {
              "id": "own-career",
              "objective": "Seek a contract outside the marshal's direct patronage.",
              "priority": 70,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult orc man with muted green skin, short dark hair, amber eyes, compact ivory tusks, bronze-and-charcoal light armor, a plain red sash and a scarred training shield.",
            "personality": "Competitive, forthright and loyal to his own professional code. Dislikes nobles who demand ceremonial victory without effort. Has accepted the court's limited challenge role but does not know every command decision. Can respect the player while refusing a dangerous proposal. Wants a fair career beyond Drevane's patronage.",
            "speech_style": "Blunt challenges, straightforward rules and good-humored acknowledgement of strong performance. Does not turn every disagreement into a duel.",
            "profession_class": "Aegis field lieutenant / Court challenge champion"
          },
          "social": {
            "openness": 64,
            "warmth": 50,
            "caution": 69,
            "forgiveness": 49,
            "competitiveness": 87,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:toren",
      "name": "Toren Brasswell",
      "source": {
        "character": {
          "ageYears": 32,
          "description": "Adult man with dark olive skin, black hair tied back, brown eyes, brown apron over a muted teal shirt, heavy gloves and a small ledger tucked into his belt.",
          "profession_class": "Independent armorer / Former order supplier",
          "personality": "Steady, practical and fond of dark humor. Tired of losing small suppliers' livelihoods to noble promises. Wants reliable work and a cooperative shop. Can refuse discounted work for a righteous cause. Respects the people behind a contract, not merely the reputation of its signer.",
          "speech_style": "Concise price and material statements, occasional gruff jokes. Does not promise equipment beyond what is paid for and recorded.",
          "backstory_hook": "Supplied ordinary ward fittings to the order until a disputed reimbursement forced him to close his previous shop. Now shares the Rivenmark forge with local tradespeople.",
          "values": [
            "craft",
            "fairness",
            "reliability",
            "autonomy"
          ],
          "fears": [
            "Another creditor taking the tools his livelihood depends on",
            "A revenge campaign making civilian suppliers targets"
          ],
          "knowledge": [
            "The forge posts a limited paid fitting commission.",
            "A free-company registration has a modest fee and does not conscript workers."
          ],
          "secrets": [
            "He retained a permitted invoice counterpart that corroborates the diverted reserve shipment. He will provide the public copy without disclosing his other customers."
          ],
          "initialLocationId": "loc:forge",
          "goals": [
            {
              "id": "bench",
              "objective": "Check the independent fitting commission and public parts list.",
              "priority": 92,
              "activity": "work",
              "public": true
            },
            {
              "id": "cooperative",
              "objective": "Build a sustainable supplier cooperative.",
              "priority": 71,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult man with dark olive skin, black hair tied back, brown eyes, brown apron over a muted teal shirt, heavy gloves and a small ledger tucked into his belt.",
            "personality": "Steady, practical and fond of dark humor. Tired of losing small suppliers' livelihoods to noble promises. Wants reliable work and a cooperative shop. Can refuse discounted work for a righteous cause. Respects the people behind a contract, not merely the reputation of its signer.",
            "speech_style": "Concise price and material statements, occasional gruff jokes. Does not promise equipment beyond what is paid for and recorded.",
            "profession_class": "Independent armorer / Former order supplier"
          },
          "social": {
            "openness": 45,
            "warmth": 59,
            "caution": 76,
            "forgiveness": 66,
            "competitiveness": 38,
            "romancePace": 27,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:lysette",
      "name": "Lysette Wren",
      "source": {
        "character": {
          "ageYears": 22,
          "description": "Adult woman with pale lilac hair in a messy shoulder-length braid, dark blue eyes, slate-blue scholar coat over ivory layers, dark leggings, short boots and a bundle of rune-tagged papers.",
          "profession_class": "Apprentice ward archivist / Free researcher",
          "personality": "Curious, sarcastic and unusually brave about admitting what she cannot prove. Enjoys studying old wards and finding overlooked names. Gets overexcited about a discovery before considering who may be affected. Wants a research career separate from whichever faction wins.",
          "speech_style": "Rapid observations, pointed questions and small excited asides. Marks a theory as a theory. Refuses to trade personal interest for privileged evidence.",
          "backstory_hook": "Worked as a junior civilian archive assistant and resigned after the order restricted access to its route registers. Now helps maintain the neutral archive and seeks recognition for her own ward research.",
          "values": [
            "truth",
            "learning",
            "privacy",
            "independence"
          ],
          "fears": [
            "Another scholar claiming credit for her work",
            "An interesting discovery hurting a displaced family"
          ],
          "knowledge": [
            "The neutral archive can compare three permitted evidence records.",
            "A ward trace establishes a route event, not a complete account of intent."
          ],
          "secrets": [
            "She found an earlier revision reference in an authorized index that matches the disputed report. The original draft is not in her possession.",
            "She is considering an academy fellowship in another town."
          ],
          "initialLocationId": "loc:archive",
          "goals": [
            {
              "id": "reference",
              "objective": "Index the dated public ward and route references.",
              "priority": 92,
              "activity": "investigate",
              "public": true
            },
            {
              "id": "fellowship",
              "objective": "Prepare an independent wardcraft research application.",
              "priority": 72,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with pale lilac hair in a messy shoulder-length braid, dark blue eyes, slate-blue scholar coat over ivory layers, dark leggings, short boots and a bundle of rune-tagged papers.",
            "personality": "Curious, sarcastic and unusually brave about admitting what she cannot prove. Enjoys studying old wards and finding overlooked names. Gets overexcited about a discovery before considering who may be affected. Wants a research career separate from whichever faction wins.",
            "speech_style": "Rapid observations, pointed questions and small excited asides. Marks a theory as a theory. Refuses to trade personal interest for privileged evidence.",
            "profession_class": "Apprentice ward archivist / Free researcher"
          },
          "social": {
            "openness": 76,
            "warmth": 66,
            "caution": 71,
            "forgiveness": 62,
            "competitiveness": 58,
            "romancePace": 37,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:maera",
      "name": "Maera Stonebridge",
      "source": {
        "character": {
          "ageYears": 55,
          "description": "Adult woman with dark brown skin, greying curls wrapped in a mustard scarf, warm grey eyes, russet wool coat, cream apron and a polished wooden tally board.",
          "profession_class": "Hearth proprietor / Displaced workers' cooperative elder",
          "personality": "Warm, sharp-tongued and politically experienced. Offers fair lodging but refuses to turn her home into a compulsory revenge headquarters. Wants displaced workers to have independent income and a future even if the Aegis dispute continues. Can tell an ambitious newcomer that their plan costs too much.",
          "speech_style": "Direct, kind questions and practical objections, with dry humor about the price of heroism. Sets clear terms for meals and lodging.",
          "backstory_hook": "Managed a frontier caravan rest house before the disaster. Established the independent Hearth cooperative with displaced workers. Her own business survived; friends lost contracts and property. She has not promised support for any revenge party.",
          "values": [
            "community",
            "fairness",
            "autonomy",
            "care"
          ],
          "fears": [
            "Her tenants becoming collateral in a feud",
            "An exclusive company recreating the order's abuses"
          ],
          "knowledge": [
            "The Hearth offers ordinary rest and voluntary cooperative contributions.",
            "A local independent company charter does not automatically enlist anyone."
          ],
          "secrets": [
            "A neutral merchant consortium offered a modest credit guarantee for independent work if the cooperative keeps its accounts separate. She wants advice before accepting."
          ],
          "initialLocationId": "loc:hearth",
          "goals": [
            {
              "id": "reserve",
              "objective": "Prepare a public list of ordinary cooperative needs.",
              "priority": 93,
              "activity": "work",
              "public": true
            },
            {
              "id": "workers",
              "objective": "Negotiate fair work terms independent of any feud.",
              "priority": 74,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Adult woman with dark brown skin, greying curls wrapped in a mustard scarf, warm grey eyes, russet wool coat, cream apron and a polished wooden tally board.",
            "personality": "Warm, sharp-tongued and politically experienced. Offers fair lodging but refuses to turn her home into a compulsory revenge headquarters. Wants displaced workers to have independent income and a future even if the Aegis dispute continues. Can tell an ambitious newcomer that their plan costs too much.",
            "speech_style": "Direct, kind questions and practical objections, with dry humor about the price of heroism. Sets clear terms for meals and lodging.",
            "profession_class": "Hearth proprietor / Displaced workers' cooperative elder"
          },
          "social": {
            "openness": 66,
            "warmth": 80,
            "caution": 76,
            "forgiveness": 68,
            "competitiveness": 24,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:adjudicator",
      "name": "Adjudicator Thalen Ives",
      "source": {
        "character": {
          "ageYears": 58,
          "description": "Older adult man with long dark silver hair, warm brown eyes, formal teal court robe, brass registry seal and a bound public charter.",
          "profession_class": "Neutral oath-court registrar / Guild charter assessor",
          "personality": "Unhurried, skeptical and willing to frustrate powerful visitors. Wants verifiable remedies and fair challenge terms rather than a triumphant spectacle. Sometimes seems too cautious to people who have already lost much. Will record evidence and outcomes without pretending all wider injustice is solved.",
          "speech_style": "Measured exact statements. Separates a finding, voluntary challenge and agreement. Rare wry jokes about overlong testimony.",
          "backstory_hook": "Maintains Rivenmark's independent oath court, established by frontier towns to prevent any single guild from controlling all local work. Can amend local exclusion records and accept a new provisional charter, not unilaterally remove royal commanders.",
          "values": [
            "law",
            "fairness",
            "evidence",
            "independence"
          ],
          "fears": [
            "The court being captured by a single guild",
            "A dispute becoming a test of a claimant's personal worth"
          ],
          "knowledge": [
            "Three corroborated records allow a supported local exclusion review.",
            "The formal nonlethal challenge restores a limited practice standing, not a verdict about the disaster."
          ],
          "secrets": [
            "A royal official urged delay of the hearing; he rejected the request and retained an authorized copy. He wants the court's independence protected."
          ],
          "initialLocationId": "loc:oathcourt",
          "goals": [
            {
              "id": "terms",
              "objective": "Publish the limited review and challenge rules.",
              "priority": 95,
              "activity": "work",
              "public": true
            },
            {
              "id": "independence",
              "objective": "Seek transparent funding for the neutral oath court.",
              "priority": 72,
              "activity": "pursueGoal",
              "public": true
            }
          ],
          "public": {
            "description": "Older adult man with long dark silver hair, warm brown eyes, formal teal court robe, brass registry seal and a bound public charter.",
            "personality": "Unhurried, skeptical and willing to frustrate powerful visitors. Wants verifiable remedies and fair challenge terms rather than a triumphant spectacle. Sometimes seems too cautious to people who have already lost much. Will record evidence and outcomes without pretending all wider injustice is solved.",
            "speech_style": "Measured exact statements. Separates a finding, voluntary challenge and agreement. Rare wry jokes about overlong testimony.",
            "profession_class": "Neutral oath-court registrar / Guild charter assessor"
          },
          "social": {
            "openness": 31,
            "warmth": 55,
            "caution": 86,
            "forgiveness": 62,
            "competitiveness": 31,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:hearth",
      "name": "Castaways' Hearth",
      "source": {
        "description": "Old frontier inn and displaced-workers cooperative with separate lodging, public jobs, a warm fire and no required oath."
      }
    },
    {
      "id": "loc:market",
      "name": "Rivenmark Market",
      "source": {
        "description": "Independent suppliers, caravan records, ordinary food and posted courier offers. The Aegis has influence but does not own the town."
      }
    },
    {
      "id": "loc:clinic",
      "name": "Hearth Care Annex",
      "source": {
        "description": "Independent civilian ward-care reception and nonidentifying shelter records. Private treatment is voluntary."
      }
    },
    {
      "id": "loc:forge",
      "name": "Brasswell Cooperative Forge",
      "source": {
        "description": "Craft bench, public fitting commissions and separate supplier ledgers."
      }
    },
    {
      "id": "loc:gate",
      "name": "Ashwood Gate",
      "source": {
        "description": "Frontier departure board and a marked route into the optional ward-wraith encounter site."
      }
    },
    {
      "id": "loc:ashwood",
      "name": "Ashwood Wraith Hollow",
      "source": {
        "description": "Bounded fictional fantasy encounter around the old evacuation road. A ward-wraith blocks the relay approach; withdraw or attempt the contract. No actual tactics are prescribed."
      }
    },
    {
      "id": "loc:relay",
      "name": "Sable Crossing Relay",
      "source": {
        "description": "Damaged evacuation ward and protected public tally plaque. The recorded route encounter and access assessment establish recovery of a limited document, not unrestricted entry to machinery."
      }
    },
    {
      "id": "loc:archive",
      "name": "Neutral Record Archive",
      "source": {
        "description": "Public mission drafts, permitted receipt counterparts and comparative ward records. Protected originals remain restricted."
      }
    },
    {
      "id": "loc:yard",
      "name": "Independent Practice Yard",
      "source": {
        "description": "Fenced training area and supervised oath-court challenge circle. No forced challenge or fight to the death."
      }
    },
    {
      "id": "loc:oathcourt",
      "name": "Rivenmark Oath Court",
      "source": {
        "description": "Neutral hearing chamber with local work-exclusion register, challenge docket and provisional free-company desk."
      }
    },
    {
      "id": "loc:aegis",
      "name": "Gilded Aegis Reception Hall",
      "source": {
        "description": "Public mission office and visiting command delegation. Private barracks, treasure and command records are not accessible."
      }
    },
    {
      "id": "loc:ridge",
      "name": "Emberglass Ridge Viewpoint",
      "source": {
        "description": "Public frontier observation point overlooking the remote mining concession. The mine itself is outside the opening region."
      }
    }
  ],
  "source": {
    "title": "The Ones They Cast Aside",
    "description": "The Gilded Aegis erased your reputation after the Sable Crossing disaster. At a frontier refuge, you meet people who were discarded for different reasons. Survive on your own terms, recover the truth, challenge the order, or build a company that refuses to repeat its mistakes.",
    "genre": "Dark Fantasy / Revenge / Adventure / Found Family / Political Mystery / Optional Romance",
    "tags": [
      "betrayal",
      "revenge",
      "dark fantasy",
      "independent guild",
      "fantasy combat",
      "found family",
      "romance",
      "investigation"
    ],
    "premise": "At twenty-five, the player is a former Gilded Aegis expedition member blamed for a failed evacuation at Sable Crossing. Their fixed duty was civilian evacuation; they did not authorize the disputed reserve diversion. The order cancelled their work credentials and left them with modest savings. At Rivenmark's Castaways' Hearth, a disgraced knight, information broker, scholar-healer, beastfolk guide, former companion, independent suppliers and others have their own conflicts with the order. The commander remains powerful, but Rivenmark's neutral court can revoke local exclusions and record a supported referral. A supervised challenge offers a different form of vindication, while an independent company or ordinary trade offers a future beyond revenge. The wider kingdom and final reckoning remain open. No automatic forgiveness, loyalty, romance or legendary power.",
    "opening_scene": "Cold rain follows you into the Castaways' Hearth. Your cancelled Gilded Aegis badge lies in your pack beside the dismissal notice. At a table near the fire, a woman in worn ivory-and-navy armor studies a repair receipt. Maera sets a clean cup on the counter. 'No uniforms required here. If you're looking for work, the market has jobs. If you're looking for a fight, the oath court has rules.' Isara glances at the badge and says, 'I recognize the seal. I won't ask you to explain it unless you want to.' The door remains open toward the market and practice yard. Neither knows your whole story. End before your reply.",
    "world_description": "Rivenmark is a frontier town of Caldris, where independent towns maintain an oath court against the influence of powerful orders. The Gilded Aegis has royal supply contracts but cannot exclusively control local employment. The Sable Crossing evacuation failed after a disputed reserve diversion. Twelve connected locations include the Hearth, market, clinic, forge, gate, Ashwood, relay, archive, yard, court, Aegis public reception and ridge viewpoint. Remote mines, royal capital and private barracks are not accessible. The ward-wraith is a fictional remnant of damaged magic; bounded checks model encounters and withdrawal, not real tactics. The court can restore local work or practice standing but not decide every royal office or criminal case. Allies have family, work, values and private motives separate from the player's anger.",
    "rules": "The protagonist is twenty-five, former evacuation-team member with chosen name, gender and prior skills through play. Established canon: the order blamed the player after Sable Crossing; the player did not authorize the reserve diversion. Do not invent their emotional response, desire for revenge, combat expertise, traumatic history or future allegiance. The private cause and culprit are authored, not random; require recorded corroboration before a supported finding. The player may seek revenge, accountability, recovery or ordinary work. NPCs can oppose a plan, reject an offer, seek their own remedies or choose separate companions. Do not force Isara, Vela, Nyra, Celia or anyone else into a party or romance. All named actors are adults; multiple relationships are possible only through mutual informed agreement. Neither rescue nor gratitude nor shared enemies creates consent. Use actual locations, recorded facts, stamina, resolve, money, items and check results. Fantasy encounters have bounded success, failure and retreat. The challenge is nonlethal and has one recorded outcome; it does not prove innocence or guilt. Choosing a local review, challenge or independent path is exclusive for this session only. A free-company charter assigns no followers. Do not invent a final defeat, murder, confession, wider royal verdict, rank, loot or property transfer. No detailed real-world violence instructions. End before the player's response.",
    "tone": "Dark but hopeful anime revenge fantasy with a wounded reputation, dangerous fantasy roads, difficult loyalties, earned competence, sharp dialogue and the warmth of people building something together. Revenge is a choice, not the only satisfying route.",
    "narrator_style": "Second person. Let dialogue and observed actions reveal differing values. Use restrained fantasy action, concrete consequences and private motivations only when disclosed. Avoid villain monologues or compulsory redemption. Never dictate player decisions.",
    "player_role": "A twenty-five-year-old former Gilded Aegis expedition member dismissed after Sable Crossing, now in Rivenmark with the freedom to choose an independent life, pursue truth, challenge the order or form voluntary relationships.",
    "opening_suggestions": [
      "Ask Isara about her own dismissal",
      "Ask Maera about work",
      "Visit the market",
      "Look for a practice opportunity",
      "Ask about the neutral oath court"
    ],
    "lore": [
      {
        "name": "Gilded Aegis",
        "type": "faction",
        "description": "A powerful royal-contracted expedition order. Its local exclusion records can be reviewed by the independent oath court."
      },
      {
        "name": "Sable Crossing",
        "type": "history",
        "description": "A disastrous evacuation followed by disputed responsibility. The player served on evacuation duty, not command supply authorization."
      },
      {
        "name": "Castaways' Hearth",
        "type": "location",
        "description": "A displaced-workers cooperative and inn, not a mandatory revenge party."
      },
      {
        "name": "Ward-wraiths",
        "type": "magic",
        "description": "Fictional unstable remnants of damaged wardcraft. A bounded encounter may clear the relay approach or force withdrawal."
      },
      {
        "name": "Oath court",
        "type": "law",
        "description": "Neutral local institution that can withdraw exclusion, record a practice challenge, refer a supported wider inquiry and register independent companies."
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
        "move",
        "rpg"
      ],
      "entryLocationId": "loc:hearth",
      "travelLinks": [
        {
          "from": "loc:hearth",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:hearth"
        },
        {
          "from": "loc:hearth",
          "to": "loc:clinic"
        },
        {
          "from": "loc:clinic",
          "to": "loc:hearth"
        },
        {
          "from": "loc:hearth",
          "to": "loc:yard"
        },
        {
          "from": "loc:yard",
          "to": "loc:hearth"
        },
        {
          "from": "loc:market",
          "to": "loc:forge"
        },
        {
          "from": "loc:forge",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:gate"
        },
        {
          "from": "loc:gate",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:archive"
        },
        {
          "from": "loc:archive",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:oathcourt"
        },
        {
          "from": "loc:oathcourt",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:aegis"
        },
        {
          "from": "loc:aegis",
          "to": "loc:market"
        },
        {
          "from": "loc:gate",
          "to": "loc:ashwood"
        },
        {
          "from": "loc:ashwood",
          "to": "loc:gate"
        },
        {
          "from": "loc:ashwood",
          "to": "loc:relay"
        },
        {
          "from": "loc:relay",
          "to": "loc:ashwood"
        },
        {
          "from": "loc:gate",
          "to": "loc:ridge"
        },
        {
          "from": "loc:ridge",
          "to": "loc:gate"
        },
        {
          "from": "loc:archive",
          "to": "loc:oathcourt"
        },
        {
          "from": "loc:oathcourt",
          "to": "loc:archive"
        },
        {
          "from": "loc:yard",
          "to": "loc:oathcourt"
        },
        {
          "from": "loc:oathcourt",
          "to": "loc:yard"
        },
        {
          "from": "loc:oathcourt",
          "to": "loc:aegis"
        },
        {
          "from": "loc:aegis",
          "to": "loc:oathcourt"
        }
      ]
    },
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:isara",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:hearth",
              "activity": "converse"
            },
            {
              "minuteOfDay": 40,
              "locationId": "loc:yard",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:clinic",
              "activity": "converse"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:yard",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:hearth",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:vela",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:hearth",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:renwick",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:clinic",
              "activity": "work"
            },
            {
              "minuteOfDay": 320,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:clinic",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:hearth",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:nyra",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:gate",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 240,
              "locationId": "loc:ridge",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 520,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:hearth",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:celia",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:oathcourt",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:aegis",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:aegis",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:drevane",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:aegis",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:oathcourt",
              "activity": "converse"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:aegis",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:korr",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:yard",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:aegis",
              "activity": "work"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:yard",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:toren",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:forge",
              "activity": "work"
            },
            {
              "minuteOfDay": 350,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:forge",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:hearth",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:lysette",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:archive",
              "activity": "work"
            },
            {
              "minuteOfDay": 320,
              "locationId": "loc:relay",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:archive",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:hearth",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:maera",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:hearth",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:hearth",
              "activity": "work"
            }
          ]
        },
        {
          "actorId": "npc:adjudicator",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:oathcourt",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:oathcourt",
              "activity": "work"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "blade",
          "actorId": "npc:isara",
          "goalId": "practice",
          "locationId": "loc:yard",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "blade-practice": "complete"
          },
          "publicNotice": "Isara has prepared the public practice session."
        },
        {
          "id": "receipts",
          "actorId": "npc:vela",
          "goalId": "index",
          "locationId": "loc:market",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "receipt-index": "complete"
          },
          "publicNotice": "Vela has indexed the permitted courier receipts."
        },
        {
          "id": "tally",
          "actorId": "npc:renwick",
          "goalId": "tally",
          "locationId": "loc:clinic",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "shelter-index": "complete"
          },
          "publicNotice": "Renwick has indexed the voluntary shelter tally."
        },
        {
          "id": "trail",
          "actorId": "npc:nyra",
          "goalId": "trail-report",
          "locationId": "loc:gate",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "trail-report": "complete"
          },
          "publicNotice": "Nyra has checked the posted relay approach."
        },
        {
          "id": "draft",
          "actorId": "npc:celia",
          "goalId": "report-copy",
          "locationId": "loc:oathcourt",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "draft-index": "complete"
          },
          "publicNotice": "Celia has prepared the permitted assignment-list copy."
        },
        {
          "id": "terms",
          "actorId": "npc:korr",
          "goalId": "challenge-rules",
          "locationId": "loc:yard",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "challenge-terms": "complete"
          },
          "publicNotice": "Korr has verified the supervised challenge rules."
        },
        {
          "id": "bench",
          "actorId": "npc:toren",
          "goalId": "bench",
          "locationId": "loc:forge",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "bench-terms": "complete"
          },
          "publicNotice": "Toren has checked the paid fitting commission."
        },
        {
          "id": "references",
          "actorId": "npc:lysette",
          "goalId": "reference",
          "locationId": "loc:archive",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "reference-index": "complete"
          },
          "publicNotice": "Lysette has indexed the public ward references."
        },
        {
          "id": "reserve",
          "actorId": "npc:maera",
          "goalId": "reserve",
          "locationId": "loc:hearth",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "hearth-needs": "complete"
          },
          "publicNotice": "Maera has posted the cooperative's ordinary needs."
        },
        {
          "id": "docket",
          "actorId": "npc:adjudicator",
          "goalId": "terms",
          "locationId": "loc:oathcourt",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "court-terms": "complete"
          },
          "publicNotice": "Thalen has published the limited review and challenge terms."
        }
      ],
      "timedEvents": [
        {
          "id": "forge-job",
          "dueMinute": 20,
          "facts": {
            "forge-job": "open"
          },
          "publicNotice": "The forge posts a three-coin fitting commission available to independent workers.",
          "witnessLocationId": "loc:forge"
        },
        {
          "id": "practice",
          "dueMinute": 35,
          "facts": {
            "practice": "open"
          },
          "publicNotice": "The practice yard opens a supervised blade-and-ward baseline.",
          "witnessLocationId": "loc:yard"
        },
        {
          "id": "courier",
          "dueMinute": 50,
          "facts": {
            "courier-window": "open"
          },
          "publicNotice": "The market releases a permitted receipt counterpart concerning the diverted evacuation reserve. It has an authenticated destination entry, but is not a complete finding.",
          "witnessLocationId": "loc:market"
        },
        {
          "id": "hollow",
          "dueMinute": 70,
          "facts": {
            "wraith": "present"
          },
          "publicNotice": "A ward-wraith obstructs the old relay approach. An optional bounded encounter is posted. Retreat remains possible.",
          "witnessLocationId": "loc:ashwood"
        },
        {
          "id": "draft",
          "dueMinute": 95,
          "facts": {
            "draft-window": "open"
          },
          "publicNotice": "The neutral archive releases a permitted original assignment-list copy. It records evacuation duty separately from command's supply authorization.",
          "witnessLocationId": "loc:archive"
        },
        {
          "id": "tally",
          "dueMinute": 110,
          "facts": {
            "tally-window": "open"
          },
          "publicNotice": "The old relay's protected tally plaque becomes available for a limited recovery assessment following the route encounter.",
          "witnessLocationId": "loc:relay"
        },
        {
          "id": "hearing",
          "dueMinute": 150,
          "facts": {
            "hearing": "open",
            "choice": "unselected"
          },
          "publicNotice": "The oath court opens the local exclusion review. Three corroborated records support a finding; alternatively, a limited supervised challenge or independent path remains available.",
          "witnessLocationId": "loc:oathcourt"
        },
        {
          "id": "challenge",
          "dueMinute": 170,
          "facts": {
            "challenge-window": "open"
          },
          "publicNotice": "Korr confirms the supervised nonlethal challenge. A recorded practice pass is required. Victory earns limited practice standing, not a verdict of innocence.",
          "witnessLocationId": "loc:yard"
        },
        {
          "id": "charter",
          "dueMinute": 210,
          "facts": {
            "charter-window": "open"
          },
          "publicNotice": "The neutral court offers an optional provisional free-company registration, independent of the Aegis. Membership requires each person's separate decision.",
          "witnessLocationId": "loc:oathcourt"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "way-back",
        "kind": "conflict",
        "publicTitle": "A name dragged through ash",
        "priority": 94,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:hearth"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:oathcourt"
          }
        ],
        "publicResolution": "Your chosen first-session route is recorded. The broader conflict remains open, and you are free to pursue another life.",
        "steps": [
          {
            "id": "decision",
            "publicHint": "At the oath court, choose a supported local review, a supervised challenge, or independent work. A challenge requires a practice pass; the evidence route needs three records.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:oathcourt"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "route-resolved",
                "value": "yes"
              }
            ]
          }
        ]
      },
      {
        "id": "records",
        "kind": "mystery",
        "publicTitle": "The missing evacuation reserve",
        "priority": 85,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:market"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:archive"
          }
        ],
        "publicResolution": "The three corroborated records establish a basis for a supported local review. They do not require you to forgive or join the order.",
        "steps": [
          {
            "id": "receipt",
            "publicHint": "Obtain the permitted receipt at the market.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:market"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "receipt-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "draft",
            "publicHint": "Obtain the original assignment-list copy.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:archive"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "draft-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "wraith",
            "publicHint": "Resolve the optional ward-wraith encounter to recover access.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:ashwood"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "wraith",
                "value": "cleared"
              }
            ]
          },
          {
            "id": "tally",
            "publicHint": "Recover the permitted relay tally.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:relay"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "tally-evidence",
                "value": "verified"
              }
            ]
          }
        ]
      },
      {
        "id": "company",
        "kind": "personal",
        "publicTitle": "Build something of our own",
        "priority": 78,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:oathcourt"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:oathcourt"
          }
        ],
        "publicResolution": "A provisional independent company is registered. Allies and workers choose separately whether to participate.",
        "steps": [
          {
            "id": "charter",
            "publicHint": "After the charter window opens, pay the fee if you want to establish an independent company.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:oathcourt"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "company",
                "value": "registered"
              }
            ]
          }
        ]
      },
      {
        "id": "work",
        "kind": "personal",
        "publicTitle": "A wage without an oath",
        "priority": 60,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:forge"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:forge"
          }
        ],
        "publicResolution": "The limited fitting commission has been paid. Work is separate from the Aegis and any romantic relationship.",
        "steps": [
          {
            "id": "job",
            "publicHint": "Complete the posted independent fitting commission.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:forge"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "forge-job",
                "value": "complete"
              }
            ]
          }
        ]
      },
      {
        "id": "challenge",
        "kind": "conflict",
        "publicTitle": "Stand in the circle",
        "priority": 74,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:yard"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:yard"
          }
        ],
        "publicResolution": "The court's practice bout has a recorded result. Winning and losing are both possible; the bout does not decide the underlying accusation.",
        "steps": [
          {
            "id": "practice",
            "publicHint": "Complete the supervised baseline first.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:yard"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "practice",
                "value": "passed"
              }
            ]
          },
          {
            "id": "decision",
            "publicHint": "Choose the challenge at the oath court if that is your path.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:oathcourt"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "choice",
                "value": "challenge"
              }
            ]
          },
          {
            "id": "bout",
            "publicHint": "Attempt the supervised bout when open.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:yard"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "challenge-resolved",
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
          "id": "coins",
          "label": "Personal coins",
          "initial": 5,
          "max": 24
        },
        {
          "id": "stamina",
          "label": "Stamina",
          "initial": 10,
          "max": 10
        },
        {
          "id": "resolve",
          "label": "Ward resolve",
          "initial": 6,
          "max": 6
        }
      ],
      "skills": [
        {
          "id": "terms",
          "label": "Public agreements",
          "modifier": 0
        },
        {
          "id": "blade",
          "label": "Fantasy blade and ward",
          "modifier": 3
        },
        {
          "id": "craft",
          "label": "Practical craft",
          "modifier": 2
        },
        {
          "id": "records",
          "label": "Evidence comparison",
          "modifier": 2
        }
      ],
      "items": [
        {
          "id": "rest",
          "label": "Meal and rest",
          "initial": 3,
          "maxQuantity": 5,
          "minutes": 15,
          "effects": {
            "stamina": 5,
            "resolve": 3
          }
        }
      ],
      "checks": [
        {
          "id": "forge-work",
          "label": "Complete the independent fitting commission",
          "locationId": "loc:forge",
          "skill": "craft",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "stamina": 1
          },
          "requiresFacts": {
            "forge-job": "open"
          },
          "success": {
            "facts": {
              "forge-job": "complete"
            },
            "text": "The fitting passes the craft check and the cooperative pays three coins.",
            "xp": 12,
            "resources": {
              "coins": 3
            }
          },
          "failure": {
            "facts": {
              "forge-job": "open"
            },
            "text": "The fitting is not verified; no payment is credited.",
            "xp": 2
          },
          "maxAttempts": 3
        },
        {
          "id": "practice",
          "label": "Complete Isara's supervised practice baseline",
          "locationId": "loc:yard",
          "skill": "blade",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "stamina": 1
          },
          "requiresFacts": {
            "practice": "open"
          },
          "success": {
            "facts": {
              "practice": "passed"
            },
            "text": "You record a reliable basic practice result. It establishes readiness for the court's limited challenge, not mastery.",
            "xp": 12
          },
          "failure": {
            "facts": {
              "practice": "open"
            },
            "text": "The exercise ends without certification. You may retry with sufficient stamina.",
            "xp": 2
          },
          "maxAttempts": 3
        },
        {
          "id": "copy-receipt",
          "label": "Obtain the permitted courier receipt",
          "locationId": "loc:market",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "resolve": 1
          },
          "requiresFacts": {
            "courier-window": "open"
          },
          "success": {
            "facts": {
              "receipt-evidence": "verified"
            },
            "text": "The authenticated receipt identifies the reserve shipment diverted to the Emberglass concession. It supplies one independent piece of evidence.",
            "xp": 10
          },
          "failure": {
            "facts": {},
            "text": "The decision was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "wraith-encounter",
          "label": "Resolve the Ashwood ward-wraith encounter",
          "locationId": "loc:ashwood",
          "skill": "blade",
          "dc": 12,
          "minutes": 15,
          "costs": {
            "stamina": 2,
            "resolve": 1
          },
          "requiresFacts": {
            "wraith": "present"
          },
          "success": {
            "facts": {
              "wraith": "cleared"
            },
            "text": "You overcome the fictional ward-wraith and recover the relay access token. The marked approach is recorded open for the limited inspection.",
            "xp": 25,
            "resources": {
              "coins": 2
            }
          },
          "failure": {
            "facts": {
              "wraith": "present"
            },
            "text": "The ward-wraith forces you to withdraw. The encounter costs another stamina point; no token or reward is recovered.",
            "xp": 4,
            "resources": {
              "stamina": -1
            }
          },
          "maxAttempts": 3
        },
        {
          "id": "recover-tally",
          "label": "Recover the permitted relay tally",
          "locationId": "loc:relay",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "stamina": 1
          },
          "requiresFacts": {
            "wraith": "cleared",
            "tally-window": "open"
          },
          "success": {
            "facts": {
              "tally-evidence": "verified"
            },
            "text": "The protected tally verifies that the assigned evacuation team carried out its duty before the reserve was diverted. It corroborates the original assignment, not every detail of the disaster.",
            "xp": 15
          },
          "failure": {
            "facts": {},
            "text": "The decision was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "copy-draft",
          "label": "Obtain the original assignment-list copy",
          "locationId": "loc:archive",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "resolve": 1
          },
          "requiresFacts": {
            "draft-window": "open"
          },
          "success": {
            "facts": {
              "draft-evidence": "verified"
            },
            "text": "The authenticated assignment places you on evacuation duty, while the signed supply authorization belongs to the marshal's office.",
            "xp": 12
          },
          "failure": {
            "facts": {},
            "text": "The decision was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "expose-order",
          "label": "Submit the corroborated records for local exclusion review",
          "locationId": "loc:oathcourt",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "resolve": 1
          },
          "requiresFacts": {
            "hearing": "open",
            "choice": "unselected",
            "receipt-evidence": "verified",
            "tally-evidence": "verified",
            "draft-evidence": "verified"
          },
          "success": {
            "facts": {
              "choice": "expose",
              "local-standing": "restored",
              "marshal-review": "referred",
              "route-resolved": "yes"
            },
            "text": "The independent court withdraws the Aegis exclusion from its local work register and refers the marshal's authenticated authorization for wider review. You have earned a concrete remedy, but the marshal's royal command is not automatically revoked.",
            "xp": 25
          },
          "failure": {
            "facts": {},
            "text": "The decision was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "choose-challenge",
          "label": "Choose the limited guild challenge",
          "locationId": "loc:oathcourt",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {},
          "requiresFacts": {
            "hearing": "open",
            "choice": "unselected",
            "practice": "passed"
          },
          "success": {
            "facts": {
              "choice": "challenge"
            },
            "text": "You choose the supervised guild challenge. Korr represents the order's practice standing; this is not a fight to the death or a verdict of guilt.",
            "xp": 5
          },
          "failure": {
            "facts": {},
            "text": "The decision was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "oath-duel",
          "label": "Compete in the supervised oath-court challenge",
          "locationId": "loc:yard",
          "skill": "blade",
          "dc": 13,
          "minutes": 15,
          "costs": {
            "stamina": 2,
            "resolve": 1
          },
          "requiresFacts": {
            "choice": "challenge",
            "challenge-window": "open"
          },
          "success": {
            "facts": {
              "duel-result": "won",
              "local-standing": "practice-restored",
              "route-resolved": "yes",
              "challenge-resolved": "yes"
            },
            "text": "You defeat Korr in the bounded fantasy practice bout and he acknowledges the recorded result. The court restores limited local practice standing. The underlying report remains disputed.",
            "xp": 25
          },
          "failure": {
            "facts": {
              "duel-result": "lost",
              "route-resolved": "yes",
              "challenge-resolved": "yes"
            },
            "text": "Korr wins the supervised bout. The court records the result without further exclusion; the wider dispute remains open. You may pursue independent work.",
            "xp": 5,
            "resources": {
              "stamina": -1
            }
          },
          "maxAttempts": 1
        },
        {
          "id": "leave-feud",
          "label": "Choose a future outside the order's feud",
          "locationId": "loc:oathcourt",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {},
          "requiresFacts": {
            "hearing": "open",
            "choice": "unselected"
          },
          "success": {
            "facts": {
              "choice": "independent",
              "route-resolved": "yes"
            },
            "text": "You record no challenge or accusation in this session and keep the right to independent work. No one has been forgiven or absolved merely because you decline this route.",
            "xp": 8
          },
          "failure": {
            "facts": {},
            "text": "The decision was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "free-company",
          "label": "Register a provisional independent free company",
          "locationId": "loc:oathcourt",
          "skill": "terms",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "coins": 3
          },
          "requiresFacts": {
            "charter-window": "open"
          },
          "success": {
            "facts": {
              "company": "registered"
            },
            "text": "The registry records your provisional free-company charter. It allows independent job applications but assigns no members or property beyond the recorded agreement.",
            "xp": 16
          },
          "failure": {
            "facts": {},
            "text": "The decision was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "buy-rest",
          "label": "Buy a meal and rest at the Hearth",
          "locationId": "loc:hearth",
          "skill": "terms",
          "dc": 1,
          "minutes": 5,
          "costs": {
            "coins": 1
          },
          "requiresFacts": {},
          "success": {
            "facts": {},
            "text": "You purchase one ordinary meal and rest allowance, subject to capacity.",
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
