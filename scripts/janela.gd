extends RefCounted
## Tamanho, posição e estado da janela nativa.
const Duelo := preload("res://batalha/duelo_debug.gd")
const World := preload("res://scripts/world.gd")
const ALTURA_PAINEL := 160

var escala := 2
var _janela: Window

func _init(janela: Window) -> void:
	_janela = janela

## A base da janela fica presa no topo da barra de tarefas; o painel cresce para cima.
func estrada(_mundo: World, aberto: bool) -> void:
	var janela := _janela
	var tela := DisplayServer.get_primary_screen()
	var area := DisplayServer.screen_get_usable_rect(tela)
	escala = maxi(1, DisplayServer.screen_get_size(tela).y / 540)
	var cena: int = World.ALTURA_CENA
	var painel := ALTURA_PAINEL if aberto else 0
	var tamanho := Vector2i(area.size.x, (cena + painel) * escala)
	janela.size = tamanho
	janela.position = Vector2i(area.position.x, area.end.y - tamanho.y)

	_mundo.largura = ceili(float(area.size.x) / escala)
	_mundo.scale = Vector2(escala, escala)
	_mundo.position.y = painel * escala
	_mundo.queue_redraw()

func duelo() -> void:
	var area := DisplayServer.screen_get_usable_rect(DisplayServer.get_primary_screen())
	var largura := maxi(1, area.size.x)
	var altura := mini(area.size.y, ceili(Duelo.ALTURA * minf(1.35, largura / Duelo.LARGURA)))
	if altura > 0:
		_janela.size = Vector2i(largura, altura)
		_janela.position = Vector2i(area.position.x, area.end.y - altura)

func alternar_topo() -> void:
	_janela.always_on_top = not _janela.always_on_top
