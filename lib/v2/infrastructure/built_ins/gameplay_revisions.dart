import '../../domain/json_value.dart';
import '../../domain/scenario_definition.dart';

/// Frozen M14F.4 second-edition rulebooks. The original first editions
/// remain separate canonical definitions. Only the rulebook and three
/// explicitly authored availability windows differ in the second edition.
final _editions = decodeObject(_rules);

List<ScenarioDefinition> gameplayRevisions(Iterable<ScenarioDefinition> originals) {
  final result = <ScenarioDefinition>[];
  for (final original in originals) {
    final raw = _editions[original.id];
    if (raw == null) continue;
    if (original.revision != 1 || !original.rpgEnabled) {
      throw StateError('Unexpected base for gameplay revision');
    }
    final edition = jsonObject(raw);
    final source = <String, Object?>{...original.source, 'rpg': edition['rpg']};
    final routine = edition['routine'];
    if (routine != null) {
      final change = jsonObject(routine);
      final simulation = jsonObject(source['worldSimulation']);
      final routines = requireList(simulation['routines'], 'routines');
      source['worldSimulation'] = {
        ...simulation,
        'routines': [
          for (final raw in routines)
            if (jsonObject(raw)['actorId'] == change['actorId'])
              {
                ...jsonObject(raw),
                'segments': [
                  ...requireList(jsonObject(raw)['segments'], 'segments'),
                  ...requireList(change['segments'], 'availability windows'),
                ],
              }
            else
              raw,
        ],
      };
    }
    result.add(ScenarioDefinition.fromJson({
      ...original.toJson(),
      'revision': 2,
      'source': source,
    }));
  }
  if (result.length != _editions.length) {
    throw StateError('Missing base scenario for gameplay revision');
  }
  return List.unmodifiable(result);
}

const _rules = r'''
{
  "legacy:unhurried-road": {
    "rpg": {
      "resources": [
        {"id":"focus","label":"Travel focus","initial":6,"max":6}
      ],
      "skills": [
        {"id":"wayfinding","label":"Wayfinding","modifier":2,"levelBonusEvery":2},
        {"id":"craft","label":"Camp craft","modifier":1,"levelBonusEvery":2},
        {"id":"wardwork","label":"Wardwork","modifier":0,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"meal","label":"Trail meal","initial":2,"maxQuantity":5,"minutes":10,"effects":{"focus":3}},
        {"id":"m14f-provisions","label":"Packed trail provisions","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Spare map-making materials","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Weatherproof route folio","initial":0,"maxQuantity":1,"equipment":{"slot":"tool","minLevel":1,"skillBonuses":{"wayfinding":2}}}
      ],
      "checks": [
        {"id":"read-waymark","label":"Examine the causeway markers","skill":"wayfinding","locationId":"loc:causeway","dc":11,"minutes":15,"costs":{"focus":1},"maxAttempts":1,"success":{"facts":{"waymark-study":"success"},"xp":10,"text":"You compare visible markers and add a useful sketch to the charm. You receive spare map-making materials for optional personal practice.","items":{"m14f-component":1}},"failure":{"facts":{"waymark-study":"attempted"},"xp":2,"text":"The worn marks are inconclusive; you record the uncertainty instead."}},
        {"id":"prepare-kit","label":"Prepare a camp repair kit","skill":"craft","locationId":"loc:camp","dc":10,"minutes":15,"costs":{"focus":1},"maxAttempts":1,"success":{"facts":{"camp-kit":"success"},"xp":10,"text":"You prepare a usable repair kit from the available materials."},"failure":{"facts":{"camp-kit":"attempted"},"xp":2,"text":"You identify missing materials and stop before wasting more effort."}},
        {"id":"practice-ward","label":"Practice a simple waylamp ward","skill":"wardwork","locationId":"loc:chapel","dc":12,"minutes":15,"costs":{"focus":1},"maxAttempts":1,"success":{"facts":{"ward-practice":"success"},"xp":10,"text":"You complete a basic practice pattern under the public instructions."},"failure":{"facts":{"ward-practice":"attempted"},"xp":2,"text":"The pattern fails to hold; you identify where the ink broke."}},
        {"id":"m14f-follow-up","label":"Cross-check the causeway sketch against the public markers","skill":"wayfinding","dc":11,"minutes":5,"locationId":"loc:causeway","minLevel":2,"costs":{"focus":1},"requiresFacts":{"waymark-study":"success"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}}
      ],
      "xpThresholds": [15,40,80,150],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare trail meal from personal provisions","minutes":5,"locationId":"loc:camp","ingredients":{"m14f-provisions":1},"outputs":{"meal":1}},
        {"id":"m14f-assemble-tool","label":"Assemble weatherproof route folio","minutes":5,"locationId":"loc:causeway","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ]
    }
  },
  "legacy:arcanum-rebuilt": {
    "rpg": {
      "resources": [
        {"id":"focus","label":"Grimoire focus","initial":8,"max":8}
      ],
      "skills": [
        {"id":"control","label":"Spell control","modifier":1,"levelBonusEvery":2},
        {"id":"research","label":"Archive research","modifier":2,"levelBonusEvery":2},
        {"id":"materials","label":"Material handling","modifier":1,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"rest-tea","label":"Restorative tea","initial":2,"maxQuantity":4,"minutes":10,"effects":{"focus":3}},
        {"id":"m14f-provisions","label":"Canteen tea ingredients","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Approved clay practice blank","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Calibrated material-testing tile","initial":0,"maxQuantity":1,"equipment":{"slot":"tool","minLevel":1,"skillBonuses":{"materials":2}}}
      ],
      "checks": [
        {"id":"barrier-pattern","label":"Attempt a supervised barrier pattern","skill":"control","locationId":"loc:arena","dc":12,"minutes":15,"costs":{"focus":2},"maxAttempts":2,"success":{"facts":{"barrier-assessment":"success"},"xp":12,"text":"You stabilize a modest training barrier under supervision."},"failure":{"facts":{"barrier-assessment":"attempted"},"xp":2,"text":"The pattern dissipates safely; the instructor records a useful correction."}},
        {"id":"catalog-compare","label":"Compare public catalog entries","skill":"research","locationId":"loc:archive-desk","dc":11,"minutes":15,"costs":{"focus":1},"maxAttempts":2,"success":{"facts":{"catalog-assessment":"success"},"xp":10,"text":"You identify a date mismatch in the public catalog. It is a clue, not a private file or proof of guilt."},"failure":{"facts":{"catalog-assessment":"attempted"},"xp":2,"text":"The public entries are inconclusive; note what needs independent verification."}},
        {"id":"clay-test","label":"Stabilize a training clay sample","skill":"materials","locationId":"loc:alchemy","dc":11,"minutes":15,"costs":{"focus":1},"maxAttempts":2,"success":{"facts":{"clay-assessment":"success"},"xp":10,"text":"Your training sample holds under the specified light load. You receive approved clay practice blank for optional personal practice.","items":{"m14f-component":1}},"failure":{"facts":{"clay-assessment":"attempted"},"xp":2,"text":"The sample cracks within the protected tray; record the limit."}},
        {"id":"m14f-follow-up","label":"Compare two permitted training samples under the same light load","skill":"materials","dc":11,"minutes":5,"locationId":"loc:alchemy","minLevel":2,"costs":{"focus":1},"requiresFacts":{"clay-assessment":"success"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}},
        {"id":"m14f-read-offer","label":"Read Kira Vex's optional cooperation notice","skill":"control","dc":1,"minutes":1,"locationId":"loc:garden","maxAttempts":1,"success":{"facts":{"m14f-cooperation-offer":"recorded"},"text":"Kira Vex has left a limited standing offer to review supervised practice notes, only when present and available. It creates no obligation, party membership, or personal relationship."},"failure":{"text":"The notice was not recorded."}},
        {"id":"m14f-cooperative-practice","label":"Review the supervised defensive-pattern notes","skill":"control","dc":10,"minutes":2,"locationId":"loc:garden","allowSupport":true,"costs":{"focus":1},"requiresFacts":{"m14f-cooperation-offer":"recorded"},"maxAttempts":1,"success":{"xp":8,"text":"The limited comparison produces a useful practice note. No additional discovery, commitment or ability is established."},"failure":{"xp":2,"text":"The comparison remains inconclusive; note the uncertainty."}}
      ],
      "xpThresholds": [20,50,100,180],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare restorative tea from personal provisions","minutes":5,"locationId":"loc:dorms","ingredients":{"m14f-provisions":1},"outputs":{"rest-tea":1}},
        {"id":"m14f-assemble-tool","label":"Assemble calibrated material-testing tile","minutes":5,"locationId":"loc:alchemy","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ],
      "companions": [
        {"actorId":"npc:kira","requiresFacts":{"m14f-cooperation-offer":"recorded"},"minTrust":25,"skillBonuses":{"control":3}}
      ]
    }
  },
  "legacy:summoned-together": {
    "rpg": {
      "resources": [
        {"id":"focus","label":"Practice focus","initial":9,"max":9}
      ],
      "skills": [
        {"id":"control","label":"Basic magic control","modifier":1,"levelBonusEvery":2},
        {"id":"research","label":"Careful research","modifier":1,"levelBonusEvery":2},
        {"id":"craft","label":"Practical craft","modifier":1,"levelBonusEvery":2},
        {"id":"survey","label":"Field observation","modifier":1,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"meal","label":"Rest and trail meal","initial":2,"maxQuantity":4,"minutes":10,"effects":{"focus":4}},
        {"id":"m14f-provisions","label":"Guest-annex provision pack","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Approved workshop offcuts","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Apprentice repair gauge","initial":0,"maxQuantity":1,"equipment":{"slot":"tool","minLevel":1,"skillBonuses":{"craft":2}}}
      ],
      "checks": [
        {"id":"control-exercise","label":"Try a supervised basic-control exercise","skill":"control","dc":11,"minutes":15,"costs":{"focus":2},"locationId":"loc:training","maxAttempts":2,"success":{"facts":{"control-baseline":"success"},"xp":12,"text":"You complete a modest focus-control exercise using approved practice material. No unique class or legendary power is established."},"failure":{"facts":{"control-baseline":"attempted"},"xp":2,"text":"The practice pattern dissipates safely. You identify a useful training correction."}},
        {"id":"research-catalog","label":"Compare two permitted public ritual records","skill":"research","dc":11,"minutes":15,"costs":{"focus":1},"locationId":"loc:archives","maxAttempts":2,"requiresFacts":{"research-offer":"posted"},"success":{"facts":{"research-baseline":"success"},"xp":12,"text":"You record one verifiable discrepancy between a public date and its catalog entry; its cause is not established."},"failure":{"facts":{"research-baseline":"attempted"},"xp":2,"text":"The public entries do not support a conclusion. You note what remains uncertain."}},
        {"id":"repair-sample","label":"Repair an approved training sample","skill":"craft","dc":10,"minutes":15,"costs":{"focus":1},"locationId":"loc:workshop","maxAttempts":2,"success":{"facts":{"craft-baseline":"success"},"xp":12,"text":"Your sample holds under the workshop's light test. The instructor records a limited practical success. You receive approved workshop offcuts for optional personal practice.","items":{"m14f-component":1}},"failure":{"facts":{"craft-baseline":"attempted"},"xp":2,"text":"The sample fails its light test. No valuable equipment or person is harmed."}},
        {"id":"survey-marker","label":"Compare the gate's public route markers","skill":"survey","dc":11,"minutes":15,"costs":{"focus":1},"locationId":"loc:city-gate","maxAttempts":2,"success":{"facts":{"survey-baseline":"success"},"xp":12,"text":"You record a useful comparison of visible route markers; the distant frontier remains unverified."},"failure":{"facts":{"survey-baseline":"attempted"},"xp":2,"text":"You cannot reconcile the markers with confidence. You preserve the uncertainty."}},
        {"id":"compare-contracts","label":"Compare published civilian and service terms","skill":"research","dc":10,"minutes":15,"costs":{"focus":1},"locationId":"loc:guest-hall","maxAttempts":1,"requiresFacts":{"civil-offer":"posted"},"success":{"facts":{"contract-baseline":"success"},"xp":12,"text":"You identify a concrete question about obligations and record it for a later discussion. Nobody has signed anything."},"failure":{"facts":{"contract-baseline":"attempted"},"xp":2,"text":"The wording remains unclear; you record the unanswered question."}},
        {"id":"m14f-follow-up","label":"Retest an approved sample with a recorded comparison","skill":"craft","dc":11,"minutes":5,"locationId":"loc:workshop","minLevel":2,"costs":{"focus":1},"requiresFacts":{"craft-baseline":"success"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}},
        {"id":"m14f-read-offer","label":"Read Yuna Amamiya's optional cooperation notice","skill":"survey","dc":1,"minutes":1,"locationId":"loc:temple","maxAttempts":1,"success":{"facts":{"m14f-cooperation-offer":"recorded"},"text":"Yuna Amamiya has left a limited standing offer to compare observable field notes, only when present and available. It creates no obligation, party membership, or personal relationship."},"failure":{"text":"The notice was not recorded."}},
        {"id":"m14f-cooperative-practice","label":"Compare the temple's visible floor marks","skill":"survey","dc":10,"minutes":2,"locationId":"loc:temple","allowSupport":true,"costs":{"focus":1},"requiresFacts":{"m14f-cooperation-offer":"recorded"},"maxAttempts":1,"success":{"xp":8,"text":"The limited comparison produces a useful practice note. No additional discovery, commitment or ability is established."},"failure":{"xp":2,"text":"The comparison remains inconclusive; note the uncertainty."}}
      ],
      "xpThresholds": [20,50,100,180,300],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare rest and trail meal from personal provisions","minutes":5,"locationId":"loc:guest-hall","ingredients":{"m14f-provisions":1},"outputs":{"meal":1}},
        {"id":"m14f-assemble-tool","label":"Assemble apprentice repair gauge","minutes":5,"locationId":"loc:workshop","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ],
      "companions": [
        {"actorId":"npc:yuna","requiresFacts":{"m14f-cooperation-offer":"recorded"},"minTrust":25,"skillBonuses":{"survey":3}}
      ]
    }
  },
  "legacy:villainess-rebuilt": {
    "rpg": {
      "resources": [
        {"id":"focus","label":"Practice focus","initial":8,"max":8},
        {"id":"credits","label":"Workshop credits","initial":4,"max":12}
      ],
      "skills": [
        {"id":"engineering","label":"Basic engineering","modifier":1,"levelBonusEvery":2},
        {"id":"balance","label":"Lift control","modifier":1,"levelBonusEvery":2},
        {"id":"research","label":"Document research","modifier":2,"levelBonusEvery":2},
        {"id":"negotiation","label":"Contract literacy","modifier":1,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"tea","label":"Rest and meal","initial":2,"maxQuantity":4,"minutes":10,"effects":{"focus":4}},
        {"id":"m14f-provisions","label":"Cooperative canteen provisions","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Practice coupler offcuts","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Low-load calibration gauge","initial":0,"maxQuantity":1,"equipment":{"slot":"tool","minLevel":1,"skillBonuses":{"engineering":2}}}
      ],
      "checks": [
        {"id":"repair-lamp","label":"Complete the posted lamp-repair commission","skill":"engineering","locationId":"loc:workshop","dc":11,"minutes":15,"costs":{"focus":1,"credits":1},"maxAttempts":1,"requiresFacts":{"repair-board":"posted"},"success":{"facts":{"lamp-repair":"success"},"xp":12,"text":"The approved lamp passes its limited inspection. The posted commission pays three workshop credits.","resources":{"credits":3}},"failure":{"facts":{"lamp-repair":"attempted"},"xp":2,"text":"The lamp does not pass the inspection. The sample cost was used and the commission pays nothing. Record the correction."}},
        {"id":"coupler","label":"Build a small practice relay coupler","skill":"engineering","locationId":"loc:workshop","dc":12,"minutes":15,"costs":{"focus":2,"credits":1},"maxAttempts":2,"requiresFacts":{},"success":{"facts":{"coupler-result":"success"},"xp":12,"text":"Your supervised coupler holds under the specified low-load test. It is a training sample, not an airship engine. You receive practice coupler offcuts for optional personal practice.","items":{"m14f-component":1}},"failure":{"facts":{"coupler-result":"attempted"},"xp":2,"text":"The coupler fails its low-load test safely. Record the weak point."}},
        {"id":"balance-rig","label":"Try a supervised tethered lift-control exercise","skill":"balance","locationId":"loc:flight-yard","dc":11,"minutes":15,"costs":{"focus":2},"maxAttempts":2,"requiresFacts":{"grant-rules":"posted"},"success":{"facts":{"balance-result":"success"},"xp":12,"text":"You stabilize the tethered practice rig within its limited test range. This is not a free-flight license."},"failure":{"facts":{"balance-result":"attempted"},"xp":2,"text":"The rig moves outside the permitted range and the safety rails arrest it. The instructor records a correction."}},
        {"id":"compare-catalog","label":"Compare permitted relay catalog entries","skill":"research","locationId":"loc:archive","dc":11,"minutes":15,"costs":{"focus":1},"maxAttempts":2,"requiresFacts":{"relay-bulletin":"posted"},"success":{"facts":{"catalog-result":"success"},"xp":12,"text":"You verify that two catalog entries repeat a serial reference despite different listed service dates. This discrepancy is a clue, not proof of forgery or guilt."},"failure":{"facts":{"catalog-result":"attempted"},"xp":2,"text":"The entries cannot be reconciled confidently. Record which fields need further confirmation."}},
        {"id":"charter-terms","label":"Read the proposed public charter terms","skill":"negotiation","locationId":"loc:petition","dc":10,"minutes":15,"costs":{"focus":1},"maxAttempts":2,"requiresFacts":{"charter-draft":"posted"},"success":{"facts":{"charter-result":"success"},"xp":12,"text":"You identify the separate requirements for commercial sponsorship and personal consent. No agreement is accepted by this check."},"failure":{"facts":{"charter-result":"attempted"},"xp":2,"text":"The wording remains ambiguous. Record a question for a qualified adviser instead of assuming agreement."}},
        {"id":"airflow-test","label":"Compare the permitted garden airflow samples","skill":"engineering","locationId":"loc:garden","dc":10,"minutes":15,"costs":{"focus":1},"maxAttempts":2,"requiresFacts":{},"success":{"facts":{"airflow-result":"success"},"xp":12,"text":"You record a useful comparison of the approved public samples within the safe range."},"failure":{"facts":{"airflow-result":"attempted"},"xp":2,"text":"The measurements vary too much for a conclusion. Preserve the uncertainty."}},
        {"id":"m14f-follow-up","label":"Compare the practice coupler's repeatability under the protected test","skill":"engineering","dc":11,"minutes":5,"locationId":"loc:workshop","minLevel":2,"costs":{"focus":1},"requiresFacts":{"coupler-result":"success"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}}
      ],
      "xpThresholds": [20,50,100,180,300],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare rest and meal from personal provisions","minutes":5,"locationId":"loc:commons","ingredients":{"m14f-provisions":1},"outputs":{"tea":1}},
        {"id":"m14f-assemble-tool","label":"Assemble low-load calibration gauge","minutes":5,"locationId":"loc:workshop","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ]
    }
  },
  "legacy:bullies-rebuilt": {
    "rpg": {
      "resources": [
        {"id":"stamina","label":"Stamina","initial":8,"max":8},
        {"id":"focus","label":"Tool focus","initial":6,"max":6}
      ],
      "skills": [
        {"id":"control","label":"Basic tool control","modifier":1,"levelBonusEvery":2},
        {"id":"observation","label":"Careful observation","modifier":1,"levelBonusEvery":2},
        {"id":"craft","label":"Practical repair","modifier":1,"levelBonusEvery":2},
        {"id":"pattern","label":"Pattern comparison","modifier":1,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"ration","label":"Emergency ration","initial":2,"maxQuantity":5,"minutes":10,"effects":{"stamina":3,"focus":2}},
        {"id":"m14f-provisions","label":"Sealed emergency provision pack","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Authorized inspection-sample offcuts","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Basic joint-inspection gauge","initial":0,"maxQuantity":1,"equipment":{"slot":"tool","minLevel":1,"skillBonuses":{"craft":2}}}
      ],
      "checks": [
        {"id":"test-tool","label":"Try the inert-pad tool exercise","skill":"control","locationId":"loc:training","dc":11,"minutes":15,"costs":{"stamina":1,"focus":1},"maxAttempts":2,"requiresFacts":{"practice-panel":"ready"},"success":{"facts":{"tool-baseline":"success"},"xp":12,"text":"You complete the limited exercise with the practice implement. It responds within a narrow range; you have no established advanced class."},"failure":{"facts":{"tool-baseline":"attempted"},"xp":2,"text":"The test fails within the protected area. You identify one correction without harming a person."}},
        {"id":"inspect-support","label":"Inspect the marked public support sample","skill":"craft","locationId":"loc:passage","dc":10,"minutes":15,"costs":{"stamina":1},"maxAttempts":2,"requiresFacts":{},"success":{"facts":{"joint-result":"success"},"xp":12,"text":"You confirm a small damaged joint on the inspection sample. The real sealed machinery is not repaired by this check. You receive authorized inspection-sample offcuts for optional personal practice.","items":{"m14f-component":1}},"failure":{"facts":{"joint-result":"attempted"},"xp":2,"text":"The accessible sample gives an inconclusive reading. You record what needs a qualified inspection."}},
        {"id":"dispense-ration","label":"Try the authorized reserve locker","skill":"craft","locationId":"loc:vault","dc":10,"minutes":15,"costs":{"focus":1},"maxAttempts":1,"requiresFacts":{"reserve-panel":"ready"},"success":{"facts":{"ration-dispense":"success"},"xp":12,"text":"The accessible locker dispenses one labeled emergency ration. The rest of the reserve remains secured.","items":{"ration":1}},"failure":{"facts":{"ration-dispense":"attempted"},"xp":2,"text":"The locker does not dispense a ration. The diagnostic consumed focus; the sealed reserve remains inaccessible."}},
        {"id":"observe-glassmoths","label":"Observe the colony from behind the screen","skill":"observation","locationId":"loc:nest","dc":10,"minutes":15,"costs":{"focus":1},"maxAttempts":2,"requiresFacts":{},"success":{"facts":{"moth-result":"success"},"xp":12,"text":"You confirm that glassmoths cluster around active relay light, not around a particular person's emotions."},"failure":{"facts":{"moth-result":"attempted"},"xp":2,"text":"The light and movement are too variable to support a conclusion. You remain behind the protective screen."}},
        {"id":"compare-marker","label":"Compare the public arrival-marker diagram","skill":"pattern","locationId":"loc:archive","dc":11,"minutes":15,"costs":{"focus":2},"maxAttempts":2,"requiresFacts":{"archive-panel":"ready"},"success":{"facts":{"marker-result":"success"},"xp":12,"text":"You verify the matching group-marker pattern in the public diagram of an emergency refuge relay. Its purpose was coordinating an arrival group, not judging guilt. The reason for a cross-world connection is not established."},"failure":{"facts":{"marker-result":"attempted"},"xp":2,"text":"The damaged diagram is incomplete. You preserve the uncertain symbols rather than invent a translation."}},
        {"id":"beacon-test","label":"Run a low-power outgoing beacon diagnostic","skill":"control","locationId":"loc:relay","dc":12,"minutes":15,"costs":{"stamina":1,"focus":2},"maxAttempts":2,"requiresFacts":{"relay-panel":"ready"},"success":{"facts":{"beacon-result":"success"},"xp":12,"text":"A short outbound pulse is recorded at the console. No response arrives; no return route has been established."},"failure":{"facts":{"beacon-result":"attempted"},"xp":2,"text":"The console's diagnostic remains inconclusive. The tool used focus and stamina, and no outbound pulse is verified."}},
        {"id":"m14f-follow-up","label":"Recheck the public support sample against the marked reference","skill":"craft","dc":11,"minutes":5,"locationId":"loc:passage","minLevel":2,"costs":{"stamina":1},"requiresFacts":{"joint-result":"success"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}},
        {"id":"m14f-read-offer","label":"Read Rei's optional cooperation notice","skill":"pattern","dc":1,"minutes":1,"locationId":"loc:arrival","maxAttempts":1,"success":{"facts":{"m14f-cooperation-offer":"recorded"},"text":"Rei has left a limited standing offer to compare visible marker shapes without assuming their meaning, only when present and available. It creates no obligation, party membership, or personal relationship."},"failure":{"text":"The notice was not recorded."}},
        {"id":"m14f-cooperative-practice","label":"Compare the visible arrival-marker shapes","skill":"pattern","dc":10,"minutes":2,"locationId":"loc:arrival","allowSupport":true,"costs":{"focus":1},"requiresFacts":{"m14f-cooperation-offer":"recorded"},"maxAttempts":1,"success":{"xp":8,"text":"The limited comparison produces a useful practice note. No additional discovery, commitment or ability is established."},"failure":{"xp":2,"text":"The comparison remains inconclusive; note the uncertainty."}}
      ],
      "xpThresholds": [20,50,100,180],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare emergency ration from personal provisions","minutes":5,"locationId":"loc:refuge","ingredients":{"m14f-provisions":1},"outputs":{"ration":1}},
        {"id":"m14f-assemble-tool","label":"Assemble basic joint-inspection gauge","minutes":5,"locationId":"loc:passage","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ],
      "companions": [
        {"actorId":"npc:rei","requiresFacts":{"m14f-cooperation-offer":"recorded"},"minTrust":25,"skillBonuses":{"pattern":3}}
      ]
    }
  },
  "legacy:tower-rebuilt": {
    "rpg": {
      "resources": [
        {"id":"stamina","label":"Expedition stamina","initial":10,"max":10},
        {"id":"focus","label":"Practice focus","initial":8,"max":8},
        {"id":"scrip","label":"Trade scrip","initial":4,"max":20}
      ],
      "skills": [
        {"id":"procedure","label":"Registration and agreements","modifier":0},
        {"id":"control","label":"Basic movement control","modifier":2,"levelBonusEvery":2},
        {"id":"survey","label":"Route observation","modifier":2,"levelBonusEvery":2},
        {"id":"logistics","label":"Load planning","modifier":2,"levelBonusEvery":2},
        {"id":"research","label":"Record comparison","modifier":1,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"meal","label":"Trail meal","initial":3,"maxQuantity":6,"minutes":10,"effects":{"stamina":4,"focus":3}},
        {"id":"m14f-provisions","label":"Public rest-station provisions","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Approved trial practice fittings","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Beginner control grip","initial":0,"maxQuantity":1,"equipment":{"slot":"tool","minLevel":1,"skillBonuses":{"control":2}}}
      ],
      "checks": [
        {"id":"register-e","label":"Register for the free E-grade learner certificate","skill":"procedure","locationId":"loc:hall","dc":1,"minutes":5,"costs":{},"requiresFacts":{"intake":"posted","grade":"unregistered"},"maxAttempts":1,"success":{"facts":{"grade":"E"},"text":"The clerk records your voluntary E-grade learner certificate. You may study and attempt the published beginner assessments.","xp":0},"failure":{"facts":{},"text":"The intake is not recorded.","xp":0}},
        {"id":"threshold-trial","label":"Complete the protected Threshold practice assessment","skill":"control","locationId":"loc:training","dc":10,"minutes":15,"costs":{"stamina":2,"focus":1},"requiresFacts":{"grade":"E","trial-one":"open"},"maxAttempts":3,"success":{"facts":{"trial-one":"passed"},"text":"You pass the limited practice-control assessment. The result is recorded as the first D-grade prerequisite. You receive approved trial practice fittings for optional personal practice.","xp":20,"items":{"m14f-component":1}},"failure":{"facts":{"trial-one":"open"},"text":"The safety apparatus stops the exercise. Record the correction; a limited retry remains if attempts and resources permit.","xp":3}},
        {"id":"winter-trial","label":"Complete the protected Winterglass bridge assessment","skill":"survey","locationId":"loc:thermal","dc":11,"minutes":20,"costs":{"stamina":2,"focus":2},"requiresFacts":{"grade":"E","trial-one":"passed","trial-two":"open"},"maxAttempts":3,"success":{"facts":{"trial-two":"passed"},"text":"You finish the approved practice walkway inspection within its constraints. The second D-grade prerequisite is recorded.","xp":25},"failure":{"facts":{"trial-two":"open"},"text":"The practice reading is outside the allowed range. The exercise ends safely and its cost is recorded.","xp":4}},
        {"id":"hinge-trial","label":"Complete the Hinge cargo handoff assessment","skill":"logistics","locationId":"loc:cargo","dc":12,"minutes":20,"costs":{"stamina":2,"focus":2},"requiresFacts":{"grade":"E","trial-one":"passed","trial-two":"passed","trial-three":"open"},"maxAttempts":3,"success":{"facts":{"trial-three":"passed"},"text":"You complete the inert-load handoff within the stated limits. All three prerequisite exercise records are now present.","xp":30},"failure":{"facts":{"trial-three":"open"},"text":"The cargo assessor identifies a missed requirement and stops the test safely. A limited retry may remain.","xp":5}},
        {"id":"certify-d","label":"Submit the three completed exercise records for D grade","skill":"procedure","locationId":"loc:council","dc":1,"minutes":10,"costs":{},"requiresFacts":{"grade":"E","trial-one":"passed","trial-two":"passed","trial-three":"passed","grade-review":"open"},"maxAttempts":1,"success":{"facts":{"grade":"D","grade-review":"complete"},"text":"The permit clerk verifies the three completed assessments and records D-grade certification. You earned a qualification, not a grant of upper-floor access.","xp":20},"failure":{"facts":{},"text":"The certificate was not recorded.","xp":0}},
        {"id":"waywarden-contract","label":"Accept the Guardian's Waywarden contract","skill":"procedure","locationId":"loc:embassy","dc":1,"minutes":5,"costs":{},"requiresFacts":{"sponsor":"none"},"maxAttempts":1,"success":{"facts":{"sponsor":"waywarden","sponsor-duty":"inspection"},"text":"You voluntarily accept the exclusive Waywarden contract. Three trade scrip are credited; you owe one documented bridge inspection. No grade or combat boon is granted.","xp":0,"resources":{"scrip":3}},"failure":{"facts":{},"text":"No contract is accepted.","xp":0}},
        {"id":"cartographer-contract","label":"Accept the masked seal's Cartographer contract","skill":"procedure","locationId":"loc:embassy","dc":1,"minutes":5,"costs":{},"requiresFacts":{"sponsor":"none"},"maxAttempts":1,"success":{"facts":{"sponsor":"cartographer","sponsor-duty":"survey"},"text":"You voluntarily accept the exclusive Cartographer contract. Three trade scrip are credited; you owe one documented public map survey. No grade or combat boon is granted.","xp":0,"resources":{"scrip":3}},"failure":{"facts":{},"text":"No contract is accepted.","xp":0}},
        {"id":"waywarden-duty","label":"Complete the Waywarden's public bridge inspection report","skill":"survey","locationId":"loc:thermal","dc":10,"minutes":15,"costs":{"focus":1},"requiresFacts":{"sponsor":"waywarden","sponsor-duty":"inspection"},"maxAttempts":3,"success":{"facts":{"sponsor-duty":"fulfilled"},"text":"Your recorded public bridge inspection satisfies the stated Waywarden obligation. No additional task or allegiance is imposed.","xp":12,"resources":{"scrip":2}},"failure":{"facts":{"sponsor-duty":"inspection"},"text":"The reading needs clarification. Your explicit report obligation remains outstanding.","xp":2}},
        {"id":"cartographer-duty","label":"Complete the Cartographer's public map comparison","skill":"research","locationId":"loc:archive","dc":10,"minutes":15,"costs":{"focus":1},"requiresFacts":{"sponsor":"cartographer","sponsor-duty":"survey"},"maxAttempts":3,"success":{"facts":{"sponsor-duty":"fulfilled"},"text":"The public map comparison is recorded and the Cartographer obligation is fulfilled. A map discrepancy is not a permit to enter a closed floor.","xp":12,"resources":{"scrip":2}},"failure":{"facts":{"sponsor-duty":"survey"},"text":"The comparison remains inconclusive. The report obligation stays outstanding.","xp":2}},
        {"id":"survey-job","label":"Complete the posted public trail marker survey","skill":"survey","locationId":"loc:forest","dc":10,"minutes":15,"costs":{"stamina":1,"focus":1},"requiresFacts":{"forest-job":"open"},"maxAttempts":2,"success":{"facts":{"forest-job":"complete"},"text":"You submit the approved public marker survey. The posted job pays two scrip.","xp":12,"resources":{"scrip":2}},"failure":{"facts":{"forest-job":"open"},"text":"The measurements are incomplete. The job pays nothing for this attempt; the recorded resource cost remains.","xp":2}},
        {"id":"freight-job","label":"Complete the limited cooperative freight job","skill":"logistics","locationId":"loc:market","dc":10,"minutes":15,"costs":{"stamina":1,"focus":1},"requiresFacts":{"freight-job":"open"},"maxAttempts":2,"success":{"facts":{"freight-job":"complete"},"text":"You finish the approved low-risk freight handoff and earn two scrip.","xp":12,"resources":{"scrip":2}},"failure":{"facts":{"freight-job":"open"},"text":"The handoff is incomplete. No payment is credited; the exercise cost is recorded.","xp":2}},
        {"id":"buy-meal","label":"Buy a trail meal from the posted market offer","skill":"procedure","locationId":"loc:market","dc":1,"minutes":5,"costs":{"scrip":1},"requiresFacts":{"meal-purchase":"open"},"maxAttempts":3,"success":{"facts":{"meal-purchase":"open"},"text":"The market clerk accepts one scrip and supplies one trail meal, subject to your inventory capacity.","xp":0,"items":{"meal":1}},"failure":{"facts":{},"text":"No meal is supplied.","xp":0}},
        {"id":"compare-register","label":"Compare two permitted commuter register entries","skill":"research","locationId":"loc:archive","dc":11,"minutes":15,"costs":{"focus":1},"requiresFacts":{},"maxAttempts":2,"success":{"facts":{"register-comparison":"verified"},"text":"You verify an inconsistent timestamp in two public register entries. It is evidence of a record discrepancy, not proof of a time loop, death or way home.","xp":15},"failure":{"facts":{"register-comparison":"inconclusive"},"text":"The entries cannot be reconciled confidently. Keep their uncertainty visible.","xp":2}},
        {"id":"m14f-follow-up","label":"Repeat a limited control drill outside the formal grade assessment","skill":"control","dc":11,"minutes":5,"locationId":"loc:training","minLevel":2,"costs":{"focus":1},"requiresFacts":{"trial-one":"passed"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}},
        {"id":"m14f-read-offer","label":"Read Jin Sera's optional cooperation notice","skill":"control","dc":1,"minutes":1,"locationId":"loc:arrival","maxAttempts":1,"success":{"facts":{"m14f-cooperation-offer":"recorded"},"text":"Jin Sera has left a limited standing offer to review beginner practice guidance, only when present and available. It creates no obligation, party membership, or personal relationship."},"failure":{"text":"The notice was not recorded."}},
        {"id":"m14f-cooperative-practice","label":"Review the beginner-control instructions","skill":"control","dc":10,"minutes":2,"locationId":"loc:arrival","allowSupport":true,"costs":{"focus":1},"requiresFacts":{"m14f-cooperation-offer":"recorded"},"maxAttempts":1,"success":{"xp":8,"text":"The limited comparison produces a useful practice note. No additional discovery, commitment or ability is established."},"failure":{"xp":2,"text":"The comparison remains inconclusive; note the uncertainty."}}
      ],
      "xpThresholds": [20,50,90,145,220,320],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare trail meal from personal provisions","minutes":5,"locationId":"loc:commons","ingredients":{"m14f-provisions":1},"outputs":{"meal":1}},
        {"id":"m14f-assemble-tool","label":"Assemble beginner control grip","minutes":5,"locationId":"loc:training","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ],
      "companions": [
        {"actorId":"npc:sera","requiresFacts":{"m14f-cooperation-offer":"recorded"},"minTrust":25,"skillBonuses":{"control":3}}
      ]
    }
  },
  "legacy:hollow-crown-rebuilt": {
    "rpg": {
      "resources": [
        {"id":"focus","label":"Investigation focus","initial":8,"max":8},
        {"id":"crowns","label":"Discretionary crowns","initial":6,"max":12}
      ],
      "skills": [
        {"id":"procedure","label":"Authorized public procedure","modifier":0},
        {"id":"research","label":"Record analysis","modifier":2,"levelBonusEvery":2},
        {"id":"negotiation","label":"Negotiation","modifier":1,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"meal","label":"Rest and meal","initial":2,"maxQuantity":4,"minutes":10,"effects":{"focus":4}},
        {"id":"m14f-provisions","label":"Ordinary market provisions","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Public charter copy supplies","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Cross-referenced charter folio","initial":0,"maxQuantity":1,"equipment":{"slot":"reference","minLevel":1,"skillBonuses":{"research":2}}}
      ],
      "checks": [
        {"id":"endorse-elara","label":"File a civil-reform preference statement","skill":"procedure","locationId":"loc:council","dc":1,"minutes":10,"costs":{},"requiresFacts":{"hearing":"open","preference":"unfiled"},"success":{"facts":{"preference":"civil-reform"},"text":"Your first-session statement supporting Elara's published civil reform proposal is entered into the docket. It creates no permanent oath, vote or personal relationship.","xp":8},"failure":{"facts":{},"text":"The requested public procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"endorse-lucien","label":"File a northern-defense preference statement","skill":"procedure","locationId":"loc:council","dc":1,"minutes":10,"costs":{},"requiresFacts":{"hearing":"open","preference":"unfiled"},"success":{"facts":{"preference":"northern-defense"},"text":"Your first-session statement supporting Lucien's published northern defense proposal is recorded. You have not enlisted, sworn allegiance or crowned anyone.","xp":8},"failure":{"facts":{},"text":"The requested public procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"endorse-civic","label":"File an independent civic-compact preference","skill":"procedure","locationId":"loc:council","dc":1,"minutes":10,"costs":{},"requiresFacts":{"hearing":"open","preference":"unfiled"},"success":{"facts":{"preference":"civic-compact"},"text":"Your first-session statement requesting a civilian relief and accountable interim compact is recorded. It does not make Mirelle a claimant or bind another person.","xp":8},"failure":{"facts":{},"text":"The requested public procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"guard-extract","label":"Obtain the authorized duty-register extract","skill":"procedure","locationId":"loc:guard","dc":1,"minutes":10,"costs":{"focus":1},"requiresFacts":{"guard-release":"authorized"},"success":{"facts":{"guard-evidence":"verified"},"text":"The authorized guard copy records a final-watch reassignment bearing the seal office's authenticated authorization and identifies the recovered ceremonial case in the receipt index. It corroborates access and custody, not by itself the cause of death.","xp":10},"failure":{"facts":{},"text":"The requested public procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"temple-extract","label":"Obtain the authorized diagnostic and case receipt extracts","skill":"procedure","locationId":"loc:temple","dc":1,"minutes":10,"costs":{"focus":1},"requiresFacts":{"temple-release":"authorized"},"success":{"facts":{"temple-evidence":"verified"},"text":"The authorized diagnostic finding connects the king's death to an abnormal oath-seal incident. The signed ceremonial-case receipt links the recovered seal to Keeper Maelor Voss. The copies establish a trace and custody, not a witnessed act.","xp":10},"failure":{"facts":{},"text":"The requested public procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"warrant-extract","label":"Obtain the authorized warrant and seal register comparison","skill":"procedure","locationId":"loc:records","dc":1,"minutes":15,"costs":{"focus":1},"requiresFacts":{"warrant-release":"authorized"},"success":{"facts":{"warrant-evidence":"verified"},"text":"The certified comparison links disputed grain warrants to the keeper's authenticated approvals and shows that the king had scheduled an audit. It supplies corroborating motive and authorization evidence; it is not a verdict.","xp":12},"failure":{"facts":{},"text":"The requested public procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"refer-case","label":"Submit the three corroborating extracts to the independent panel","skill":"procedure","locationId":"loc:council","dc":1,"minutes":15,"costs":{"focus":1},"requiresFacts":{"case-review":"open","guard-evidence":"verified","temple-evidence":"verified","warrant-evidence":"verified"},"success":{"facts":{"case-review":"referred","case-finding":"keeper-referred"},"text":"The independent panel records a supported referral concerning Keeper Maelor Voss: the custody, diagnostic and financial records corroborate one another. A formal inquiry is warranted. Guilt, punishment and the succession remain matters for lawful proceedings.","xp":20},"failure":{"facts":{},"text":"The requested public procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"fund-relief","label":"Contribute two crowns to the verified kitchen allotment","skill":"procedure","locationId":"loc:relief","dc":1,"minutes":10,"costs":{"crowns":2},"requiresFacts":{"relief-contribution":"open"},"success":{"facts":{"relief-contribution":"funded"},"text":"The cooperative credits two crowns to the posted kitchen allotment and issues a receipt. Your contribution is independent of claimant preference and cannot buy affection or political loyalty.","xp":10},"failure":{"facts":{},"text":"The requested public procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"review-charter","label":"Compare the public succession charter clauses","skill":"research","locationId":"loc:archive","dc":10,"minutes":15,"costs":{"focus":1},"requiresFacts":{},"success":{"facts":{"charter-analysis":"verified"},"text":"You verify that birth order creates a presumption, while a separate council confirmation is required. The emergency council has limited authority. You receive public charter copy supplies for optional personal practice.","xp":12,"items":{"m14f-component":1}},"failure":{"facts":{"charter-analysis":"inconclusive"},"text":"The clauses remain ambiguous in your comparison; preserve the question for a qualified adviser.","xp":2},"maxAttempts":2},
        {"id":"review-northern","label":"Compare the documented northern supply proposals","skill":"negotiation","locationId":"loc:truce","dc":11,"minutes":15,"costs":{"focus":1},"requiresFacts":{"truce-consultation":"open"},"success":{"facts":{"north-analysis":"verified"},"text":"You identify a concrete discrepancy between requested and funded supplies and record it for negotiation. No regional agreement or military commitment has been accepted.","xp":12},"failure":{"facts":{"north-analysis":"inconclusive"},"text":"The public figures are not yet comparable. Record what clarification is needed.","xp":2},"maxAttempts":2},
        {"id":"review-treaty","label":"Compare the published treaty and safe-conduct terms","skill":"negotiation","locationId":"loc:embassy","dc":11,"minutes":15,"costs":{"focus":1},"requiresFacts":{"treaty-consultation":"open"},"success":{"facts":{"treaty-analysis":"verified"},"text":"You distinguish a proposed trade concession from a ratified agreement and identify an unresolved inspection clause. You have not accepted any treaty.","xp":12},"failure":{"facts":{"treaty-analysis":"inconclusive"},"text":"The proposal needs additional clarification. No agreement has been made.","xp":2},"maxAttempts":2},
        {"id":"m14f-follow-up","label":"Cross-reference the public charter's procedural clauses","skill":"research","dc":11,"minutes":5,"locationId":"loc:archive","minLevel":2,"costs":{"focus":1},"requiresFacts":{"charter-analysis":"verified"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}}
      ],
      "xpThresholds": [20,50,90,145,220],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare rest and meal from personal provisions","minutes":5,"locationId":"loc:market","ingredients":{"m14f-provisions":1},"outputs":{"meal":1}},
        {"id":"m14f-assemble-tool","label":"Assemble cross-referenced charter folio","minutes":5,"locationId":"loc:archive","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ]
    }
  },
  "legacy:ninth-hour-rebuilt": {
    "rpg": {
      "resources": [
        {"id":"focus","label":"Investigation focus","initial":8,"max":8}
      ],
      "skills": [
        {"id":"procedure","label":"Public record request","modifier":0},
        {"id":"observe","label":"Observation","modifier":2,"levelBonusEvery":2},
        {"id":"compare","label":"Record comparison","modifier":2,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"rest","label":"Quiet break","initial":4,"maxQuantity":5,"minutes":15,"effects":{"focus":4}},
        {"id":"m14f-provisions","label":"Personal break provisions","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Public record index supplies","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Dated reference notebook","initial":0,"maxQuantity":1,"equipment":{"slot":"reference","minLevel":1,"skillBonuses":{"compare":2}}}
      ],
      "checks": [
        {"id":"record-shop","label":"Record the current storefront and protected recollection","locationId":"loc:corner","skill":"procedure","dc":1,"minutes":10,"costs":{},"requiresFacts":{"night-one":"changed"},"success":{"facts":{"shop-evidence":"verified"},"text":"You document the observed antique-shop sign and your remembered bookstore separately. The record establishes a discrepancy, not an original universe.","xp":8},"failure":{"facts":{},"text":"The request was not recorded.","xp":0},"maxAttempts":1},
        {"id":"compare-library","label":"Compare the permitted duplicate register","locationId":"loc:library","skill":"compare","dc":10,"minutes":15,"costs":{"focus":1},"requiresFacts":{"archive-access":"open"},"success":{"facts":{"library-evidence":"verified"},"text":"You verify that the protected entry differs from the current entry. The earlier record survived; its provenance needs review.","xp":12},"failure":{"facts":{"library-evidence":"inconclusive"},"text":"The entries cannot be reconciled confidently.","xp":2},"maxAttempts":2},
        {"id":"compare-clock","label":"Observe the public reference instrument","locationId":"loc:shop","skill":"observe","dc":11,"minutes":15,"costs":{"focus":1},"requiresFacts":{"clock-access":"open"},"success":{"facts":{"clock-evidence":"verified"},"text":"The reference instrument retains its documented reading despite the storefront substitution. This supplies an independent comparison.","xp":12},"failure":{"facts":{"clock-evidence":"inconclusive"},"text":"The reading is unclear; preserve the uncertainty.","xp":2},"maxAttempts":2},
        {"id":"record-second","label":"Record the second-night station-name discrepancy","locationId":"loc:library","skill":"procedure","dc":1,"minutes":10,"costs":{"focus":1},"requiresFacts":{"night-two":"changed"},"success":{"facts":{"second-evidence":"verified"},"text":"You copy both permitted station-name entries. Their coexistence is documented without deciding which history is authentic.","xp":8},"failure":{"facts":{},"text":"The request was not recorded.","xp":0},"maxAttempts":1},
        {"id":"record-third","label":"Record the permitted address discrepancy","locationId":"loc:station","skill":"procedure","dc":1,"minutes":10,"costs":{"focus":1},"requiresFacts":{"night-three":"changed"},"success":{"facts":{"third-evidence":"verified"},"text":"You document the two public address entries with identifying details omitted. Iris's own testimony and choice remain separate.","xp":8},"failure":{"facts":{},"text":"The request was not recorded.","xp":0},"maxAttempts":1},
        {"id":"historical-compare","label":"Compare the historical public account","locationId":"loc:church","skill":"compare","dc":10,"minutes":15,"costs":{"focus":1},"requiresFacts":{},"success":{"facts":{"historical-evidence":"verified"},"text":"The 1743 transcription describes a similar record discrepancy; this does not establish the phenomenon's origin. You receive public record index supplies for optional personal practice.","xp":12,"items":{"m14f-component":1}},"failure":{"facts":{"historical-evidence":"inconclusive"},"text":"The historical description is too ambiguous for a conclusion.","xp":2},"maxAttempts":2},
        {"id":"preserve-records","label":"File a parallel-record preservation request","locationId":"loc:white-room","skill":"procedure","dc":1,"minutes":10,"costs":{},"requiresFacts":{"archive-choice":"unfiled","preservation-window":"open","shop-evidence":"verified","second-evidence":"verified","third-evidence":"verified"},"success":{"facts":{"archive-choice":"preserve","request-status":"filed"},"text":"The console records your request to preserve all three documented observations. Nobody's memory or identity has been overwritten.","xp":8},"failure":{"facts":{},"text":"The request was not recorded.","xp":0},"maxAttempts":1},
        {"id":"review-records","label":"File an independent local-review request","locationId":"loc:white-room","skill":"procedure","dc":1,"minutes":10,"costs":{},"requiresFacts":{"archive-choice":"unfiled","preservation-window":"open","shop-evidence":"verified","second-evidence":"verified","third-evidence":"verified"},"success":{"facts":{"archive-choice":"review","request-status":"filed"},"text":"The console records a request for independent review of the three documented observations. No restoration or new timeline has occurred.","xp":8},"failure":{"facts":{},"text":"The request was not recorded.","xp":0},"maxAttempts":1},
        {"id":"m14f-follow-up","label":"Recheck the dated public sources without assuming a cause","skill":"compare","dc":11,"minutes":5,"locationId":"loc:church","minLevel":2,"costs":{"focus":1},"requiresFacts":{"historical-evidence":"verified"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}}
      ],
      "xpThresholds": [20,50,90,145],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare quiet break from personal provisions","minutes":5,"locationId":"loc:cafe","ingredients":{"m14f-provisions":1},"outputs":{"rest":1}},
        {"id":"m14f-assemble-tool","label":"Assemble dated reference notebook","minutes":5,"locationId":"loc:church","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ]
    }
  },
  "legacy:ellen-rebuilt": {
    "rpg": {
      "resources": [
        {"id":"power","label":"Auxiliary power units","initial":5,"max":10},
        {"id":"air","label":"Emergency air allowance","initial":6,"max":8},
        {"id":"focus","label":"Work focus","initial":8,"max":8}
      ],
      "skills": [
        {"id":"procedure","label":"Approved procedure","modifier":0},
        {"id":"service","label":"Fictional systems assessment","modifier":2,"levelBonusEvery":2},
        {"id":"research","label":"Record comparison","modifier":2,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"cell","label":"Approved spare cell","initial":2,"maxQuantity":4,"minutes":10,"effects":{"power":3}},
        {"id":"rest","label":"Sheltered rest","initial":3,"maxQuantity":4,"minutes":15,"effects":{"focus":4,"air":1}},
        {"id":"m14f-provisions","label":"Sealed personal welfare pack","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Authorized diagnostic practice fittings","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Bench diagnostic reference probe","initial":0,"maxQuantity":1,"equipment":{"slot":"tool","minLevel":1,"skillBonuses":{"service":2}}}
      ],
      "checks": [
        {"id":"inspect-bus","label":"Record the approved auxiliary bus assessment","locationId":"loc:engineering","skill":"procedure","dc":1,"minutes":15,"costs":{"focus":1,"air":1},"requiresFacts":{"bus-window":"open"},"success":{"facts":{"bus-assessed":"yes"},"text":"The permitted assessment establishes that the auxiliary bus may undergo the bounded test. The reactor is still isolated.","xp":8},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"restore-bus","label":"Attempt the protected auxiliary-bus restoration test","locationId":"loc:engineering","skill":"service","dc":10,"minutes":15,"costs":{"power":1,"focus":1,"air":1},"requiresFacts":{"bus-assessed":"yes"},"success":{"facts":{"bus-status":"stable"},"text":"The fictional protected test reports stable auxiliary distribution and credits two reserve power units. The main drive and reactor remain unavailable. You receive authorized diagnostic practice fittings for optional personal practice.","xp":20,"resources":{"power":2},"items":{"m14f-component":1}},"failure":{"facts":{"bus-status":"unstable"},"text":"The protected test terminates safely. Its cost remains recorded; additional approved attempts may be available.","xp":3},"maxAttempts":3},
        {"id":"verify-air","label":"Verify the environmental reserve after bus recovery","locationId":"loc:life-support","skill":"procedure","dc":1,"minutes":15,"costs":{"power":1},"requiresFacts":{"bus-status":"stable","air-window":"open"},"success":{"facts":{"air-status":"verified"},"text":"The approved emergency-air status is verified and two abstract allowance units are restored. Unchecked compartments remain unverified.","xp":15,"resources":{"air":2}},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"check-crew","label":"Review the authorized confirmed-status list","locationId":"loc:infirmary","skill":"procedure","dc":1,"minutes":15,"costs":{"focus":1},"requiresFacts":{"roll-window":"open"},"success":{"facts":{"crew-status":"reviewed"},"text":"You record the confirmed accessible crew reports, distinguish the remaining forty-two-person manifest entries as unverified where applicable, and do not declare missing people dead.","xp":8},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"send-distress","label":"Transmit the verified distress summary","locationId":"loc:comms","skill":"procedure","dc":1,"minutes":15,"costs":{"power":2},"requiresFacts":{"bus-status":"stable","air-status":"verified","crew-status":"reviewed","contact-window":"open"},"success":{"facts":{"distress":"sent"},"text":"The verified packet is accepted by the buffered external channel. It requests rescue and states the limits of current knowledge. Acknowledgment and physical rescue remain unconfirmed.","xp":18},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"compare-signal","label":"Compare two permitted dated transmission headers","locationId":"loc:lab","skill":"research","dc":11,"minutes":15,"costs":{"focus":1,"power":1},"requiresFacts":{"signal-window":"open"},"success":{"facts":{"signal-evidence":"verified"},"text":"The dated headers contain a matching repeated pattern. This confirms a record correspondence, not a conscious sender or a cause of the incident.","xp":12},"failure":{"facts":{"signal-evidence":"inconclusive"},"text":"The buffered fragments are insufficient to authenticate a correspondence.","xp":2},"maxAttempts":3},
        {"id":"file-consent-review","label":"File a voluntary independent continuity-review request","locationId":"loc:ops","skill":"procedure","dc":1,"minutes":15,"costs":{"focus":1},"requiresFacts":{"authority-window":"open","authority-choice":"unfiled"},"success":{"facts":{"authority-choice":"independent-review","authority-review-filed":"yes"},"text":"The limited request is filed. ELLEN retains the right to accept, refuse or limit any future examination; no private memory access has been granted.","xp":8},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"file-command-review","label":"File a limited emergency-authority review","locationId":"loc:ops","skill":"procedure","dc":1,"minutes":15,"costs":{"focus":1},"requiresFacts":{"authority-window":"open","authority-choice":"unfiled"},"success":{"facts":{"authority-choice":"command-review","authority-review-filed":"yes"},"text":"The request for a documented emergency-authority review is filed. It confers no ownership, unilateral memory access or new system permissions.","xp":8},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"prioritize-relief","label":"Reserve one power unit for crew welfare","locationId":"loc:ops","skill":"procedure","dc":1,"minutes":15,"costs":{"power":1},"requiresFacts":{"bus-status":"stable","authority-window":"open","priority":"unassigned"},"success":{"facts":{"priority":"crew-welfare"},"text":"One recorded power unit is reserved for crew welfare; this is not a claim that every crew member has been reached.","xp":8},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"prioritize-records","label":"Reserve one power unit for the verified record archive","locationId":"loc:ops","skill":"procedure","dc":1,"minutes":15,"costs":{"power":1},"requiresFacts":{"bus-status":"stable","authority-window":"open","priority":"unassigned"},"success":{"facts":{"priority":"record-archive"},"text":"One recorded power unit is reserved for the permitted incident records. No private contents are released, and crew rescue remains a separate responsibility.","xp":8},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"collect-cell","label":"Collect the approved spare cell from the service tally","locationId":"loc:engineering","skill":"procedure","dc":1,"minutes":15,"costs":{},"requiresFacts":{"bus-window":"open"},"success":{"facts":{"spare-issue":"recorded"},"text":"The bench issues one authorized spare cell, subject to your inventory capacity. It does not grant unlimited power.","xp":4,"items":{"cell":1}},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"m14f-follow-up","label":"Verify a disconnected test sample against the service reference","skill":"service","dc":11,"minutes":5,"locationId":"loc:engineering","minLevel":2,"costs":{"focus":1},"requiresFacts":{"bus-status":"stable"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}}
      ],
      "xpThresholds": [20,50,90,145,220],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare sheltered rest from personal provisions","minutes":5,"locationId":"loc:quarters","ingredients":{"m14f-provisions":1},"outputs":{"rest":1}},
        {"id":"m14f-assemble-tool","label":"Assemble bench diagnostic reference probe","minutes":5,"locationId":"loc:engineering","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ]
    }
  },
  "legacy:analog-heart-rebuilt": {
    "rpg": {
      "resources": [
        {"id":"credits","label":"Personal credits","initial":6,"max":14},
        {"id":"focus","label":"Work focus","initial":8,"max":8}
      ],
      "skills": [
        {"id":"procedure","label":"Public requests","modifier":0},
        {"id":"craft","label":"Practice-device inspection","modifier":2,"levelBonusEvery":2},
        {"id":"research","label":"Document comparison","modifier":2,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"meal","label":"Meal and quiet break","initial":2,"maxQuantity":4,"minutes":15,"effects":{"focus":4}},
        {"id":"m14f-provisions","label":"Personal meal provisions","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Approved bench-test offcuts","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Bench calibration jig","initial":0,"maxQuantity":1,"equipment":{"slot":"tool","minLevel":1,"skillBonuses":{"craft":2}}}
      ],
      "checks": [
        {"id":"request-consult","label":"Request general independent consultation information","locationId":"loc:clinic","skill":"procedure","dc":1,"minutes":15,"costs":{},"requiresFacts":{"clinic-window":"open"},"success":{"facts":{"consult-request":"filed"},"text":"The clinic provides general appointment information. Mira may independently accept, decline or choose another provider; no examination has been booked on her behalf.","xp":8},"failure":{"facts":{},"text":"The request was not recorded.","xp":0},"maxAttempts":1},
        {"id":"paid-bench","label":"Attempt the posted training-module inspection","locationId":"loc:garage","skill":"craft","dc":10,"minutes":15,"costs":{"focus":1},"requiresFacts":{"bench-offer":"open"},"success":{"facts":{"bench-offer":"complete"},"text":"The protected practice module passes its limited inspection. Two credits are paid for the recorded work. You receive approved bench-test offcuts for optional personal practice.","xp":12,"resources":{"credits":2},"items":{"m14f-component":1}},"failure":{"facts":{"bench-offer":"open"},"text":"The reading is inconclusive and no payment is credited for this attempt.","xp":2},"maxAttempts":2},
        {"id":"fund-community","label":"Contribute two credits to the general support fund","locationId":"loc:advocacy","skill":"procedure","dc":1,"minutes":15,"costs":{"credits":2},"requiresFacts":{"fund-offer":"open"},"success":{"facts":{"fund-offer":"funded"},"text":"The desk issues a receipt for a two-credit general service contribution. It does not purchase another person's cooperation, affection or private information.","xp":10},"failure":{"facts":{},"text":"The request was not recorded.","xp":0},"maxAttempts":1},
        {"id":"copy-statement","label":"Read Mira's voluntary public statement","locationId":"loc:advocacy","skill":"procedure","dc":1,"minutes":15,"costs":{"focus":1},"requiresFacts":{"statement-window":"open"},"success":{"facts":{"statement-evidence":"verified"},"text":"You record the permitted statement: Mira disputes the transfer and seeks an independent choice about her work, care and records. Her private journal is not included.","xp":10},"failure":{"facts":{},"text":"The request was not recorded.","xp":0},"maxAttempts":1},
        {"id":"copy-registry","label":"Obtain the permitted continuity certificate","locationId":"loc:university","skill":"procedure","dc":1,"minutes":15,"costs":{"focus":1},"requiresFacts":{"registry-window":"open"},"success":{"facts":{"registry-evidence":"verified"},"text":"The certificate verifies twenty-two years of continuous adult operating history predating the latest retrofit. It does not establish an ownership right or philosophical conclusion.","xp":12},"failure":{"facts":{},"text":"The request was not recorded.","xp":0},"maxAttempts":1},
        {"id":"copy-response","label":"Obtain the authorized project response","locationId":"loc:helix","skill":"procedure","dc":1,"minutes":15,"costs":{"focus":1},"requiresFacts":{"corporate-window":"open"},"success":{"facts":{"project-evidence":"verified"},"text":"The limited response describes a recent retrofit and the revised project classification. The asserted control right conflicts with the separate earlier registration; no ruling is established.","xp":12},"failure":{"facts":{},"text":"The request was not recorded.","xp":0},"maxAttempts":1},
        {"id":"compare-classification","label":"Compare the three permitted public records","locationId":"loc:records","skill":"research","dc":10,"minutes":15,"costs":{"focus":1},"requiresFacts":{"statement-evidence":"verified","registry-evidence":"verified","project-evidence":"verified","record-window":"open"},"success":{"facts":{"comparison":"verified"},"text":"The records corroborate an earlier autonomous continuity history and a later disputed classification. The discrepancy supports independent review; it does not establish any individual's full private history.","xp":18},"failure":{"facts":{"comparison":"inconclusive"},"text":"The records need additional reconciliation. No identity judgment is made.","xp":2},"maxAttempts":3},
        {"id":"file-review","label":"File a supported independent-review request","locationId":"loc:civic","skill":"procedure","dc":1,"minutes":15,"costs":{"focus":1},"requiresFacts":{"review-window":"open","review-choice":"unfiled","comparison":"verified"},"success":{"facts":{"review-choice":"independent","dossier":"filed"},"text":"The civic desk records the supported request for neutral independent review. Mira retains her own legal and personal choices; no ruling or custody transfer has occurred.","xp":20},"failure":{"facts":{},"text":"The request was not recorded.","xp":0},"maxAttempts":1},
        {"id":"file-mediation","label":"File a protected voluntary-mediation request","locationId":"loc:civic","skill":"procedure","dc":1,"minutes":15,"costs":{"focus":1},"requiresFacts":{"review-window":"open","review-choice":"unfiled","comparison":"verified"},"success":{"facts":{"review-choice":"mediation","dossier":"filed"},"text":"The desk records the request for protected mediation. Every participant must independently consent to any future session or agreement. No resolution has occurred.","xp":20},"failure":{"facts":{},"text":"The request was not recorded.","xp":0},"maxAttempts":1},
        {"id":"buy-meal","label":"Purchase an ordinary market meal","locationId":"loc:market","skill":"procedure","dc":1,"minutes":15,"costs":{"credits":1},"requiresFacts":{},"success":{"facts":{},"text":"One credit purchases one meal, subject to inventory capacity.","xp":0,"items":{"meal":1}},"failure":{"facts":{},"text":"The purchase was not recorded.","xp":0},"maxAttempts":3},
        {"id":"m14f-follow-up","label":"Repeat a protected bench calibration with a documented result","skill":"craft","dc":11,"minutes":5,"locationId":"loc:garage","minLevel":2,"costs":{"focus":1},"requiresFacts":{"bench-offer":"complete"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}}
      ],
      "xpThresholds": [20,50,90,145,220],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare meal and quiet break from personal provisions","minutes":5,"locationId":"loc:market","ingredients":{"m14f-provisions":1},"outputs":{"meal":1}},
        {"id":"m14f-assemble-tool","label":"Assemble bench calibration jig","minutes":5,"locationId":"loc:garage","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ]
    }
  },
  "legacy:last-light-rebuilt": {
    "rpg": {
      "resources": [
        {"id":"effort","label":"Work effort","initial":8,"max":8},
        {"id":"supplies","label":"Personal supply units","initial":4,"max":10},
        {"id":"power","label":"Relay reserve units","initial":3,"max":6}
      ],
      "skills": [
        {"id":"procedure","label":"Civilian records and agreements","modifier":0},
        {"id":"craft","label":"Fictional equipment assessment","modifier":2,"levelBonusEvery":2},
        {"id":"observe","label":"Public observation","modifier":2,"levelBonusEvery":2},
        {"id":"records","label":"Document comparison","modifier":2,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"ration","label":"Meal and rest","initial":3,"maxQuantity":5,"minutes":15,"effects":{"effort":4}},
        {"id":"cell","label":"Approved relay reserve cell","initial":1,"maxQuantity":3,"minutes":10,"effects":{"power":2}},
        {"id":"m14f-provisions","label":"Allocated personal meal provisions","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Approved noncritical spare fittings","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Mechanical inspection kit","initial":0,"maxQuantity":1,"equipment":{"slot":"tool","minLevel":1,"skillBonuses":{"craft":2}}}
      ],
      "checks": [
        {"id":"claim-reserve","label":"Collect the verified limited cooperative reserve","locationId":"loc:stores","skill":"procedure","dc":1,"minutes":15,"costs":{},"requiresFacts":{"reserve-window":"open"},"success":{"facts":{"reserve-claim":"recorded"},"text":"The desk allocates two personal supply units and one meal under its posted offer, within your inventory limits. This creates no faction allegiance.","xp":8,"resources":{"supplies":2},"items":{"ration":1}},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"module-test","label":"Assess the approved practice equipment module","locationId":"loc:garage","skill":"craft","dc":10,"minutes":15,"costs":{"effort":1,"supplies":1},"requiresFacts":{"workshop-window":"open"},"success":{"facts":{"module-status":"verified"},"text":"The fictional protected practice test records a usable module result. No dangerous equipment or vehicle has been repaired. You receive approved noncritical spare fittings for optional personal practice.","xp":15,"items":{"m14f-component":1}},"failure":{"facts":{"module-status":"inconclusive"},"text":"The approved module test is inconclusive. Its abstract effort and supply costs remain recorded.","xp":2},"maxAttempts":3},
        {"id":"support-care","label":"Contribute one supply unit to the public care reserve","locationId":"loc:infirmary","skill":"procedure","dc":1,"minutes":15,"costs":{"supplies":1},"requiresFacts":{"care-window":"open"},"success":{"facts":{"care-contribution":"recorded"},"text":"The desk records one donated supply unit for ordinary care. No medical intervention, information or personal obligation is implied.","xp":8},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"review-contact","label":"Review the attributed public civilian-contact reports","locationId":"loc:checkpoint","skill":"procedure","dc":1,"minutes":15,"costs":{"effort":1},"requiresFacts":{"contact-window":"open"},"success":{"facts":{"contact-reviewed":"yes"},"text":"You record confirmed public entries separately from unverified routes and disputed settlement reports. No distant rescue or safe route is assumed.","xp":10},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"relay-test","label":"Run the approved fictional relay-status assessment","locationId":"loc:radio","skill":"craft","dc":11,"minutes":15,"costs":{"effort":1,"power":1},"requiresFacts":{"relay-window":"open","module-status":"verified"},"success":{"facts":{"relay-status":"verified"},"text":"The protected display verifies local relay operation. This is not evidence of a live distant correspondent.","xp":18},"failure":{"facts":{"relay-status":"inconclusive"},"text":"The protected status test remains inconclusive; the recorded resource cost stands.","xp":2},"maxAttempts":3},
        {"id":"meadow-observation","label":"Compare the permitted meadow observation entries","locationId":"loc:meadow","skill":"observe","dc":10,"minutes":15,"costs":{"effort":1},"requiresFacts":{},"success":{"facts":{"meadow-record":"verified"},"text":"The public entries agree about a limited period of quiet observation. They do not establish a permanently safe or infection-free zone.","xp":10},"failure":{"facts":{"meadow-record":"inconclusive"},"text":"The observations differ in scope. No safety assurance is established.","xp":2},"maxAttempts":2},
        {"id":"site-compare","label":"Compare the permitted closure summaries","locationId":"loc:perimeter","skill":"records","dc":11,"minutes":15,"costs":{"effort":1},"requiresFacts":{"site-window":"open"},"success":{"facts":{"site-evidence":"verified"},"text":"The dated summaries disagree about the scope of a closure notice. The record discrepancy warrants review, not a conclusion about outbreak origin, immunity or treatment.","xp":12},"failure":{"facts":{"site-evidence":"inconclusive"},"text":"The permitted summaries cannot yet be reconciled.","xp":2},"maxAttempts":3},
        {"id":"overlook-record","label":"Record the attributed public highway observation","locationId":"loc:overlook","skill":"observe","dc":10,"minutes":15,"costs":{"effort":1},"requiresFacts":{},"success":{"facts":{"highway-record":"verified"},"text":"The observation annex supplies a limited dated movement report. It establishes neither a clear crossing nor a safe travel method.","xp":10},"failure":{"facts":{"highway-record":"inconclusive"},"text":"The report is too incomplete to support a route conclusion.","xp":2},"maxAttempts":2},
        {"id":"reserve-shelter","label":"Commit two supply units to local shelter reserves","locationId":"loc:stores","skill":"procedure","dc":1,"minutes":15,"costs":{"supplies":2},"requiresFacts":{"priority-window":"open","priority":"unassigned"},"success":{"facts":{"priority":"shelter","priority-recorded":"yes"},"text":"Two units are credited to the local shelter reserve. The contribution does not compel anyone to stay or join your group.","xp":10},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"reserve-contact","label":"Commit two supply units to a future contact assessment","locationId":"loc:stores","skill":"procedure","dc":1,"minutes":15,"costs":{"supplies":2},"requiresFacts":{"priority-window":"open","priority":"unassigned"},"success":{"facts":{"priority":"contact","priority-recorded":"yes"},"text":"Two units are reserved for a future voluntary civilian-contact assessment. No expedition, departure or arrival is recorded.","xp":10},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"send-status","label":"Send the verified civilian status packet","locationId":"loc:radio","skill":"procedure","dc":1,"minutes":15,"costs":{"power":1},"requiresFacts":{"message-window":"open","relay-status":"verified","contact-reviewed":"yes"},"success":{"facts":{"status-packet":"sent"},"text":"The local relay accepts your verified civilian status packet. It requests ordinary contact and records uncertainty. No reply, rescue or evacuation is established.","xp":20},"failure":{"facts":{},"text":"The procedure was not recorded.","xp":0},"maxAttempts":1},
        {"id":"courtyard-encounter","label":"Attempt the exposed reserve-cache encounter","locationId":"loc:courtyard","skill":"observe","dc":12,"minutes":15,"costs":{"effort":2},"maxAttempts":1,"requiresFacts":{"yard-pressure":"present"},"success":{"facts":{"yard-encounter":"resolved","yard-result":"recovered"},"xp":18,"resources":{"supplies":2},"items":{"cell":1},"text":"The encounter resolves successfully. You return from the immediate cache with two supply units and one spare relay cell, within capacity. The figures outside remain a threat; no route is certified safe."},"failure":{"facts":{"yard-encounter":"resolved","yard-result":"withdrawn"},"xp":4,"resources":{"effort":-1},"text":"The encounter becomes untenable. You abandon the cache, expend one additional effort point and withdraw to the courtyard return boundary. No item is recovered; retreat via a recorded route remains available."}},
        {"id":"m14f-follow-up","label":"Check a noncritical workshop sample against the verified module","skill":"craft","dc":11,"minutes":5,"locationId":"loc:garage","minLevel":2,"costs":{"effort":1},"requiresFacts":{"module-status":"verified"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}},
        {"id":"m14f-read-offer","label":"Read Juniper \"June\" Cross's optional cooperation notice","skill":"observe","dc":1,"minutes":1,"locationId":"loc:entrance","maxAttempts":1,"success":{"facts":{"m14f-cooperation-offer":"recorded"},"text":"Juniper \"June\" Cross has left a limited standing offer to compare independently observed route notes, only when present and available. It creates no obligation, party membership, or personal relationship."},"failure":{"text":"The notice was not recorded."}},
        {"id":"m14f-cooperative-practice","label":"Compare the visible entrance route notices","skill":"observe","dc":10,"minutes":2,"locationId":"loc:entrance","allowSupport":true,"costs":{"effort":1},"requiresFacts":{"m14f-cooperation-offer":"recorded"},"maxAttempts":1,"success":{"xp":8,"text":"The limited comparison produces a useful practice note. No additional discovery, commitment or ability is established."},"failure":{"xp":2,"text":"The comparison remains inconclusive; note the uncertainty."}}
      ],
      "xpThresholds": [20,50,90,145,220],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare meal and rest from personal provisions","minutes":5,"locationId":"loc:shelter","ingredients":{"m14f-provisions":1},"outputs":{"ration":1}},
        {"id":"m14f-assemble-tool","label":"Assemble mechanical inspection kit","minutes":5,"locationId":"loc:garage","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ],
      "companions": [
        {"actorId":"npc:june","requiresFacts":{"m14f-cooperation-offer":"recorded"},"minTrust":25,"skillBonuses":{"observe":3}}
      ]
    }
  },
  "legacy:adventurers-under-one-roof": {
    "rpg": {
      "resources": [
        {"id":"coins","label":"Personal coins","initial":6,"max":30},
        {"id":"stamina","label":"Stamina","initial":10,"max":10},
        {"id":"mana","label":"Practice mana","initial":6,"max":6}
      ],
      "skills": [
        {"id":"terms","label":"Ordinary agreements","modifier":0},
        {"id":"craft","label":"Practical rune craft","modifier":2,"levelBonusEvery":2},
        {"id":"trail","label":"Trail and balance","modifier":2,"levelBonusEvery":2},
        {"id":"combat","label":"Beginner fantasy combat","modifier":2,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"meal","label":"Meal","initial":2,"maxQuantity":5,"minutes":10,"effects":{"stamina":4,"mana":3}},
        {"id":"m14f-provisions","label":"Kitchen provision pack","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Guild-issued spare practice fittings","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Bronze trail assessment kit","initial":0,"maxQuantity":1,"equipment":{"slot":"tool","minLevel":1,"skillBonuses":{"trail":2}}}
      ],
      "checks": [
        {"id":"rent-room","label":"Rent the Copper Kettle private room","locationId":"loc:common","skill":"terms","dc":1,"minutes":10,"costs":{"coins":2},"requiresFacts":{"lodging":"unassigned","room-offer":"open"},"success":{"facts":{"lodging":"kettle","lodging-recorded":"yes"},"text":"You pay two coins for the opening private stay. Your room and boundaries remain your own; this does not establish a romance or party.","xp":0},"failure":{"facts":{},"text":"The agreement was not recorded.","xp":0},"maxAttempts":1},
        {"id":"rent-inn","label":"Rent a private stay at the Blue Heron","locationId":"loc:inn","skill":"terms","dc":1,"minutes":10,"costs":{"coins":2},"requiresFacts":{"lodging":"unassigned","room-offer":"open"},"success":{"facts":{"lodging":"inn","lodging-recorded":"yes"},"text":"You pay two coins for an independent inn stay. Visits to the Copper Kettle remain optional.","xp":0},"failure":{"facts":{},"text":"The agreement was not recorded.","xp":0},"maxAttempts":1},
        {"id":"register","label":"Take the free bronze learner badge","locationId":"loc:guild","skill":"terms","dc":1,"minutes":10,"costs":{},"requiresFacts":{"guild-offer":"open","grade":"visitor"},"success":{"facts":{"grade":"bronze"},"text":"The guild records a bronze learner badge. This does not make you a skilled veteran.","xp":5},"failure":{"facts":{},"text":"The agreement was not recorded.","xp":0},"maxAttempts":1},
        {"id":"herb-delivery","label":"Complete the canal herb delivery","locationId":"loc:canal","skill":"trail","dc":9,"minutes":15,"costs":{"stamina":1},"requiresFacts":{"herb-job":"open"},"success":{"facts":{"herb-job":"complete"},"text":"You deliver the marked garden parcel and earn two coins.","xp":10,"resources":{"coins":2}},"failure":{"facts":{"herb-job":"open"},"text":"The delivery is delayed and earns no payment this attempt.","xp":2},"maxAttempts":2},
        {"id":"lantern-repair","label":"Complete the apprentice lantern commission","locationId":"loc:workshop","skill":"craft","dc":10,"minutes":15,"costs":{"mana":1},"requiresFacts":{"bench-job":"open"},"success":{"facts":{"bench-job":"complete"},"text":"The protected rune device passes its test and the commission pays three coins.","xp":12,"resources":{"coins":3}},"failure":{"facts":{"bench-job":"open"},"text":"The lantern remains unverified. No payment is credited.","xp":2},"maxAttempts":3},
        {"id":"bridge-test","label":"Pass the beginner bridge assessment","locationId":"loc:bridge","skill":"trail","dc":10,"minutes":15,"costs":{"stamina":2},"requiresFacts":{"grade":"bronze","bridge-job":"open"},"success":{"facts":{"bridge-job":"passed"},"text":"You complete the marked crossing assessment. The guild records the prerequisite for the marsh job. You receive guild-issued spare practice fittings for optional personal practice.","xp":15,"items":{"m14f-component":1}},"failure":{"facts":{"bridge-job":"open"},"text":"You withdraw from the exercise. It costs stamina but does not exclude you from ordinary city life.","xp":3},"maxAttempts":3},
        {"id":"marsh-encounter","label":"Resolve the reed-slime contract","locationId":"loc:marsh","skill":"combat","dc":12,"minutes":15,"costs":{"stamina":2,"mana":1},"requiresFacts":{"marsh-job":"open","bridge-job":"passed"},"success":{"facts":{"marsh-job":"complete"},"text":"You drive the fantasy reed slimes from the marked route and recover the contract token. The guild credits five coins; no permanent party is formed.","xp":25,"resources":{"coins":5}},"failure":{"facts":{"marsh-job":"open"},"text":"The encounter forces a retreat to the marked approach. No reward is credited.","xp":4,"resources":{"stamina":-1}},"maxAttempts":3,"combat":true,"allowSupport":true},
        {"id":"roof-inspect","label":"Check the roof repair sample","locationId":"loc:workshop","skill":"craft","dc":10,"minutes":15,"costs":{"stamina":1,"mana":1},"requiresFacts":{"roof-materials":"available","roof-inspection-state":"open"},"success":{"facts":{"roof-inspected":"yes","roof-inspection-state":"closed"},"text":"You verify the sample latch and materials fit the limited repair estimate.","xp":12},"failure":{"facts":{"roof-inspected":"inconclusive","roof-inspection-state":"open"},"text":"The sample needs another check. No repair is certified.","xp":2},"maxAttempts":3},
        {"id":"fund-roof","label":"Commit three coins to the limited roof repair","locationId":"loc:common","skill":"terms","dc":1,"minutes":10,"costs":{"coins":3},"requiresFacts":{"roof-fund":"open","roof-inspected":"yes"},"success":{"facts":{"roof-fund":"committed"},"text":"Your three coins are allocated to the verified limited repair plan. Marit records the contribution separately from rent. The wider lease decision remains hers.","xp":12},"failure":{"facts":{},"text":"The agreement was not recorded.","xp":0},"maxAttempts":1},
        {"id":"join-supper","label":"Pay for the voluntary common supper","locationId":"loc:kitchen","skill":"terms","dc":1,"minutes":10,"costs":{"coins":1},"requiresFacts":{"supper":"open"},"success":{"facts":{"supper":"paid"},"text":"The cook credits your meal contribution and issues one meal. Company and conversation remain voluntary.","xp":5,"items":{"meal":1}},"failure":{"facts":{},"text":"The agreement was not recorded.","xp":0},"maxAttempts":1},
        {"id":"buy-meal","label":"Buy a market meal","locationId":"loc:market","skill":"terms","dc":1,"minutes":5,"costs":{"coins":1},"requiresFacts":{},"success":{"facts":{},"text":"You purchase one ordinary meal, within inventory limits.","xp":0,"items":{"meal":1}},"failure":{"facts":{},"text":"The purchase was not recorded.","xp":0},"maxAttempts":4},
        {"id":"m14f-follow-up","label":"Review the marked bridge approach with a second practice assessment","skill":"trail","dc":11,"minutes":5,"locationId":"loc:bridge","minLevel":2,"costs":{"stamina":1},"requiresFacts":{"bridge-job":"passed"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}},
        {"id":"m14f-read-offer","label":"Read Kessa Brindle's optional cooperation notice","skill":"combat","dc":1,"minutes":1,"locationId":"loc:guild","maxAttempts":1,"success":{"facts":{"m14f-cooperation-offer":"recorded"},"text":"Kessa Brindle has left a limited standing offer to offer limited help on the posted reed-slime contract, only when present and available. It creates no obligation, party membership, or personal relationship."},"failure":{"text":"The notice was not recorded."}}
      ],
      "xpThresholds": [20,50,90,150,230],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare meal from personal provisions","minutes":5,"locationId":"loc:kitchen","ingredients":{"m14f-provisions":1},"outputs":{"meal":1}},
        {"id":"m14f-assemble-tool","label":"Assemble bronze trail assessment kit","minutes":5,"locationId":"loc:bridge","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ],
      "companions": [
        {"actorId":"npc:kessa","requiresFacts":{"m14f-cooperation-offer":"recorded"},"minTrust":25,"skillBonuses":{"combat":3}}
      ]
    },
    "routine": {"actorId":"npc:kessa","segments":[{"minuteOfDay":360,"locationId":"loc:marsh","activity":"converse"},{"minuteOfDay":420,"locationId":"loc:bridge","activity":"investigate"}]}
  },
  "legacy:ones-they-cast-aside": {
    "rpg": {
      "resources": [
        {"id":"coins","label":"Personal coins","initial":5,"max":24},
        {"id":"stamina","label":"Stamina","initial":10,"max":10},
        {"id":"resolve","label":"Ward resolve","initial":6,"max":6}
      ],
      "skills": [
        {"id":"terms","label":"Public agreements","modifier":0},
        {"id":"blade","label":"Fantasy blade and ward","modifier":3,"levelBonusEvery":2},
        {"id":"craft","label":"Practical craft","modifier":2,"levelBonusEvery":2},
        {"id":"records","label":"Evidence comparison","modifier":2,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"rest","label":"Meal and rest","initial":3,"maxQuantity":5,"minutes":15,"effects":{"stamina":5,"resolve":3}},
        {"id":"m14f-provisions","label":"Personal Hearth provisions","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Supervised practice fittings","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Balanced practice ward grip","initial":0,"maxQuantity":1,"equipment":{"slot":"tool","minLevel":1,"skillBonuses":{"blade":2}}}
      ],
      "checks": [
        {"id":"forge-work","label":"Complete the independent fitting commission","locationId":"loc:forge","skill":"craft","dc":10,"minutes":15,"costs":{"stamina":1},"requiresFacts":{"forge-job":"open"},"success":{"facts":{"forge-job":"complete"},"text":"The fitting passes the craft check and the cooperative pays three coins.","xp":12,"resources":{"coins":3}},"failure":{"facts":{"forge-job":"open"},"text":"The fitting is not verified; no payment is credited.","xp":2},"maxAttempts":3},
        {"id":"practice","label":"Complete Isara's supervised practice baseline","locationId":"loc:yard","skill":"blade","dc":10,"minutes":15,"costs":{"stamina":1},"requiresFacts":{"practice":"open"},"success":{"facts":{"practice":"passed"},"text":"You record a reliable basic practice result. It establishes readiness for the court's limited challenge, not mastery. You receive supervised practice fittings for optional personal practice.","xp":12,"items":{"m14f-component":1}},"failure":{"facts":{"practice":"open"},"text":"The exercise ends without certification. You may retry with sufficient stamina.","xp":2},"maxAttempts":3},
        {"id":"copy-receipt","label":"Obtain the permitted courier receipt","locationId":"loc:market","skill":"terms","dc":1,"minutes":10,"costs":{"resolve":1},"requiresFacts":{"courier-window":"open"},"success":{"facts":{"receipt-evidence":"verified"},"text":"The authenticated receipt identifies the reserve shipment diverted to the Emberglass concession. It supplies one independent piece of evidence.","xp":10},"failure":{"facts":{},"text":"The decision was not recorded.","xp":0},"maxAttempts":1},
        {"id":"wraith-encounter","label":"Resolve the Ashwood ward-wraith encounter","locationId":"loc:ashwood","skill":"blade","dc":12,"minutes":15,"costs":{"stamina":2,"resolve":1},"requiresFacts":{"wraith":"present"},"success":{"facts":{"wraith":"cleared"},"text":"You overcome the fictional ward-wraith and recover the relay access token. The marked approach is recorded open for the limited inspection.","xp":25,"resources":{"coins":2}},"failure":{"facts":{"wraith":"present"},"text":"The ward-wraith forces you to withdraw. The encounter costs another stamina point; no token or reward is recovered.","xp":4,"resources":{"stamina":-1}},"maxAttempts":3,"combat":true,"allowSupport":true},
        {"id":"recover-tally","label":"Recover the permitted relay tally","locationId":"loc:relay","skill":"terms","dc":1,"minutes":10,"costs":{"stamina":1},"requiresFacts":{"wraith":"cleared","tally-window":"open"},"success":{"facts":{"tally-evidence":"verified"},"text":"The protected tally verifies that the assigned evacuation team carried out its duty before the reserve was diverted. It corroborates the original assignment, not every detail of the disaster.","xp":15},"failure":{"facts":{},"text":"The decision was not recorded.","xp":0},"maxAttempts":1},
        {"id":"copy-draft","label":"Obtain the original assignment-list copy","locationId":"loc:archive","skill":"terms","dc":1,"minutes":10,"costs":{"resolve":1},"requiresFacts":{"draft-window":"open"},"success":{"facts":{"draft-evidence":"verified"},"text":"The authenticated assignment places you on evacuation duty, while the signed supply authorization belongs to the marshal's office.","xp":12},"failure":{"facts":{},"text":"The decision was not recorded.","xp":0},"maxAttempts":1},
        {"id":"expose-order","label":"Submit the corroborated records for local exclusion review","locationId":"loc:oathcourt","skill":"terms","dc":1,"minutes":10,"costs":{"resolve":1},"requiresFacts":{"hearing":"open","choice":"unselected","receipt-evidence":"verified","tally-evidence":"verified","draft-evidence":"verified"},"success":{"facts":{"choice":"expose","local-standing":"restored","marshal-review":"referred","route-resolved":"yes"},"text":"The independent court withdraws the Aegis exclusion from its local work register and refers the marshal's authenticated authorization for wider review. You have earned a concrete remedy, but the marshal's royal command is not automatically revoked.","xp":25},"failure":{"facts":{},"text":"The decision was not recorded.","xp":0},"maxAttempts":1},
        {"id":"choose-challenge","label":"Choose the limited guild challenge","locationId":"loc:oathcourt","skill":"terms","dc":1,"minutes":10,"costs":{},"requiresFacts":{"hearing":"open","choice":"unselected","practice":"passed"},"success":{"facts":{"choice":"challenge"},"text":"You choose the supervised guild challenge. Korr represents the order's practice standing; this is not a fight to the death or a verdict of guilt.","xp":5},"failure":{"facts":{},"text":"The decision was not recorded.","xp":0},"maxAttempts":1},
        {"id":"oath-duel","label":"Compete in the supervised oath-court challenge","locationId":"loc:yard","skill":"blade","dc":13,"minutes":15,"costs":{"stamina":2,"resolve":1},"requiresFacts":{"choice":"challenge","challenge-window":"open"},"success":{"facts":{"duel-result":"won","local-standing":"practice-restored","route-resolved":"yes","challenge-resolved":"yes"},"text":"You defeat Korr in the bounded fantasy practice bout and he acknowledges the recorded result. The court restores limited local practice standing. The underlying report remains disputed.","xp":25},"failure":{"facts":{"duel-result":"lost","route-resolved":"yes","challenge-resolved":"yes"},"text":"Korr wins the supervised bout. The court records the result without further exclusion; the wider dispute remains open. You may pursue independent work.","xp":5,"resources":{"stamina":-1}},"maxAttempts":1,"combat":true},
        {"id":"leave-feud","label":"Choose a future outside the order's feud","locationId":"loc:oathcourt","skill":"terms","dc":1,"minutes":10,"costs":{},"requiresFacts":{"hearing":"open","choice":"unselected"},"success":{"facts":{"choice":"independent","route-resolved":"yes"},"text":"You record no challenge or accusation in this session and keep the right to independent work. No one has been forgiven or absolved merely because you decline this route.","xp":8},"failure":{"facts":{},"text":"The decision was not recorded.","xp":0},"maxAttempts":1},
        {"id":"free-company","label":"Register a provisional independent free company","locationId":"loc:oathcourt","skill":"terms","dc":1,"minutes":10,"costs":{"coins":3},"requiresFacts":{"charter-window":"open"},"success":{"facts":{"company":"registered"},"text":"The registry records your provisional free-company charter. It allows independent job applications but assigns no members or property beyond the recorded agreement.","xp":16},"failure":{"facts":{},"text":"The decision was not recorded.","xp":0},"maxAttempts":1},
        {"id":"buy-rest","label":"Buy a meal and rest at the Hearth","locationId":"loc:hearth","skill":"terms","dc":1,"minutes":5,"costs":{"coins":1},"requiresFacts":{},"success":{"facts":{},"text":"You purchase one ordinary meal and rest allowance, subject to capacity.","xp":0,"items":{"rest":1}},"failure":{"facts":{},"text":"The purchase was not recorded.","xp":0},"maxAttempts":4},
        {"id":"m14f-follow-up","label":"Perform a separate controlled practice drill","skill":"blade","dc":11,"minutes":5,"locationId":"loc:yard","minLevel":2,"costs":{"stamina":1},"requiresFacts":{"practice":"passed"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}},
        {"id":"m14f-read-offer","label":"Read Nyra Ashfang's optional cooperation notice","skill":"blade","dc":1,"minutes":1,"locationId":"loc:gate","maxAttempts":1,"success":{"facts":{"m14f-cooperation-offer":"recorded"},"text":"Nyra Ashfang has left a limited standing offer to offer limited assistance on the marked Ashwood route, only when present and available. It creates no obligation, party membership, or personal relationship."},"failure":{"text":"The notice was not recorded."}}
      ],
      "xpThresholds": [20,50,90,150,230],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare meal and rest from personal provisions","minutes":5,"locationId":"loc:hearth","ingredients":{"m14f-provisions":1},"outputs":{"rest":1}},
        {"id":"m14f-assemble-tool","label":"Assemble balanced practice ward grip","minutes":5,"locationId":"loc:yard","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ],
      "companions": [
        {"actorId":"npc:nyra","requiresFacts":{"m14f-cooperation-offer":"recorded"},"minTrust":25,"skillBonuses":{"blade":3}}
      ]
    },
    "routine": {"actorId":"npc:nyra","segments":[{"minuteOfDay":120,"locationId":"loc:ashwood","activity":"converse"},{"minuteOfDay":180,"locationId":"loc:gate","activity":"investigate"}]}
  },
  "legacy:only-human-beyond-border": {
    "rpg": {
      "resources": [
        {"id":"tokens","label":"Trade tokens","initial":3,"max":20},
        {"id":"stamina","label":"Travel stamina","initial":10,"max":10},
        {"id":"focus","label":"Waystone focus","initial":7,"max":7}
      ],
      "skills": [
        {"id":"terms","label":"Guest agreements","modifier":0},
        {"id":"trade","label":"Trade and language","modifier":2,"levelBonusEvery":2},
        {"id":"craft","label":"Practical waystone craft","modifier":2,"levelBonusEvery":2},
        {"id":"trail","label":"Fantasy route assessment","modifier":3,"levelBonusEvery":2},
        {"id":"records","label":"Historical comparison","modifier":2,"levelBonusEvery":2}
      ],
      "items": [
        {"id":"rest","label":"Meal and quiet rest","initial":3,"maxQuantity":5,"minutes":15,"effects":{"stamina":5,"focus":4}},
        {"id":"m14f-provisions","label":"Guesthouse provision pack","initial":1,"maxQuantity":3,"material":true},
        {"id":"m14f-component","label":"Authorized waystone sample fittings","initial":0,"maxQuantity":2,"material":true},
        {"id":"m14f-tool","label":"Apprentice lens alignment jig","initial":0,"maxQuantity":1,"equipment":{"slot":"tool","minLevel":1,"skillBonuses":{"craft":2}}}
      ],
      "checks": [
        {"id":"register-guest","label":"Register neutral guest status","locationId":"loc:gate","skill":"terms","dc":1,"minutes":10,"costs":{},"requiresFacts":{"guest-window":"open","status":"visitor"},"success":{"facts":{"status":"guest","guest-registered":"yes"},"text":"The desk records your neutral guest status and lends a limited trade-language charm. It covers ordinary practical meaning, not perfect translation or authority.","xp":5},"failure":{"facts":{},"text":"The agreement was not recorded.","xp":0},"maxAttempts":1},
        {"id":"market-work","label":"Complete the posted route-listing commission","locationId":"loc:market","skill":"trade","dc":9,"minutes":15,"costs":{"focus":1},"requiresFacts":{"market-job":"open","guest-registered":"yes"},"success":{"facts":{"market-job":"complete","local-contribution":"verified"},"text":"You complete the ordinary route list with the posted translation aid. Two trade tokens are credited, and the guild records a local contribution.","xp":12,"resources":{"tokens":2}},"failure":{"facts":{"market-job":"open"},"text":"The list needs clarification. No payment is credited this attempt.","xp":2},"maxAttempts":3},
        {"id":"lens-assess","label":"Complete the protected waystone-lens assessment","locationId":"loc:workshop","skill":"craft","dc":10,"minutes":15,"costs":{"focus":1},"requiresFacts":{"lens-window":"open","lens-assessment-state":"open"},"success":{"facts":{"lens-status":"verified","local-contribution":"verified","lens-assessment-state":"closed"},"text":"The apprentice lens passes the protected test, supplying one independent prerequisite for the old gate comparison. You receive authorized waystone sample fittings for optional personal practice.","xp":15,"items":{"m14f-component":1}},"failure":{"facts":{"lens-status":"inconclusive","lens-assessment-state":"open"},"text":"The lens reading remains uncertain. The test cost is recorded.","xp":2},"maxAttempts":3},
        {"id":"glasswing","label":"Resolve the optional glasswing encounter","locationId":"loc:clearing","skill":"trail","dc":11,"minutes":15,"costs":{"stamina":2,"focus":1},"requiresFacts":{"clearing":"crowded"},"success":{"facts":{"clearing":"cleared","local-contribution":"verified"},"text":"You resolve the bounded fantasy encounter and recover the marked route token. The local guild credits three trade tokens. No distant passage has opened.","xp":20,"resources":{"tokens":3}},"failure":{"facts":{"clearing":"crowded"},"text":"The glasswings force a withdrawal to the return marker. No reward is recovered and one extra stamina point is spent.","xp":3,"resources":{"stamina":-1}},"maxAttempts":3,"combat":true,"allowSupport":true},
        {"id":"copy-inscription","label":"Record the permitted grove inscription","locationId":"loc:grove","skill":"terms","dc":1,"minutes":10,"costs":{"focus":1},"requiresFacts":{"grove-window":"open"},"success":{"facts":{"grove-evidence":"verified"},"text":"You copy the dated public inscription, which records a shared waystone shelter before the present boundary. Its existence does not determine modern sovereignty.","xp":10},"failure":{"facts":{},"text":"The agreement was not recorded.","xp":0},"maxAttempts":1},
        {"id":"copy-truce","label":"Obtain the permitted shared-route record","locationId":"loc:archive","skill":"terms","dc":1,"minutes":10,"costs":{"focus":1},"requiresFacts":{"truce-window":"open"},"success":{"facts":{"truce-evidence":"verified"},"text":"The authorized record confirms a historical shared route and separate shelter rights. No current human-side route is certified.","xp":10},"failure":{"facts":{},"text":"The agreement was not recorded.","xp":0},"maxAttempts":1},
        {"id":"settle","label":"Register a limited independent resident stay","locationId":"loc:council","skill":"terms","dc":1,"minutes":10,"costs":{"tokens":2},"requiresFacts":{"status":"guest","local-contribution":"verified","residence-window":"open","settlement-choice":"unfiled"},"success":{"facts":{"status":"resident","settlement-choice":"resident","settlement-recorded":"yes"},"text":"The council records your limited independent resident stay. You may live and seek ordinary work here under the same posted terms. You receive no noble rank, ownership or spouse.","xp":18},"failure":{"facts":{},"text":"The agreement was not recorded.","xp":0},"maxAttempts":1},
        {"id":"travel-permit","label":"Choose a seasonal district travel arrangement","locationId":"loc:council","skill":"terms","dc":1,"minutes":10,"costs":{"tokens":1},"requiresFacts":{"status":"guest","local-contribution":"verified","residence-window":"open","settlement-choice":"unfiled"},"success":{"facts":{"status":"seasonal-guest","settlement-choice":"travel","settlement-recorded":"yes"},"text":"Your seasonal district-travel arrangement is recorded. You keep independent guest status and owe no political loyalty. The sealed external routes remain closed.","xp":15},"failure":{"facts":{},"text":"The agreement was not recorded.","xp":0},"maxAttempts":1},
        {"id":"gate-compare","label":"Compare the local old-gate resonance","locationId":"loc:old-gate","skill":"records","dc":11,"minutes":15,"costs":{"focus":1},"requiresFacts":{"gate-window":"open","lens-status":"verified","grove-evidence":"verified","truce-evidence":"verified","gate-assessment-state":"open"},"success":{"facts":{"gate-result":"verified","gate-assessment-state":"closed"},"text":"The console confirms a correspondence between the lens reading and the historical shared-route marks. It provides a clue to your arrival but no usable return route.","xp":22},"failure":{"facts":{"gate-result":"inconclusive","gate-assessment-state":"open"},"text":"The local comparison remains inconclusive. The crossing does not open.","xp":3},"maxAttempts":3},
        {"id":"support-market","label":"Record support for a nonexclusive trade compact","locationId":"loc:council","skill":"terms","dc":1,"minutes":10,"costs":{},"requiresFacts":{"trade-window":"open","trade-choice":"unfiled"},"success":{"facts":{"trade-choice":"nonexclusive","trade-recorded":"yes"},"text":"Your nonbinding preference for an independent market compact enters the council record. No treaty, house allegiance or personal debt follows.","xp":8},"failure":{"facts":{},"text":"The agreement was not recorded.","xp":0},"maxAttempts":1},
        {"id":"defer-trade","label":"Defer the trade preference","locationId":"loc:council","skill":"terms","dc":1,"minutes":10,"costs":{},"requiresFacts":{"trade-window":"open","trade-choice":"unfiled"},"success":{"facts":{"trade-choice":"deferred","trade-recorded":"yes"},"text":"You record that you are not endorsing a trade proposal in this session. Ordinary guest and work rights remain separate.","xp":3},"failure":{"facts":{},"text":"The agreement was not recorded.","xp":0},"maxAttempts":1},
        {"id":"buy-rest","label":"Buy an ordinary guesthouse meal and rest","locationId":"loc:guesthouse","skill":"terms","dc":1,"minutes":5,"costs":{"tokens":1},"requiresFacts":{},"success":{"facts":{},"text":"You purchase one ordinary meal and rest allowance within inventory capacity.","xp":0,"items":{"rest":1}},"failure":{"facts":{},"text":"The purchase was not recorded.","xp":0},"maxAttempts":4},
        {"id":"m14f-follow-up","label":"Compare a noncritical sample against the verified apprentice lens","skill":"craft","dc":11,"minutes":5,"locationId":"loc:workshop","minLevel":2,"costs":{"focus":1},"requiresFacts":{"lens-status":"verified"},"maxAttempts":1,"success":{"items":{"m14f-provisions":1},"xp":10,"text":"The limited follow-up meets its stated practice criteria. One personal provision pack is issued for the completed exercise; no broader certification follows."},"failure":{"xp":2,"text":"The follow-up is inconclusive. You retain the recorded correction; no further qualification or supply reward is established."}},
        {"id":"m14f-read-offer","label":"Read Kaida Flintmane's optional cooperation notice","skill":"trail","dc":1,"minutes":1,"locationId":"loc:market","maxAttempts":1,"success":{"facts":{"m14f-cooperation-offer":"recorded"},"text":"Kaida Flintmane has left a limited standing offer to offer limited help with the optional glasswing route assessment, only when present and available. It creates no obligation, party membership, or personal relationship."},"failure":{"text":"The notice was not recorded."}}
      ],
      "xpThresholds": [20,50,90,150,230],
      "recipes": [
        {"id":"m14f-prepare-provisions","label":"Prepare meal and quiet rest from personal provisions","minutes":5,"locationId":"loc:guesthouse","ingredients":{"m14f-provisions":1},"outputs":{"rest":1}},
        {"id":"m14f-assemble-tool","label":"Assemble apprentice lens alignment jig","minutes":5,"locationId":"loc:workshop","ingredients":{"m14f-component":1},"outputs":{"m14f-tool":1}}
      ],
      "companions": [
        {"actorId":"npc:kaida","requiresFacts":{"m14f-cooperation-offer":"recorded"},"minTrust":25,"skillBonuses":{"trail":3}}
      ]
    },
    "routine": {"actorId":"npc:kaida","segments":[{"minuteOfDay":360,"locationId":"loc:clearing","activity":"converse"},{"minuteOfDay":420,"locationId":"loc:canal","activity":"investigate"}]}
  }
}
''';
