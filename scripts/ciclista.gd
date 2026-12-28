extends RefCounted
## Bicicleta em coordenadas locais do sprite de 72 × 66 px.
const TRAS := Vector2(14,51)
const FRENTE := Vector2(57,51)
const EIXO := Vector2(32,53)
const SELIM := Vector2(25,32)
const GARFO := Vector2(49,32)
const PNEU := Color("25252c")
const ARO := Color("aeb3b5")
const TUBO := Color("c73337")
const PELE := Color("efaf86")
const AZUL := Color("24498a")
const OURO := Color("ffcb32")
const RAIO := 13.0
const MARCHA := 0.78

static func joelho(quadril: Vector2, tornozelo: Vector2) -> Vector2:
	# Dois segmentos de 17 px. A dobra aponta para a frente da bicicleta.
	var d := tornozelo-quadril
	var altura := sqrt(maxf(0.0,289.0-d.length_squared()*0.25))
	return quadril+d*0.5+d.orthogonal().normalized()*altura

static func _barra(t: Node2D,a: Vector2,b: Vector2,cor: Color,largura: float) -> void:
	t.draw_line(a,b,cor,largura)
	t.draw_circle(a,largura*0.5,cor)
	t.draw_circle(b,largura*0.5,cor)

static func _roda(t: Node2D,p: Vector2,giro: float,luz: Color) -> void:
	t.draw_circle(p,13.1,PNEU*luz,false,2.8)
	t.draw_circle(p,11.8,ARO*luz,false,1.0)
	for i in 5:
		var raio := Vector2.from_angle(giro+PI*i/5.0)*11.5
		t.draw_line(p-raio,p+raio,Color(ARO*luz,0.58))
	t.draw_circle(p,2,PNEU*luz)
	t.draw_circle(p+Vector2.from_angle(giro)*11.5,1.25,OURO*luz)

static func _perna(t: Node2D,quadril: Vector2,angulo: float,luz: Color) -> void:
	var pedal := EIXO+Vector2.from_angle(angulo)*6.5
	var tornozelo := pedal+Vector2(-3,-4)
	var meio := joelho(quadril,tornozelo)
	var barra := quadril.lerp(meio,0.65)
	var ponta := pedal+Vector2(4,-1)
	t.draw_line(EIXO,pedal,ARO*luz,2)
	_barra(t,quadril,meio,PNEU*luz,7)
	_barra(t,meio,tornozelo,PNEU*luz,5)
	_barra(t,barra,meio,PELE*luz,5)
	_barra(t,meio,tornozelo,PELE*luz,3.6)
	_barra(t,quadril,barra,AZUL*luz,6)
	t.draw_line(barra,barra.direction_to(meio)*2+barra,Color("269761")*luz,6)
	_barra(t,tornozelo.lerp(meio,0.27),tornozelo,Color.WHITE*luz,3.8)
	_barra(t,tornozelo,ponta,PNEU*luz,5)
	_barra(t,tornozelo,ponta,OURO*luz,3)
	t.draw_line(pedal-Vector2(3,0),pedal+Vector2(4,0),PNEU*luz,2)

static func desenhar(t: Node2D,base: Vector2,tex: Texture2D,distancia: float,luz: Color) -> void:
	var giro := distancia/RAIO
	var fase := giro/MARCHA
	var pulso := roundf(0.65*sin(fase*2))
	var quadril := Vector2(25,25+pulso)
	t.draw_set_transform(base)
	_perna(t,quadril,fase+PI,luz.darkened(0.32))
	for p: Vector2 in [TRAS,FRENTE]:
		_roda(t,p,giro,luz)
	t.draw_polyline(PackedVector2Array([TRAS,SELIM,EIXO,GARFO,SELIM]),PNEU*luz,3)
	t.draw_polyline(PackedVector2Array([TRAS,SELIM,EIXO,GARFO,SELIM]),TUBO*luz,1.6)
	t.draw_line(TRAS,EIXO,TUBO*luz,2)
	t.draw_line(GARFO,FRENTE,TUBO*luz,2.6)
	t.draw_line(SELIM,quadril,PNEU*luz,2)
	t.draw_line(Vector2(18,26),Vector2(28,26),PNEU*luz,3)
	t.draw_polyline(PackedVector2Array([Vector2(6,35),Vector2(20,35),SELIM]),ARO*luz,1.6)
	t.draw_line(TRAS,Vector2(8,35),ARO*luz)
	t.draw_rect(Rect2(6,35,2,3),Color("fa5142")*luz)
	t.draw_line(TRAS-Vector2(0,1),EIXO-Vector2(0,4),PNEU*luz)
	t.draw_line(TRAS+Vector2(0,1),EIXO+Vector2(0,4),PNEU*luz)
	t.draw_circle(EIXO,4,ARO*luz,false,1.5)
	# Tronco e guidão vêm das poses originais. As pernas são articuladas.
	t.draw_texture_rect_region(tex,Rect2(0,pulso,72,25),Rect2(0,0,72,25),luz)
	t.draw_texture_rect_region(tex,Rect2(42,25+pulso,22,10),Rect2(42,25,22,10),luz)
	t.draw_line(GARFO,Vector2(52,29+pulso),PNEU*luz,2)
	_perna(t,quadril,fase,luz)
	t.draw_set_transform(Vector2.ZERO)
