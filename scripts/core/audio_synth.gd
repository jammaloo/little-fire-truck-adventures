class_name AudioSynth
extends RefCounted
## Tiny offline synthesiser. Every sound in the game is generated from
## maths at startup - no external audio files, no licensing questions, and the
## whole project stays a few hundred kilobytes.

const RATE := 22050
const TAU_F := TAU


static func _buf(seconds: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(maxi(1, int(seconds * RATE)))
	return b


static func to_wav(buf: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var n := buf.size()
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in range(n):
		data.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = n
	return w


static func _osc(wave: int, phase: float) -> float:
	match wave:
		0:
			return sin(phase)
		1:
			return tanh(3.0 * sin(phase))
		2:
			return 2.0 / PI * asin(clampf(sin(phase), -1.0, 1.0))
		_:
			var p := phase / TAU_F
			return 2.0 * (p - floor(p + 0.5))


static func _env(t: float, dur: float, attack: float, release: float) -> float:
	if t < attack:
		return t / maxf(attack, 0.0001)
	if t > dur - release:
		return maxf(0.0, (dur - t) / maxf(release, 0.0001))
	return 1.0


static func _loopify(buf: PackedFloat32Array, fade: int = 512) -> void:
	var n := buf.size()
	if n < fade * 2:
		return
	for i in range(fade):
		var a := float(i) / float(fade)
		buf[i] = buf[i] * a + buf[n - fade + i] * (1.0 - a)


# ----------------------------------------------------------------------
# individual sounds
# ----------------------------------------------------------------------

static func horn() -> AudioStreamWAV:
	var dur := 0.55
	var b := _buf(dur)
	var freqs := [370.0, 466.0, 587.0]
	var amps := [0.42, 0.30, 0.12]
	for i in range(b.size()):
		var t := float(i) / RATE
		var e := _env(t, dur, 0.02, 0.18)
		var vib := 1.0 + 0.004 * sin(TAU_F * 5.5 * t)
		var s := 0.0
		for k in range(freqs.size()):
			s += amps[k] * _osc(1, TAU_F * freqs[k] * vib * t)
		b[i] = s * e * 0.8
	return to_wav(b)


static func bell() -> AudioStreamWAV:
	var dur := 1.1
	var b := _buf(dur)
	var base := 880.0
	var partials := [1.0, 2.76, 5.40, 8.93]
	var amps := [0.5, 0.28, 0.16, 0.08]
	for i in range(b.size()):
		var t := float(i) / RATE
		var s := 0.0
		for k in range(partials.size()):
			s += amps[k] * sin(TAU_F * base * partials[k] * t) * exp(-t * (3.0 + k * 2.2))
		b[i] = s * 0.55 * _env(t, dur, 0.002, 0.05)
	return to_wav(b)


static func siren() -> AudioStreamWAV:
	var dur := 2.0
	var b := _buf(dur)
	var phase := 0.0
	for i in range(b.size()):
		var t := float(i) / RATE
		# gentle two-tone wail, loops seamlessly
		var f := 620.0 + 200.0 * sin(TAU_F * t / dur)
		phase += TAU_F * f / RATE
		var s := _osc(2, phase) * 0.5 + _osc(0, phase * 2.0) * 0.12
		b[i] = s * 0.55
	_loopify(b, 1024)
	return to_wav(b, true)


static func engine() -> AudioStreamWAV:
	var dur := 1.0
	var b := _buf(dur)
	var lp := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	for i in range(b.size()):
		var t := float(i) / RATE
		var s := _osc(3, TAU_F * 55.0 * t) * 0.30
		s += _osc(0, TAU_F * 110.0 * t) * 0.16
		s += _osc(0, TAU_F * 165.0 * t) * 0.07
		lp += (rng.randf_range(-1.0, 1.0) - lp) * 0.05
		s += lp * 0.35
		s *= 0.85 + 0.15 * sin(TAU_F * 27.0 * t)
		b[i] = s * 0.6
	_loopify(b, 1024)
	return to_wav(b, true)


static func water() -> AudioStreamWAV:
	var dur := 1.0
	var b := _buf(dur)
	var lp := 0.0
	var hp := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	for i in range(b.size()):
		var t := float(i) / RATE
		var x := rng.randf_range(-1.0, 1.0)
		lp += (x - lp) * 0.35
		hp = lp - hp * 0.92
		var s := hp * (0.75 + 0.25 * sin(TAU_F * 9.0 * t))
		b[i] = s * 0.5
	_loopify(b, 2048)
	return to_wav(b, true)


static func bubbles_loop() -> AudioStreamWAV:
	var dur := 1.2
	var b := _buf(dur)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in range(b.size()):
		var t := float(i) / RATE
		var s := sin(TAU_F * (300.0 + 120.0 * sin(TAU_F * 3.0 * t)) * t) * 0.05
		s += rng.randf_range(-1.0, 1.0) * 0.03
		b[i] = s
	_loopify(b, 1024)
	return to_wav(b, true)


static func splash() -> AudioStreamWAV:
	var dur := 0.42
	var b := _buf(dur)
	var lp := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var phase := 0.0
	for i in range(b.size()):
		var t := float(i) / RATE
		var x := rng.randf_range(-1.0, 1.0)
		lp += (x - lp) * 0.5
		var f := 900.0 * exp(-t * 6.0) + 220.0
		phase += TAU_F * f / RATE
		var s := lp * exp(-t * 11.0) * 0.55 + sin(phase) * exp(-t * 9.0) * 0.3
		b[i] = s * _env(t, dur, 0.004, 0.08)
	return to_wav(b)


static func pop() -> AudioStreamWAV:
	var dur := 0.13
	var b := _buf(dur)
	var phase := 0.0
	for i in range(b.size()):
		var t := float(i) / RATE
		var f := 700.0 + 1500.0 * t / dur
		phase += TAU_F * f / RATE
		b[i] = sin(phase) * exp(-t * 26.0) * 0.5
	return to_wav(b)


static func crackle() -> AudioStreamWAV:
	var dur := 0.7
	var b := _buf(dur)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024
	var clicks := 26
	for c in range(clicks):
		var start := int(rng.randf() * (b.size() - 400))
		var amp := rng.randf_range(0.15, 0.5)
		for i in range(300):
			b[start + i] += rng.randf_range(-1.0, 1.0) * amp * exp(-float(i) / 60.0)
	for i in range(b.size()):
		b[i] *= 0.8
	return to_wav(b)


static func sizzle() -> AudioStreamWAV:
	var dur := 0.8
	var b := _buf(dur)
	var lp := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 31337
	for i in range(b.size()):
		var t := float(i) / RATE
		var x := rng.randf_range(-1.0, 1.0)
		lp += (x - lp) * 0.6
		var hp := x - lp
		b[i] = hp * exp(-t * 3.2) * 0.45
	return to_wav(b)


static func quack() -> AudioStreamWAV:
	var dur := 0.3
	var b := _buf(dur)
	var phase := 0.0
	for i in range(b.size()):
		var t := float(i) / RATE
		var f := 420.0 - 190.0 * (t / dur)
		phase += TAU_F * f / RATE
		var s := _osc(1, phase) * 0.4 + _osc(2, phase * 2.0) * 0.15
		var e := _env(t, dur, 0.01, 0.09) * (0.6 + 0.4 * sin(TAU_F * 28.0 * t))
		b[i] = s * e
	return to_wav(b)


static func chirp() -> AudioStreamWAV:
	var dur := 0.22
	var b := _buf(dur)
	var phase := 0.0
	for i in range(b.size()):
		var t := float(i) / RATE
		var f := 1900.0 + 900.0 * sin(PI * t / dur)
		phase += TAU_F * f / RATE
		b[i] = sin(phase) * exp(-t * 12.0) * 0.32
	return to_wav(b)


static func bark() -> AudioStreamWAV:
	var dur := 0.26
	var b := _buf(dur)
	var lp := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 5150
	var phase := 0.0
	for i in range(b.size()):
		var t := float(i) / RATE
		phase += TAU_F * (240.0 - 90.0 * t / dur) / RATE
		lp += (rng.randf_range(-1.0, 1.0) - lp) * 0.25
		var s := _osc(1, phase) * 0.35 + lp * 0.3
		b[i] = s * exp(-t * 9.0) * _env(t, dur, 0.005, 0.05)
	return to_wav(b)


static func _note(buf: PackedFloat32Array, start: float, freq: float, dur: float, amp: float, wave: int = 2) -> void:
	var s0 := int(start * RATE)
	var n := int(dur * RATE)
	for i in range(n):
		var idx := s0 + i
		if idx < 0 or idx >= buf.size():
			continue
		var t := float(i) / RATE
		var e := exp(-t * 3.4) * _env(t, dur, 0.008, 0.06)
		buf[idx] += _osc(wave, TAU_F * freq * t) * amp * e


static func jingle() -> AudioStreamWAV:
	var dur := 1.25
	var b := _buf(dur)
	var notes := [523.25, 659.25, 783.99, 1046.5]
	for i in range(notes.size()):
		_note(b, i * 0.11, notes[i], 0.7, 0.24)
	_note(b, 0.44, 1318.5, 0.8, 0.16)
	return to_wav(b)


static func fanfare() -> AudioStreamWAV:
	var dur := 2.0
	var b := _buf(dur)
	var seq := [[0.0, 523.25], [0.12, 659.25], [0.24, 783.99], [0.36, 1046.5],
		[0.60, 783.99], [0.72, 1046.5], [0.90, 1318.5]]
	for n in seq:
		_note(b, n[0], n[1], 0.9, 0.2)
		_note(b, n[0], n[1] * 0.5, 0.9, 0.1, 0)
	return to_wav(b)


static func click() -> AudioStreamWAV:
	var dur := 0.07
	var b := _buf(dur)
	for i in range(b.size()):
		var t := float(i) / RATE
		b[i] = sin(TAU_F * 1200.0 * t) * exp(-t * 60.0) * 0.35
	return to_wav(b)


static func whoosh() -> AudioStreamWAV:
	var dur := 0.55
	var b := _buf(dur)
	var lp := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 8080
	for i in range(b.size()):
		var t := float(i) / RATE
		var k := sin(PI * t / dur)
		lp += (rng.randf_range(-1.0, 1.0) - lp) * (0.05 + 0.5 * k)
		b[i] = lp * k * 0.6
	return to_wav(b)


static func servo() -> AudioStreamWAV:
	var dur := 0.75
	var b := _buf(dur)
	var phase := 0.0
	for i in range(b.size()):
		var t := float(i) / RATE
		var f := 110.0 + 90.0 * (t / dur)
		phase += TAU_F * f / RATE
		var s := _osc(3, phase) * 0.3 + _osc(1, phase * 2.0) * 0.1
		b[i] = s * _env(t, dur, 0.03, 0.15)
	return to_wav(b)


static func beep() -> AudioStreamWAV:
	var dur := 0.16
	var b := _buf(dur)
	for i in range(b.size()):
		var t := float(i) / RATE
		b[i] = _osc(1, TAU_F * 880.0 * t) * _env(t, dur, 0.005, 0.05) * 0.3
	return to_wav(b)


static func slide_whistle() -> AudioStreamWAV:
	var dur := 0.9
	var b := _buf(dur)
	var phase := 0.0
	for i in range(b.size()):
		var t := float(i) / RATE
		var k := t / dur
		var f := 420.0 + 700.0 * sin(PI * k)
		phase += TAU_F * f / RATE
		b[i] = sin(phase) * _env(t, dur, 0.03, 0.2) * 0.3
	return to_wav(b)


static func rain() -> AudioStreamWAV:
	var dur := 2.0
	var b := _buf(dur)
	var lp := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 6060
	for i in range(b.size()):
		var x := rng.randf_range(-1.0, 1.0)
		lp += (x - lp) * 0.4
		b[i] = (x - lp) * 0.18 + lp * 0.1
	_loopify(b, 2048)
	return to_wav(b, true)


static func music() -> AudioStreamWAV:
	# Cheerful 4-bar loop, 132 bpm, C major: C  G  Am  F
	var bpm := 132.0
	var beat := 60.0 / bpm
	var bars := 4
	var dur := beat * 4.0 * bars
	var b := _buf(dur)
	var chords := [
		[261.63, 329.63, 392.00],
		[196.00, 246.94, 392.00],
		[220.00, 261.63, 329.63],
		[174.61, 220.00, 261.63],
	]
	var melody := [523.25, 587.33, 659.25, 783.99, 659.25, 587.33, 523.25, 392.00,
		440.00, 523.25, 659.25, 523.25, 440.00, 392.00, 349.23, 392.00]
	for bar in range(bars):
		var t0 := bar * beat * 4.0
		var ch: Array = chords[bar]
		# bass on beats 1 and 3
		_note(b, t0, ch[0] * 0.5, beat * 1.6, 0.16, 0)
		_note(b, t0 + beat * 2.0, ch[0] * 0.5, beat * 1.6, 0.14, 0)
		# off-beat chord stabs
		for k in range(4):
			for n in ch:
				_note(b, t0 + beat * (k + 0.5), n, beat * 0.45, 0.035, 2)
		# melody, eighth notes
		for k in range(8):
			var idx := (bar * 8 + k) % melody.size()
			_note(b, t0 + beat * 0.5 * k, melody[idx], beat * 0.5, 0.085, 2)
	# gentle shaker
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	for i in range(b.size()):
		var t := float(i) / RATE
		var pos := fmod(t, beat * 0.5) / (beat * 0.5)
		if pos < 0.06:
			b[i] += rng.randf_range(-1.0, 1.0) * 0.02 * (1.0 - pos / 0.06)
	_loopify(b, 2048)
	return to_wav(b, true)


static func build_all() -> Dictionary:
	return {
		"horn": horn(),
		"bell": bell(),
		"siren": siren(),
		"engine": engine(),
		"water": water(),
		"bubbles": bubbles_loop(),
		"splash": splash(),
		"pop": pop(),
		"crackle": crackle(),
		"sizzle": sizzle(),
		"quack": quack(),
		"chirp": chirp(),
		"bark": bark(),
		"jingle": jingle(),
		"fanfare": fanfare(),
		"click": click(),
		"whoosh": whoosh(),
		"servo": servo(),
		"beep": beep(),
		"whistle": slide_whistle(),
		"rain": rain(),
		"music": music(),
	}
