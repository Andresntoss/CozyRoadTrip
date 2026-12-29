extends RefCounted
## Sprint com largada lançada. Velocidades em km/h e distâncias em metros.
enum Fase { LIVRE, CONTAGEM, CORRENDO, RESULTADO }
const RETORNO := 4.0
const META := 400.0
const PREMIO := 100
const LIMITES := [61.0,96.0,135.0,174.0,218.0]
const VERDE := 0.70
const FIM_VERDE := 0.91
# A janela encolhe geometricamente. O centro continua na mesma velocidade.
const JANELA_INICIAL := 31.0/13.0*(FIM_VERDE-VERDE)
const FATOR := 0.60
var fase := Fase.LIVRE
var tempo := 0.0
var marcha := 1
var velocidade := 30.0
var rival := 30.0
var metros := 0.0
var adversario := 0.0
var venceu := false
var aviso := ""
var efeito := 0.0
var bonus := 0.0
var perfeitas := 0
var modelo := 0
var inicio_x := 0.0
var teste := false
var saldo := 0
var retorno := 0.0
var velocidade_final := 0.0
var ritmo_final := 0.0
var intensidade_final := 0.0
var x_final := 0.0

func desacelerar(delta:float,cruzeiro:float) -> void:
	retorno = minf(1.0,retorno+delta/RETORNO)
	velocidade = lerpf(velocidade_final,cruzeiro,smoothstep(0,1,retorno))


func iniciar(tipo:int,desvio:float) -> void:
	retorno = 0.0
	modelo = tipo
	inicio_x = desvio
	fase = Fase.CONTAGEM
	tempo = 0
	marcha = 1
	velocidade = 30
	rival = 30
	metros = 0
	adversario = 0
	venceu = false
	efeito = 0
	bonus = 0
	perfeitas = 0
	aviso = ""

func giro() -> float:
	var base := 30.0 if marcha==1 else float(LIMITES[marcha-2])*0.85
	var faixa := float(LIMITES[marcha-1])-base
	var v := clampf((velocidade-base)/faixa,0,1)
	if marcha==1 or marcha==5:
		return v
	var centro := (VERDE+FIM_VERDE)*0.5
	var janela := JANELA_INICIAL*pow(FATOR,marcha-1)
	var largura := janela*(14.0-marcha)/faixa
	var inicio := centro-largura*0.5
	var fim := centro+largura*0.5
	# Acelera antes da faixa e atravessa o verde em velocidade constante.
	if v<inicio:
		var t := v/inicio
		var pico := (FIM_VERDE-VERDE)*inicio/(VERDE*largura)
		return VERDE*(0.45*t+0.55*pow(t,(pico-0.45)/0.55))
	if v<=fim:
		return remap(v,inicio,fim,VERDE,FIM_VERDE)
	return remap(v,fim,1.0,FIM_VERDE,1.0)

func intensidade() -> float:
	if fase==Fase.LIVRE:
		return 0.0
	if fase==Fase.RESULTADO:
		return intensidade_final*(1.0-smoothstep(0,1,retorno))
	return clampf((velocidade-30.0)/155.0,0.0,1.0)

func ritmo_visual() -> float:
	if fase==Fase.LIVRE:
		return velocidade/30.0
	if fase==Fase.RESULTADO:
		return velocidade/30.0*(1.0+(ritmo_final-1.0)*(1.0-smoothstep(0,1,retorno)))
	var pulso := maxf(0.0,(efeito-0.5)/0.3) if bonus>0 else 0.0
	return velocidade/30.0*(1.0+0.84*intensidade()+0.22*pulso)

func trocar() -> void:
	if fase!=Fase.CORRENDO or marcha>=5 or efeito>0.32:
		return
	var rpm := giro()
	efeito = 0.8
	if rpm<VERDE:
		aviso = "Cedo demais"
		bonus = -8
	elif rpm>FIM_VERDE:
		aviso = "Tarde demais"
		bonus = -5
	else:
		aviso = "Perfeita!"
		bonus = 5
		perfeitas += 1
	marcha += 1

func avancar(delta:float) -> void:
	if fase==Fase.CONTAGEM:
		tempo += delta
		if tempo<3:
			return
		delta = tempo-3
		tempo = 0
		fase = Fase.CORRENDO
	# Subpassos limitam a diferença entre taxas de quadros.
	while delta>0 and fase==Fase.CORRENDO:
		var dt := minf(delta,1.0/120.0)
		delta -= dt
		var impulso := bonus if efeito>0 else 0.0
		efeito = maxf(0,efeito-dt)
		velocidade = minf(LIMITES[marcha-1],velocidade+(14.0-marcha+impulso)*dt)
		var aceleracao := 11.5 if modelo==0 else 12.3
		if rival>105:
			aceleracao = 10.4 if modelo==0 else 9.0
		rival = minf(201,rival+aceleracao*dt)
		var passo := minf(dt,minf((META-metros)*3.6/velocidade,(META-adversario)*3.6/rival))
		tempo += passo
		metros += velocidade*passo/3.6
		adversario += rival*passo/3.6
		if passo<dt or maxf(metros,adversario)>=META:
			venceu = metros>adversario
			velocidade_final = velocidade
			intensidade_final = intensidade()
			ritmo_final = ritmo_visual()*30.0/velocidade
			fase = Fase.RESULTADO

func deslocamento() -> float:
	if fase==Fase.CONTAGEM:
		return inicio_x*(1.0-smoothstep(0,1,tempo))
	return clampf((adversario-metros)*5.0,-185,185)
