extends RefCounted

const Climate=preload("climate.gd")
const HISTORY=48*60
const LIMIT_MM=160.

# Integrate the same hourly weather cells for every visit, including the two
# partial cells at the ends. Entering a city or loading a save needs no warm-up.
static func depth(world,time,length):
	if world in [1,5] or time<=0: return 0.
	var start=maxi(0,time-HISTORY)
	if Climate.season_at(time,length)!=3 and Climate.season_at(start,length)!=3: return 0.
	var mm=0.
	for hour in range(start/60,(time-1)/60+1):
		var begin=maxi(start,hour*60)
		var end=mini(time,(hour+1)*60)
		var weather=Climate.frame(world,hour*60+30,length)
		var deposit=weather.snow*(14.+minf(6.,weather.wind*.25))
		var thaw=maxf(weather.temp,0.)*(1.15+.62*weather.day)+weather.water*4.
		var erosion=.22+weather.wind*.018
		mm=clampf(mm+(deposit-thaw-erosion)*(end-begin)/60.,0.,LIMIT_MM)
	return mm

static func coverage(mm):
	return smoothstep(0.,54.,mm)

static func driving(mm):
	return lerpf(1.,.74,smoothstep(0.,80.,mm))
