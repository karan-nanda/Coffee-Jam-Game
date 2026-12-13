extends Node
## Plays every sound. Autoloaded as `Sound`.
## Game events and button clicks play on their own. Stations call Sound.play("grinder") and so on;
## play() returns the player, so a long sound can be cut short with .stop().

const FILES := {
	"music": "res://audio/Coffee Shop Main Background.mp3",
	"order": "res://audio/Order Arrives.mp3",
	"angry": "res://audio/Customer leaves angry or without order.wav",
	"good": "res://audio/Give to Customer good serve.mp3",
	"bad": "res://audio/Give to Customer bad serve.mp3",
	"result": "res://audio/Fnished Level-Result.mp3",
	"click": "res://audio/Overall Click sound.mp3",
	"grinder": "res://audio/Grinder Sound.wav",
	"steam": "res://audio/Steam Wand.wav",
	"pour": "res://audio/Pour in Cup.wav",
	"bin": "res://audio/Bin Dispose.mp3",
	"freshness": "res://audio/Timer Countdown for freshness.mp3",
}
const MUSIC_DB := -10.0 # music sits under the effects; tune by ear

var music := AudioStreamPlayer.new()


func _ready() -> void:
	music.stream = load(FILES.music)
	music.stream.loop = true
	music.volume_db = MUSIC_DB
	add_child(music)
	music.play()
	Game.ticket_added.connect(func(_t): play("order"))
	Game.ticket_expired.connect(func(_t): play("angry"))
	Game.drink_served.connect(func(_t, _points, _perfect): play("good"))
	Game.drink_refused.connect(func(_drink): play("bad"))
	Game.rush_over.connect(func(_score, _stars): play("result"))
	get_tree().node_added.connect(_on_node_added)


## Play a sound once by name (a key of FILES).
func play(sound: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load(FILES[sound])
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	return p


func _on_node_added(node: Node) -> void:
	if node is BaseButton: # every button in every scene clicks, title screen included
		node.pressed.connect(play.bind("click"))
