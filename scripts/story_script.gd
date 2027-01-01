extends RefCounted
## Turns a scene written as plain text into a list of steps. docs/guide.md lists the commands.

## Commands and the fewest words each one needs after its name.
const COMMANDS: Dictionary = {
	"actor": 6, "prop": 6, "move": 3, "place": 3, "face": 2, "hide": 1, "show": 1, "lie": 1, "stand": 1,
	"hop": 1, "drop": 1, "crumble": 2, "camera": 1, "cut": 1, "water": 2, "book": 1, "wait": 1,
	"picture": 1, "walk": 2, "choice": 2, "card": 1, "bark": 3, "fight": 2,
	"town": 3, "cast": 1, "press": 1, "hold": 2, "holding": 1, "release": 1, "join": 1, "tune": 0, "sound": 1,
	"shake": 1, "fade": 1, "if": 2, "else": 0, "end": 0, "label": 1, "goto": 1,
}
const BARK_EVENTS: Array[String] = ["start", "hit", "lunge", "dodge", "swap", "combo", "fall", "half", "low", "trick", "song", "lose"]

var steps: Array[Dictionary] = []
## What is wrong with the text, with line numbers. Empty when all is well.
var problems: Array[String] = []

var _pattern: RegEx = RegEx.create_from_string("^([A-Z][A-Z' ]*?)(?: \\((.+?)\\))?: (.+)$")


func _init(text: String) -> void:
	var lines: PackedStringArray = text.split("\n")
	for i: int in lines.size():
		var line: String = lines[i].strip_edges()
		if line == "" or line.begins_with("#"):
			continue
		var step: Dictionary = {}
		if line.begins_with("*"):
			step = {"op": "direction", "text": line.substr(1).strip_edges()}
		else:
			step = _speech(line)
			if step.is_empty():
				step = _command(line)
		if step.has("problem"):
			problems.append("line %d: %s" % [i + 1, step["problem"]])
		else:
			steps.append(step)
	_check_names()
	_check_jumps()


func _speech(line: String) -> Dictionary:
	var found: RegExMatch = _pattern.search(line)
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
			var spoken: Dictionary = _speech(rest.substr(words[0].length()).strip_edges())
			if spoken.is_empty():
				return {"problem": "a bark needs a speaker"}
			return {"op": op, "on": words[0], "who": spoken["who"], "how": spoken["how"], "text": spoken["text"]}
		"fight":
			return {"op": op, "id": words[0], "name": rest.substr(words[0].length()).strip_edges()}
		"town":
			return {"op": op, "sky": words[0], "ground": words[1], "name": " ".join(words.slice(2))}
		"cast":
			var sides: PackedStringArray = _parts(rest)
			if sides.size() != 2:
				return {"problem": "\"cast\" needs a left and a right side, with | between them"}
			return {"op": op, "left": sides[0].split(" ", false), "right": sides[1].split(" ", false)}
		"press", "release":
			var said: PackedStringArray = _parts(rest)
			return {"op": op, "prompt": said[0], "lines": said.slice(1)}
		"hold":
			var told: PackedStringArray = _parts(rest.substr(words[0].length()))
			return {"op": op, "time": float(words[0]), "prompt": told[0], "lines": told.slice(1)}
		"holding":
			return {"op": op, "prompt": "" if rest == "off" else rest}
	return {"op": op, "words": words}


func _parts(text: String) -> PackedStringArray:
	var parts: PackedStringArray = text.split("|")
	for i: int in parts.size():
		parts[i] = parts[i].strip_edges()
	return parts


## Every "if" needs an "end", and every "goto" needs its label.
func _check_jumps() -> void:
	var labels: Array = steps.filter(func(step: Dictionary) -> bool: return step["op"] == "label")
	var names: Array = labels.map(func(step: Dictionary) -> String: return step["words"][0])
	var open: bool = false
	for step: Dictionary in steps:
		match step["op"]:
			"if":
				if open:
					problems.append("an \"if\" inside another one")
				open = true
			"else":
				if not open:
					problems.append("an \"else\" without an \"if\"")
			"end":
				if not open:
					problems.append("an \"end\" without an \"if\"")
				open = false
			"goto":
				if not names.has(step["words"][0]):
					problems.append("no label \"%s\"" % step["words"][0])
	if open:
		problems.append("an \"if\" without an \"end\"")


## Every command that moves somebody must name somebody who exists by then.
func _check_names() -> void:
	var known: Dictionary = {}
	for step: Dictionary in steps:
		var op: String = step["op"]
		if op == "actor" or op == "prop":
			known[step["words"][0]] = true
		elif op == "cast":
			for somebody: String in step["left"] + step["right"]:
				known[somebody] = true
		var id: String = ""
		if op == "walk":
			id = step["id"]
		elif op == "crumble":
			id = step["words"][1]
		elif op in ["move", "place", "face", "hide", "show", "lie", "stand", "hop", "drop"]:
			id = step["words"][0]
		if id != "" and not known.has(id):
			problems.append("\"%s %s\": nobody has that name yet" % [op, id])
