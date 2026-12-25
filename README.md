# Ilha Zero: Battle Royale

Projeto independente de Battle Royale de sobrevivência em uma ilha tropical isolada.

## Direção do projeto
- Plataforma inicial de desenvolvimento: PC Windows.
- Hardware de referência: computador modesto, com Intel Core i5-3470, NVIDIA GT 730 4 GB DDR3 e 16 GB RAM.
- Motor escolhido para o protótipo: Godot 3.6.3, usando renderização GLES2 para priorizar compatibilidade.
- Direção visual: 3D mobile-first, leve e escalável. Android poderá ser avaliado depois que o protótipo estiver estável.

## Estado atual
O repositório contém documentação de design, um esqueleto anterior de Unreal Engine e um protótipo inicial separado em Godot/. O protótipo Godot já tem cena principal criada por código, cenário de teste, personagem provisório Soldado Zero, câmera em terceira pessoa e controles de movimentação, corrida e salto. **Ainda não foi aberto, executado ou validado no computador do usuário.** Não há combate, armas, loot, zona segura, bots ou multiplayer implementados.

## Como abrir o protótipo Godot
1. Baixe Godot 3.6.3 padrão para Windows 64 bits.
2. Extraia o arquivo ZIP.
3. Execute Godot e escolha Importar.
4. Selecione a pasta Godot/ deste repositório, onde está project.godot.
5. Abra o projeto e pressione F6/F5 para executar a cena principal.

## Estrutura
- Godot/: protótipo leve em Godot 3.6.3.
- IlhaZero.uproject e Source/: rascunho anterior de Unreal Engine, não é o motor escolhido para o protótipo atual.
- docs/GDD.md: documento de design.
- docs/MAPA.md: regiões da Ilha Zero.
- docs/PERSONAGEM.md: conceito do Soldado Zero.
- docs/ROADMAP.md: etapas de desenvolvimento.

## Controles provisórios
- W, A, S, D: movimentar.
- Shift: correr.
- Espaço: pular.
- Mouse: olhar ao redor.
- Esc: liberar o cursor.

## Próximo marco
Abrir e validar o protótipo no PC real. Depois corrigir erros, medir desempenho e construir o mapa em blocos simples antes de implementar combate e sistemas de Battle Royale.
