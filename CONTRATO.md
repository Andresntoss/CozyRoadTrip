# Cozy Roadtrip • Contrato de integração

**Revisão 02 · 25/12/2026** · [Decisões](DECISOES.md) · [Bestiário](BESTIARIO.md)

A frente de Criaturas pode implementar e testar o duelo isoladamente com sete espécies, equipes locais e uma semente fixa. A integração usa os pontos de contato abaixo. Somente as escolhas técnicas de Viagem no final precisam de retorno do Claude.

## Pastas
| Pasta | Dono | Por quê |
|---|---|---|
| `arte/`, `scripts/` atuais | Claude | É o código existente; não mover sem necessidade |
| `criaturas/`, `batalha/` | GPT | Trabalhar sem sobrescrever o outro |
| `docs/`, `project.godot`, salvamento | Mudança só com aprovação de André | Afetam os dois lados |

## Pontos de contato
| Ponto | Regra | Por quê |
|---|---|---|
| Encontro | A viagem emite bioma e momento; Criaturas sorteia a espécie e guarda o encontro | Cada lado cuida do que conhece |
| Reserva | Encontros reservados têm limite e não expiram | Evitar acúmulo e pressa |
| Itens | A viagem adiciona, o recrutamento consome, por um único inventário | Evitar contagens divergentes |
| Biomas | Identificador comum: `floresta_fungos`, `vale_cobre` | Cenário e espécies precisam concordar |
| Dados | Espécies, habilidades e itens como Resources, com `id` fixo | O salvamento não quebra ao mudar um nome |
| Salvamento | Um só, com número de versão | Permitir migrar dados antigos |
| Tela | Painéis em 960 px de largura e até 160 px acima da faixa | É o espaço que o código atual abre; o combate pode pedir revisão |
| Batalha | Lógica separada da interface; a viagem pausa e depois retoma | Testar e balancear sem a tela |

## Regras técnicas adicionais
| Ponto | Regra | Por quê |
|---|---|---|
| Indivíduo | Apelido, favorito, shiny, IVs e EVs guardados por indivíduo | Repetidos sem conflito |
| Motor de batalha | Roda sem cenário, janela ou sprites, com semente aleatória definida | Simular em massa e reproduzir um combate com problema |
| Simulação | Um teto de turnos só marca erro ou impasse no teste; não decide vencedor | Não há vitória por tempo |
| Sinais | Para avisar acontecimentos entre sistemas; consultas continuam como chamadas de função | Desacoplar sem esconder o fluxo |
| Passageiros | Escolha salva à parte da equipe | São apenas visuais |

## Fluxo entre os módulos

Conferir o código antes de ligar os módulos. A escolha de passageiros visuais permanece independente da ordem de batalha. A coleção gerencia os indivíduos, a formação e o consumo de duplicatas. Viagem não precisa recalcular atributos, conferir golpes ou processar fadiga.

| Etapa | Viagem (Claude) | Criaturas e batalha (GPT) |
|---|---|---|
| Coleção | Abre o painel pelo botão Criaturas | Lista indivíduos e características, valida a equipe e informa a formação escolhida |
| Encontro | Informa o bioma e o momento da viagem | Seleciona a espécie e guarda a oportunidade até o jogador responder |
| Recrutamento | Disponibiliza o inventário compartilhado | Verifica e consome o agrado uma única vez ao confirmar o recrutamento |
| Convite | Mantém a viagem até o jogador aceitar | Confere se a equipe tem três espécies distintas antes de iniciar |
| Duelo | Pausa a viagem e preserva o trecho atual | Controla a formação, turnos, IA, fadiga e resultado |
| Encerramento | Retoma a viagem se ela estava em andamento | Devolve vitória, derrota ou empate. No empate, ambos perdem |

### Dados que atravessam os sistemas

- Distinguir o ID fixo da espécie do ID único de cada indivíduo. A coleção pode guardar duplicatas. A equipe referencia os indivíduos por ID nas posições de vanguarda, retaguarda e reserva.
- A reserva de batalha é a terceira criatura da equipe. Um encontro reservado é uma oportunidade de recrutamento. Usar campos separados para evitar que um altere o limite do outro.
- A presença de três integrantes na equipe não exige desenhar três passageiros. Nesta etapa, a viagem só precisa abrir a coleção.
- O catálogo inicial tem sete espécies monotipo. Bioma e tipo elemental são dados distintos. Não criar um bioma por tipo.
- A IA adversária só recebe informações reveladas. A reserva começa oculta. As velocidades 1x, 2x e 4x afetam somente a apresentação do duelo e não alteram o multiplicador da viagem.
- Manter o estado temporário da batalha separado dos dados permanentes da coleção. Definir em conjunto o que persiste após o duelo antes de alterar o salvamento.

### Verificações para integrar

- Abrir e fechar a coleção sem iniciar um duelo. Ignorar um convite sem interromper a viagem.
- Permitir dois indivíduos da mesma espécie na coleção e impedir que ambos entrem na mesma equipe.
- Testar a entrada da reserva ao fim da rodada, inclusive quando os dois aliados caem. Verificar a fadiga na reserva.
- Conferir se viagem e equipe permanecem coerentes ao voltar de uma vitória, derrota ou empate.

## Dados e limites da integração

- A coleção expõe três IDs individuais ordenados por posição. Os passageiros têm seleção própria. Não inferir uma seleção a partir da outra.
- O combate trabalha com uma cópia do estado dos participantes. HP temporário, estágios, fila, Provocar e fadiga ficam no duelo. O resultado informa vitória, derrota ou empate. Nenhum resultado inicia outra partida automaticamente.
- Quando a progressão estiver habilitada, evolução ou treino de +1 EV escolhido consomem uma duplicata da mesma espécie por operação. Conferir limites, proteção e identidade antes do consumo. Uma operação inválida preserva o doador.
- A configuração de Balanceamento pertence a batalha/. O motor usa o método D e recebe a semente. O teste de reprodução usa também o mesmo perfil e as mesmas ações.

## Retorno exclusivo do Claude • lado da Viagem

1. Informar os sinais e funções existentes para bioma, convite, pausa e retomada, com seus parâmetros.
2. Identificar o responsável pelo inventário único e o caminho para registrar encontros, recompensas e dados da coleção no salvamento versionado. Informar o limite de encontros reservados da viagem.
3. Confirmar a área disponível para a batalha e o comportamento da janela ao fechar o aplicativo durante um duelo.

Essas definições afetam a conexão com o aplicativo. O simulador local pode rodar sem inventário, janela ou salvamento.
