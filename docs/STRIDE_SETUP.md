# Ilha Zero — iniciar no Stride

Este projeto está migrando do protótipo anterior para **Stride 4.4 ou superior**. O Stride é gratuito e de código aberto.

## Requisitos
- Windows 64 bits.
- Stride Launcher/Game Studio instalado.
- .NET SDK compatível com a versão do Stride (a linha 4.4 usa .NET 10).
- Espaço livre para o projeto e os pacotes do motor.

## Criar o projeto-base
Abra o PowerShell e execute, uma linha por vez:

```powershell
dotnet tool install -g Stride.Cli
stride sdk install
stride new fps -n IlhaZero
cd IlhaZero
stride studio
```

Se o comando informar que a ferramenta já está instalada, continue para a próxima linha. Se o comando `stride new` disser que o modelo `fps` não existe na versão instalada, execute `stride new list` e escolha o modelo de jogo 3D disponível.

## Estado real
Este repositório contém o design e o protótipo anterior em Godot. A migração para Stride ainda não foi executada nem validada no computador do usuário. O projeto Stride-base será criado localmente pelo CLI; depois adicionaremos o cenário, o Soldado Zero e os sistemas em etapas pequenas.

## Meta do primeiro protótipo
1. Abrir o projeto 3D no Game Studio.
2. Criar uma cena de teste com chão, luz e câmera.
3. Montar um pequeno trecho tropical com árvores e construções simples.
4. Adicionar o personagem e validar a movimentação.
5. Medir desempenho antes de aumentar o mapa.

## Observação sobre o hardware
O PC de referência informado anteriormente tem i5-3470, GT 730 4 GB DDR3 e 16 GB RAM. A compatibilidade e o desempenho precisam ser medidos no próprio computador. Começaremos com geometria simples, resolução baixa e efeitos desativados.
