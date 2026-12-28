extends RefCounted
## Tráfego visual independente da coleção e dos sorteios de encontros.
enum Tipo { CHAMELEON, CASSETE, CICLISTA }
enum Fase { ESPERA, APROXIMACAO, LADO, SAIDA }
const NOMES := ["Chameleon 69","Cassete GTi","Ciclista"]
const FONTES := [
	preload("res://arte/trafego/chameleon_69.webp"),
	preload("res://arte/trafego/cassete_gti.webp"),
	preload("res://arte/trafego/ciclista_1.webp"),
	preload("res://arte/trafego/ciclista_2.webp")]
const REGIOES := [Rect2i(136,240,1080,344),Rect2i(112,216,1128,392),
	Rect2i(344,88,656,600),Rect2i(344,88,656,600)]
const LARGURAS := [202,181,72,72]
const EIXOS := [[Vector2(44,49),Vector2(162,49)],[Vector2(33,50),Vector2(145,50)]]
const DURACAO := 12.0
const AMPLITUDE := 92.0
var fase := Fase.ESPERA
var tipo := Tipo.CHAMELEON
var x := 0.0
var tempo := 0.0
var espera := 15.0
var giro := 0.0
var _passo := 0.0
var _velocidade := 0.0
var _origem := 0.0
var _rng := RandomNumberGenerator.new()
var _sprites: Array[Texture2D] = []
var _rodas: Array[Texture2D] = []

func _init() -> void:
	_rng.randomize()
	for i in FONTES.size():
		var img: Image = FONTES[i].get_image().get_region(REGIOES[i])
		if img.is_compressed():
			img.decompress()
		img.fix_alpha_edges()
		img.resize(LARGURAS[i],roundi(float(img.get_height())*LARGURAS[i]/img.get_width()),Image.INTERPOLATE_LANCZOS)
		_sprites.append(ImageTexture.create_from_image(img))
		if i < 2:
			for eixo: Vector2 in EIXOS[i]:
				var roda := img.get_region(Rect2i(Vector2i(eixo)-Vector2i(10,10),Vector2i(20,20)))
				for y in 20:
					for col in 20:
						if Vector2(col-9.5,y-9.5).length() > 9.6:
							roda.set_pixel(col,y,Color.TRANSPARENT)
				_rodas.append(ImageTexture.create_from_image(roda))

func iniciar(indice: int, largura: int) -> void:
	if indice < 0 or indice >= NOMES.size():
		return
	tipo = indice as Tipo
	tempo = 0
	giro = 0
	fase = Fase.APROXIMACAO
	_velocidade = _rng.randf_range(110,155)
	if tipo == Tipo.CICLISTA:
		x = largura+42.0
		_velocidade = _rng.randf_range(16,23)
	else:
		x = -112.0
	_origem = x
	_passo = maxf(1.0,(largura*0.5-AMPLITUDE-x)/_velocidade)

func _finalizar() -> void:
	fase = Fase.ESPERA
	espera = _rng.randf_range(35,75)

func avancar(delta: float, largura: int, ritmo: float) -> void:
	if fase == Fase.ESPERA:
		espera -= delta
		if espera <= 0:
			iniciar(_rng.randi_range(0,2),largura)
		return
	tempo += delta
	var estrada := ritmo*40.0
	if tipo == Tipo.CICLISTA:
		x -= (estrada-_velocidade)*delta
		if x < -42:
			_finalizar()
		return
	var anterior := x
	var centro := largura*0.5
	match fase:
		Fase.APROXIMACAO:
			var t := minf(tempo/_passo,1.0)
			x = lerpf(_origem,centro-AMPLITUDE,t*(2.0-t))
			if t >= 1:
				fase = Fase.LADO
				tempo = 0
		Fase.LADO:
			# Três meias oscilações, com saída à frente do jogador.
			x = centro-AMPLITUDE*cos(PI*3.0*minf(tempo/DURACAO,1.0))
			if tempo >= DURACAO:
				fase = Fase.SAIDA
				tempo = 0
		Fase.SAIDA:
			x += _velocidade*minf(tempo,1.0)*delta
			if x > largura+120:
				_finalizar()
	giro = fposmod(giro+(estrada*delta+x-anterior)/13.0,TAU)

func desenhar(tela: Node2D, frente: bool, luz: Color, noite: float) -> void:
	if fase == Fase.ESPERA or frente != (tipo==Tipo.CICLISTA):
		return
	var quadro := int(tipo)
	if frente:
		quadro += int(tempo*7.0)%2
	var tex := _sprites[quadro]
	var piso := 131 if frente else 106
	var base := Vector2(roundf(x-tex.get_width()*0.5),piso-tex.get_height())
	var raio := 32 if frente else 89
	tela.draw_rect(Rect2(x-raio,piso-3,2*raio,3),Color(0.05,0.04,0.08,0.27))
	tela.draw_texture(tex,base,luz)
	if frente:
		return
	for i in 2:
		tela.draw_set_transform(base+EIXOS[tipo][i],giro)
		tela.draw_texture(_rodas[tipo*2+i],Vector2(-10,-10),luz)
	tela.draw_set_transform(Vector2.ZERO)
	if noite>0:
		var farol := Vector2(187,37) if tipo==Tipo.CHAMELEON else Vector2(171,35)
		tela.draw_circle(base+farol,6,Color(1,0.85,0.5,0.22*noite))
		tela.draw_rect(Rect2(base+farol-Vector2(2,2),Vector2(5,4)),Color(1,0.95,0.76,noite))
