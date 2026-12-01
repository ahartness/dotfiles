#!/usr/bin/env python3
"""Interactive bar layout editor, launched from Settings → Bar Widgets."""
import copy
import curses
import json
import os
from pathlib import Path
import subprocess
import tempfile
import time

SECTIONS = ['left', 'centerBegin', 'center', 'centerEnd', 'right', 'tray']
DATA = Path(os.environ.get('XDG_DATA_HOME', str(Path.home() / '.local/share'))) / 'dotfiles-quickshell'


def ipc(method):
    result = subprocess.run(['quickshell', '-c', 'desktop-shell', 'ipc', 'call', 'shell', method],
                            check=True, capture_output=True, text=True, timeout=10)
    return result.stdout.strip()


def entry_id(entry):
    return entry if isinstance(entry, str) else entry['id']


def rows_for(config, plugins):
    names = {p['id']: p['name'] for p in plugins if 'bar-widget' in p['kinds']}
    rows = []
    for section in SECTIONS:
        for entry in config['bar']['layout'].get(section, []):
            ident = entry_id(entry)
            rows.append(dict(entry=copy.deepcopy(entry), name=names.get(ident, ident), section=section, enabled=True))
    present = {entry_id(row['entry']) for row in rows}
    for ident, name in sorted(names.items(), key=lambda pair: pair[1].lower()):
        if ident not in present:
            rows.append(dict(entry={'id': ident}, name=name, section='right', enabled=False))
    return rows


def updated(config, rows):
    result = copy.deepcopy(config)
    result['bar']['layout'] = {section: [r['entry'] for r in rows if r['enabled'] and r['section'] == section] for section in SECTIONS}
    enabled = {entry_id(r['entry']) for r in rows if r['enabled']}
    result['disabledPlugins'] = [ident for ident in result.get('disabledPlugins', []) if ident not in enabled]
    return result


def save(original, rows):
    # Do not overwrite a concurrent drag or another shell settings change.
    if json.loads(ipc('listShellConfig')) != original:
        raise RuntimeError('The bar changed while this editor was open. Reopen it and try again.')
    DATA.mkdir(parents=True, exist_ok=True)
    target = DATA / 'shell.json'
    if target.exists():
        target.with_name(f'shell.json.backup-{time.time_ns()}').write_bytes(target.read_bytes())
    fd, temporary = tempfile.mkstemp(prefix='.shell-', suffix='.json', dir=DATA)
    try:
        with os.fdopen(fd, 'w') as stream:
            json.dump(updated(original, rows), stream, indent=2)
            stream.write('\n')
        os.replace(temporary, target)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)
    ipc('reloadConfig')


def editor(screen, original, rows):
    curses.curs_set(0)
    selected = 0
    status = 'Some bundled widgets require additional desktop services.'
    while True:
        screen.erase()
        height, width = screen.getmaxyx()
        def line(y, text, attr=0):
            if 0 <= y < height - 1 and width > 1:
                screen.addnstr(y, 0, text, width - 1, attr)
        line(0, 'Bar Widgets', curses.A_BOLD)
        line(1, '↑/↓ select   Space enable/disable   ←/→ section   +/- reorder')
        line(2, 'Enter save and close   Esc cancel   • Drag widgets on the bar for fine placement')
        count = max(1, height - 7)
        start = max(0, min(selected - count // 2, len(rows) - count))
        for i in range(start, min(len(rows), start + count)):
            row = rows[i]
            label = f"[{'x' if row['enabled'] else ' '}] {row['name']:<28} {row['section']}"
            line(4 + i - start, label, curses.A_REVERSE if i == selected else 0)
        if rows:
            line(height - 3, entry_id(rows[selected]['entry']))
        line(height - 2, status)
        screen.refresh()
        key = screen.getch()
        if key in (27, ord('q')):
            return
        if not rows:
            continue
        row = rows[selected]
        if key == curses.KEY_UP:
            selected = max(0, selected - 1)
        elif key == curses.KEY_DOWN:
            selected = min(len(rows) - 1, selected + 1)
        elif key == ord(' '):
            row['enabled'] = not row['enabled']
        elif key in (curses.KEY_LEFT, curses.KEY_RIGHT):
            sections = [s for s in SECTIONS if s != 'tray' or entry_id(row['entry']) != 'omarchy.tray']
            row['section'] = sections[(sections.index(row['section']) + (1 if key == curses.KEY_RIGHT else -1)) % len(sections)]
        elif key in (ord('+'), ord('-')):
            direction = -1 if key == ord('-') else 1
            candidates = range(selected + direction, len(rows) if direction > 0 else -1, direction)
            other = next((i for i in candidates if rows[i]['section'] == row['section']), None)
            if other is not None:
                rows[selected], rows[other] = rows[other], rows[selected]
                selected = other
        elif key in (10, 13, curses.KEY_ENTER):
            try:
                save(original, rows)
                return
            except (RuntimeError, OSError, subprocess.SubprocessError) as error:
                status = str(error)


def main():
    try:
        config = json.loads(ipc('listShellConfig'))
        plugins = json.loads(ipc('listPlugins'))
        curses.wrapper(editor, config, rows_for(config, plugins))
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        print(f'Cannot open bar settings: {error}')
        input('Press Enter to close.')


if __name__ == '__main__':
    main()
