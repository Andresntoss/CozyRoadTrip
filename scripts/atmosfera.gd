extends RefCounted
## Efeitos em pixels internos. A interface é desenhada fora destas camadas.
const Clima = preload("res://scripts/clima.gd")
const ESCURO := [Color("101831"),Color("424778"),Color("796490")]
const OCASO := [Color("74659e"),Color("ffac76"),Color("ffdd98")]
var c: Clima
var _pontos := PackedVector2Array()
var _ceu := 1.0

func _init(clima: Clima) -> void:
	c = clima
	var rng := RandomNumberGenerator.new()
	rng.seed = 4702
	for i in 640:
		_pontos.append(Vector2(rng.randf(),rng.randf()))

func ceu(dia: Color, i: int) -> Color:
	var tom := dia.lerp(ESCURO[i],c.noite).lerp(OCASO[i],c.horizonte*0.85)
	return tom.lerp(Color("8798a5").lerp(Color("1c2840"),c.noite),c.chuva*0.76)

func luz(carro := false) -> Color:
	var sombra := Color("8692b7") if carro else Color("414e82")
	return Color.WHITE.lerp(sombra,c.noite).lerp(Color("ffbf94"),c.horizonte*0.45) * Color.WHITE.lerp(Color("a9bed2"),c.chuva*0.65)

func estrelas(tela: Node2D,w: int) -> void:
	_ceu = c.noite*(1.0-c.chuva)*(1.0-c.neblina)
	if _ceu <= 0.01:
		return
	for i in mini(180,w/7):
		var p := _pontos[i]
		var brilho := (0.64+0.3*sin(c.tempo*1.7+i))*_ceu
		tela.draw_rect(Rect2(floor(p.x*w),floor(p.y*65),1,1),Color(0.95,0.96,1.0,brilho))
	if c.noite < 0.99:
		return
	var intervalo := 0.42 if c.tempestade else 37.0
	for atraso in range(2 if c.tempestade else 1):
		var n := floori(c.tempo/intervalo)-atraso
		var idade := c.tempo-n*intervalo
		if idade >= 0.78:
			continue
		var p := _pontos[posmod(n,640)]
		var inicio := Vector2(w*(0.21+0.78*p.x),p.y*19)
		for k in 18:
			var t := idade-k*0.014
			if t < 0:
				break
			var pos := inicio+Vector2(-165,59)*t
			var a := (1.0-k/18.0)*(1.0-smoothstep(0.4,0.78,idade))*_ceu
			tela.draw_rect(Rect2(pos.round(),Vector2(3,2 if k==0 else 1)),Color(0.86,0.95,1.0,a))

func bruma(tela: Node2D,w: int,altura: int,forca: float) -> void:
	if c.neblina <= 0.001:
		return
	var tom := Color("e6efea").lerp(Color("7986a5"),c.noite)
	tom.a = c.neblina*forca
	var base := float(altura)
	for i in 7:
		var y := base-12.0*i
		var a := tom
		a.a *= 1.0-i/7.0
		tela.draw_rect(Rect2(0,y-12,w,12),a)
	for i in 10:
		var p := _pontos[350+i]
		var x := fposmod(p.x*(w+240)-c.tempo*forca*38,w+240)-120
		tela.draw_circle(Vector2(x,altura-22+p.y*25).round(),75.0,Color(tom,tom.a*0.12))

func gotas(tela: Node2D,w: int,perto: bool,ritmo: float,distancia: float) -> void:
	if c.chuva <= 0.001:
		return
	var arrasto := 82.0 if perto else 48.0
	var v := Vector2(-30-arrasto*ritmo,244 if perto else 162)
	var cor := Color(0.75,0.88,1.0,c.chuva*(0.56 if perto else 0.34))
	for i in mini(300,w/(7 if perto else 4)):
		var p := _pontos[i+(300 if perto else 0)]
		var pos := Vector2(fposmod(p.x*(w+20)-30*c.tempo-arrasto*distancia,w+20),fposmod(p.y*154+v.y*c.tempo,154)-12)
		tela.draw_line(pos.round(),(pos+v*(0.035 if perto else 0.024)).round(),cor,1.0)

func farois(tela: Node2D,base: Vector2) -> void:
	if c.noite <= 0.01:
		return
	var p := base+Vector2(216,41)
	for i in 3:
		var alcance := 172-i*34
		var cor := Color(1.0,0.91,0.62,c.noite*0.19)
		var fim := Color(cor,0.0)
		tela.draw_polygon(PackedVector2Array([p+Vector2(0,-3),p+Vector2(alcance,-9+i*4),p+Vector2(alcance,36-i*5),p+Vector2(0,3)]),PackedColorArray([cor,fim,fim,cor]))
	tela.draw_circle(p,8,Color(1,0.86,0.52,c.noite*0.2))
	tela.draw_rect(Rect2(p-Vector2(4,3),Vector2(7,6)),Color(1,0.96,0.77,c.noite))
	tela.draw_rect(Rect2(base+Vector2(4,34),Vector2(3,6)),Color(1,0.18,0.09,c.noite))
