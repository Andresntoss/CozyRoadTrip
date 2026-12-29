# Cozy Roadtrip • Contrato de integração

**Revisão 12 · 28/12/2026 · 0.0.17** · [Decisões](DECISOES.md) · [Bestiário](BESTIARIO.md)

Este documento descreve a organização modular da 0.0.17 após a refatoração. André define a direção do jogo. GPT mantém o conjunto durante o recesso do Claude. Conferir a `main` antes de editar e publicar nela as mudanças de rotina. Usar branches para trabalhos divergentes.

Mudanças em `docs/`, `project.godot` e no formato de salvamento dependem da aprovação de André. Manter a lógica de combate independente da interface. Usar sinais para eventos e chamadas diretas para consultas.

## Responsabilidades

| Módulo | Responsabilidade |
|---|---|
| [main.gd](scripts/main.gd) | Inicializa a cena única, conecta os módulos e coordena o relógio de viagem e os atalhos |
| [janela.gd](scripts/janela.gd) | Dimensiona e posiciona a janela da estrada e do duelo e alterna a exibição sempre no topo |
| [interface_estrada.gd](scripts/interface_estrada.gd) | Monta os controles da estrada, organiza o HUD e coordena os painéis |
| [painel_encontros.gd](scripts/painel_encontros.gd) | Exibe grupos e tentativas, pede confirmação de dispensa e emite `batalhar(indice)` |
| [sessao_duelo.gd](scripts/sessao_duelo.gd) | Prepara a equipe, preserva a pausa, registra o resultado e emite `voltar(grupo, venceu)` |
| [biomas.gd](scripts/biomas.gd) | Distribui peças por camada e célula com semente local, controla a transição de seis segundos e a prévia temporária |
| [world.gd](scripts/world.gd) e [velocimetro.gd](scripts/velocimetro.gd) | Desenham estrada, carro, velocidade, distância e progresso até o próximo marco especial |
| [clima.gd](scripts/clima.gd) e [atmosfera.gd](scripts/atmosfera.gd) | O relógio e a semente ficam no campo opcional `clima` do salvamento v3. O mundo desenha os efeitos por camada. A prévia é temporária e usa o mesmo relógio de fundo |
| [racha.gd](scripts/racha.gd) e [hud_racha.gd](scripts/hud_racha.gd) | Simulam o sprint e exibem convite, marchas, faixa ideal, progresso e resultado. O prêmio usa o item `moeda` do inventário |
| [trafego.gd](scripts/trafego.gd) | Controla o tráfego e desenha os veículos atrás do jogador e o ciclista à frente. O sinal `trafego_escolhido` do Debug dispara uma passagem. |
| [inventario.gd](scripts/inventario.gd) | Centraliza as quantidades, adiciona e consome agrados, grava e emite `mudou` |
| [recrutamento.gd](scripts/recrutamento.gd) | Gera e migra grupos, limita vagas, valida tentativas e entrega as capturas |
| [jornada.gd](criaturas/jornada.gd) | Mantém indivíduos, equipes, progressão, distância, estatísticas, diário e descobertas |
| [colecao.gd](criaturas/colecao.gd) | Apresenta as seis abas de Criaturas e os painéis independentes Viagem e Diário |
| [catalogo.tres](criaturas/catalogo.tres) | Define formas, linhagens, golpes, passivas e a matriz elemental por IDs estáveis |
| [motor.gd](batalha/motor.gd), [calculo.gd](batalha/calculo.gd) e [ia.gd](batalha/ia.gd) | Resolvem o combate sem depender da janela. O [perfil](batalha/balanceamento.tres) centraliza os parâmetros globais |
| [palco.gd](batalha/palco.gd) | Desenha a estrada, recorta as 28 poses comuns e as 28 poses Shiny sob demanda em memória e controla sombras e animações da batalha |
| [duelo_debug.gd](batalha/duelo_debug.gd) | Apresenta o duelo local e o selvagem. Emite `finalizado(motor_atual)` para a equipe personalizada e `sair` ao retornar |
| [salvamento.gd](scripts/salvamento.gd) | Carrega e grava o único arquivo versionado do jogo |

## Janela e controles

Godot 4.7.2 é a referência do projeto. Usar GDScript tipado, renderizador Compatibility e limite de 30 FPS. A faixa da estrada tem 135 px internos de altura. A largura acompanha a tela. Painéis acrescentam 160 px internos acima da estrada. A coleção usa 960 × 160 como referência e reduz a escala em janelas estreitas. O duelo usa uma área de referência de 1344 × 756.

| Controle | Ação |
|---|---|
| F1 e F2 | Informações técnicas e alternância de janela sempre visível |
| F4 ou clique no velocímetro | Alterna 60, 90 e 30 km/h |
| Espaço | Pausa ou retoma a viagem |
| F3 | Treina um racha sem prêmio. Durante o sprint, Espaço troca marcha e Esc sai |
| F5 | Abre ou fecha o duelo local. Em encontro ativo segue a confirmação de fuga |
| F6 e F7 | Adicionam um agrado e forçam um encontro comum para testes |
| Debug, abaixo do X | Executa os atalhos por clique e seleciona diretamente uma prévia de clima. Natural retoma o ciclo. O jogo não intercepta F8 |
| Esc | Fecha o painel, sai do duelo local ou pede confirmação de fuga no selvagem |

## Fluxo de viagem e encontros

1. `Main` compartilha a mesma instância de salvamento com o inventário, o recrutamento e a jornada. A jornada prepara os indivíduos antes de `Recrutamento.carregar(jornada)` migrar os grupos.
2. Somente em movimento, `Main` conta segundos para agrados e encontros comuns. `Jornada.avancar(km, inv, recruta)` recebe o incremento de distância calculado por `delta × km/h ÷ 3600`. Os intervalos atuais são 360 s por agrado e 600 s por grupo comum. O encontro especial usa múltiplos de 50 km. A barra mostra a distância no ciclo atual.
3. `encontrar(especial)` recusa a criação quando três grupos ocupam a reserva. As vagas incluem grupos vencidos com tentativas pendentes. Encontros não expiram. Se os dois gatilhos coincidirem no mesmo quadro, a distância é processada primeiro.
4. O grupo tem `especial`, `venceu` e três entradas em `membros`. Cada entrada tem `id` da forma, `iv`, `shiny` e `tentou`. O sorteio usa formas básicas distintas do catálogo, independentemente do bioma. Floresta dos Fungos e Vale dos Gigantes alternam a cada 50 km. O campo `origem` registra a rota do encontro. Grupos antigos sem esse campo pertencem à floresta. A prévia do Debug só muda o cenário.
5. `Sessao` guarda a pausa anterior e oculta a estrada. `usar_fichas` recebe três cópias de combate com `id`, `iv` e `ev`. No selvagem, `grupo` fornece a equipe B. A IA recebe apenas a visão revelada do lado que controla. O estado temporário de HP, estágios, status, fila e fadiga permanece no motor.
6. Ao finalizar, `Sessao._fim_batalha` resolve o grupo e registra o resultado da equipe personalizada. Vitória de A abre o recrutamento. Derrota ou empate remove o grupo. Fuga confirmada remove o grupo sem resultado de combate. Fechar o aplicativo durante uma partida inconclusa mantém o grupo para reiniciar o duelo. Sair restaura a pausa anterior.
7. `pode_oferecer(i, k)` exige vitória, índices válidos, tentativa livre e saldo. `oferecer(i, k)` marca a tentativa, resolve a chance de 20% e consome um agrado. Em caso de sucesso, a jornada recebe um novo ID individual com os IVs e o brilho originais. A última tentativa ou a dispensa confirmada libera a vaga.

## Identidade e persistência

O arquivo é `user://salvamento.json`, **versão 3**. O salvamento passa por arquivo temporário e renomeação. Antes da migração, o carregador tenta preservar uma cópia com o sufixo da versão anterior, como `.v2.bak`. Uma versão mais nova bloqueia a gravação. Evitar renomear IDs persistentes sem uma migração.

| Dados | Invariante |
|---|---|
| `colecao` | `id_individual` identifica o indivíduo. `especie` aponta para a forma do catálogo. Apelido, brilho, IVs, EVs, marcas, origem, afinidade e estatísticas pertencem ao indivíduo |
| `equipe` e `times` | Três IDs ordenados por vanguarda, retaguarda e reserva. Linhagens distintas por equipe. Até três formações salvas além da ativa |
| `encontros` | Até três grupos. O carregamento converte encontros antigos de uma espécie em trios, preserva a categoria especial e reconverte IVs lidos do JSON para inteiros |
| `inventario`, `coleta`, `espera_encontro`, `km` | Saldo, segundos parciais e distância acumulada. Sem progressão com o aplicativo fechado |
| `dex`, `diario`, `recordes`, `vitorias` | Histórico independente da permanência na coleção. Libertar não apaga descobertas |

Ao migrar coleções anteriores à persistência da equipe, os oito indivíduos iniciais recebem IDs estáveis. Capturas antigas sem IV recebem valores uma única vez. Um doador protegido ou uma operação inválida devem preservar o indivíduo. Ver [regras de progressão](BESTIARIO.md#progressão-sem-níveis). A reserva da batalha, a fila de encontros e a futura escolha de passageiros são conceitos independentes.

## Verificações de integração

Na raiz do projeto, importe os recursos e execute as suítes em perfil de teste.

```sh
godot --headless --import
godot --headless --script criaturas/testes_colecao.gd
godot --headless --script scripts/testes_encontros.gd
godot --headless --script scripts/testes_clima.gd
godot --headless --script scripts/testes_trafego.gd
godot --headless --script batalha/testes.gd
godot --headless --script batalha/testes_motor.gd
godot --headless --script batalha/testes_duelo.gd
godot --headless --script batalha/testes_ia.gd
```

- Conferir as 14 formas, os 49 confrontos de tipos e a proteção contra consumo ou libertação indevida.
- Testar reserva cheia, pausa, marco especial, fuga, captura sem saldo e repetição da mesma tentativa.
- Verificar em disco a migração e a reabertura com grupo vencido e tentativas parciais.
- Comparar a sequência de eventos em 1×, 2× e 4× com a mesma semente, perfil e ações. O teto de passos dos testes detecta impasses e não define o vencedor.
- Conferir manualmente janela, foco, escala e retorno à estrada no Windows com Godot 4.7.2. Os testes automatizados da 0.0.17 foram executados com Godot 4.8.
