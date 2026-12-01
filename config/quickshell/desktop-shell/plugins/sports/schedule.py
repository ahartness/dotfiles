#!/usr/bin/env python3
"""Fetch public schedules, retaining each feed independently when offline."""
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone, timedelta
import fcntl
import json
import os
from pathlib import Path
import tempfile
import urllib.request

FEEDS = {
    'Bears': 'https://site.api.espn.com/apis/site/v2/sports/football/nfl/teams/chi/schedule',
    'Cubs': 'https://site.api.espn.com/apis/site/v2/sports/baseball/mlb/teams/chc/schedule',
    'Blackhawks': 'https://site.api.espn.com/apis/site/v2/sports/hockey/nhl/teams/chi/schedule',
    'Formula 1': 'https://api.jolpi.ca/ergast/f1/current.json',
}
LEAGUES = {'Bears': 'NFL', 'Cubs': 'MLB', 'Blackhawks': 'NHL'}
CACHE = Path(os.environ.get('XDG_CACHE_HOME', str(Path.home() / '.cache'))) / 'dotfiles-quickshell/sports.json'


def fetch(url):
    request = urllib.request.Request(url, headers={'User-Agent': 'dotfiles-quickshell-sports/1.0'})
    with urllib.request.urlopen(request, timeout=12) as response:
        return json.load(response)


def instant(value):
    return datetime.fromisoformat(value.replace('Z', '+00:00'))


def team_events(data):
    result = []
    for event in data['events']:
        comp = event['competitions'][0]
        status = comp.get('status', {}).get('type', {})
        if status.get('completed') or status.get('name') in ('STATUS_CANCELED', 'STATUS_POSTPONED'):
            continue
        result.append(dict(title=event['shortName'], date=event['date'],
                           timed=event.get('timeValid', comp.get('timeValid', True)),
                           live=status.get('state') == 'in'))
    return result


def race_events(data):
    return [dict(title=r['raceName'], date=r['date'] + 'T' + r.get('time', '00:00:00Z'),
                 timed=bool(r.get('time')), live=False)
            for r in data['MRData']['RaceTable']['Races']]


def upcoming(events, now):
    return sorted((e for e in events if
                   (e['live'] and instant(e['date']) > now - timedelta(hours=12)) or
                   (instant(e['date']) >= now if e['timed'] else instant(e['date']).date() >= now.date())),
                  key=lambda e: e['date'])


def load_feed(name, previous, now):
    if now.timestamp() - previous.get('checked', 0) < 900:
        return previous
    try:
        data = fetch(FEEDS[name])
        events = race_events(data) if name == 'Formula 1' else team_events(data)
        if not upcoming(events, now):
            # Published next-season schedules may already be available in the offseason.
            if name == 'Formula 1':
                year = int(data['MRData']['RaceTable']['season']) + 1
                url = f'https://api.jolpi.ca/ergast/f1/{year}.json'
            else:
                year = int(data['season']['year']) + 1
                url = FEEDS[name] + f'?season={year}'
            following = fetch(url)
            events += race_events(following) if name == 'Formula 1' else team_events(following)
        return dict(events=events, checked=now.timestamp(), updated=now.timestamp(), error=False)
    except (OSError, ValueError, KeyError, IndexError, TypeError):
        return dict(previous, checked=now.timestamp(), error=True)


def live_scores(previous, now):
    if now.timestamp() - previous.get('checked', 0) < 55:
        return previous
    def read(name):
        url = (FEEDS[name].split('/teams/')[0] + '/scoreboard') if name != 'Formula 1' else 'https://site.api.espn.com/apis/site/v2/sports/racing/f1/scoreboard'
        labels = []
        try:
            for event in fetch(url)['events']:
                for comp in event.get('competitions', []):
                    status = comp.get('status', event.get('status', {})).get('type', {})
                    if status.get('state') != 'in' or status.get('completed'):
                        continue
                    if name == 'Formula 1':
                        if comp.get('type', {}).get('abbreviation', '').lower() in ('race', 'r', 'sprint', 'sr'):
                            labels.append('F1 LIVE')
                        continue
                    competitors = comp.get('competitors', [])
                    team_name = 'Chicago ' + name
                    if not any(c.get('team', {}).get('displayName') == team_name for c in competitors):
                        continue
                    def score(c):
                        value = c.get('score')
                        if isinstance(value, dict):
                            value = value.get('displayValue', value.get('value'))
                        return str(value) if value is not None else '–'
                    competitors = sorted(competitors, key=lambda c: c.get('homeAway') != 'away')
                    labels.append(LEAGUES[name] + ' · ' + ' '.join(c['team']['abbreviation'] + ' ' + score(c) for c in competitors))
            return {'labels': labels, 'error': False}
        except (OSError, ValueError, KeyError, TypeError):
            # Do not advertise a cached score as a currently live game.
            return {'labels': [], 'error': True}
    with ThreadPoolExecutor(max_workers=4) as pool:
        results = list(pool.map(read, FEEDS))
    return {'checked': now.timestamp(), 'labels': [label for r in results for label in r['labels']],
            'error': any(r['error'] for r in results)}


def presentation(feeds, now):
    groups, candidates = [], []
    for name in FEEDS:
        feed = feeds[name]
        events = upcoming(feed.get('events', []), now)[:3]
        rows = []
        for event in events:
            date = instant(event['date'])
            when = date.astimezone().strftime('%a %b %-d · %-I:%M %p %Z') if event['timed'] else date.strftime('%a %b %-d') + ' · Time TBD'
            if event['live']:
                when = 'LIVE · ' + when
            rows.append(dict(title=event['title'], when=when))
            if event['timed']:
                candidates.append((date, name, event))
        stale = feed.get('error', False)
        updated = feed.get('updated')
        note = ('Cached · updated ' + datetime.fromtimestamp(updated).astimezone().strftime('%b %-d %-I:%M %p %Z')) if stale and updated else ('Schedule unavailable' if stale else '')
        groups.append(dict(name=name, events=rows, note=note or ('' if rows else 'No upcoming events published')))
    live = feeds.get('_live', {})
    return dict(label=' · '.join(live.get('labels', [])), groups=groups,
                liveError=live.get('error', False))


def main():
    CACHE.parent.mkdir(parents=True, exist_ok=True)
    with CACHE.with_suffix('.lock').open('w') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        try:
            previous = json.loads(CACHE.read_text())
            if not isinstance(previous, dict):
                previous = {}
        except (OSError, ValueError):
            previous = {}
        now = datetime.now(timezone.utc)
        with ThreadPoolExecutor(max_workers=4) as pool:
            results = pool.map(lambda name: load_feed(name, previous.get(name, {}), now), FEEDS)
            feeds = dict(zip(FEEDS, results))
        feeds['_live'] = live_scores(previous.get('_live', {}), now)
        fd, path = tempfile.mkstemp(dir=CACHE.parent, prefix='.sports-')
        try:
            with os.fdopen(fd, 'w') as stream:
                json.dump(feeds, stream)
            os.replace(path, CACHE)
        finally:
            if os.path.exists(path):
                os.unlink(path)
    print(json.dumps(presentation(feeds, now)))


if __name__ == '__main__':
    main()
