import unittest
from datetime import datetime, timezone
from unittest.mock import patch
import schedule


class ScheduleTests(unittest.TestCase):
    def setUp(self):
        self.now = datetime(2026, 12, 1, 12, tzinfo=timezone.utc)

    def test_completed_and_postponed_are_excluded(self):
        events = []
        for status in ({'completed': True}, {'name': 'STATUS_POSTPONED'}, {'state': 'pre'}):
            events.append({'shortName': 'CHI @ TEST', 'date': '2026-12-02T18:00Z',
                           'competitions': [{'status': {'type': status}}]})
        self.assertEqual(len(schedule.team_events({'events': events})), 1)

    def test_tbd_and_past_events(self):
        events = [dict(title='TBD', date='2026-12-01T00:00Z', timed=False, live=False),
                  dict(title='Past', date='2026-11-30T12:00Z', timed=True, live=False)]
        upcoming = schedule.upcoming(events, self.now)
        self.assertEqual([e['title'] for e in upcoming], ['TBD'])
        feeds = {name: {'events': upcoming} for name in schedule.FEEDS}
        result = schedule.presentation(feeds, self.now)
        self.assertIn('Time TBD', result['groups'][0]['events'][0]['when'])
        self.assertEqual(result['label'], '')

    def test_offline_retains_cache(self):
        previous = {'events': [{'title': 'Cached'}], 'updated': 123}
        with patch.object(schedule, 'fetch', side_effect=OSError):
            result = schedule.load_feed('Bears', previous, self.now)
        self.assertTrue(result['error'])
        self.assertEqual(result['events'], previous['events'])
        self.assertEqual(result['updated'], 123)

    def test_f1_offseason_tries_next_season(self):
        empty = {'MRData': {'RaceTable': {'season': '2026', 'Races': []}}}
        next_year = {'MRData': {'RaceTable': {'season': '2027', 'Races': [
            {'raceName': 'Test Grand Prix', 'date': '2027-03-01', 'time': '12:00:00Z'}]}}}
        with patch.object(schedule, 'fetch', side_effect=[empty, next_year]) as fetch:
            result = schedule.load_feed('Formula 1', {}, self.now)
        self.assertIn('/2027.json', fetch.call_args.args[0])
        self.assertEqual(result['events'][0]['title'], 'Test Grand Prix')

    def test_live_score_zero_and_final(self):
        comp = {'status': {'type': {'state': 'in', 'completed': False}},
                'competitors': [
                    {'homeAway': 'home', 'team': {'displayName': 'Chicago Bears', 'abbreviation': 'CHI'}, 'score': '0'},
                    {'homeAway': 'away', 'team': {'displayName': 'Detroit Lions', 'abbreviation': 'DET'}, 'score': {'displayValue': '7'}}]}
        with patch.object(schedule, 'fetch', return_value={'events': [{'competitions': [comp]}]}):
            result = schedule.live_scores({}, self.now)
            self.assertEqual(result['labels'], ['NFL · DET 7 CHI 0'])
            comp['status']['type']['completed'] = True
            self.assertEqual(schedule.live_scores({}, self.now)['labels'], [])

    def test_failed_live_feed_does_not_show_stale_score(self):
        with patch.object(schedule, 'fetch', side_effect=OSError):
            result = schedule.live_scores({'labels': ['DET 7 CHI 0']}, self.now)
        self.assertEqual(result['labels'], [])
        self.assertTrue(result['error'])

    def test_f1_race_only(self):
        comp = {'status': {'type': {'state': 'in'}}, 'type': {'abbreviation': 'Race'}}
        with patch.object(schedule, 'fetch', return_value={'events': [{'competitions': [comp]}]}):
            self.assertEqual(schedule.live_scores({}, self.now)['labels'], ['F1 LIVE'])
            comp['type']['abbreviation'] = 'FP1'
            self.assertEqual(schedule.live_scores({}, self.now)['labels'], [])


if __name__ == '__main__':
    unittest.main()
