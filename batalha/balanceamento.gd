extends Resource
## Perfil compartilhado. As porcentagens são frações de 1.

@export_group("Balanceamento • Dano")
@export_range(0.01, 3.0) var k: float = 0.75
@export_range(0.1, 5.0) var expoente: float = 1.5
@export var minimo: int = 1
@export var stab: float = 1.2
@export var fraqueza: float = 1.5
@export var resistencia: float = 0.75
@export var multiplicador_critico: float = 1.25
@export var chances: PackedFloat64Array = PackedFloat64Array([0.05, 0.15, 0.30, 0.50, 1.0])

@export_group("Balanceamento • Treinamento")
@export var iv_max: int = 20
@export var ev_max: int = 20
@export var ev_total: int = 40
@export var bonus_iv: float = 0.005
@export var bonus_ev: float = 0.01
@export var ev_linhagem: int = 5
@export var ev_tipo: int = 3
@export var ev_outro: int = 2
@export var custo_evolucao: int = 1

@export_group("Balanceamento • Estágios e status")
@export var limite: int = 3
@export var passo: float = 0.10
@export var passo_spd: float = 0.05
@export var queimadura_atk: float = 0.20
@export var paralisia_spd: float = 0.25
@export var queimadura_hp: float = 0.05
@export var veneno_hp: float = 0.10

@export_group("Balanceamento • Passivas")
@export var absorcao: float = 0.20
@export var cura_parceiro: float = 0.15
@export var limiar_brasa: float = 0.50
@export var bonus_brasa: float = 0.30
@export var crit_brasa: int = 2
@export var protecao_propria: float = 0.20
@export var protecao_aliado: float = 0.15
@export var vento_spd: float = 0.10
@export var chance_esporos: float = 0.20
@export var regeneracao: float = 0.05
@export var chama_errante: float = 0.20

@export_group("Balanceamento • Fadiga")
@export var inicio: int = 11
@export var inicial: float = 0.05
@export var incremento: float = 0.05

@export_group("Debug")
@export var variar: bool = false
@export var piso: float = 0.90
@export var teto: float = 1.0
