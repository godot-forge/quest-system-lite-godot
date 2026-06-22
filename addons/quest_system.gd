extends Node

# Quest System Lite — max 8 active quests
# Upgrade to PRO for unlimited quests, chains, prerequisites, branching, save/load

const MAX_QUESTS: int = 8

enum QuestState { INACTIVE, ACTIVE, COMPLETED, FAILED }

signal quest_started(quest_id: String)
signal quest_completed(quest_id: String)
signal quest_failed(quest_id: String)
signal objective_updated(quest_id: String, obj_id: String, current: int, required: int)

var _quests: Dictionary = {}

# Register a quest definition.
# objectives: Array of {id, description, required}
# rewards: Dictionary (optional, stored as-is)
func define(quest_id: String, title: String, description: String, objectives: Array, rewards: Dictionary = {}) -> bool:
	if _quests.size() >= MAX_QUESTS:
		push_warning("QuestSystem Lite: max %d quests reached. Upgrade to PRO." % MAX_QUESTS)
		return false
	_quests[quest_id] = {
		"id": quest_id,
		"title": title,
		"description": description,
		"objectives": _build_objectives(objectives),
		"rewards": rewards,
		"state": QuestState.INACTIVE
	}
	return true

func _build_objectives(raw: Array) -> Dictionary:
	var out: Dictionary = {}
	for obj in raw:
		out[obj["id"]] = {
			"description": obj.get("description", ""),
			"required": int(obj.get("required", 1)),
			"current": 0,
			"done": false
		}
	return out

# Start a defined quest
func start(quest_id: String) -> bool:
	if not _quests.has(quest_id):
		push_error("QuestSystem: quest not defined: " + quest_id)
		return false
	if _quests[quest_id]["state"] != QuestState.INACTIVE:
		return false
	_quests[quest_id]["state"] = QuestState.ACTIVE
	emit_signal("quest_started", quest_id)
	return true

# Advance an objective by amount
func advance(quest_id: String, obj_id: String, amount: int = 1) -> void:
	if not _quests.has(quest_id):
		return
	if _quests[quest_id]["state"] != QuestState.ACTIVE:
		return
	var objs: Dictionary = _quests[quest_id]["objectives"]
	if not objs.has(obj_id):
		return
	var obj: Dictionary = objs[obj_id]
	if obj["done"]:
		return
	obj["current"] = mini(obj["current"] + amount, obj["required"])
	emit_signal("objective_updated", quest_id, obj_id, obj["current"], obj["required"])
	if obj["current"] >= obj["required"]:
		obj["done"] = true
		_check_completion(quest_id)

func _check_completion(quest_id: String) -> void:
	var objs: Dictionary = _quests[quest_id]["objectives"]
	for key in objs:
		if not objs[key]["done"]:
			return
	_quests[quest_id]["state"] = QuestState.COMPLETED
	emit_signal("quest_completed", quest_id)

func fail(quest_id: String) -> void:
	if not _quests.has(quest_id):
		return
	if _quests[quest_id]["state"] != QuestState.ACTIVE:
		return
	_quests[quest_id]["state"] = QuestState.FAILED
	emit_signal("quest_failed", quest_id)

func state(quest_id: String) -> QuestState:
	if not _quests.has(quest_id):
		return QuestState.INACTIVE
	return _quests[quest_id]["state"] as QuestState

func objective_progress(quest_id: String, obj_id: String) -> Dictionary:
	if not _quests.has(quest_id):
		return {}
	var objs: Dictionary = _quests[quest_id]["objectives"]
	if not objs.has(obj_id):
		return {}
	return objs[obj_id].duplicate()

func active_quests() -> Array:
	var out: Array = []
	for qid in _quests:
		if _quests[qid]["state"] == QuestState.ACTIVE:
			out.append(qid)
	return out

func completed_quests() -> Array:
	var out: Array = []
	for qid in _quests:
		if _quests[qid]["state"] == QuestState.COMPLETED:
			out.append(qid)
	return out

func reset(quest_id: String) -> void:
	if not _quests.has(quest_id):
		return
	var q: Dictionary = _quests[quest_id]
	q["state"] = QuestState.INACTIVE
	for key in q["objectives"]:
		q["objectives"][key]["current"] = 0
		q["objectives"][key]["done"] = false

func remove(quest_id: String) -> void:
	_quests.erase(quest_id)

func quest_info(quest_id: String) -> Dictionary:
	if not _quests.has(quest_id):
		return {}
	return _quests[quest_id].duplicate(true)
