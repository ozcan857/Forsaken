extends "res://Scripts/HarborSky.gd"

signal ended
signal coda_started
const LENGTH=26.0
const FOG_LENGTH=41.0
const LOGO_IN=35.0
const CUTS=[5.7,11.7,17.7]
const BELL=preload("res://Assets/Forsaken/SFX/pier_bell.wav")
const STEP=preload("res://Assets/Forsaken/SFX/footstep.wav")
const WAVE=preload("res://Assets/Forsaken/SFX/splash.wav")
const FOGBOUND=[
	[.75,4.85,"Son kapıda çanı bir kez çaldım.","At the last gate, I rang the bell once."],
	[6.1,9.35,"Sisin içinden bir çan cevap verdi.","A bell answered from the fog."],
	[9.55,11.4,"Sonra sessizlik.","Then silence."],
	[12.2,14.66,"Su çekildiğinde izler hâlâ oradaydı.","When the tide went out, the tracks were still there."],
	[14.89,17.34,"Hiçbiri geri dönmüyordu.","Not one led back."],
	[18.35,21.8,"O gece iskeleden ayrılmadım.","I stayed on the pier that night."],
	[22.35,25.22,"Çanı bir kez daha çaldım.","I rang the bell once more."],
	[26.65,28.5,"O an anladım.","Then I understood."],
	[28.85,31.45,"Kaybolan onlar değildi.","They weren’t the ones who were lost."],
	[31.95,34.55,"Terk edilen bendim.","I was the one forsaken."]]
var english:=false
var subtitle:Label
var surf:AudioStreamPlayer
var finished:=false

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	size=Vector2(1152,648)
	subtitle=Label.new()
	subtitle.position=Vector2(0,524)
	subtitle.size=Vector2(1152,74)
	subtitle.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	subtitle.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color",PAPER)
	subtitle.add_theme_font_size_override("font_size",29)
	subtitle.add_theme_constant_override("outline_size",5)
	subtitle.add_theme_color_override("font_outline_color",NIGHT)
	add_child(subtitle)
	surf=AudioStreamPlayer.new()
	surf.stream=get_node("/root/AudioManager").harbor.stream
	surf.volume_db=-25
	add_child(surf)
	surf.play()

func sound(sample,db,pitch):
	var emitter=AudioStreamPlayer.new()
	emitter.stream=sample
	emitter.volume_db=db
	emitter.pitch_scale=pitch
	add_child(emitter)
	emitter.finished.connect(emitter.queue_free)
	emitter.play()

func _process(delta):
	if finished:return
	var last=clock
	clock+=delta
	if clock>=FOG_LENGTH:
		finished=true
		ended.emit()
		return
	surf.volume_db=-15-19*(1-smoothstep(0,1,clock)+smoothstep(24.8,26,clock))
	for cue in [[1.8,BELL,-5,.82],[6.52,BELL,-10,1.08],[11.96,WAVE,-15,.65]]:
		if last<cue[0] and clock>=cue[0]:sound(cue[1],cue[2],cue[3])
	if last<22.75 and clock>=22.75:sound(BELL,-7,.82)
	if last<LENGTH and clock>=LENGTH:
		surf.stop()
		coda_started.emit()
		subtitle.position.y=287
		subtitle.add_theme_constant_override("outline_size",0)
		subtitle.add_theme_font_size_override("font_size",35)
	subtitle.visible=false
	for cue in FOGBOUND:
		if clock>=cue[0] and clock<cue[1]:
			subtitle.text=cue[3 if english else 2]
			var duration=.48 if cue[0]>=LENGTH else .24
			subtitle.modulate.a=clampf(minf(clock-cue[0],cue[1]-clock)/duration,0,1)
			subtitle.visible=true
			break
	queue_redraw()

func sailor(x,y,k,left=false,frame=0):
	draw_set_transform(Vector2(x,y),0,Vector2(-k if left else k,k))
	draw_texture_rect_region(AARON,Rect2(-40,-104,80,110),Rect2(frame*80,0,80,110))
	draw_set_transform(Vector2.ZERO)

func bell_at(x,y,t):
	var elapsed=maxf(0,t)
	var swing=sin(elapsed*7)*.48*exp(-elapsed*1.7)
	draw_set_transform(Vector2(x,y),swing)
	box(-5,0,10,22,NIGHT)
	box(-3,1,6,18,GLINT)
	dot(8*sin(elapsed*10)*exp(-elapsed),61,8,Color("9d5a32"))
	for i in 10:
		var w=12+i*i*.22
		box(-w,13+i*5,w*2,6,Color("be7535"))
		box(-w+5,13+i*5,7,5,GLINT)
		box(w-9,13+i*5,8,5,Color("81442b"))
	box(-35,55,70,7,SUN)
	draw_set_transform(Vector2.ZERO)
	if t>=0 and elapsed<1.6:
		for i in 2:
			var r=elapsed*108+i*25
			draw_arc(Vector2(x,y+45),r,0,TAU,70,Color(GLINT,.42*(1-elapsed/1.6)),2)

func pull(x,y,t,side):
	var reach=smoothstep(-.63,-.12,t)*(1-smoothstep(.17,.62,t))
	var dip=26*smoothstep(-.11,.04,t)*(1-smoothstep(.05,.21,t))
	var swing=sin(maxf(0,t)*7)*.48*exp(-maxf(0,t)*1.7)
	var cord=Vector2(x,y)+Vector2(0,64).rotated(swing)
	var end=Vector2(x+side*(25*reach+12*swing),y+128+dip)
	line(cord,end,Color("c5a067"),3)
	dot(end.x,end.y,5,GLINT)
	if reach>0:
		var elbow=Vector2(x+side*61,y+148)
		var hand=elbow.lerp(end,reach)
		line(elbow,hand,Color("422e28"),15)
		line(elbow,hand,Color("b17d58"),10)
		box(hand.x-6,hand.y-6,12,12,Color("d6a16d"))

func gate():
	var t=clock
	var x=589
	var open=smoothstep(2.1,5.32,t)
	sky(812,159,327)
	sea(327,812)
	haze(325,1.2)
	for i in range(-4,5):
		var u=x+i*144
		var h=322-abs(i)*43
		box(u-73,455-h,146,h,DEEP)
		box(u-75,446-h,150,10,ROCK)
		dot(u,503-h,42,NIGHT)
		box(u-42,503-h,84,h,NIGHT)
	for i in 6:box(x-138+i*15,131-i*11,276-i*30,12,DEEP)
	for side in [-1,1]:
		pillar(x+side*130-25,454,50,318,Color("163849"))
		pillar(x+side*321-21,454,42,211,DEEP)
	box(x-104,138,208,310,NIGHT)
	draw_arc(Vector2(x,267),87,PI,TAU,48,ROCK,12)
	for side in [-1,1]:box(x+side*87-6,267,12,185,ROCK)
	var lid=1-smoothstep(2.1,3.35,t)
	halo(Vector2(x,224),69*lid,Color("4cfbce"))
	for i in range(-20,21):
		var h=lid*17*(1-absf(i/20.0)**1.6)
		box(x+i*2,224-h,2,h*2,Color("8be2c2"))
	box(x-4,208,8,32,NIGHT)
	var wing=72*open
	if wing>0:
		box(x-wing,275,wing*2,175,Color("32535c"))
		for i in 18:box(x-wing,275+9*i,wing*2,10,Color(FOG,i*.044))
		halo(Vector2(x,359),150*open,FOG)
	for i in 4:
		var u=x+[-391,-167,167,391][i]
		var v=303
		box(u-14,v-19,28,38,NIGHT)
		if (beacons & (1<<i)) and t>2.24+i*.38:
			halo(Vector2(u,v),78,SUN)
			box(u-10,v-15,20,30,SUN)
			box(u-5,v-11,10,22,PAPER)
	sea(461-64*open,x)
	haze(412,1.07)
	pier(-251,466)
	box(354,240,16,226,Color("4f3b32"))
	box(274,239,110,13,Color("88583a"))
	bell_at(311,250,t-1.8)
	sailor(172+70*minf(1,t/1.55),471,1.4,false,1+int(t*6)%2 if t<1.55 else 0)

	pull(311,250,t-1.8,-1)

func vessel(x,y,k,phase,lit):
	var bob=sin(clock*1.73+phase)*4
	draw_set_transform(Vector2(x,y+bob),.022*sin(clock*1.4+phase),Vector2(k,k))
	box(-18,-157,6,156,Color("4b322b"))
	var wind=sin(clock*2+phase)*4
	poly([Vector2(-10,-136),Vector2(58+wind,-36),Vector2(-10,-39)],Color("c9b995"))
	poly([Vector2(-21,-122),Vector2(-68+wind,-29),Vector2(-21,-40)],Color("897967"))
	poly([Vector2(-16,-155),Vector2(-71,-150+wind),Vector2(-52,-143),Vector2(-70,-133+wind),Vector2(-16,-139)],Color("9d4336"))
	line(Vector2(-15,-143),Vector2(82,0),INK,2)
	if lit:
		box(60,-49,4,54,DEEP)
		halo(Vector2(61,-41),46,SUN)
		box(55,-48,13,15,SUN)
		box(58,-45,6,10,PAPER)
	draw_texture_rect(SHIP,Rect2(-96,-33,192,64),false)
	draw_set_transform(Vector2.ZERO)
	for i in 15:
		box(x-80*k+sin(i+clock)*13,y+28*k+i*5+bob,k*(150-i*8),3,Color(NIGHT,.55-i*.033))
		if lit:box(x+61*k+sin(i*19+clock*2)*13,y+31*k+i*5+bob,6+i,2,Color(GLINT,.55-i*.033))
	for i in 12:box(x-k*95+i*16*k,y+25*k+sin(i+clock*4)*3+bob,25*k,3,Color(FOG,.66))

func answer(t):
	sky(858-t*8,165,343)
	sea(343,858-t*8)
	vessel(193+t*43,370,.65,0,t>.8)
	haze(336,1.3)
	var mist=.63+.31*smoothstep(2,6,t)
	for i in 60:
		var strength=smoothstep(0,21,i)*(1-smoothstep(41,59,i))
		box(0,80+i*8,1152,8,Color(DEEP,mist*.74*strength))
	haze(320,2.4*mist)
	haze(370,2.4*mist)
	pier(805,468)
	lantern(1057,468)
	sailor(965,474,1.75,true)
	haze(520,.54)
func footprint(x,y,k,side,angle):
	draw_set_transform(Vector2(x,y),angle,Vector2(k*side,k))
	for n in 2:
		var c=Color("9a9274") if n==0 else Color("192f38")
		var d=3 if n==0 else 0
		dot(2,14+d,7,c)
		poly([Vector2(-4,13+d),Vector2(-8,-1+d),Vector2(-10,-13+d),Vector2(9,-13+d),Vector2(7,0+d),Vector2(4,10+d)],c)
		dot(-1,-10+d,10,c)
		for j in 5:dot(-8+j*4.6,-24+j*j*.36+d,3.4-j*.36,c)
	draw_set_transform(Vector2.ZERO)

func shore(t):
	for i in 33:box(0,i*20,1152,21,Color("355258").lerp(Color("746757"),i/34.0))
	for i in 660:
		var x=(i*711+i*i*23+int(sin(i)*71)+1400)%1152
		var y=(i*311+int(sin(i*22)*77)+100)%660
		box(x,y,3+i%19,2+i%4,Color(NIGHT,.08+i%5*.031))
		if i%17==0:
			dot(x,y,3+i%8,Color("314447"))
			box(x-2,y-3,5,2,Color("a19b7b"))
	for row in 2:
		for j in 9:
			var side=1 if j%2==0 else -1
			var y=79+j*64+row*17
			var k=(.74+y/730.0)*(.68 if row else 1.0)
			var x=450+row*196+side*24*k+sin(j*.73)*27
			footprint(x,y,k,side,side*.12+sin(j)*.1)
	var waterline=560-477*smoothstep(.0,4.8,t)+14*sin(t*1.6)
	for i in 288:
		var x=i*4
		var y=waterline+21*sin(i*.04+t)+8*sin(i*.12+.7*t)+3*cos(i*.4)
		box(x,0,4,y,Color("16394b"))
		box(x,y-69,4,72,Color("265968"))
		box(x,y-17,4,26,Color("598688"))
		box(x,y+4,4,5+i%4,Color("bfd3bd"))
		box(x,y+12+i%8,4,2,Color(FOG,.57))
	for i in 165:
		var y=(i*53)%570
		if y<waterline-34:box((i*31)%1152,y+sin(i+clock*3)*4,5+i%50,2,Color(FOG,.35))

func home(t):
	var morning=0.0
	sky(718,194,341)
	for i in 40:box(0,8*i,1152,8,Color(Color("fc9b72"),morning*.56*(i/40.0)**2))
	sea(341,718)
	for row in 2:
		for i in 8:
			var x=15+i*69+row*23
			house(x,281+row*38,73,52+i*17%55,false,ROCK if row==0 else DEEP)
	box(0,319,588,16,NIGHT)
	for i in 19:box(i*32,335,7,44,NIGHT)
	haze(315,1.55-.9*morning)
	boat(318,452,1.45)
	haze(359,2.2)
	pier(432,445)
	pier(1080,445)
	lantern(1010,445)
	box(714,240,15,205,Color("4f3b32"))
	box(710,238,110,13,Color("88583a"))
	bell_at(793,249,t-5.05)
	sailor(874,450,1.5,true)
	pull(793,249,t-5.05,1)
	haze(507,.53)

func _draw():
	if clock>=LENGTH:
		box(0,0,1152,648,Color.BLACK)
		if clock>=LOGO_IN:
			# Center the same 505 x 86 pixel wordmark drawn in the main menu.
			draw_set_transform(Vector2(266,196))
			wordmark()
			draw_set_transform(Vector2.ZERO)
			var opacity=smoothstep(LOGO_IN,38.0,clock)*(1-smoothstep(40.0,FOG_LENGTH,clock))
			box(0,0,1152,648,Color(Color.BLACK,1-opacity))
		return
	if clock<5.7:gate()
	elif clock<11.7:answer(clock-5.7)
	elif clock<17.7:shore(clock-11.7)
	else:home(clock-17.7)
	for i in 32:
		box(0,i*4,1152,4,Color(NIGHT,.31*(1-i/32.0)))
		box(0,647-i*6,1152,6,Color(NIGHT,.90*(1-i/32.0)))
	box(0,0,1152,38,NIGHT)
	box(0,610,1152,38,NIGHT)
	var fade=maxf(1-smoothstep(0,.7,clock),smoothstep(24.9,LENGTH,clock))
	for cut in CUTS:fade=maxf(fade,1-smoothstep(0,.28,absf(clock-cut)))
	box(0,0,1152,648,Color(NIGHT,fade))
	if clock>24.9:box(0,0,1152,648,Color(Color.BLACK,fade))
