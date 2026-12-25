# Cozy Roadtrip 0.0.2
Abra project.godot na Godot 4.7.2. Antes de rodar, na aba Game do editor, desative
"Embed Game on Next Play"; senão a janela abre dentro do editor.

Atalhos (com a janela em foco): F1 info, F2 sempre visível, F4 velocidade,
F5 altura 270/216, F6 +1 agrado (teste), Espaço pausa, Esc fecha o painel.

## Trocar a arte (pasta arte/, mesmo nome de arquivo, PNG transparente)
- nuvens, montanhas, ruinas, arvores, estrada, grama: hoje 373x160. Outra largura
  funciona; a imagem deve repetir na horizontal. São ancoradas pela base.
- carro: 224x78, sem rodas, vidros transparentes.
- roda: quadros quadrados de 30x30 lado a lado (hoje 8).
- motorista: 16x20, provisório, desenhado atrás do carro.
Se o carro mudar de forma, ajuste RODAS e POS_MOTORISTA em scripts/world.gd.
