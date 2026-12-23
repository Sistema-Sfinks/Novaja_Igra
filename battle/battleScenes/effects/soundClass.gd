extends Object
class_name soundClass ##효과음. soundClass.play("shot")처럼 어디서나 한 줄로 부름

const FOLDER:String = "res://assets/sounds/"
const SAMEGAP:int = 45 ##같은 소리가 이 시간(ms) 안에 겹치면 하나만. 자동소총, BTR 때문

static var lastPlayed:Dictionary[String, int]

static func play(Rname:String)->void: ##파일이 없으면 조용히 넘어감
	var path:String = FOLDER + Rname + ".wav"
	var now:int = Time.get_ticks_msec()
	if not ResourceLoader.exists(path) or now - lastPlayed.get(Rname, -SAMEGAP) < SAMEGAP:
		return
	lastPlayed[Rname] = now
	var player:AudioStreamPlayer = AudioStreamPlayer.new()
	player.stream = load(path)
	player.pitch_scale = randf_range(0.94, 1.06) ##매번 똑같이 들리지 않게
	player.finished.connect(player.queue_free)
	Global.add_child(player) ##전투가 끝나도 소리는 끝까지 남
	player.play()
