extends SceneTree
const Main = preload("res://scripts/main.gd")
const Racha = Main.Racha
var erros := 0
func verificar(ok:bool,caso:String) -> void:
	if not ok:
		push_error(caso)
		erros += 1
func _initialize() -> void:
	testar.call_deferred()
func testar() -> void:
	var jogo := Main.new()
	jogo.salvamento = Main.Salvamento.new()
	jogo.salvamento.pode_gravar = false
	root.add_child(jogo)
	var m := jogo._mundo
	var r := m.racha
	var t := m.trafego
	m.largura = 960
	var saldo := 0
	for tipo in 2:
		for alvo:float in [0.8,0.2,1.1,1.0]:
			t.iniciar(tipo,960)
			t.avancar(10,960,2)
			m._process(0.01)
			m.hud.convite.pressed.emit()
			jogo._executar(KEY_SPACE)
			verificar(r.fase==Racha.Fase.CONTAGEM and r.marcha==1 and not m.pausado,"Contagem")
			m._process(3)
			for i in 1200:
				if r.giro()>=alvo:
					jogo._executar(KEY_SPACE)
				jogo._process(1.0/30)
				m._process(1.0/30)
				if r.fase==Racha.Fase.RESULTADO:
					break
			print(tipo," alvo ",alvo," distância ",r.metros," x ",r.adversario," tempo ",r.tempo)
			verificar(r.fase==Racha.Fase.RESULTADO and r.venceu==(alvo==0.8),"Resultado")
			if alvo==0.8:
				saldo += Racha.PREMIO
			m._process(0.1)
			verificar(r.saldo==saldo and jogo._j.d.km==0 and t.recuar==r.venceu,"Prêmio e viagem")
			jogo._process(5)
			verificar(r.fase==Racha.Fase.LIVRE and jogo._interface.visible,"Retorno")
	t.iniciar(2,960)
	jogo._correr()
	verificar(r.fase==Racha.Fase.LIVRE,"Ciclista")
	t.iniciar(0,960)
	t.avancar(10,960,2)
	jogo._correr()
	jogo._executar(KEY_ESCAPE)
	verificar(r.fase==Racha.Fase.LIVRE and jogo._inventario.quantidade("moeda")==saldo,"Cancelamento")
	m.pausado = true
	jogo._interface.debug.comandos[KEY_F3].pressed.emit()
	m._process(3)
	for i in 600:
		if r.giro()>=0.8:
			m.hud.troca.pressed.emit()
		m._process(1.0/30)
		if r.fase==Racha.Fase.RESULTADO:
			break
	verificar(r.venceu and jogo._inventario.quantidade("moeda")==saldo,"Treino sem prêmio")
	jogo._executar(KEY_ESCAPE)
	verificar(m.pausado,"Restaura pausa")
	print("Rachas • %d falhas" % erros)
	quit(int(erros>0))
