# Quest System Lite — Godot 4

Track quests, objectives and rewards in Godot 4. Zero boilerplate.

## Features (Lite — Free)
- Up to 8 active quests
- define() / start() / advance() / fail() / reset()
- Multi-objective quests with progress tracking
- Signals: quest_started, quest_completed, quest_failed, objective_updated
- completed_quests() / active_quests()

## Upgrade to PRO ($5.99)
- Unlimited quests
- Quest chains and prerequisites
- Branching objectives
- Save/Load serialization
- chain_completed signal

👉 [Get PRO on itch.io](https://godot-forge.itch.io/quest-system-godot)

## Quick Start

```gdscript
QuestSystem.define("q_main", "Main Quest", "Defeat the boss",
    [{"id":"kill_boss","required":1}, {"id":"collect_orbs","required":3}])
QuestSystem.start("q_main")
QuestSystem.advance("q_main", "kill_boss", 1)
QuestSystem.advance("q_main", "collect_orbs", 3)
# => quest_completed emitted
```

## License
MIT
