"""Keep the normal-mode coverage ledger in sync with the packaged Lua dataset."""
import json
from pathlib import Path
import shutil
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]


class ForeverCoverageTests(unittest.TestCase):
    def test_all_enabled_encounters_have_current_build_identity_and_tips(self):
        lua = shutil.which('lua5.1') or shutil.which('luajit')
        assert lua is not None, "Lua 5.1 or LuaJIT is required"
        report = json.loads((ROOT / 'Forever/Coverage.json').read_text())
        evidence = json.loads((ROOT / report['current_build_evidence']).read_text())
        self.assertTrue(report['current_build_ids_reverified'])
        self.assertEqual(evidence['build'], report['current_client_build_observed'])
        self.assertFalse(evidence['complete_tables'])
        hotfixes = evidence['local_hotfixes']
        if hotfixes.get('build_matched_cache', True):
            self.assertEqual(hotfixes['row_changes'], 0)
        else:
            # No cache written by this build: the overlay is unqualified, not clean.
            self.assertIsNone(hotfixes['row_changes'])
            self.assertNotEqual(hotfixes['cross_build_cache']['cache_build'], evidence['build'])
            self.assertEqual(hotfixes['cross_build_cache']['dungeon_encounter_records_differing_from_71427_rows'], [])
            self.assertIn('without a build-matched hotfix cache', report['candidate_status'])
        verified = {row['instanceID']: row for row in evidence['maps']}
        units = evidence['units']
        self.assertEqual(len(units), len({row['name'] for row in units}))
        self.assertEqual({row['instanceID'] for row in units}, set(verified))
        source = '''
local ns = {}
assert(loadfile('Forever/DungeonData.lua'))('KwikTip_Forever', ns)
for _, d in ipairs(ns.DUNGEONS) do
    assert(d.overview and #d.overview > 20, 'Missing preparation: '..d.name)
    assert(d.type == 'dungeon' or d.type == 'raid', 'Unknown type: '..d.name)
    assert(#d.difficultyIDs == 1, 'One difficulty only: '..d.name)
    assert((d.type == 'dungeon') == (d.difficultyIDs[1] == 1), 'Dungeons are Normal only, raids never Normal: '..d.name)
    for _, boss in ipairs(d.bosses) do
        assert(boss.tip and #boss.tip > 15, 'Missing tip: '..boss.name)
        print(d.type .. '\\t' .. d.instanceID .. '\\t' .. d.difficultyIDs[1] .. '\\t' .. boss.encounterID .. '\\t' .. boss.name)
    end
end
'''
        actual, raids = {}, {}
        for line in subprocess.check_output([lua, '-e', source], cwd=ROOT, text=True).splitlines():
            kind, map_id, difficulty, encounter_id, name = line.split('\t', 4)
            target = actual if kind == 'dungeon' else raids
            target.setdefault(int(map_id), []).append((int(encounter_id), name, int(difficulty)))
        self.assertEqual(set(actual), set(verified))
        self.check_raids(report, evidence, raids, verified)
        actual = {map_id: [(e, n) for e, n, _ in rows] for map_id, rows in actual.items()}
        declared = {row['instanceID']: row for row in report['included_dungeons']}
        self.assertEqual(set(declared), set(verified))
        self.assertEqual(len(declared), len(report['included_dungeons']))
        known_global = set()
        for map_id, encounters in actual.items():
            with self.subTest(instance=map_id):
                self.assertEqual(verified[map_id]['type'], 1)
                self.assertEqual(verified[map_id]['difficultyID'], 1)
                static = {row['encounterID']: row for row in verified[map_id]['encounters']}
                ids = [encounter_id for encounter_id, _ in encounters]
                self.assertEqual(ids, declared[map_id]['encounterIDs'])
                self.assertEqual(len(ids), len(set(ids)))
                self.assertFalse(set(ids) & known_global)
                known_global.update(ids)
                exclusions = {x.get('encounterID') for x in declared[map_id].get('excluded_encounters', [])}
                self.assertFalse(set(ids) & exclusions)
                self.assertLessEqual(set(static) - set(ids), exclusions,
                                     'Every omitted readable Normal-compatible event needs an explicit disposition')
                for encounter_id, name in encounters:
                    self.assertEqual(name, static[encounter_id]['name'])
                    self.assertIn(static[encounter_id]['tableDifficultyID'], (0, 1))

    def check_raids(self, report, evidence, raids, verified_dungeons):
        """Raid rows sit in an unreadable table section. A raid encounter is admitted when
        the saved log shows the client sending that exact start event, or when the pinned
        published records identify it. The ledger says which, encounter by encounter."""
        declared = {row['instanceID']: row for row in report.get('included_raids', [])}
        self.assertEqual(set(raids), set(declared))
        self.assertEqual(len(declared), len(report.get('included_raids', [])))
        self.assertFalse(set(raids) & set(verified_dungeons))
        self.assertFalse(set(raids) & {row['instanceID'] for row in report['included_dungeons']})
        readable_raid_maps = {row['instanceID'] for row in evidence['comparison']['added_maps'] if row['type'] == 2}
        dungeon_ids = {i for row in report['included_dungeons'] for i in row['encounterIDs']}
        published = json.loads((ROOT / report['raid_published_evidence']).read_text())
        self.assertEqual(published['evidence_class'], 'published encounter records')
        self.assertFalse(published['client_tested'])
        for source in published['sources'].values():
            # A published source is pinned to a commit; a repository source names its file.
            if 'commit' in source:
                self.assertRegex(source['commit'], r'^[0-9a-f]{40}$')
                self.assertIn(source['commit'], source['url'])
            else:
                self.assertTrue((ROOT / source['path']).is_file())
        published_raids = {row['instanceID']: row for row in published['raids']}
        raid_ids_global = set()
        for map_id, encounters in raids.items():
            with self.subTest(raid=map_id):
                row = declared[map_id]
                self.assertIn(map_id, readable_raid_maps, 'The readable Map row must say this instance is a raid')
                difficulty = {d for _, _, d in encounters}
                self.assertEqual(len(difficulty), 1)
                raid_difficulty = next(iter(difficulty))
                self.assertEqual([raid_difficulty], row['difficultyIDs'])
                ids = [e for e, _, _ in encounters]
                self.assertEqual(ids, row['encounterIDs'])
                self.assertEqual(len(ids), len(set(ids)))
                self.assertFalse(set(ids) & dungeon_ids)
                self.assertFalse(set(ids) & raid_ids_global)
                raid_ids_global.update(ids)
                # Every registered encounter is in exactly one evidence class.
                observed_ids, published_ids = row['observed_encounterIDs'], row['published_encounterIDs']
                self.assertEqual(ids, observed_ids + published_ids)
                self.assertEqual(row['evidence_class'], {
                    (True, False): 'observed encounter starts',
                    (False, True): 'published encounter records',
                    (True, True): 'observed encounter starts and published encounter records',
                }[(bool(observed_ids), bool(published_ids))])
                names = {e: n for e, n, _ in encounters}
                log = json.loads((ROOT / report['live_events_evidence']).read_text())
                observed = {(e['instanceID'], e['difficultyID'], e['encounterID']): e
                            for e in log['events'] + log['observed_unregistered']}
                for encounter_id in observed_ids:
                    seen = observed.get((map_id, raid_difficulty, encounter_id))
                    self.assertIsNotNone(seen, f'{names[encounter_id]} was never observed on this raid and difficulty')
                    self.assertEqual(seen['encounterName'], names[encounter_id])
                    self.assertGreaterEqual(seen['starts'], 1)
                record = published_raids.get(map_id, {'encounters': []})
                records = {e['encounterID']: e for e in record['encounters']}
                single_source = []
                for encounter_id in published_ids:
                    self.assertEqual(row['published_evidence'], report['raid_published_evidence'])
                    entry = records.get(encounter_id)
                    self.assertIsNotNone(entry, f'{names[encounter_id]} has neither an observed start nor a published record')
                    self.assertEqual(entry['name'], names[encounter_id])
                    self.assertTrue(entry['sources'])
                    self.assertLessEqual(set(entry['sources']), set(published['sources']))
                    self.assertIsNone(observed.get((map_id, raid_difficulty, encounter_id)),
                                      'An observed event belongs in observed_encounterIDs')
                    if len(entry['sources']) < 2:
                        single_source.append(encounter_id)
                self.assertEqual(row['single_source_encounterIDs'], single_source,
                                 'An ID with one published source must be declared in the ledger')
                if published_ids:
                    # The difficulty is either the one observed here or sourced twice.
                    self.assertEqual(record['difficultyID'], raid_difficulty)
                    self.assertLessEqual(set(record['difficulty_sources']), set(published['sources']))
                    if not observed_ids:
                        self.assertGreaterEqual(len(record['difficulty_sources']), 2)
                excluded = {x['encounterID'] for x in row.get('excluded_encounters', [])}
                self.assertFalse(set(ids) & excluded)
                cache_only = {x['encounterID'] for x in evidence['local_hotfixes']['cross_build_cache']
                              ['dungeon_encounter_records_absent_from_readable_rows'] if x['instanceID'] == map_id}
                self.assertLessEqual(cache_only - set(ids), excluded,
                                     'Every cache-only raid encounter left out needs an explicit disposition')
        # A raid the published records name but the package leaves out needs a recorded reason.
        for row in published.get('not_admitted', []):
            self.assertNotIn(row['instanceID'], raids)
            self.assertTrue(row['reason'])
            self.assertLessEqual(set(row['sources']), set(published['sources']))


if __name__ == '__main__':
    unittest.main()
