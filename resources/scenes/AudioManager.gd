extends Node

var volume:float = 2

func setVolume(value):
	AudioServer.set_bus_volume_linear(0, value)
	volume = value
	Global.volume = volume
