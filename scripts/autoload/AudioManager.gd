extends Node

var bgm_player1: AudioStreamPlayer
var bgm_player2: AudioStreamPlayer
var active_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []

var current_bgm_name: String = ""

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS # Ensure music plays during pause
	
	# Dynamically check/create BGM and SFX buses if they don't exist
	var bgm_bus_idx = AudioServer.get_bus_index("BGM")
	if bgm_bus_idx == -1:
		AudioServer.add_bus()
		bgm_bus_idx = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(bgm_bus_idx, "BGM")
		AudioServer.set_bus_send(bgm_bus_idx, "Master")
		
	var sfx_bus_idx = AudioServer.get_bus_index("SFX")
	if sfx_bus_idx == -1:
		AudioServer.add_bus()
		sfx_bus_idx = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(sfx_bus_idx, "SFX")
		AudioServer.set_bus_send(sfx_bus_idx, "Master")

	bgm_player1 = AudioStreamPlayer.new()
	bgm_player2 = AudioStreamPlayer.new()
	bgm_player1.bus = "BGM"
	bgm_player2.bus = "BGM"
	add_child(bgm_player1)
	add_child(bgm_player2)
	
	# Setting name for debugging
	bgm_player1.name = "BGM_Player1"
	bgm_player2.name = "BGM_Player2"
	
	# Default active
	active_player = bgm_player1
	
	# Create SFX pool
	for i in range(8):
		var sfx_p = AudioStreamPlayer.new()
		sfx_p.bus = "SFX"
		add_child(sfx_p)
		sfx_p.name = "SFX_Player_" + str(i)
		sfx_players.append(sfx_p)


func play_bgm(bgm_name: String):
	if current_bgm_name == bgm_name:
		return
	
	current_bgm_name = bgm_name
	print("Playing BGM: ", bgm_name)
	
	var next_player = bgm_player2 if active_player == bgm_player1 else bgm_player1
	var prev_player = active_player
	
	# Load stream
	var stream = load_audio_asset("res://assets/audio/" + bgm_name)
	next_player.stream = stream
	next_player.volume_db = -60.0
	next_player.play()
	
	active_player = next_player
	
	# Cross-fade tween
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(next_player, "volume_db", 0.0, 1.5)
	if prev_player and prev_player.playing:
		tween.tween_property(prev_player, "volume_db", -60.0, 1.5)
		# Chain a call to stop the player after the fade is complete
		var stop_tween = create_tween()
		stop_tween.tween_interval(1.5)
		stop_tween.tween_callback(prev_player.stop)

func play_sfx(sfx_name: String):
	var stream = load_audio_asset("res://assets/audio/" + sfx_name)
	if not stream:
		return
	
	# Find idle sfx player
	for p in sfx_players:
		if not p.playing:
			p.stream = stream
			p.play()
			return
	
	# Override first one if all busy
	var p = sfx_players[0]
	p.stream = stream
	p.play()

func load_audio_asset(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		return load(path)
	
	# Fallback: create synthetic sound so it doesn't crash
	return create_synthetic_sound(path)

func create_synthetic_sound(file_path: String) -> AudioStream:
	# Generate simple sine wave beep
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = 11025
	
	var data = PackedByteArray()
	var duration = 0.1
	var name = file_path.get_file()
	
	if name.contains("swing") or name.contains("Swing"):
		duration = 0.15
		# Noise-like sound for swing
		for i in range(int(11025 * duration)):
			data.append(int(randf_range(-40, 40)) + 128)
	elif name.contains("impact") or name.contains("Impact") or name.contains("Hit") or name.contains("flesh"):
		duration = 0.12
		# Decaying low frequency thump
		for i in range(int(11025 * duration)):
			var t = float(i) / 11025.0
			var val = sin(2.0 * PI * 120.0 * t) * exp(-20.0 * t) * 127
			data.append(int(val) + 128)
	elif name.contains("Crit") or name.contains("crit") or name.contains("shatter"):
		duration = 0.25
		# High frequency beep + glass shatter noise
		for i in range(int(11025 * duration)):
			var t = float(i) / 11025.0
			var val = sin(2.0 * PI * 1200.0 * t) * exp(-10.0 * t) * 80
			var noise = randf_range(-30, 30) * exp(-15.0 * t)
			data.append(int(val + noise) + 128)
	elif name.contains("magic") or name.contains("Chime") or name.contains("chime"):
		duration = 0.35
		# Arpeggio/rising chime
		for i in range(int(11025 * duration)):
			var t = float(i) / 11025.0
			var freq = 440.0
			if t > 0.1: freq = 660.0
			if t > 0.2: freq = 880.0
			var val = sin(2.0 * PI * freq * t) * exp(-5.0 * t) * 100
			data.append(int(val) + 128)
	elif name.contains("Title_Theme") or name.contains("History") or name.contains("Challenger") or name.contains("Steel") or name.contains("Sovereign") or name.contains("Requiem"):
		# Background music synth - loop a small 2-second simple melody
		duration = 2.0
		var note_duration = 0.25
		# Simple pentatonic scale melody
		var melody = [261.63, 293.66, 329.63, 392.00, 440.00, 523.25, 440.00, 392.00] # C, D, E, G, A, C5, A, G
		for i in range(int(11025 * duration)):
			var t = float(i) / 11025.0
			var note_idx = int(t / note_duration) % melody.size()
			var freq = melody[note_idx]
			var val = sin(2.0 * PI * freq * t) * 60
			# Add a bit of square wave crunch for chiptune feel
			if val > 0: val = 30
			else: val = -30
			data.append(int(val) + 128)
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = int(11025 * duration)
	elif name.contains("Clear") or name.contains("Jingle") or name.contains("Level_Ascend") or name.contains("ascend"):
		# Fanfare
		duration = 1.0
		var melody = [261.63, 329.63, 392.00, 523.25] # C, E, G, C5
		for i in range(int(11025 * duration)):
			var t = float(i) / 11025.0
			var note_idx = clampi(int(t * 8), 0, melody.size() - 1)
			var freq = melody[note_idx]
			var val = sin(2.0 * PI * freq * t) * 80
			data.append(int(val) + 128)
	else:
		if name.contains("Hover") or name.contains("hover"):
			duration = 0.05
			for i in range(int(11025 * duration)):
				var t = float(i) / 11025.0
				var freq = 800.0 + t * 4000.0
				var val = sin(2.0 * PI * freq * t) * 60 * exp(-10.0 * t)
				data.append(int(val) + 128)
		else:
			# Generic UI click (decaying noise + 180Hz thump)
			duration = 0.08
			for i in range(int(11025 * duration)):
				var t = float(i) / 11025.0
				var thump = sin(2.0 * PI * 180.0 * t) * exp(-30.0 * t) * 80
				var noise = randf_range(-20, 20) * exp(-40.0 * t)
				data.append(int(thump + noise) + 128)
			
	stream.data = data
	return stream
