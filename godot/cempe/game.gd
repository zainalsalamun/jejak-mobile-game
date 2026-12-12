extends Node2D

const BG = preload("river.png")
const HERO = [preload("hero0.png"), preload("hero1.png"), preload("hero2.png")]
const KID = preload("kid.png")
const FRIENDS = [preload("friend8.png"),preload("friend9.png"),preload("friend10.png")]
const BANKS = [Vector2(60,540),Vector2(750,948),Vector2(1137,1325),Vector2(1540,1670)]
const BUTTONS = [Vector2(84,636),Vector2(204,636),Vector2(1184,624),Vector2(1050,642),Vector2(1212,60)]
var held := {}
var x := 320.0
var speed := 0.0
var face := 1
var clock := 0.0
var stride := 0.0
var bank := 0
var air := -1.0
var height := 0.0
var landing := 1.0
var falling := -1.0
var rescue := -1.0
var light := false
var paused := false
var camera := 0.0
var takeoff := 0
var jump_buffer := 0.0
var splash := AudioStreamPlayer.new()
var music := AudioStreamPlayer.new()

var vertical := 0.0
var grace := 0.0
var jump_down := false
var running := 0.0
var follow := 320.0
var otter := 510.0
var call_time := 0.0
var impact := Vector2.ZERO
var leaves := [false,false,false]
var treasures := [Vector2(635,359),Vector2(1040,355),Vector2(1430,358)]
var landscape := Sprite2D.new()
var water := ShaderMaterial.new()
var flash := 0.0
var last_pick := Vector2.ZERO

func _ready():
	landscape.texture = BG
	landscape.centered = false
	landscape.z_index = -1
	water.shader = preload("valley.gdshader")
	landscape.material = water
	add_child(landscape)
	add_child(splash)
	splash.stream = preload("splash.wav")
	add_child(music)
	music.stream = preload("stream.wav")
	music.finished.connect(_loop_music)
	music.play()

func _loop_music():
	music.play()

func _exit_tree():
	music.stop()
	splash.stop()

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		held.clear()

func button_position(i:int) -> Vector2:
	var extra := get_viewport_rect().size - Vector2(1280,720)
	return BUTTONS[i] + Vector2(extra.x if i >= 2 else 0.0, extra.y if i != 4 else 0.0)

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_SPACE,KEY_UP,KEY_W]: press(2)
		if e.keycode in [KEY_E,KEY_ENTER]: press(3)
		if e.keycode in [KEY_ESCAPE,KEY_P]: press(4)
		if e.keycode == KEY_R: get_tree().reload_current_scene()
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		if e is InputEventScreenTouch and not e.pressed:
			held.erase(e.index)
			return
		var key := -1
		for i in BUTTONS.size():
			if e.position.distance_to(button_position(i)) < (54 if i != 2 else 70): key = i
		if e is InputEventScreenTouch:
			if key >= 0: press(key)
			elif not paused:
				var point := landscape.to_local(e.position)
				if point.distance_to(Vector2(213,400)) < 100 and bank==0: press(3)
				elif point.distance_to(Vector2(1801,430)) < 95 and bank==3: press(3)
				elif point.distance_to(Vector2(otter,595)) < 90: call_time = 2.5
		held[e.index] = key

func press(key):
	if key == 4:
		paused = not paused
		music.stream_paused = paused
		held.clear()
		queue_redraw()
		return
	if paused or falling >= 0: return
	if key == 2 and rescue < 0: jump_buffer = .14
	if key == 3:
		if rescue >= 2.3: get_tree().reload_current_scene()
		elif rescue < 0 and bank == 3 and air < 0 and x >= 1580:
			rescue = 0
			face = 1
			speed = 0
		elif rescue < 0 and bank in [1,2]: call_time = 2.5
		elif rescue < 0: light = not light

func _physics_process(dt):
	if paused: return
	var direction := int(held.values().has(1) or Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D))-int(held.values().has(0) or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A))
	jump_down = held.values().has(2) or Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W)
	step(dt,direction)
	queue_redraw()

func step(dt:float, direction:int):
	clock += dt
	landing += dt
	flash = maxf(0,flash-dt)
	call_time = maxf(0,call_time-dt)
	follow = lerpf(follow,x+speed*.13,1-exp(-9*dt))
	var target := x if falling>=0 else x+170
	if call_time>0: target = [510,1040,1430,1570][bank]
	otter = move_toward(otter,clampf(target,455,1680),dt*460)
	if rescue >= 0:
		x = move_toward(x,1670,230*dt)
		if x == 1670: rescue += dt
		else: stride += dt
	elif falling >= 0:
		falling += dt
		height = -minf(240,980*falling*falling)
		if falling > .68:
			x = [320,850,1230,1590][bank]
			speed = 0
			height = 0
			falling = -1
			face = 1
	else:
		var grounded := air < 0 and grace <= 0
		if jump_buffer > 0 and air < 0:
			air = 0
			grace = 0
			takeoff = bank
			vertical = 647
			jump_buffer = 0
			grounded = false
		jump_buffer = maxf(0,jump_buffer-dt)
		if grounded:
			running = minf(.34,running+dt) if direction else 0.0
			var pace := lerpf(178,370,smoothstep(.06,.34,running))
			speed = move_toward(speed,direction*pace,dt*(3200 if not direction else 2450))
		elif direction:
			speed = move_toward(speed,direction*370,dt*1120)
		else:
			speed = move_toward(speed,0,dt*48)
		if absf(speed)>5: face = 1 if speed>0 else -1
		var prev := x
		x = clampf(x+speed*dt,60,1670)
		if grounded: stride += absf(x-prev)/235
		if air >= 0:
			air += dt
			if not jump_down and vertical>360: vertical = 360
			vertical -= 1310*dt
			height += vertical*dt
			if height>0:
				for i in treasures.size():
					if not leaves[i] and Vector2(x,491-height).distance_to(treasures[i])<54:
						leaves[i] = true
						last_pick = treasures[i]
						flash = .4
				return
			height = 0
		for i in BANKS.size():
			if x >= BANKS[i].x-6 and x <= BANKS[i].y+6:
				if air >= 0:
					landing = 0
					impact = Vector2(x,489)
					splash.pitch_scale = 1.25
					splash.play()
				bank = i
				air = -1
				grace = 0
				return
		if air < 0 and grace < .085:
			grace += dt
			return
		grace = 0
		falling = 0
		air = -1
		running = 0
		splash.pitch_scale = .72
		splash.play()

func frame_index() -> int:
	if rescue > 2.28: return 489+absi(int((rescue-2.28)*60)%100-50)
	if rescue > 0: return 402+mini(137,int(rescue*60))
	if falling >= 0: return 149
	if air >= 0: return [87,182,277,87][takeoff]+clampi(int((647-vertical)*.051),0,65)
	if landing < .16: return [153,248,344,153][takeoff]+int(landing*60)
	if running>0 and running < .22 and landing>.2: return 21+int(running*80)
	if (absf(speed)>2 and (x<1670 or speed<0)) or rescue == 0: return 39+int(stride*60)%32
	return int(clock*15)%19

func label_at(pos:Vector2,s:String,size:int):
	var font = ThemeDB.fallback_font
	draw_string(font,pos-Vector2(font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5,-size*.32),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("fff3d2"))

func _draw():
	var view := get_viewport_rect().size
	var floor_y := view.y * (485.0 / 720.0)
	var zoom := maxf((1.15+.22*smoothstep(1550,1670,x))*view.y/720.0,view.x/1980.0)
	camera = clampf(follow-view.x*0.355/zoom,0,1982-view.x/zoom)
	draw_set_transform(Vector2(-camera*zoom,floor_y-491*zoom),0,Vector2.ONE*zoom)
	landscape.position = Vector2(-camera*zoom,floor_y-491*zoom)
	landscape.scale = Vector2.ONE*zoom
	water.set_shader_parameter("scroll",camera)
	water.set_shader_parameter("phase",clock)
	for i in treasures.size():
		if leaves[i]: continue
		var loc:Vector2 = treasures[i]+Vector2(0,5*sin(clock*4+i))
		draw_circle(loc,25,Color("ffdc493d"))
		draw_colored_polygon(PackedVector2Array([loc+Vector2(0,-16),loc+Vector2(11,0),loc+Vector2(0,16),loc+Vector2(-11,0)]),Color("ffce52"))
		draw_line(loc+Vector2(0,-11),loc+Vector2(-6,0),Color.WHITE,3,true)
	if flash>0: draw_arc(last_pick,12+(.4-flash)*115,0,TAU,32,Color(1,.85,.32,flash*2),3,true)
	for base in [395,475,780,910,1180,1280,1580,1640]:
		for blade in 9:
			var px:float = base+blade*4
			var bend := clampf((px-x)/30,-1,1)*maxf(0,1-absf(px-x)/65)*maxf(0,1-height/45)
			draw_line(Vector2(px,490),Vector2(px+sin(clock*3+blade)*3+bend*24,479-6*sin(blade)+absf(bend)*11),Color("b3bd54"),2,true)
	for n in 60:
		draw_circle(Vector2(fmod(n*113+clock*32,1990),240+190*sin(n*71)+12*sin(clock+n)),1.8,Color(1,.87,.43,.45+.2*sin(clock+n)))
	draw_texture_rect(FRIENDS[int(light)],Rect2(103,272,220,220),false)
	var lamp := Vector2(282,418) if light else Vector2(273,363)
	for radius in range(110,0,-5): draw_circle(lamp,radius,Color(1,.78,.2,.034))
	if light:
		draw_colored_polygon(PackedVector2Array([lamp,Vector2(900,482),Vector2(770,513)]),Color(1,.8,.2,.15))
		for center in [850,1230]:
			for offset in [-14,14]: draw_circle(Vector2(center+offset,485),9,Color("fff3ab"))
	var bx := otter
	if call_time>0:
		var mark := Vector2([500,915,1295,1600][bank],447+6*sin(clock*6))
		label_at(mark,"Lompat!",24)
	draw_texture_rect(FRIENDS[2],Rect2(bx-92,491+9*sin(clock*7),184,184),false)
	for n in 45:
		var p := fmod(clock*1.8+n*.37,1)
		draw_circle(Vector2(bx+69-p*210,608-24*sin(p*PI)*sin(n*4)),2+n%3,Color("ccf6ffba"))
	var kid_frame := 42+mini(137,int(rescue*60)) if rescue>0 else int(clock*60)%42
	if rescue>2.28: kid_frame = 129+absi(int((rescue-2.28)*60)%100-50)
	draw_texture_rect_region(KID,Rect2(1701,361,200,150),Rect2(kid_frame%12*200,floori(kid_frame/12.0)*150,200,150))
	if falling<0: draw_circle(Vector2(x,490),14,Color("10242c66"))
	if landing<.48:
		for n in 30: draw_circle(Vector2(impact.x+sin(n*44)*(20+landing*96),489-landing*(.48-landing)*(80+n*6)),2,Color("e7fbff"))
	var f := frame_index()
	draw_set_transform(Vector2((x-camera)*zoom,floor_y-height*zoom),0,Vector2(face,1)*zoom)
	draw_texture_rect_region(HERO[floori(f/180.0)],Rect2(-120,-215,240,224),Rect2(f%15*240,floori(f%180/15.0)*224,240,224))
	draw_set_transform(Vector2.ZERO)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("082229dc")
	panel.set_corner_radius_all(31)
	draw_style_box(panel,Rect2(32,30,350,62))
	draw_circle(Vector2(65,61),10,Color("f8cc67"))
	var mission := "Selamatkan Cempe"
	if bank in [1,2]: mission = "Panggil Banyu"
	if call_time>0: mission = "Ikuti Banyu"
	if falling>=0: mission = "Coba lagi!"
	elif rescue>=.75: mission = "Cempe ditemukan!"
	elif bank==3 and x>=1580: mission = "Elus Cempe"
	label_at(Vector2(222,61),mission,25)
	draw_style_box(panel,Rect2(392,30,118,62))
	draw_circle(Vector2(418,61),9,Color("ffce52"))
	label_at(Vector2(465,61),str(leaves.count(true))+" / 3",23)
	for i in BUTTONS.size():
		var at:Vector2 = button_position(i)
		var active := held.values().has(i) or (i==3 and (light or bank==3))
		var radius := [48,48,62,48,32][i] as int
		draw_circle(at,radius,Color("df9e32ef") if active else Color("081b25ad"))
		draw_arc(at,radius,0,TAU,64,Color("ffe1a3"),2,true)
		if i<3:
			var d := Vector2.RIGHT.rotated([PI,0,-PI/4][i])
			draw_line(at-d*21,at+d*21,Color.WHITE,5,true)
			for side in [-1,1]: draw_line(at+d*21,at+d*4+d.orthogonal()*side*17,Color.WHITE,5,true)
		elif i==3:
			if rescue>=2.3: label_at(at,"Ulang",22)
			elif bank==3: label_at(at,"Elus",22)
			elif bank in [1,2]: label_at(at,"Banyu",20)
			elif bank==0: label_at(at,"Luma",22)
			else:
				for a in 4: draw_line(at,at+Vector2.RIGHT.rotated(a*PI/2)*22,Color.WHITE,4,true)
				draw_arc(at,11,0,TAU,4,Color.WHITE,3,true)
		elif paused: draw_colored_polygon(PackedVector2Array([at+Vector2(-7,-12),at+Vector2(13,0),at+Vector2(-7,12)]),Color.WHITE)
		else:
			for side in [-6,6]: draw_rect(Rect2(at+Vector2(side-2,-11),Vector2(5,22)),Color.WHITE)
	if paused: label_at(view*0.5,"Jeda",52)


