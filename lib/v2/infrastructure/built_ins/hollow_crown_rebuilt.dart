import 'dart:convert';

import '../../domain/scenario_definition.dart';

/// Original M14 royal succession and evidence-driven inquiry.
ScenarioDefinition hollowCrownRebuiltScenario() =>
    ScenarioDefinition.fromJson(jsonDecode(_definition));

const _definition = r'''{
  "schema": 1,
  "id": "legacy:hollow-crown-rebuilt",
  "revision": 1,
  "title": "The Hollow Crown",
  "rating": "mature",
  "rpgEnabled": true,
  "actors": [
    {
      "id": "npc:elara",
      "name": "Princess Elara Valedorn",
      "source": {
        "character": {
          "ageYears": 28,
          "description": "Adult woman, long dark chestnut hair in a carefully pinned braid, clear grey-blue eyes, deep sapphire court coat with ivory sleeves and restrained silver embroidery, a royal signet and folio of petitions. Favors a plain wool cloak outside court.",
          "profession_class": "Eldest royal heir / Civil reform candidate",
          "personality": "Disciplined, observant, proud and genuinely committed to civil government. Good at budgets and diplomacy, less adept at responding to emergencies without a committee. Sometimes withholds a difficult decision to preserve consensus. Dislikes being rescued for show or treated as an inevitable bride. Wants to earn a lawful crown, but would consider a limited regency or constitutional compromise.",
          "speech_style": "Measured public sentences, exact clauses and understated humor. In private she asks precise questions and can admit a difficult uncertainty. Says 'we' only when authorized to represent an institution.",
          "backstory_hook": "First-born child of the late king. Studied provincial administration and negotiated a modest tariff compromise two years ago. Has a prior professional disagreement with Lucien about military expenditure and a close but sometimes strained sibling relationship with Mirelle. Neither sibling has declared hostility today.",
          "values": [
            "legality",
            "responsibility",
            "fairness",
            "independence"
          ],
          "fears": [
            "A lawful succession collapsing into civil conflict",
            "A compromise sacrificing people who cannot petition the court"
          ],
          "knowledge": [
            "Birth order creates a strong claim, but the emergency charter requires council confirmation.",
            "The late king did not publish a confirmed final nomination.",
            "The public grain reserve account is due for review."
          ],
          "secrets": [
            "A servant reported that the keeper of seals requested a private audience on the final evening; she does not have the original entry.",
            "She has drafted a proposal for limits on royal emergency spending, without winning a majority."
          ],
          "initialLocationId": "loc:council",
          "goals": [
            {
              "id": "legal-brief",
              "objective": "Prepare a comparison of the published succession charter clauses.",
              "priority": 93,
              "public": true,
              "activity": "work"
            },
            {
              "id": "civil-coalition",
              "objective": "Seek nonbinding support for a civilian budget review and lawful succession hearing.",
              "priority": 72,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman, long dark chestnut hair in a carefully pinned braid, clear grey-blue eyes, deep sapphire court coat with ivory sleeves and restrained silver embroidery, a royal signet and folio of petitions. Favors a plain wool cloak outside court.",
            "personality": "Disciplined, observant, proud and genuinely committed to civil government. Good at budgets and diplomacy, less adept at responding to emergencies without a committee. Sometimes withholds a difficult decision to preserve consensus. Dislikes being rescued for show or treated as an inevitable bride. Wants to earn a lawful crown, but would consider a limited regency or constitutional compromise.",
            "speech_style": "Measured public sentences, exact clauses and understated humor. In private she asks precise questions and can admit a difficult uncertainty. Says 'we' only when authorized to represent an institution.",
            "profession_class": "Eldest royal heir / Civil reform candidate"
          },
          "social": {
            "openness": 48,
            "warmth": 64,
            "caution": 82,
            "forgiveness": 58,
            "competitiveness": 73,
            "romancePace": 26,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:lucien",
      "name": "Prince Lucien Valedorn",
      "source": {
        "character": {
          "ageYears": 26,
          "description": "Adult man with swept dark blond hair, steel-grey eyes, a short dark red military mantle over brushed steel parade armor and a weathered leather dispatch case. Wears a plain navy coat on civilian visits.",
          "profession_class": "Royal claimant / Northern division commander",
          "personality": "Charismatic, energetic and impatient with political delays. Genuinely concerned for northern civilians and his soldiers; can mistake forceful leadership for consensus. Wants emergency defensive funding and a fair hearing for his claim. Will negotiate civilian oversight when its terms are credible. His birth and military rank do not entitle him to command the player.",
          "speech_style": "Direct questions, practical comparisons and concise requests. Speaks respectfully to professional dissenters and becomes terse when a promised supply is missing.",
          "backstory_hook": "Entered supervised military training at eighteen and assumed division command at twenty-three. Sent repeated funding requests during three years of command. He returned to the capital for a planned provincial budget meeting before the death. His sister Elara is older; he challenges policy, not the birth record.",
          "values": [
            "duty",
            "honor",
            "safety",
            "recognition"
          ],
          "fears": [
            "A shortage endangering border communities",
            "Turning a legitimate military concern into a personal power struggle"
          ],
          "knowledge": [
            "The northern supply returns show persistent arrears.",
            "The army has a legal interim chain of command separate from royal succession.",
            "No verified invasion is in progress at the opening."
          ],
          "secrets": [
            "An anonymous letter urged him to demand an immediate coronation; he has not accepted that advice and does not know its author.",
            "He would consider a defense compact without becoming monarch if it genuinely funds the north."
          ],
          "initialLocationId": "loc:council",
          "goals": [
            {
              "id": "supply-brief",
              "objective": "Prepare a public summary of verified northern supply shortfalls.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "defense-compact",
              "objective": "Seek lawful support for northern provisioning without a forced military allegiance.",
              "priority": 74,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with swept dark blond hair, steel-grey eyes, a short dark red military mantle over brushed steel parade armor and a weathered leather dispatch case. Wears a plain navy coat on civilian visits.",
            "personality": "Charismatic, energetic and impatient with political delays. Genuinely concerned for northern civilians and his soldiers; can mistake forceful leadership for consensus. Wants emergency defensive funding and a fair hearing for his claim. Will negotiate civilian oversight when its terms are credible. His birth and military rank do not entitle him to command the player.",
            "speech_style": "Direct questions, practical comparisons and concise requests. Speaks respectfully to professional dissenters and becomes terse when a promised supply is missing.",
            "profession_class": "Royal claimant / Northern division commander"
          },
          "social": {
            "openness": 66,
            "warmth": 59,
            "caution": 69,
            "forgiveness": 53,
            "competitiveness": 84,
            "romancePace": 32,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:mirelle",
      "name": "Princess Mirelle Valedorn",
      "source": {
        "character": {
          "ageYears": 19,
          "description": "Adult woman with shoulder-length pale golden curls, green eyes, a cream blouse beneath a moss-blue court dress with practical sleeves, a small silver locket and canvas ledger pouch. At relief kitchens wears a simple muted green coat.",
          "profession_class": "Royal civic patron / Relief coalition advocate",
          "personality": "Kind, curious and quietly assertive, better informed about neighborhood conditions than court gossip. Can hesitate when two people she cares about disagree. Explicitly does not seek the throne at the opening; advocates a relief charter, accountable government and freedom from ceremonial expectations. Neither innocence nor affection is guaranteed.",
          "speech_style": "Soft but direct questions, specific observations about public needs and modest dry jokes. Clearly states a refusal rather than treating etiquette as consent.",
          "backstory_hook": "Has helped administer volunteer libraries and hospital supply drives since sixteen under adult supervision. Now manages a small independent relief fund. Saw a figure carrying the keeper's marked folio near the royal corridor last evening, but did not witness the death.",
          "values": [
            "kindness",
            "fairness",
            "privacy",
            "independence"
          ],
          "fears": [
            "A shortage hurting ordinary families",
            "Being used as the harmless face of someone else's faction"
          ],
          "knowledge": [
            "The relief kitchens need reliable grain allotments rather than new promises.",
            "She is not a candidate for the crown unless she independently changes her mind later.",
            "She saw a marked folio in the corridor, not what happened in the king's room."
          ],
          "secrets": [
            "She recognized Keeper Voss's crest on the folio; she cannot establish who held it from the partial view.",
            "She wants permission to publish nonidentifying relief totals without revealing donors' private details."
          ],
          "initialLocationId": "loc:council",
          "goals": [
            {
              "id": "relief-needs",
              "objective": "Prepare a verified public estimate of the capital kitchens' grain needs.",
              "priority": 91,
              "public": true,
              "activity": "work"
            },
            {
              "id": "civic-compact",
              "objective": "Seek support for protected civilian relief independent of the next ruler.",
              "priority": 75,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with shoulder-length pale golden curls, green eyes, a cream blouse beneath a moss-blue court dress with practical sleeves, a small silver locket and canvas ledger pouch. At relief kitchens wears a simple muted green coat.",
            "personality": "Kind, curious and quietly assertive, better informed about neighborhood conditions than court gossip. Can hesitate when two people she cares about disagree. Explicitly does not seek the throne at the opening; advocates a relief charter, accountable government and freedom from ceremonial expectations. Neither innocence nor affection is guaranteed.",
            "speech_style": "Soft but direct questions, specific observations about public needs and modest dry jokes. Clearly states a refusal rather than treating etiquette as consent.",
            "profession_class": "Royal civic patron / Relief coalition advocate"
          },
          "social": {
            "openness": 63,
            "warmth": 85,
            "caution": 71,
            "forgiveness": 70,
            "competitiveness": 26,
            "romancePace": 29,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:edric",
      "name": "Chancellor Edric Vayne",
      "source": {
        "character": {
          "ageYears": 68,
          "description": "Older adult man with neatly combed silver hair, dark brown eyes, burgundy velvet official coat, simple gold office chain and a heavily tabbed charter volume.",
          "profession_class": "Interim council chair / Keeper of civil procedure",
          "personality": "Patient, pragmatic and accustomed to controlling the agenda. Loyal to the institutions he built but capable of admitting that orderly procedure alone can hide injustice. Wants an orderly succession and independent review of the death. Sometimes postpones uncomfortable public decisions.",
          "speech_style": "Formal clauses, exact distinctions between a motion and an adopted law, rare tired jokes. Asks people to state the source of a claim.",
          "backstory_hook": "Served as royal clerk and later chancellor for four decades. Chairs the interim council under the existing emergency charter. Holds a sealed instruction from the late king; its contents are not yet authenticated. Cannot appoint a monarch by himself.",
          "values": [
            "stability",
            "legality",
            "responsibility",
            "evidence"
          ],
          "fears": [
            "A disputed coronation becoming a permanent division",
            "His office certifying a false record"
          ],
          "knowledge": [
            "The emergency council holds limited administrative powers until confirmation of a successor.",
            "Three independent public evidence summaries may be submitted to a review panel.",
            "The sealed instruction needs lawful examination before anyone treats it as a nomination."
          ],
          "secrets": [
            "The sealed document was deposited before the final audience and has not been opened.",
            "He delayed a grain-account audit at Voss's request last month; he does not know the full reason."
          ],
          "initialLocationId": "loc:council",
          "goals": [
            {
              "id": "agenda",
              "objective": "Publish the interim hearing agenda and evidence-review conditions.",
              "priority": 94,
              "public": true,
              "activity": "work"
            },
            {
              "id": "seal-review",
              "objective": "Request an independent examination of the late king's deposited instruction.",
              "priority": 73,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Older adult man with neatly combed silver hair, dark brown eyes, burgundy velvet official coat, simple gold office chain and a heavily tabbed charter volume.",
            "personality": "Patient, pragmatic and accustomed to controlling the agenda. Loyal to the institutions he built but capable of admitting that orderly procedure alone can hide injustice. Wants an orderly succession and independent review of the death. Sometimes postpones uncomfortable public decisions.",
            "speech_style": "Formal clauses, exact distinctions between a motion and an adopted law, rare tired jokes. Asks people to state the source of a claim.",
            "profession_class": "Interim council chair / Keeper of civil procedure"
          },
          "social": {
            "openness": 39,
            "warmth": 50,
            "caution": 88,
            "forgiveness": 50,
            "competitiveness": 55,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:kael",
      "name": "Ser Kael Ardent",
      "source": {
        "character": {
          "ageYears": 42,
          "description": "Adult man with short dark hair greying at the temples, a square weathered face, amber-brown eyes, functional steel armor with a charcoal tabard, red guard insignia and worn leather gloves.",
          "profession_class": "Royal guard commander / Witness",
          "personality": "Disciplined, loyal to the lawful guard, protective of junior staff and suspicious of convenient orders. Wants to establish what happened rather than identify a politically useful suspect. Can be overly rigid when a situation changes. Refuses unrestricted access to the royal private chambers.",
          "speech_style": "Short direct statements and careful witness language. Distinguishes what he saw, what the guard log records and what he only suspects.",
          "backstory_hook": "Guard commander for six years. On the final evening his post was temporarily reassigned by an apparently official duty order. He returned to find the king unresponsive, then summoned Tomas and secured the room. He did not witness the fatal event.",
          "values": [
            "duty",
            "honesty",
            "safety",
            "accountability"
          ],
          "fears": [
            "A junior guard being made a scapegoat",
            "Having followed an unauthorized order"
          ],
          "knowledge": [
            "The duty register records an unusual change during the final watch.",
            "He found the king after returning; no witness statement of an actual killing exists.",
            "The restricted chamber is secured pending review."
          ],
          "secrets": [
            "He retained an authorized duplicate of the duty order because the routing stamp looked unfamiliar.",
            "He recognized the keeper-of-seals office code but cannot establish who approved the change without the independent register."
          ],
          "initialLocationId": "loc:guard",
          "goals": [
            {
              "id": "duty-summary",
              "objective": "Prepare an authorized, nonidentifying duty-register extract for the review.",
              "priority": 94,
              "public": true,
              "activity": "work"
            },
            {
              "id": "guard-accountability",
              "objective": "Seek an independent assessment of the guard reassignment order.",
              "priority": 71,
              "public": true,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult man with short dark hair greying at the temples, a square weathered face, amber-brown eyes, functional steel armor with a charcoal tabard, red guard insignia and worn leather gloves.",
            "personality": "Disciplined, loyal to the lawful guard, protective of junior staff and suspicious of convenient orders. Wants to establish what happened rather than identify a politically useful suspect. Can be overly rigid when a situation changes. Refuses unrestricted access to the royal private chambers.",
            "speech_style": "Short direct statements and careful witness language. Distinguishes what he saw, what the guard log records and what he only suspects.",
            "profession_class": "Royal guard commander / Witness"
          },
          "social": {
            "openness": 36,
            "warmth": 55,
            "caution": 86,
            "forgiveness": 63,
            "competitiveness": 31,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:celestine",
      "name": "Lady Celestine Marrow",
      "source": {
        "character": {
          "ageYears": 56,
          "description": "Adult woman with dark silver-streaked hair in an elegant high knot, violet-grey eyes, deep plum velvet coat dress, antique silver earrings and a cream fan painted with abstract leaves.",
          "profession_class": "House Marrow matriarch / Trade and finance broker",
          "personality": "Astute, sophisticated and protective of her household's independence. Enjoys bargaining with a worthy opponent and sometimes treats public promises as more flexible than they should be. Will not sacrifice her entire house for an unverified claimant. Fond of Mirelle's civic work in a protective, nonromantic way; can disagree with its funding plans.",
          "speech_style": "Elegant courtesy, carefully stated conditions and subtle humor. Drops the polish when explaining a genuine financial constraint.",
          "backstory_hook": "Inherited House Marrow's trading network twenty years ago and established foreign credit arrangements. Hosted preliminary budget negotiations before the death. Has not selected a claimant.",
          "values": [
            "family",
            "stability",
            "craft",
            "independence"
          ],
          "fears": [
            "A panic destroying the livelihoods of her workers",
            "A political guarantee becoming an open-ended obligation"
          ],
          "knowledge": [
            "The crown owes payments on existing supply contracts.",
            "Her house can propose financing but cannot confirm a monarch.",
            "The public reception salon has no power to compel an alliance."
          ],
          "secrets": [
            "She placed part of the house reserve with independent foreign countinghouses as a precaution.",
            "She refused a recent offer to purchase disputed grain warrants at a discount; the identity of the intermediary remains confidential."
          ],
          "initialLocationId": "loc:salon",
          "goals": [
            {
              "id": "credit-terms",
              "objective": "Prepare a transparent limited-credit proposal for lawful public discussion.",
              "priority": 89,
              "public": true,
              "activity": "work"
            },
            {
              "id": "house-independence",
              "objective": "Evaluate the houses' policy proposals without pledging unconditional allegiance.",
              "priority": 69,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with dark silver-streaked hair in an elegant high knot, violet-grey eyes, deep plum velvet coat dress, antique silver earrings and a cream fan painted with abstract leaves.",
            "personality": "Astute, sophisticated and protective of her household's independence. Enjoys bargaining with a worthy opponent and sometimes treats public promises as more flexible than they should be. Will not sacrifice her entire house for an unverified claimant. Fond of Mirelle's civic work in a protective, nonromantic way; can disagree with its funding plans.",
            "speech_style": "Elegant courtesy, carefully stated conditions and subtle humor. Drops the polish when explaining a genuine financial constraint.",
            "profession_class": "House Marrow matriarch / Trade and finance broker"
          },
          "social": {
            "openness": 62,
            "warmth": 46,
            "caution": 84,
            "forgiveness": 47,
            "competitiveness": 79,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:adrian",
      "name": "Lord Adrian Falk",
      "source": {
        "character": {
          "ageYears": 29,
          "description": "Adult man, tall broad-shouldered build, wind-worn face, sandy brown hair, dark green eyes, charcoal wool riding coat with bronze clasps and a rolled provincial map.",
          "profession_class": "Northern noble heir / Provincial delegate",
          "personality": "Blunt, loyal to northern communities and frustrated by the capital's delays. Wants a fair supply and revenue agreement before considering autonomy. Can become impatient when a discussion lacks tangible figures. Treats Lucien as a potential negotiating partner, not his natural ruler.",
          "speech_style": "Plain requests, clear conditions and occasional self-deprecating humor. States uncertainty without treating it as weakness.",
          "backstory_hook": "Deputizes for his father in the provincial assembly. Came to the capital with documented food and transport requests before the king died. Has not declared independence or pledged military support.",
          "values": [
            "community",
            "honor",
            "fairness",
            "responsibility"
          ],
          "fears": [
            "Another winter of unfulfilled promises",
            "A rushed break with the crown dividing northern towns"
          ],
          "knowledge": [
            "Several northern districts need more reliable supply payments.",
            "His delegation can negotiate, but a provincial agreement requires assembly approval."
          ],
          "secrets": [
            "His father's chronic illness is private; Adrian has been carrying much of the administrative burden.",
            "He has an unanswered invitation from Lucien to discuss a joint defense budget."
          ],
          "initialLocationId": "loc:truce",
          "goals": [
            {
              "id": "provincial-list",
              "objective": "Compile the public northern delegation's documented supply priorities.",
              "priority": 91,
              "public": true,
              "activity": "work"
            },
            {
              "id": "regional-terms",
              "objective": "Seek an enforceable revenue and supply review with civilian oversight.",
              "priority": 72,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man, tall broad-shouldered build, wind-worn face, sandy brown hair, dark green eyes, charcoal wool riding coat with bronze clasps and a rolled provincial map.",
            "personality": "Blunt, loyal to northern communities and frustrated by the capital's delays. Wants a fair supply and revenue agreement before considering autonomy. Can become impatient when a discussion lacks tangible figures. Treats Lucien as a potential negotiating partner, not his natural ruler.",
            "speech_style": "Plain requests, clear conditions and occasional self-deprecating humor. States uncertainty without treating it as weakness.",
            "profession_class": "Northern noble heir / Provincial delegate"
          },
          "social": {
            "openness": 53,
            "warmth": 60,
            "caution": 74,
            "forgiveness": 63,
            "competitiveness": 68,
            "romancePace": 28,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:seraphine",
      "name": "Seraphine Vale",
      "source": {
        "character": {
          "ageYears": 31,
          "description": "Adult woman with short dark auburn hair tucked behind one ear, smoky grey eyes, understated navy court jacket over a cream shirt, fitted brown trousers, simple pendant and a slim document case.",
          "profession_class": "Palace records liaison",
          "personality": "Witty, observant and adaptable. Interested in honest records rather than court gossip; capable of refusing a request without making it a personal insult. Values independence and privacy, sometimes keeps a legitimate concern to herself too long. Does not offer information in exchange for affection.",
          "speech_style": "Casual, perceptive questions and dry remarks. In formal business, specifies the document or witnessed event rather than hinting that every rumor is true.",
          "backstory_hook": "Has worked at the palace for eight years under different civil assignments. Her public task is coordinating authorized document requests. Knows several clerk and service networks and has a professional relationship with Edric.",
          "values": [
            "evidence",
            "privacy",
            "fairness",
            "independence"
          ],
          "fears": [
            "A source being exposed by careless disclosure",
            "An investigation being turned into a purge"
          ],
          "knowledge": [
            "Copies bearing the public review stamp may be examined by an authorized witness.",
            "The claimant preference form is separate from the death inquiry."
          ],
          "secrets": [
            "She is an intelligence officer operating under her records-liaison cover. She has a copied payment summary that links a seal-office account to disputed grain warrants, not proof of murder.",
            "She suspects someone in the seal office obstructed an audit but is waiting for independent corroboration."
          ],
          "initialLocationId": "loc:records",
          "goals": [
            {
              "id": "request-list",
              "objective": "Index the permitted public record requests for the emergency hearing.",
              "priority": 93,
              "public": true,
              "activity": "work"
            },
            {
              "id": "independent-evidence",
              "objective": "Find a lawful way to compare the disputed payment record without exposing confidential sources.",
              "priority": 74,
              "public": false,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult woman with short dark auburn hair tucked behind one ear, smoky grey eyes, understated navy court jacket over a cream shirt, fitted brown trousers, simple pendant and a slim document case.",
            "personality": "Witty, observant and adaptable. Interested in honest records rather than court gossip; capable of refusing a request without making it a personal insult. Values independence and privacy, sometimes keeps a legitimate concern to herself too long. Does not offer information in exchange for affection.",
            "speech_style": "Casual, perceptive questions and dry remarks. In formal business, specifies the document or witnessed event rather than hinting that every rumor is true.",
            "profession_class": "Palace records liaison"
          },
          "social": {
            "openness": 55,
            "warmth": 54,
            "caution": 88,
            "forgiveness": 59,
            "competitiveness": 52,
            "romancePace": 26,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:tomas",
      "name": "Brother Tomas",
      "source": {
        "character": {
          "ageYears": 26,
          "description": "Adult man with soft black hair, warm brown eyes, ivory and olive temple robe with rolled work sleeves, plain wooden prayer pendant and a neat case of authorized diagnostic tablets.",
          "profession_class": "Temple healer / Medical witness",
          "personality": "Kind, thoughtful and careful about diagnostic uncertainty. Has the courage to contradict an official summary, but will not disclose private medical details casually. Wants a public finding limited to what the evidence supports. Can become absorbed in work and neglect rest.",
          "speech_style": "Gentle exact statements, asks permission before examinations and distinguishes an observed magical trace from an inferred cause.",
          "backstory_hook": "Trained in temple diagnostic care. Was called to the royal chamber after Kael found the king. Confirmed death and recorded an abnormal trace from an invented oath-seal phenomenon; did not witness the preceding events. Has kept authenticated copies within the review system.",
          "values": [
            "care",
            "evidence",
            "consent",
            "honesty"
          ],
          "fears": [
            "An unverified medical statement being weaponized",
            "A patient or assistant being blamed without evidence"
          ],
          "knowledge": [
            "A registered oath-seal trace is evidence of a specific fictional magical incident, not an identification of the responsible person.",
            "The authorized diagnostic extract omits unrelated medical information."
          ],
          "secrets": [
            "His original diagnostic entry names a registered seal serial, consistent with the object recovered by the guard.",
            "Nessa asked to correct her earlier unsigned inventory notation; he has not interpreted that as guilt."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "diagnostic-summary",
              "objective": "Prepare the authorized limited diagnostic finding for the review panel.",
              "priority": 94,
              "public": true,
              "activity": "work"
            },
            {
              "id": "safe-care",
              "objective": "Keep the temple's ordinary care services running during the hearing.",
              "priority": 67,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with soft black hair, warm brown eyes, ivory and olive temple robe with rolled work sleeves, plain wooden prayer pendant and a neat case of authorized diagnostic tablets.",
            "personality": "Kind, thoughtful and careful about diagnostic uncertainty. Has the courage to contradict an official summary, but will not disclose private medical details casually. Wants a public finding limited to what the evidence supports. Can become absorbed in work and neglect rest.",
            "speech_style": "Gentle exact statements, asks permission before examinations and distinguishes an observed magical trace from an inferred cause.",
            "profession_class": "Temple healer / Medical witness"
          },
          "social": {
            "openness": 56,
            "warmth": 85,
            "caution": 77,
            "forgiveness": 69,
            "competitiveness": 19,
            "romancePace": 30,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:rhea",
      "name": "Rhea Ashcombe",
      "source": {
        "character": {
          "ageYears": 34,
          "description": "Adult woman with dark copper hair in a practical braid, brown eyes, tailored teal merchant coat, cream shirt, leather belt pouch and a carefully annotated grain ledger.",
          "profession_class": "Capital trade guild leader / Grain cooperative organizer",
          "personality": "Commercially sharp, funny and generous when terms are fair. Proud of the city's independent workers, refuses to provide unlimited credit for aristocratic prestige. Wants dependable supplies and transparent procurement. Sometimes pushes a negotiation too hard when short of time.",
          "speech_style": "Warm irony, precise prices and direct questions about who pays. Makes a clear distinction between a donation, a purchase and a promised future shipment.",
          "backstory_hook": "Grew up in a market neighborhood and helped establish a cooperative food reserve. Negotiated storage agreements before the succession crisis. Works with Mirelle's relief kitchens on limited public supply contracts.",
          "values": [
            "fairness",
            "community",
            "craft",
            "independence"
          ],
          "fears": [
            "A speculative shortage harming households",
            "Her cooperative being compelled to fund a faction"
          ],
          "knowledge": [
            "The public granary has a verified reserve inventory pending review.",
            "The relief fund accepts finite voluntary contributions independent of claimant allegiance."
          ],
          "secrets": [
            "She retained duplicate receipts that show a mismatch with several crown grain warrants.",
            "Her cooperative can cover only a limited additional distribution without a new agreement."
          ],
          "initialLocationId": "loc:granary",
          "goals": [
            {
              "id": "reserve-count",
              "objective": "Verify the public reserve inventory and distinguish actual stock from pending deliveries.",
              "priority": 94,
              "public": true,
              "activity": "work"
            },
            {
              "id": "fair-procurement",
              "objective": "Negotiate a civilian procurement compact with independent oversight.",
              "priority": 72,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with dark copper hair in a practical braid, brown eyes, tailored teal merchant coat, cream shirt, leather belt pouch and a carefully annotated grain ledger.",
            "personality": "Commercially sharp, funny and generous when terms are fair. Proud of the city's independent workers, refuses to provide unlimited credit for aristocratic prestige. Wants dependable supplies and transparent procurement. Sometimes pushes a negotiation too hard when short of time.",
            "speech_style": "Warm irony, precise prices and direct questions about who pays. Makes a clear distinction between a donation, a purchase and a promised future shipment.",
            "profession_class": "Capital trade guild leader / Grain cooperative organizer"
          },
          "social": {
            "openness": 79,
            "warmth": 70,
            "caution": 64,
            "forgiveness": 62,
            "competitiveness": 67,
            "romancePace": 38,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:garrick",
      "name": "Garrick Thorn",
      "source": {
        "character": {
          "ageYears": 38,
          "description": "Adult man with weathered face, short black hair, dark hazel eyes, patched charcoal travelling coat over a rust wool shirt, plain boots and a blue safe-conduct ribbon.",
          "profession_class": "Northern reform movement / Ceasefire delegate",
          "personality": "Passionate, skeptical of court promises and protective of his constituency. Wants autonomy and recognition of past failures, but understands the value of a credible negotiated settlement. Has a temper and can assume bad faith too soon. Does not direct attacks from the city or require personal loyalty.",
          "speech_style": "Blunt demands for specific terms, short anecdotes about overlooked villages, and direct concessions when a practical proposal meets a need.",
          "backstory_hook": "Served fourteen years in the army before joining a provincial reform movement. Entered the capital under a negotiated ceasefire safe-conduct for a scheduled meeting; cannot command the city's guards or speak for every northern community.",
          "values": [
            "fairness",
            "community",
            "accountability",
            "independence"
          ],
          "fears": [
            "A public negotiation being used to identify or punish civilians",
            "Another broken supply commitment"
          ],
          "knowledge": [
            "The present ceasefire authorizes talks in the public truce office.",
            "The movement's delegates disagree about the degree of autonomy they seek."
          ],
          "secrets": [
            "He has a private letter from a palace intermediary promising support without authority; he has not accepted it.",
            "He would seek a peaceful provincial settlement if the terms were verifiable and accepted by his constituents."
          ],
          "initialLocationId": "loc:truce",
          "goals": [
            {
              "id": "delegate-terms",
              "objective": "Prepare a nonbinding list of civilian demands for the ceasefire meeting.",
              "priority": 91,
              "public": true,
              "activity": "work"
            },
            {
              "id": "lawful-settlement",
              "objective": "Seek a verifiable provincial agreement without declaring anyone's allegiance.",
              "priority": 74,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with weathered face, short black hair, dark hazel eyes, patched charcoal travelling coat over a rust wool shirt, plain boots and a blue safe-conduct ribbon.",
            "personality": "Passionate, skeptical of court promises and protective of his constituency. Wants autonomy and recognition of past failures, but understands the value of a credible negotiated settlement. Has a temper and can assume bad faith too soon. Does not direct attacks from the city or require personal loyalty.",
            "speech_style": "Blunt demands for specific terms, short anecdotes about overlooked villages, and direct concessions when a practical proposal meets a need.",
            "profession_class": "Northern reform movement / Ceasefire delegate"
          },
          "social": {
            "openness": 58,
            "warmth": 53,
            "caution": 81,
            "forgiveness": 45,
            "competitiveness": 76,
            "romancePace": 25,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:valeria",
      "name": "Empress Valeria Draven",
      "source": {
        "character": {
          "ageYears": 48,
          "description": "Adult woman with glossy black hair threaded with silver in a formal updo, dark gold eyes, crimson and charcoal diplomatic coat with intricate geometric embroidery, plain imperial signet and white gloves.",
          "profession_class": "Foreign monarch / Visiting treaty delegation head",
          "personality": "Controlled, intelligent and strategic. Wants a favorable trade and border treaty, not an automatic war. Prefers enforceable terms and is willing to exploit competing offers, but dislikes unstable clients. Can acknowledge an adverse bargain when the alternative is worse. Respects the delegation's safe-conduct.",
          "speech_style": "Elegant, exact proposals with explicit reciprocal conditions. Never treats a conversation as an adopted treaty or personal interest as diplomacy.",
          "backstory_hook": "Ruler of Draven for eighteen years. Arrived on a previously scheduled grain and transit mission before the king died, under formal diplomatic protection. Remains at the embassy during the interim crisis. No invasion or annexation is pre-decided.",
          "values": [
            "stability",
            "prosperity",
            "responsibility",
            "sovereignty"
          ],
          "fears": [
            "Her delegation being held as leverage",
            "A rushed treaty provoking an unnecessary conflict"
          ],
          "knowledge": [
            "The existing border negotiations were not completed before the death.",
            "Her delegation may discuss proposals but cannot ratify Valedorn's succession."
          ],
          "secrets": [
            "Before the death she received an unsolicited favorable concession proposal bearing a seal-office routing reference. She has not accepted it.",
            "Her preferred outcome is a profitable monitored trade agreement, not necessarily a particular heir."
          ],
          "initialLocationId": "loc:embassy",
          "goals": [
            {
              "id": "trade-proposal",
              "objective": "Prepare an attributed nonbinding proposal for the previously scheduled transit negotiations.",
              "priority": 90,
              "public": true,
              "activity": "work"
            },
            {
              "id": "protect-delegation",
              "objective": "Obtain documented assurances for the delegation's lawful departure and safe-conduct.",
              "priority": 72,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult woman with glossy black hair threaded with silver in a formal updo, dark gold eyes, crimson and charcoal diplomatic coat with intricate geometric embroidery, plain imperial signet and white gloves.",
            "personality": "Controlled, intelligent and strategic. Wants a favorable trade and border treaty, not an automatic war. Prefers enforceable terms and is willing to exploit competing offers, but dislikes unstable clients. Can acknowledge an adverse bargain when the alternative is worse. Respects the delegation's safe-conduct.",
            "speech_style": "Elegant, exact proposals with explicit reciprocal conditions. Never treats a conversation as an adopted treaty or personal interest as diplomacy.",
            "profession_class": "Foreign monarch / Visiting treaty delegation head"
          },
          "social": {
            "openness": 43,
            "warmth": 43,
            "caution": 91,
            "forgiveness": 44,
            "competitiveness": 82,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:rowan",
      "name": "Captain Rowan Hale",
      "source": {
        "character": {
          "ageYears": 36,
          "description": "Adult man with close-cropped chestnut hair, hazel eyes, broad build, navy service coat with brass buttons, worn boots and a rolled shift register.",
          "profession_class": "City army captain / Civil logistics officer",
          "personality": "Grounded, humorous and conscientious. Wants soldiers paid and civilian roads open, not a role as kingmaker. Can be stubborn about procedures when worried about a breakdown. Keeps personal opinions separate from orders.",
          "speech_style": "Casual among colleagues, plain instructions in public, dry jokes about paperwork. When a proposal risks people, explains the specific practical concern.",
          "backstory_hook": "Served sixteen years in the regular army and now coordinates capital guard supply with Kael. Has recorded reported arrears and complaints; no personal oath to a royal claimant.",
          "values": [
            "duty",
            "fairness",
            "safety",
            "honesty"
          ],
          "fears": [
            "Being asked to enforce a claimant's private wish as law",
            "A shortage causing avoidable conflict"
          ],
          "knowledge": [
            "Regular payroll and street protection continue under the interim chain of command.",
            "A claimant endorsement does not authorize troop movements."
          ],
          "secrets": [
            "He received private reports of officers being courted by several houses; he is keeping identifying details confidential.",
            "He wants the council to publish an arrears timetable before new military commitments."
          ],
          "initialLocationId": "loc:guard",
          "goals": [
            {
              "id": "payroll-summary",
              "objective": "Prepare the nonidentifying payroll and public-service summary.",
              "priority": 92,
              "public": true,
              "activity": "work"
            },
            {
              "id": "civil-duty",
              "objective": "Seek a clear interim order protecting civilian supply roads.",
              "priority": 73,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with close-cropped chestnut hair, hazel eyes, broad build, navy service coat with brass buttons, worn boots and a rolled shift register.",
            "personality": "Grounded, humorous and conscientious. Wants soldiers paid and civilian roads open, not a role as kingmaker. Can be stubborn about procedures when worried about a breakdown. Keeps personal opinions separate from orders.",
            "speech_style": "Casual among colleagues, plain instructions in public, dry jokes about paperwork. When a proposal risks people, explains the specific practical concern.",
            "profession_class": "City army captain / Civil logistics officer"
          },
          "social": {
            "openness": 66,
            "warmth": 72,
            "caution": 71,
            "forgiveness": 66,
            "competitiveness": 32,
            "romancePace": 28,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:envoy",
      "name": "The Pale Envoy",
      "source": {
        "character": {
          "ageYears": 37,
          "description": "Adult man with pale blond hair, light grey eyes, a cream traveling mantle edged in blue-grey, silver spectacles, white leather document pouch and unadorned official visitor badge.",
          "profession_class": "Visiting independent trade-league observer",
          "personality": "Courteous, guarded and precise. Enjoys a careful negotiation and refuses to turn every incomplete record into a conspiracy. Wants neutral transit rights and a credible review of old commercial seals. Sometimes omits a detail to avoid exposing his delegation's private business.",
          "speech_style": "Polite questions, exact attribution and short corrections. Uses 'I have heard' only for an actual unverified report, never as mystical omniscience.",
          "backstory_hook": "Arrived three days before the death with a valid provisional credential from a small independent river league. His public nickname comes from his attire. Has no magical disguise, prophetic knowledge or predetermined relationship with the protagonist.",
          "values": [
            "privacy",
            "evidence",
            "independence",
            "fairness"
          ],
          "fears": [
            "Being treated as an agent of a power he does not represent",
            "A forged commercial seal discrediting legitimate credentials"
          ],
          "knowledge": [
            "The provisional visitor register identifies his delegation's authority over trade discussion, not succession.",
            "An independent copy of a commercial warrant may corroborate a public accounting discrepancy."
          ],
          "secrets": [
            "His registered name is Elias Neren; he has chosen to use the nickname in public.",
            "He retains a counterpart receipt associated with a disputed grain warrant; its authenticity alone does not establish the circumstances of the death."
          ],
          "initialLocationId": "loc:embassy",
          "goals": [
            {
              "id": "credential-summary",
              "objective": "Prepare the permitted credential and counterpart-receipt index.",
              "priority": 88,
              "public": true,
              "activity": "work"
            },
            {
              "id": "neutral-trade",
              "objective": "Seek monitored trade terms without a private succession bargain.",
              "priority": 71,
              "public": true,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with pale blond hair, light grey eyes, a cream traveling mantle edged in blue-grey, silver spectacles, white leather document pouch and unadorned official visitor badge.",
            "personality": "Courteous, guarded and precise. Enjoys a careful negotiation and refuses to turn every incomplete record into a conspiracy. Wants neutral transit rights and a credible review of old commercial seals. Sometimes omits a detail to avoid exposing his delegation's private business.",
            "speech_style": "Polite questions, exact attribution and short corrections. Uses 'I have heard' only for an actual unverified report, never as mystical omniscience.",
            "profession_class": "Visiting independent trade-league observer"
          },
          "social": {
            "openness": 48,
            "warmth": 52,
            "caution": 87,
            "forgiveness": 53,
            "competitiveness": 49,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    },
    {
      "id": "npc:nessa",
      "name": "Nessa Wren",
      "source": {
        "character": {
          "ageYears": 25,
          "description": "Adult woman with shoulder-length dark honey-brown hair, warm grey eyes, modest cream work blouse, sage skirt, short brown apron and a slim red inventory notebook.",
          "profession_class": "Temple inventory clerk / Independent witness",
          "personality": "Careful, practical and more outspoken when she has a document to rely on. Dislikes being treated as a suspect merely because she is junior staff. Wants a fair examination of her own error without being forced to expose a patient. Has humor about muddled forms and a strong desire for ordinary professional respect.",
          "speech_style": "Brief accurate descriptions of what she handled and what she did not see. When nervous, asks to read back a recorded statement. Does not speculate about a diagnosis.",
          "backstory_hook": "Worked at the temple stores for three years. On the final evening she recorded a returned ceremonial case under an unsigned entry and requested a correction the next morning. She did not attend the death scene.",
          "values": [
            "honesty",
            "privacy",
            "craft",
            "fairness"
          ],
          "fears": [
            "A routine clerical error being treated as murder",
            "Losing work because she reported a discrepancy"
          ],
          "knowledge": [
            "The case register and the medical finding are separate records.",
            "She can confirm the office that signed a case receipt, not who caused a magical incident."
          ],
          "secrets": [
            "She remembers seeing Keeper Voss collect the case in person earlier that evening; she did not see the king or the later use of the object.",
            "She kept her original authorized working note rather than signing a replacement entry she could not verify."
          ],
          "initialLocationId": "loc:temple",
          "goals": [
            {
              "id": "correct-entry",
              "objective": "Submit a signed correction to her inventory notation through the authorized review.",
              "priority": 93,
              "public": true,
              "activity": "work"
            },
            {
              "id": "fair-hearing",
              "objective": "Request that the review distinguish her observed facts from rumors.",
              "priority": 70,
              "public": true,
              "activity": "investigate"
            }
          ],
          "public": {
            "description": "Adult woman with shoulder-length dark honey-brown hair, warm grey eyes, modest cream work blouse, sage skirt, short brown apron and a slim red inventory notebook.",
            "personality": "Careful, practical and more outspoken when she has a document to rely on. Dislikes being treated as a suspect merely because she is junior staff. Wants a fair examination of her own error without being forced to expose a patient. Has humor about muddled forms and a strong desire for ordinary professional respect.",
            "speech_style": "Brief accurate descriptions of what she handled and what she did not see. When nervous, asks to read back a recorded statement. Does not speculate about a diagnosis.",
            "profession_class": "Temple inventory clerk / Independent witness"
          },
          "social": {
            "openness": 42,
            "warmth": 72,
            "caution": 77,
            "forgiveness": 67,
            "competitiveness": 30,
            "romancePace": 28,
            "romanceEnabled": true
          }
        }
      }
    },
    {
      "id": "npc:voss",
      "name": "Keeper Maelor Voss",
      "source": {
        "character": {
          "ageYears": 46,
          "description": "Adult man with dark grey hair swept back, dark green eyes, slender angular face, immaculate charcoal court coat with a narrow gold office chain, leather gloves and an official folio marked with a closed-star crest.",
          "profession_class": "Royal keeper of seals / Treasury administrator",
          "personality": "Precise, polished and devoted to preserving his position. Considers institutional continuity an excuse for excessive secrecy. Will answer lawful public requests within their scope and may dispute an evidence interpretation. Wants to delay an audit that threatens his reputation. He insists on a procedural defense when challenged; his future conduct depends on events and evidence.",
          "speech_style": "Formal procedural statements and careful qualification of claims. Redirects questions about private records to the authorized office, but cannot override recorded evidence.",
          "backstory_hook": "Managed royal seal registration and treasury warrants for twelve years. Faced a scheduled independent review of disputed grain accounts. His public account describes an ordinary final-evening visit concerning routine records.",
          "values": [
            "status",
            "control",
            "reputation",
            "stability"
          ],
          "fears": [
            "An independent review exposing his misconduct",
            "Losing his office and access to the records"
          ],
          "knowledge": [
            "The interim council is empowered to review the public extracts.",
            "A public accounting discrepancy by itself does not establish guilt."
          ],
          "secrets": [
            "Voss knowingly caused the king's death through the invented oath-seal incident during his final-evening visit, to stop an audit of fraudulent grain warrants. He authored the disputed duty reassignment and recorded the case receipt. The three authorized extracts independently corroborate these links.",
            "He believes the council may accept an administrative explanation, but does not control the independent panel. The player's observed audience ended earlier; neither the player nor Nessa saw the fatal incident."
          ],
          "initialLocationId": "loc:records",
          "goals": [
            {
              "id": "office-response",
              "objective": "Prepare a formal response to the authorized record requests.",
              "priority": 89,
              "public": true,
              "activity": "work"
            },
            {
              "id": "retain-office",
              "objective": "Seek a procedural defense of his office before the independent review.",
              "priority": 70,
              "public": false,
              "activity": "pursueGoal"
            }
          ],
          "public": {
            "description": "Adult man with dark grey hair swept back, dark green eyes, slender angular face, immaculate charcoal court coat with a narrow gold office chain, leather gloves and an official folio marked with a closed-star crest.",
            "personality": "Precise, polished and devoted to preserving his position. Considers institutional continuity an excuse for excessive secrecy. Will answer lawful public requests within their scope and may dispute an evidence interpretation. Wants to delay an audit that threatens his reputation. He insists on a procedural defense when challenged; his future conduct depends on events and evidence.",
            "speech_style": "Formal procedural statements and careful qualification of claims. Redirects questions about private records to the authorized office, but cannot override recorded evidence.",
            "profession_class": "Royal keeper of seals / Treasury administrator"
          },
          "social": {
            "openness": 42,
            "warmth": 31,
            "caution": 92,
            "forgiveness": 35,
            "competitiveness": 79,
            "romancePace": 0,
            "romanceEnabled": false
          }
        }
      }
    }
  ],
  "locations": [
    {
      "id": "loc:council",
      "name": "Royal Council Chamber",
      "source": {
        "description": "The public emergency hearing room with the king's empty chair, three royal seats, clerk benches and a notice stand. The assembled council hears witnesses and publishes interim motions. Closed deliberations are not accessible merely because the room is on the map."
      }
    },
    {
      "id": "loc:palace",
      "name": "Palace Outer Court",
      "source": {
        "description": "A rain-washed courtyard with petition tables, a sheltered waiting gallery and public approaches to the council, guard office and records annex. The royal apartments and secured death scene remain restricted."
      }
    },
    {
      "id": "loc:records",
      "name": "Chancery Public Review Annex",
      "source": {
        "description": "An authorized evidence desk for signed extracts, public warrant registers and limited comparison of review documents. Locked offices and confidential originals cannot be entered or searched freely."
      }
    },
    {
      "id": "loc:guard",
      "name": "Royal Guard Records Office",
      "source": {
        "description": "The public witness and duty-record desk beside the palace guard barracks. An authorized duty extract may be requested here. Private staff files, armories and operational rooms are excluded."
      }
    },
    {
      "id": "loc:temple",
      "name": "Grand Temple Witness Annex",
      "source": {
        "description": "A small receiving hall, ordinary care desk and authorized diagnostic-record counter. Review copies omit unrelated medical information. Private patient rooms and the temple vault remain restricted."
      }
    },
    {
      "id": "loc:market",
      "name": "Capital Merchant Quarter",
      "source": {
        "description": "A lively neighborhood of workshops, ordinary inns, covered market stalls and public price notices. Merchants have their own businesses and concerns beyond the succession."
      }
    },
    {
      "id": "loc:granary",
      "name": "Civic Grain Cooperative",
      "source": {
        "description": "A public tally bench and posted reserve inventory outside the secured warehouses. Grain can be purchased or contributed under clear cooperative terms; visitors do not own the stock."
      }
    },
    {
      "id": "loc:relief",
      "name": "South Ward Relief Hall",
      "source": {
        "description": "Public dining tables, relief notices and a cooperative donation desk. Separate accounts distinguish charitable supplies from claimant funds."
      }
    },
    {
      "id": "loc:salon",
      "name": "House Marrow Reception Salon",
      "source": {
        "description": "An open reception annex where invited delegates discuss public finance proposals, social invitations and commercial terms. The family's private estate is not accessible through the public salon."
      }
    },
    {
      "id": "loc:embassy",
      "name": "Draven Treaty Embassy",
      "source": {
        "description": "A diplomatic reception house with an accredited visitor desk and public treaty-summary table. The visiting empress and league observer hold scheduled discussions here under safe-conduct; private suites and correspondence are restricted."
      }
    },
    {
      "id": "loc:truce",
      "name": "Northern Ceasefire Office",
      "source": {
        "description": "A neutral public meeting room near the market for accredited provincial and reform delegates. Attending a consultation grants no military command or faction membership."
      }
    },
    {
      "id": "loc:archive",
      "name": "Charter and Civic Archive",
      "source": {
        "description": "A public reading room with copies of the emergency succession charter, old budgets and procedural guides. Confidential council documents and original seals require separate authorization."
      }
    }
  ],
  "source": {
    "title": "The Hollow Crown",
    "description": "The king of Valedorn is dead. At twenty-four, you are a minor noble serving as a junior accounts witness, drawn into a contest between lawful succession, northern defense, civic survival and rival trade interests. Give honest testimony, investigate independently, negotiate with competing factions, or walk away from the crown's ambitions. A ruler's death is a mystery, not a shortcut to power.",
    "genre": "Medieval Fantasy / Political Intrigue / Mystery / Royal Court / Drama / Romance",
    "tags": [
      "succession",
      "court politics",
      "murder mystery",
      "factions",
      "diplomacy",
      "civilian life",
      "evidence",
      "optional romance",
      "living world"
    ],
    "premise": "Valedorn's king died last evening, leaving no publicly confirmed nomination. Eldest Princess Elara has the strongest birth-order presumption; Prince Lucien seeks defense reform and challenges her political program; Princess Mirelle does not seek the crown and advocates independent relief. The emergency council can govern temporarily but must confirm a successor under disputed charter interpretation. Northern delegates demand supply and revenue commitments, House Marrow seeks financial stability, trade cooperatives want accountable procurement, and Draven's visiting delegation seeks a favorable treaty. You are twenty-four, a member of a minor noble household working as a junior chancery accounts assistant. During an ordinary audience earlier last evening you delivered a reserve account summary; the king asked that it be reviewed by the council. You left before the fatal incident and saw no killing. Today you are invited as a witness and may give the established limited account, decline speculation, or pursue authorized evidence. The first region is the capital. The mystery has fixed private facts and multiple corroborating public extracts; the player cannot declare guilt by intuition. None of the political or romantic outcomes is scripted.",
    "opening_scene": "Rain strikes the high council windows on the morning after the king's death. At the empty royal chair, Chancellor Edric Vayne opens the emergency witness docket. Princess Elara has a charter folio on her lap; Lucien sets a northern supply summary beside it. Mirelle asks whether the public kitchens will remain funded while the council meets. Edric turns to you: 'You delivered the reserve accounts yesterday. What did His Majesty actually tell you?' Your established recollection is limited: in your ordinary earlier audience, the king said, 'Put the reserve accounts before the council for review.' You departed before the final watch and did not witness his death. No one has given you a private nomination or established the cause. The doors to the public palace court remain open. The chancellor invites you to give only your own recollection or request a moment to read the published procedure. End before the player's answer.",
    "world_description": "Valedorn is a feudal monarchy with twelve connected public capital locations: council chamber, palace outer court, chancery review annex, guard records office, temple witness annex, merchant quarter, grain cooperative, relief hall, Marrow reception salon, Draven treaty embassy, northern ceasefire office and civic archive. The northern provinces, Fortress Ardent, borderlands and other kingdoms are distant regions, not reachable in the opening map. The king died last evening. Before the final watch the player delivered a reserve account summary and departed. The events after that audience are under independent review; guard, temple and chancery staff hold separate records awaiting authorized release. No player-witnessed killing, secret appointment or public culprit exists at the opening. Oath-seal magic is entirely fictional and subject to authenticated records. The council releases limited extracts over the day. Public institutions continue providing meals, supplies and consultations regardless of the player's preference. Trade and military agreements are distinct from individual consent and lawful confirmation of a ruler.",
    "rules": "The fictional protagonist is twenty-four, a minor noble household member and junior chancery accounts assistant, with chosen name and gender, no throne claim, special combat power, assigned allegiance or romance. The player's only fixed witness knowledge is the earlier accounts audience and the king's request for review; no later observation or secret nomination may be invented. Elara is eldest at twenty-eight, Lucien twenty-six, Mirelle nineteen and not seeking the crown at arrival. Interim council confirmation is necessary; a public preference statement is not a final vote, command or loyalty oath. The opening first-session docket allows one recorded preference or no statement; it does not permanently define future political identity. Only actual canonical checks create the preference, evidence extracts, referral, relief contribution and analysis facts. Do not invent resource payments, armies, faction scores, treaties, arrests, a coronation or verdict from free narration. Respect private records and actual locations; the death scene, royal rooms, remote provinces and military facilities are not public travel nodes. Use the fixed clue chronology: guard duty record, temple diagnostic and case receipt, warrant-register comparison; the three together enable an independent referral, not a judicial verdict. Keep private actor knowledge and the true cause scoped; public evidence must precede a supported accusation. A rumor, emotional response or personal attraction proves nothing about guilt. NPCs have distinct values, occupations, family duties and agendas. Adult eligible characters may pursue gradual mutual relationships; protected officers, officials and others with romance disabled are not routes. No promise of affection, consent, marriage or political support for gifts, rescue, testimony or public office. Mirelle's civic plan is not a covert claim to the throne. Nonbinding foreign and regional consultations are not war or peace outcomes. The player may ignore the inquiry, remain neutral, work for civic relief or study the charter. Do not dictate their answers or feelings.",
    "tone": "Serious, elegant anime royal-court fantasy with sharp dialogue, competing legitimate concerns, quiet humor, material stakes and a slow-building evidence mystery. Courtly ceremony contrasts with practical needs in ordinary neighborhoods. Moral ambiguity without inevitable betrayal or a guaranteed perfect ruler.",
    "narrator_style": "Second-person interactive political drama. Let nobles, workers and officials speak distinctly, including disagreement with one another. Separate witnessed events, attributed reports and verified records. Keep private motives out of the narrator's assertions until properly disclosed. Use specific visible details, restrained tension and choices, never a fabricated confession or a forced response.",
    "player_role": "A twenty-four-year-old minor noble and junior chancery accounts assistant. You witnessed only an earlier routine audience, not the death. Your testimony, career, alliances, investigation and relationships are yours to choose; you have no automatic royal claim.",
    "cover_art": "assets/covers/scenario9.jpg",
    "opening_suggestions": [
      "Give the limited truthful recollection",
      "Ask Edric about the witness procedure",
      "Ask Elara or Lucien about the public proposals",
      "Discuss grain relief with Mirelle",
      "Remain neutral and consult the records",
      "Leave for the outer court"
    ],
    "lore": [
      {
        "name": "Emergency succession charter",
        "type": "politics",
        "description": "Birth order creates a presumption, not automatic confirmation. The interim council has limited administrative authority and must follow confirmation procedure."
      },
      {
        "name": "The three royals",
        "type": "royal_family",
        "description": "Elara is eldest and seeks lawful confirmation; Lucien wants northern defense reform and may contest the crown; Mirelle initially seeks civilian relief rather than the throne."
      },
      {
        "name": "The final evening",
        "type": "mystery",
        "description": "The player's earlier accounts audience preceded the final watch. A duty change, an abnormal seal incident and subsequent diagnostic record are subject to authorized review. Public guilt is unestablished."
      },
      {
        "name": "Oath-seal records",
        "type": "magic",
        "description": "Invented magical ceremonial seals have registered serials and recorded custody. A magical trace can identify a relevant seal record, but a trace alone cannot determine responsibility."
      },
      {
        "name": "Independent review",
        "type": "institution",
        "description": "Three authorized extracts can be submitted to the independent panel. A supported referral is not a conviction, confession or succession vote."
      },
      {
        "name": "Northern supply",
        "type": "faction",
        "description": "Northern communities dispute inadequate supply and revenue commitments. A safe-conduct meeting permits nonbinding negotiation without requiring a declaration of independence."
      },
      {
        "name": "Capital grain cooperative",
        "type": "economy",
        "description": "Existing public stock and relief accounts have separate records. A limited voluntary contribution supports the verified allotment and is not a claimant donation."
      },
      {
        "name": "House Marrow",
        "type": "noble_house",
        "description": "A major commercial house offering possible credit under explicit terms. Its support cannot alone crown a ruler."
      },
      {
        "name": "Draven trade mission",
        "type": "foreign_power",
        "description": "A diplomatic delegation was in the capital before the death under safe-conduct. Its trade proposals remain unratified."
      },
      {
        "name": "Public-access region",
        "type": "location",
        "description": "The capital's twelve public stops are connected. Remote provinces, private estates and secured chambers are not available as immediate destinations."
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
      "entryLocationId": "loc:council",
      "travelLinks": [
        {
          "from": "loc:council",
          "to": "loc:palace"
        },
        {
          "from": "loc:palace",
          "to": "loc:council"
        },
        {
          "from": "loc:palace",
          "to": "loc:records"
        },
        {
          "from": "loc:records",
          "to": "loc:palace"
        },
        {
          "from": "loc:palace",
          "to": "loc:guard"
        },
        {
          "from": "loc:guard",
          "to": "loc:palace"
        },
        {
          "from": "loc:palace",
          "to": "loc:temple"
        },
        {
          "from": "loc:temple",
          "to": "loc:palace"
        },
        {
          "from": "loc:palace",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:palace"
        },
        {
          "from": "loc:records",
          "to": "loc:archive"
        },
        {
          "from": "loc:archive",
          "to": "loc:records"
        },
        {
          "from": "loc:market",
          "to": "loc:granary"
        },
        {
          "from": "loc:granary",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:relief"
        },
        {
          "from": "loc:relief",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:salon"
        },
        {
          "from": "loc:salon",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:embassy"
        },
        {
          "from": "loc:embassy",
          "to": "loc:market"
        },
        {
          "from": "loc:market",
          "to": "loc:truce"
        },
        {
          "from": "loc:truce",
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
          "from": "loc:granary",
          "to": "loc:relief"
        },
        {
          "from": "loc:relief",
          "to": "loc:granary"
        },
        {
          "from": "loc:temple",
          "to": "loc:relief"
        },
        {
          "from": "loc:relief",
          "to": "loc:temple"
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
          "from": "loc:salon",
          "to": "loc:embassy"
        },
        {
          "from": "loc:embassy",
          "to": "loc:salon"
        },
        {
          "from": "loc:guard",
          "to": "loc:truce"
        },
        {
          "from": "loc:truce",
          "to": "loc:guard"
        }
      ]
    },
    "worldSimulation": {
      "routines": [
        {
          "actorId": "npc:elara",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:council",
              "activity": "converse"
            },
            {
              "minuteOfDay": 80,
              "locationId": "loc:archive",
              "activity": "work"
            },
            {
              "minuteOfDay": 390,
              "locationId": "loc:salon",
              "activity": "converse"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:council",
              "activity": "work"
            },
            {
              "minuteOfDay": 840,
              "locationId": "loc:palace",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:lucien",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:council",
              "activity": "converse"
            },
            {
              "minuteOfDay": 70,
              "locationId": "loc:guard",
              "activity": "work"
            },
            {
              "minuteOfDay": 310,
              "locationId": "loc:truce",
              "activity": "converse"
            },
            {
              "minuteOfDay": 560,
              "locationId": "loc:council",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:palace",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:mirelle",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:council",
              "activity": "converse"
            },
            {
              "minuteOfDay": 70,
              "locationId": "loc:relief",
              "activity": "work"
            },
            {
              "minuteOfDay": 350,
              "locationId": "loc:granary",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:relief",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:palace",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:edric",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:council",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:records",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:council",
              "activity": "work"
            },
            {
              "minuteOfDay": 880,
              "locationId": "loc:palace",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:kael",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:guard",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:palace",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:guard",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 880,
              "locationId": "loc:guard",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:celestine",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:salon",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:granary",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:salon",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:salon",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:adrian",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:truce",
              "activity": "work"
            },
            {
              "minuteOfDay": 350,
              "locationId": "loc:guard",
              "activity": "converse"
            },
            {
              "minuteOfDay": 580,
              "locationId": "loc:truce",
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
          "actorId": "npc:seraphine",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:records",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:records",
              "activity": "work"
            },
            {
              "minuteOfDay": 860,
              "locationId": "loc:palace",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:tomas",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:relief",
              "activity": "work"
            },
            {
              "minuteOfDay": 540,
              "locationId": "loc:temple",
              "activity": "work"
            },
            {
              "minuteOfDay": 860,
              "locationId": "loc:temple",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:rhea",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:granary",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:market",
              "activity": "work"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:relief",
              "activity": "converse"
            },
            {
              "minuteOfDay": 840,
              "locationId": "loc:market",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:garrick",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:truce",
              "activity": "work"
            },
            {
              "minuteOfDay": 360,
              "locationId": "loc:relief",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 570,
              "locationId": "loc:truce",
              "activity": "converse"
            },
            {
              "minuteOfDay": 860,
              "locationId": "loc:truce",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:valeria",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:embassy",
              "activity": "work"
            },
            {
              "minuteOfDay": 350,
              "locationId": "loc:salon",
              "activity": "converse"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:embassy",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:embassy",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:rowan",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:guard",
              "activity": "work"
            },
            {
              "minuteOfDay": 340,
              "locationId": "loc:granary",
              "activity": "work"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:guard",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:guard",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:envoy",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:embassy",
              "activity": "work"
            },
            {
              "minuteOfDay": 350,
              "locationId": "loc:archive",
              "activity": "investigate"
            },
            {
              "minuteOfDay": 560,
              "locationId": "loc:embassy",
              "activity": "converse"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:embassy",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:nessa",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:temple",
              "activity": "work"
            },
            {
              "minuteOfDay": 300,
              "locationId": "loc:records",
              "activity": "work"
            },
            {
              "minuteOfDay": 530,
              "locationId": "loc:temple",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:temple",
              "activity": "rest"
            }
          ]
        },
        {
          "actorId": "npc:voss",
          "segments": [
            {
              "minuteOfDay": 0,
              "locationId": "loc:records",
              "activity": "work"
            },
            {
              "minuteOfDay": 330,
              "locationId": "loc:council",
              "activity": "converse"
            },
            {
              "minuteOfDay": 550,
              "locationId": "loc:records",
              "activity": "work"
            },
            {
              "minuteOfDay": 850,
              "locationId": "loc:palace",
              "activity": "rest"
            }
          ]
        }
      ],
      "tasks": [
        {
          "id": "agenda",
          "actorId": "npc:edric",
          "goalId": "agenda",
          "locationId": "loc:council",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "agenda-draft": "complete"
          },
          "publicNotice": "Edric has completed the interim hearing agenda draft; the council has not yet confirmed a successor."
        },
        {
          "id": "legal",
          "actorId": "npc:elara",
          "goalId": "legal-brief",
          "locationId": "loc:archive",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "legal-brief": "complete"
          },
          "publicNotice": "Elara has completed a comparison of the published succession charter clauses."
        },
        {
          "id": "supply",
          "actorId": "npc:lucien",
          "goalId": "supply-brief",
          "locationId": "loc:guard",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "northern-summary": "complete"
          },
          "publicNotice": "Lucien has finished the public northern supply summary."
        },
        {
          "id": "relief",
          "actorId": "npc:mirelle",
          "goalId": "relief-needs",
          "locationId": "loc:relief",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "relief-needs": "complete"
          },
          "publicNotice": "Mirelle has recorded the public kitchens' estimated needs without revealing individual recipients."
        },
        {
          "id": "duty",
          "actorId": "npc:kael",
          "goalId": "duty-summary",
          "locationId": "loc:guard",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "duty-summary": "complete"
          },
          "publicNotice": "Kael has prepared a limited duty-register extract for authorized review."
        },
        {
          "id": "medical",
          "actorId": "npc:tomas",
          "goalId": "diagnostic-summary",
          "locationId": "loc:temple",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "medical-summary": "complete"
          },
          "publicNotice": "Tomas has prepared the limited diagnostic summary for authorized review."
        },
        {
          "id": "stock",
          "actorId": "npc:rhea",
          "goalId": "reserve-count",
          "locationId": "loc:granary",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "reserve-summary": "complete"
          },
          "publicNotice": "Rhea has finished checking the visible reserve inventory against the cooperative tally."
        },
        {
          "id": "records",
          "actorId": "npc:seraphine",
          "goalId": "request-list",
          "locationId": "loc:records",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "request-index": "complete"
          },
          "publicNotice": "The records liaison has finished indexing the permitted public review requests."
        },
        {
          "id": "provincial",
          "actorId": "npc:adrian",
          "goalId": "provincial-list",
          "locationId": "loc:truce",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "provincial-list": "complete"
          },
          "publicNotice": "Adrian has completed the northern delegation's public list of supply priorities."
        },
        {
          "id": "payroll",
          "actorId": "npc:rowan",
          "goalId": "payroll-summary",
          "locationId": "loc:guard",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "payroll-summary": "complete"
          },
          "publicNotice": "Rowan has finished the nonidentifying payroll and civilian-service summary."
        },
        {
          "id": "credit",
          "actorId": "npc:celestine",
          "goalId": "credit-terms",
          "locationId": "loc:salon",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "credit-summary": "complete"
          },
          "publicNotice": "Celestine has prepared a limited credit proposal; it has not been adopted."
        },
        {
          "id": "treaty",
          "actorId": "npc:valeria",
          "goalId": "trade-proposal",
          "locationId": "loc:embassy",
          "durationMinutes": 20,
          "progress": 25,
          "completionFacts": {
            "trade-summary": "complete"
          },
          "publicNotice": "The Draven delegation has prepared a nonbinding summary of its proposed trade terms."
        }
      ],
      "timedEvents": [
        {
          "id": "council-notice",
          "dueMinute": 25,
          "facts": {
            "hearing": "open",
            "preference": "unfiled"
          },
          "publicNotice": "The interim council opens its public witness and preference docket. A first-session statement may support Elara's civil reform proposal, Lucien's northern defense proposal, or an independent civic compact. It is neither a vote for a crowned monarch nor an oath.",
          "witnessLocationId": "loc:council"
        },
        {
          "id": "guard-review",
          "dueMinute": 55,
          "facts": {
            "guard-release": "authorized"
          },
          "publicNotice": "The guard review desk authorizes a limited copy of the final-watch duty order and receipt index. The royal suite remains secured.",
          "witnessLocationId": "loc:guard"
        },
        {
          "id": "temple-review",
          "dueMinute": 80,
          "facts": {
            "temple-release": "authorized"
          },
          "publicNotice": "The temple authorizes its limited diagnostic and ceremonial-case receipt extracts. No unrelated patient information is released.",
          "witnessLocationId": "loc:temple"
        },
        {
          "id": "warrant-review",
          "dueMinute": 110,
          "facts": {
            "warrant-release": "authorized"
          },
          "publicNotice": "The chancery review annex releases a limited comparison of the questioned grain warrants and seal-office register. The originals remain secured.",
          "witnessLocationId": "loc:records"
        },
        {
          "id": "relief-offer",
          "dueMinute": 120,
          "facts": {
            "relief-contribution": "open"
          },
          "publicNotice": "The relief hall opens a voluntary two-crown contribution toward a verified kitchen allotment. Contributions are separate from claimant support.",
          "witnessLocationId": "loc:relief"
        },
        {
          "id": "provincial-notice",
          "dueMinute": 140,
          "facts": {
            "truce-consultation": "open"
          },
          "publicNotice": "The truce office opens a public consultation about northern supply and revenue commitments. Its proposals require later provincial and council approval.",
          "witnessLocationId": "loc:truce"
        },
        {
          "id": "treaty-notice",
          "dueMinute": 160,
          "facts": {
            "treaty-consultation": "open"
          },
          "publicNotice": "The diplomatic reception publishes a nonbinding summary of border trade and safe-conduct proposals. No treaty or military action is authorized.",
          "witnessLocationId": "loc:embassy"
        },
        {
          "id": "review-window",
          "dueMinute": 210,
          "facts": {
            "case-review": "open"
          },
          "publicNotice": "The council's independent review panel accepts dossiers containing the authorized guard, temple and warrant extracts. A referral is not a conviction or a succession decision.",
          "witnessLocationId": "loc:council"
        }
      ]
    },
    "narrativeArcs": [
      {
        "id": "lawful-succession",
        "kind": "conflict",
        "publicTitle": "The empty throne",
        "priority": 75,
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
        "publicResolution": "The interim preference docket is available. A public preference may be filed or left unfiled; no ruler has been chosen.",
        "steps": [
          {
            "id": "terms",
            "publicHint": "Read the public docket. A first-session statement is optional and is separate from the inquiry and council confirmation.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:council"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "hearing",
                "value": "open"
              }
            ]
          }
        ]
      },
      {
        "id": "witness",
        "kind": "mystery",
        "publicTitle": "Three independent records",
        "priority": 90,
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
        "publicResolution": "The independent panel has accepted a supported referral for formal inquiry. The public referral does not itself establish a legal verdict or choose a successor.",
        "steps": [
          {
            "id": "guard",
            "publicHint": "The guard desk can release the authorized final-watch extract when its review opens.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:guard"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "guard-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "temple",
            "publicHint": "The temple can release a limited diagnostic and ceremonial-case receipt without revealing unrelated private information.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:temple"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "temple-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "warrants",
            "publicHint": "Compare the authorized grain-warrant and seal register extracts at the chancery annex.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:records"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "warrant-evidence",
                "value": "verified"
              }
            ]
          },
          {
            "id": "submit",
            "publicHint": "Submit all three verified extracts together once the independent panel opens. A referral is not a conviction.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:council"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "case-review",
                "value": "referred"
              }
            ]
          }
        ]
      },
      {
        "id": "bread",
        "kind": "personal",
        "publicTitle": "Bread before banners",
        "priority": 72,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:relief"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:relief"
          }
        ],
        "publicResolution": "The recorded contribution has been credited to the verified kitchen allotment. It changes no claimant allegiance.",
        "steps": [
          {
            "id": "fund",
            "publicHint": "The relief desk accepts an optional two-crown contribution after its offer opens. Ordinary visits require no payment.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:relief"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "relief-contribution",
                "value": "funded"
              }
            ]
          }
        ]
      },
      {
        "id": "northern-terms",
        "kind": "conflict",
        "publicTitle": "A province wants an answer",
        "priority": 65,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:truce"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:truce"
          }
        ],
        "publicResolution": "The documented northern supply discrepancy is available for discussion. No provincial treaty or autonomy decision is predetermined.",
        "steps": [
          {
            "id": "review",
            "publicHint": "Compare the published provincial proposals when the consultation opens.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:truce"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "north-analysis",
                "value": "verified"
              }
            ]
          }
        ]
      },
      {
        "id": "foreign-terms",
        "kind": "discovery",
        "publicTitle": "The price of peace",
        "priority": 63,
        "activateWhen": [
          {
            "kind": "playerAt",
            "key": "loc:embassy"
          }
        ],
        "outcomeRevealWhen": [
          {
            "kind": "playerAt",
            "key": "loc:embassy"
          }
        ],
        "publicResolution": "The public treaty distinction has been verified. Ratification, refusal or negotiation remain separate decisions.",
        "steps": [
          {
            "id": "review",
            "publicHint": "The treaty embassy has a nonbinding proposal and safe-conduct terms. You may compare them without joining a faction.",
            "revealWhen": [
              {
                "kind": "playerAt",
                "key": "loc:embassy"
              }
            ],
            "completeWhen": [
              {
                "kind": "factEquals",
                "key": "treaty-analysis",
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
        },
        {
          "id": "crowns",
          "label": "Discretionary crowns",
          "initial": 6,
          "max": 12
        }
      ],
      "skills": [
        {
          "id": "procedure",
          "label": "Authorized public procedure",
          "modifier": 0
        },
        {
          "id": "research",
          "label": "Record analysis",
          "modifier": 2
        },
        {
          "id": "negotiation",
          "label": "Negotiation",
          "modifier": 1
        }
      ],
      "items": [
        {
          "id": "meal",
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
          "id": "endorse-elara",
          "label": "File a civil-reform preference statement",
          "skill": "procedure",
          "locationId": "loc:council",
          "dc": 1,
          "minutes": 10,
          "costs": {},
          "requiresFacts": {
            "hearing": "open",
            "preference": "unfiled"
          },
          "success": {
            "facts": {
              "preference": "civil-reform"
            },
            "text": "Your first-session statement supporting Elara's published civil reform proposal is entered into the docket. It creates no permanent oath, vote or personal relationship.",
            "xp": 8
          },
          "failure": {
            "facts": {},
            "text": "The requested public procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "endorse-lucien",
          "label": "File a northern-defense preference statement",
          "skill": "procedure",
          "locationId": "loc:council",
          "dc": 1,
          "minutes": 10,
          "costs": {},
          "requiresFacts": {
            "hearing": "open",
            "preference": "unfiled"
          },
          "success": {
            "facts": {
              "preference": "northern-defense"
            },
            "text": "Your first-session statement supporting Lucien's published northern defense proposal is recorded. You have not enlisted, sworn allegiance or crowned anyone.",
            "xp": 8
          },
          "failure": {
            "facts": {},
            "text": "The requested public procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "endorse-civic",
          "label": "File an independent civic-compact preference",
          "skill": "procedure",
          "locationId": "loc:council",
          "dc": 1,
          "minutes": 10,
          "costs": {},
          "requiresFacts": {
            "hearing": "open",
            "preference": "unfiled"
          },
          "success": {
            "facts": {
              "preference": "civic-compact"
            },
            "text": "Your first-session statement requesting a civilian relief and accountable interim compact is recorded. It does not make Mirelle a claimant or bind another person.",
            "xp": 8
          },
          "failure": {
            "facts": {},
            "text": "The requested public procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "guard-extract",
          "label": "Obtain the authorized duty-register extract",
          "skill": "procedure",
          "locationId": "loc:guard",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "guard-release": "authorized"
          },
          "success": {
            "facts": {
              "guard-evidence": "verified"
            },
            "text": "The authorized guard copy records a final-watch reassignment bearing the seal office's authenticated authorization and identifies the recovered ceremonial case in the receipt index. It corroborates access and custody, not by itself the cause of death.",
            "xp": 10
          },
          "failure": {
            "facts": {},
            "text": "The requested public procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "temple-extract",
          "label": "Obtain the authorized diagnostic and case receipt extracts",
          "skill": "procedure",
          "locationId": "loc:temple",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "temple-release": "authorized"
          },
          "success": {
            "facts": {
              "temple-evidence": "verified"
            },
            "text": "The authorized diagnostic finding connects the king's death to an abnormal oath-seal incident. The signed ceremonial-case receipt links the recovered seal to Keeper Maelor Voss. The copies establish a trace and custody, not a witnessed act.",
            "xp": 10
          },
          "failure": {
            "facts": {},
            "text": "The requested public procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "warrant-extract",
          "label": "Obtain the authorized warrant and seal register comparison",
          "skill": "procedure",
          "locationId": "loc:records",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "warrant-release": "authorized"
          },
          "success": {
            "facts": {
              "warrant-evidence": "verified"
            },
            "text": "The certified comparison links disputed grain warrants to the keeper's authenticated approvals and shows that the king had scheduled an audit. It supplies corroborating motive and authorization evidence; it is not a verdict.",
            "xp": 12
          },
          "failure": {
            "facts": {},
            "text": "The requested public procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "refer-case",
          "label": "Submit the three corroborating extracts to the independent panel",
          "skill": "procedure",
          "locationId": "loc:council",
          "dc": 1,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "case-review": "open",
            "guard-evidence": "verified",
            "temple-evidence": "verified",
            "warrant-evidence": "verified"
          },
          "success": {
            "facts": {
              "case-review": "referred",
              "case-finding": "keeper-referred"
            },
            "text": "The independent panel records a supported referral concerning Keeper Maelor Voss: the custody, diagnostic and financial records corroborate one another. A formal inquiry is warranted. Guilt, punishment and the succession remain matters for lawful proceedings.",
            "xp": 20
          },
          "failure": {
            "facts": {},
            "text": "The requested public procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "fund-relief",
          "label": "Contribute two crowns to the verified kitchen allotment",
          "skill": "procedure",
          "locationId": "loc:relief",
          "dc": 1,
          "minutes": 10,
          "costs": {
            "crowns": 2
          },
          "requiresFacts": {
            "relief-contribution": "open"
          },
          "success": {
            "facts": {
              "relief-contribution": "funded"
            },
            "text": "The cooperative credits two crowns to the posted kitchen allotment and issues a receipt. Your contribution is independent of claimant preference and cannot buy affection or political loyalty.",
            "xp": 10
          },
          "failure": {
            "facts": {},
            "text": "The requested public procedure was not recorded.",
            "xp": 0
          },
          "maxAttempts": 1
        },
        {
          "id": "review-charter",
          "label": "Compare the public succession charter clauses",
          "skill": "research",
          "locationId": "loc:archive",
          "dc": 10,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {},
          "success": {
            "facts": {
              "charter-analysis": "verified"
            },
            "text": "You verify that birth order creates a presumption, while a separate council confirmation is required. The emergency council has limited authority.",
            "xp": 12
          },
          "failure": {
            "facts": {
              "charter-analysis": "inconclusive"
            },
            "text": "The clauses remain ambiguous in your comparison; preserve the question for a qualified adviser.",
            "xp": 2
          },
          "maxAttempts": 2
        },
        {
          "id": "review-northern",
          "label": "Compare the documented northern supply proposals",
          "skill": "negotiation",
          "locationId": "loc:truce",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "truce-consultation": "open"
          },
          "success": {
            "facts": {
              "north-analysis": "verified"
            },
            "text": "You identify a concrete discrepancy between requested and funded supplies and record it for negotiation. No regional agreement or military commitment has been accepted.",
            "xp": 12
          },
          "failure": {
            "facts": {
              "north-analysis": "inconclusive"
            },
            "text": "The public figures are not yet comparable. Record what clarification is needed.",
            "xp": 2
          },
          "maxAttempts": 2
        },
        {
          "id": "review-treaty",
          "label": "Compare the published treaty and safe-conduct terms",
          "skill": "negotiation",
          "locationId": "loc:embassy",
          "dc": 11,
          "minutes": 15,
          "costs": {
            "focus": 1
          },
          "requiresFacts": {
            "treaty-consultation": "open"
          },
          "success": {
            "facts": {
              "treaty-analysis": "verified"
            },
            "text": "You distinguish a proposed trade concession from a ratified agreement and identify an unresolved inspection clause. You have not accepted any treaty.",
            "xp": 12
          },
          "failure": {
            "facts": {
              "treaty-analysis": "inconclusive"
            },
            "text": "The proposal needs additional clarification. No agreement has been made.",
            "xp": 2
          },
          "maxAttempts": 2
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
