class_name FGValidator
extends RefCounted
## Static checks on a microgame's source, run by CI and again by the loader before anything is compiled.
## The real trust boundary is the signature (only merged code is signed); this keeps games on the kit and is a
## second wall: no files, no network, no OS, no reaching outside the game's own node.

const MAX_BYTES := 32 * 1024
const VERBS := ["tap", "hold", "drag", "swipe"]

const DENY := ["OS", "FileAccess", "DirAccess", "ResourceLoader", "ResourceSaver", "ProjectSettings", "Engine",
	"EngineDebugger", "ClassDB", "Expression", "JavaScriptBridge", "JavaScriptObject", "HTTPRequest", "HTTPClient",
	"StreamPeerTCP", "StreamPeerTLS", "StreamPeer", "TCPServer", "PacketPeerUDP", "PacketPeer", "UDPServer", "WebSocketPeer",
	"WebRTCPeerConnection", "ENetConnection", "MultiplayerAPI", "Thread", "Mutex", "Semaphore", "WorkerThreadPool",
	"GDScript", "Script", "PackedScene", "ResourceUID", "IP", "Crypto", "Time", "Input", "DisplayServer", "Performance",
	"Marshalls", "JSON", "EditorInterface", "Callable", "Object", "Node", "SceneTree", "Window", "Viewport",
	"set_script", "get_script", "load", "preload", "get_tree", "get_node", "get_node_or_null", "find_child",
	"get_parent", "owner", "get_viewport", "get_window", "get_world_2d", "str_to_var", "bytes_to_var",
	"bytes_to_var_with_objects", "callv", "call_deferred", "set_deferred", "propagate_call", "call_group",
	"source_code", "reload", "instance_from_id", "set_indexed", "get_indexed", "free", "queue_free",
	"set_meta", "get_meta", "connect", "add_user_signal", "tool", "class_name", "print_debug", "push_error"]

## Bare or self-addressed dynamic access (`call("x")`, `self.set(...)`): a way around the deny-list.
const DYNAMIC := ["call", "set", "get"]


## Returns a list of problems; empty means the source passed.
static func check(src: String) -> Array:
	var errs := []
	if src.to_utf8_buffer().size() > MAX_BYTES:
		errs.append("larger than %d bytes" % MAX_BYTES)
	var code := strip(src)
	var first := ""
	for line in code.split("\n"):
		if line.strip_edges() != "":
			first = line.strip_edges()
			break
	if first != "extends ForeverGame":
		errs.append("the first line must be `extends ForeverGame`")
	if code.find("$") >= 0:
		errs.append("`$` node paths are not allowed")
	if code.find("@tool") >= 0:
		errs.append("@tool is not allowed")
	var re := RegEx.new()
	re.compile("[A-Za-z_][A-Za-z0-9_]*")
	var seen := {}
	for m in re.search_all(code):
		var w := m.get_string()
		if DENY.has(w) and not seen.has(w):
			seen[w] = true
			errs.append("`%s` is not allowed in a microgame" % w)
	var dyn := RegEx.new()
	dyn.compile("(^|[^.A-Za-z0-9_]|self\\.)(call|set|get)\\s*\\(")
	if dyn.search(code) != null:
		errs.append("dynamic `call`/`set`/`get` on the game itself is not allowed")
	for c in ["TITLE", "COMMAND", "VERB", "BLURB", "THOUGHTS"]:
		var cr := RegEx.new()
		cr.compile("(?m)^const\\s+" + c + "\\b")
		if cr.search(code) == null:
			errs.append("missing `const %s`" % c)
	var vr := RegEx.new()
	vr.compile("(?m)^const\\s+VERB\\s*(:=|=)\\s*\"([a-z]+)\"")
	var vm := vr.search(src)
	if vm != null and not VERBS.has(vm.get_string(2)):
		errs.append("VERB must be one of %s" % ", ".join(VERBS))
	for f in ["_build", "_tick", "_draw_game", "_autoplay"]:
		if code.find("func " + f) < 0:
			errs.append("missing `func %s`" % f)
	return errs


## The source with comments removed and every string literal emptied, so names inside strings never count.
static func strip(src: String) -> String:
	var out := PackedStringArray()
	var i := 0
	var n := src.length()
	while i < n:
		var ch := src[i]
		if ch == "#":
			while i < n and src[i] != "\n":
				i += 1
			continue
		if ch == "\"" or ch == "'":
			var triple := src.substr(i, 3) == ch + ch + ch
			var q := ch + ch + ch if triple else ch
			i += q.length()
			while i < n and src.substr(i, q.length()) != q:
				if src[i] == "\\":
					i += 1
				i += 1
			i += q.length()
			out.append("\"\"")
			continue
		out.append(ch)
		i += 1
	return "".join(out)
