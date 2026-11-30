import json
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "agents"))
from collectors import codex_home, codex_rollout_cache, codex_rollouts, today


def usage():
    home = codex_home()
    if not any((home / folder).is_dir() for folder in ("sessions", "archived_sessions")):
        return None

    day = today()
    records, complete = codex_rollouts(codex_rollout_cache(), native=True)
    counts = [
        counts
        for record in records.values()
        for counts in record["days"].get(day, {}).values()
    ]
    return {
        "input": sum(row[0] for row in counts),
        "output": sum(row[1] for row in counts),
        "cached": sum(row[2] + row[3] for row in counts),
        "complete": complete,
    }


if __name__ == "__main__":
    print(json.dumps(usage()))
