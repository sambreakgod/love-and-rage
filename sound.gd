extends Node
# Short, cached PCM effects. Music and voice each have their own playback lane.
const RATE=16000
var music=AudioStreamPlayer.new()
var voice=AudioStreamPlayer.new()
var sfx=AudioStreamPlayer.new()
var clips={}
func _ready():
	for node in [music,voice,sfx]: add_child(node)
	music.volume_db=-14
	voice.volume_db=-8
	sfx.volume_db=-6

func update(enabled,level):
	if !enabled:
		music.stop()
		return
	if !music.playing:
		if !music.stream: music.stream=theme()
		music.play()
	music.pitch_scale=1.+level*.004

func pcm(samples,loop=false):
	var wave=AudioStreamWAV.new()
	wave.mix_rate=RATE
	wave.data=samples
	if loop:
		wave.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wave.loop_end=samples.size()
	return wave

func theme():
	var bytes=PackedByteArray()
	var notes=[130.81,155.56,196.,233.08,207.65,174.61,146.83,123.47]
	var bass=[0,0,2,0,4,4,5,4,1,1,3,1,2,2,6,7]
	var melody=[2,3,2,1,5,4,5,2,3,2,1,0,6,7,6,2]
	for beat in 32:
		var pitch=TAU*notes[bass[beat%16]]
		var lead=TAU*notes[melody[beat%16]]*(3 if beat>15 else 2)
		for i in 4000:
			var t=i/float(RATE)
			var value=sin(t*pitch)*exp(-18*t)*59
			if beat%4!=2: value+=sin(t*lead+.5*sin(t*lead*2))*exp(-22*t)*37
			if beat%2: value+=randf_range(-21,21)*exp(-45*t)
			else: value+=sin(460*t-630*t*t)*exp(-29*t)*25
			bytes.append(int(value))
	return pcm(bytes,true)

func chirp(hz,duration,end):
	var key=Vector3(hz,duration,end)
	if !clips.has(key):
		var bytes=PackedByteArray()
		for i in int(duration*RATE):
			var t=i/float(RATE)
			var angle=TAU*hz*t*(1+(end-1)*t/duration*.5)
			bytes.append(int((52*sin(angle)+12*sin(2*angle))*(1-t/duration)))
		clips[key]=pcm(bytes)
	sfx.stream=clips[key]
	sfx.play()

func react(stage,girl):
	var key=stage+int(girl)*10
	if !clips.has(key):
		var bytes=PackedByteArray()
		var angle=0.
		var duration=.32+stage*.09
		for i in int(duration*RATE):
			var u=i/(RATE*duration)
			var pulse=sin(PI*fmod(u*(2 if stage<3 else 3),1.))
			angle+=TAU*(158+int(girl)*67+stage*21+92*pulse-55*u)/RATE
			var formant=sin(angle*3+2*sin(angle))+sin(angle*5)
			bytes.append(int((48*sin(angle)+19*formant)*pulse))
		clips[key]=pcm(bytes)
	voice.stream=clips[key]
	voice.play()

# Different envelopes for kitchen clatter, food crunches, electronics and a
# four-note combo sting. The seed keeps each object's sound repeatable.
func prank(id,combo):
	var key=200 if combo else 300+id
	if !clips.has(key):
		var rng=RandomNumberGenerator.new()
		rng.seed=key
		var bytes=PackedByteArray()
		var notes=[523.,659.,784.,1046.] if combo else [250.+id*3,180.+id]
		var clank=id in [12,15,17,39,49,102,107] and !combo
		var crunch=id in [2,8,11,14,46,69,75,84,87] and !combo
		var static_noise=id in [0,33,38,41,55,69,92] and !combo
		if clank: notes=[980.,735.,840.]
		if crunch: notes=[137.,170.,112.]
		if static_noise: notes=[1050.,885.]
		for pitch in notes:
			var duration=.21 if combo and pitch>1000 else .085
			for i in int(RATE*duration):
				var t=i/float(RATE)
				var angle=t*TAU*pitch
				var tone=sin(angle)+.32*sin(2*angle)
				if crunch or static_noise: tone=.3*tone+rng.randf_range(-1.,1.)
				elif clank: tone+=.68*sin(angle*2.43)+.21*sin(angle*4.1)
				bytes.append(int(tone*58*exp(-t*16)*(1.-t/duration)))
		clips[key]=pcm(bytes)
	sfx.stream=clips[key]
	sfx.play()
