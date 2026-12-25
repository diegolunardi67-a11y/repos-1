# Ilha Zero: Battle Royale

Projeto inicial de um jogo Battle Royale original, planejado para Unreal Engine 5.

## Visão
Um Battle Royale de sobrevivência em uma ilha tropical isolada, tomada por instalações militares abandonadas, áreas urbanas em ruínas e vegetação densa. O jogador salta de uma aeronave, procura equipamentos, enfrenta outros sobreviventes e tenta permanecer dentro da zona segura até ser o último sobrevivente.

## Estado atual
Este repositório contém a documentação de pré-produção e o primeiro esqueleto C++ do projeto Unreal Engine 5. O código inicial inclui um personagem em terceira pessoa com movimentação, salto, agachamento, corrida e câmera, além de GameMode e configurações iniciais de entrada mobile. **O projeto ainda não foi compilado nem testado no Unreal Editor; ainda não há mapa jogável, armas, modelos 3D, animações, multiplayer ou servidor.**

## Estrutura inicial do projeto
- `IlhaZero.uproject`: arquivo do projeto Unreal Engine.
- `Source/IlhaZero/`: módulo C++ e classes iniciais do personagem e GameMode.
- `Config/`: configurações iniciais de renderização mobile e controles.

## Documentos
- [Documento de design (GDD)](docs/GDD.md)
- [Mapa Ilha Zero](docs/MAPA.md)
- [Personagem Soldado Zero](docs/PERSONAGEM.md)
- [Plano de desenvolvimento](docs/ROADMAP.md)

## Direção visual provisória
Visual mobile-first: bonito, legível e leve, com qualidade gráfica escalável para diferentes níveis de celulares. A prioridade é desempenho estável, controles por toque e partidas rápidas. Android será a plataforma inicial de referência; suporte a iOS será avaliado. 

## Motor planejado
Unreal Engine 5. A implementação começará por um protótipo offline e evoluirá para testes multiplayer quando o núcleo de movimentação e combate estiver estável.
