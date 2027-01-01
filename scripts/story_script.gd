extends RefCounted
## Turns a scene written as plain text into a list of steps. The README lists the commands.

## Commands and the fewest words each one needs after its name.
const COMMANDS: Dictionary = {
	"actor": 6, "prop": 6, "move": 3, "place": 3, "face": 2, "hide": 1, "show": 1, "lie": 1, "stand": 1,
	"hop": 1, "drop": 1, "crumble": 2, "camera": 1, "cut": 1, "water": 2, "book": 1, "wait": 1,
	"picture": 1, "walk": 2, "choice": 2, "card": 1, "bark": 3, "fight": 1,
}
const BARK_EVENTS: Array[String] = ["hit", "lunge", "dodge"]

var steps: Array[Dictionary] = []
## What is wrong with the text, with line numbers. Empty when all is well.
var problems: Array[String] = []


func _init(text: String) -> void:
	var speech: RegEx = RegEx.create_from_string("^([A-Z][A-Z' ]*?)(?: \\((.+?)\\))?: (.+)$")
	var lines: PackedStringArray = text.split("\n")
	for i: int in lines.size():
		var line: String = lines[i].strip_edges()
		if line == "" or line.begins_with("#"):
			continue
		var step: Dictionary = {}
		if line.begins_with("*"):
			step = {"op": "direction", "text": line.substr(1).strip_edges()}
		else:
			step = _speech(speech, line)
			if step.is_empty():
				step = _command(line)
		if step.has("problem"):
			problems.append("line %d: %s" % [i + 1, step["problem"]])
		else:
			steps.append(step)
	_check_names()


func _speech(pattern: RegEx, line: String) -> Dictionary:
	var found: RegExMatch = pattern.search(line)
	if found == null:
		return {}
	return {"op": "say", "who": found.get_string(1), "how": found.get_string(2), "text": found.get_string(3)}


func _command(line: String) -> Dictionary:
	var op: String = line.get_slice(" ", 0)
	var rest: String = line.substr(op.length()).strip_edges()
	var words: PackedStringArray = rest.split(" ", false)
	if not COMMANDS.has(op):
		return {"problem": "unknown command \"%s\"" % op}
	if words.size() < int(COMMANDS[op]):
		return {"problem": "\"%s\" needs more words" % op}
	match op:
		"choice":
			return {"op": op, "key": words[0], "options": _parts(rest.substr(words[0].length()))}
		"card":
			return {"op": op, "lines": _parts(rest)}
		"picture":
			return {"op": op, "name": words[0].trim_suffix("|"), "note": rest.substr(rest.find("|") + 1).strip_edges()}
		"walk":
			var parts: PackedStringArray = _parts(rest)
			if parts.size() != 1 and parts.size() != 3:
				return {"problem": "\"walk\" needs a prompt and what happens, or neither"}
			return {
				"op": op, "id": words[0], "x": float(words[1]),
				"prompt": parts[1] if parts.size() > 1 else "", "gag": parts[2] if parts.size() > 1 else "",
			}
		"bark":
			if not BARK_EVENTS.has(words[0]):
				return {"problem": "unknown bark \"%s\"" % words[0]}
			var spoken: String = rest.substr(words[0].length()).strip_edges()
			if not spoken.contains(": "):
				return {"problem": "a bark needs a speaker"}
			return {"op": op, "on": words[0], "who": spoken.get_slice(": ", 0), "text": spoken.substr(spoken.find(": ") + 2)}
		"fight":
			return {"op": op, "name": rest}
	return {"op": op, "words": words}


func _parts(text: String) -> PackedStringArray:
	var parts: PackedStringArray = text.split("|")
	for i: int in parts.size():
		parts[i] = parts[i].strip_edges()
	return parts


## Every command that moves somebody must name somebody who exists by then.
func _check_names() -> void:
	var known: Dictionary = {}
	for step: Dictionary in steps:
		var op: String = step["op"]
		if op == "actor" or op == "prop":
			known[step["words"][0]] = true
		var id: String = ""
		if op == "walk":
			id = step["id"]
		elif op == "crumble":
			id = step["words"][1]
		elif op in ["move", "place", "face", "hide", "show", "lie", "stand", "hop", "drop"]:
			id = step["words"][0]
		if id != "" and not known.has(id):
			problems.append("\"%s %s\": nobody has that name yet" % [op, id])
