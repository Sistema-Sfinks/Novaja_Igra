extends Object
class_name soundClass ##효과음. soundClass.play("shot")처럼 어디서나 한 줄로 부름

const FOLDER:String = "res://assets/sounds/"
const SAMEGAP:int = 45 ##같은 소리가 이 시간(ms) 안에 겹치면 하나만. 자동소총, BTR 때문

static var lastPlayed:Dictionary[String, int]
static var variants:Dictionary[String, int] ##shot_1.wav, shot_2.wav처럼 번호가 붙은 것이 몇 개인가

static func countVariants(Rname:String)->int:
	if not variants.has(Rname):
		var count:int = 0
		while ResourceLoader.exists(FOLDER + Rname + "_" + str(count + 1) + ".wav"):
			count += 1
		variants[Rname] = count
	return variants[Rname]

static func play(Rname:String)->void: ##번호가 붙은 것이 있으면 하나를 뽑음. 파일이 없으면 조용히 넘어감
	var now:int = Time.get_ticks_msec()
	if now - lastPlayed.get(Rname, -SAMEGAP) < SAMEGAP:
		return
	var path:String = FOLDER + Rname + ".wav"
	if countVariants(Rname) > 0:
		path = FOLDER + Rname + "_" + str(randi_range(1, countVariants(Rname))) + ".wav"
	if not ResourceLoader.exists(path):
		return
	lastPlayed[Rname] = now
	var player:AudioStreamPlayer = AudioStreamPlayer.new()
	player.stream = load(path)
	player.pitch_scale = randf_range(0.96, 1.04) ##매번 똑같이 들리지 않게
	player.finished.connect(player.queue_free)
	Global.add_child(player) ##전투가 끝나도 소리는 끝까지 남
	player.play()
