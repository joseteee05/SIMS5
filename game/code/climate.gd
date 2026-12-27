extends RefCounted

enum {CLEAR, RAIN, STORM, FOG, SNOW, HAIL, HEAT, WIND, OVERCAST}
const NAMES=["Despejado","Lluvia","Tormenta","Niebla","Nieve","Granizo","Ola de calor","Viento","Cubierto"]
const ICONS=["Sol","Lluvia","Tormenta","Niebla","Nieve","Granizo","Calor","Viento","Nubes"]
const ADVICE=[
	"Buen tiempo para pasear por el barrio.",
	"Cuida tu comodidad en los trayectos a pie. El asfalto tarda en secarse.",
	"Busca refugio. El tráfico y los desplazamientos a pie van más despacio.",
	"La visibilidad es baja. Calcula más tiempo para llegar.",
	"Elige ropa de invierno para protegerte del frío.",
	"Es mejor quedarse a cubierto hasta que pase el granizo.",
	"La ropa de verano reduce el cansancio al caminar.",
	"Las rachas frenan los desplazamientos por la calle.",
	"Las nubes reducen la luz directa del sol."]
# Mean afternoon temperature by world and season, then local annual rainfall propensity.
const MAXIMA=[[18,28,15,4],[23,31,24,17],[17,29,17,5],[16,26,13,3],[9,20,7,-4],[27,32,28,24]]
const WET=[28,15,23,30,31,21]
const CLOUD=[.13,.85,1.,.72,.87,.97,.06,.37,.67]
const WATER=[0.,.78,1.,0.,0.,.64,0.,0.,0.]
const DRIVING=[1.,.78,.53,.55,.57,.45,.91,.77,.95]
const WALKING=[1.,.95,.85,.90,.81,.76,.9,.9,1.]
const FRONT=240

static func season_at(time,length):
	return (time/(1440*length))%4

# Fixed arithmetic lets the forecast, simulation, travel and restored games agree,
# without consuming the random sequence used for jobs or relationships.
static func draw(world,slot,salt=0):
	var n=((world+2)*374761393+slot*668265263+salt*1274126177)&0x7fffffff
	n=((n^(n>>13))*1274126177)&0x7fffffff
	return (n^(n>>16))%100

static func front(world,slot,length):
	var season=season_at(slot*FRONT,length)
	var block=slot%6
	if slot<=2: return CLEAR
	var chance=draw(world,slot)
	var wet=WET[world]+[5,-8,6,0][season]
	if season==1 and block in [2,3,4] and draw(world,slot/6,7)<22: return HEAT
	if block in [0,1] and chance>=84 and world!=5: return FOG
	if chance<wet:
		if season==3 and world not in [1,5]: return SNOW
		if chance<4 and season!=1 and world not in [1,5]: return HAIL
		if chance<10: return STORM
		return RAIN
	if chance<wet+11: return WIND
	if chance<wet+29: return OVERCAST
	return CLEAR

static func outfit(kind):
	match kind:
		SNOW,HAIL: return 7
		HEAT: return 8
	return -1

static func frame(world,time,length):
	var slot=time/FRONT
	var current=front(world,slot,length)
	var prev=front(world,slot-1,length)
	var minute=time%FRONT
	var t=smoothstep(0.,48.,float(minute))
	var season=season_at(time,length)
	var water=lerpf(WATER[prev],WATER[current],t)
	var wet=maxf(water,WATER[prev]*(1.-smoothstep(12.,165.,float(minute))))
	var clouds=lerpf(CLOUD[prev],CLOUD[current],t)
	var mist=lerpf(float(prev==FOG),float(current==FOG),t)
	var snow=lerpf(float(prev==SNOW),float(current==SNOW),t)
	var wind=lerpf(wind_at(world,slot-1,prev),wind_at(world,slot,current),t)
	var hour=(time%1440)/60.
	var hot=lerpf(float(prev==HEAT),float(current==HEAT),t)
	var base=MAXIMA[world][season]+draw(world,time/1440,3)%5-2.
	var temp=base-4.8+4.8*cos((hour-15.)*TAU/24.)-clouds*3.
	temp=lerpf(temp,maxf(temp+8.,35.+3.*sin((hour-8.)*PI/12.)),hot)
	temp=lerpf(temp,minf(temp,-1.),snow)
	var span=[12.9,14.7,11.8,9.7][season] if world!=5 else 12.5
	var sunrise=12.5-span*.5
	var sunset=12.5+span*.5
	var phase=(hour-sunrise)/span
	var altitude=sin(phase*PI)*[.88,1.10,.77,.56][season] if phase>=0 and phase<1 else -minf(.9,minf(absf(hour-sunrise),absf(hour-sunset))*.19)
	var day=smoothstep(-.13,.38,altitude)
	return {"kind":current,"day":day,"elevation":altitude,"azimuth":PI*(.5-phase),
		"rise":roundi(sunrise*60),"set":roundi(sunset*60),"temp":roundi(temp),
		"wind":wind,"water":water,"wet":wet,"snow":snow,"mist":mist,"clouds":clouds,
		"season":season,"icon":"Luna" if current==CLEAR and day<.24 else ICONS[current]}

static func wind_at(world,slot,kind):
	return float([6,16,42,3,12,32,4,53,11][kind]+draw(world,slot,1)%10)

static func expose(person,kind,wrapped=false):
	var equipped=wrapped or person.get("occasion",0)==outfit(kind)
	match kind:
		RAIN: person.needs[6]=maxf(0.,person.needs[6]-.9)
		STORM,HAIL,SNOW: person.needs[6]=maxf(0.,person.needs[6]-(.35 if equipped else 2.4))
		HEAT: person.needs[1]=maxf(0.,person.needs[1]-(.5 if equipped else 2.))
