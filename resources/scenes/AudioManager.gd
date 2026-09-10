extends Node 
##오토로드

var volume:float = 2

func setVolume(value):
	AudioServer.set_bus_volume_linear(0, value)
	volume = value
