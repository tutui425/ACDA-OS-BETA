# ACDA OS

Sistema operacional baseado em Linux (Debian 13 "trixie", 64 bits), leve, com visual inspirado no Windows 10,
feito para reviver computadores fracos (Celeron, 2 GB de RAM) e continuar servindo para o uso do dia a dia.

> Este pacote e o **projeto completo** (receita) do sistema. A ISO final e gerada na sua maquina com o
> script `construir.sh`. Ele nao foi compilado nem testado em boot real, entao a primeira construcao
> pode pedir um ou outro ajuste. Se der erro, envie as ultimas 50 linhas do arquivo `build.log`.

## O que o ACDA OS tem
- Base Debian 13 + kernel Linux, 64 bits, boot em BIOS legada **e** UEFI
- Ambiente XFCE com barra de tarefas embaixo, menu iniciar, relogio e bandeja do sistema
- Atalhos: tecla Windows abre o menu, Win+E arquivos, Win+D area de trabalho, Win+L bloquear,
  Win+R executar, Win+setas ajusta janelas, Ctrl+Shift+Esc gerenciador de tarefas, PrintScreen captura
- Tema claro (Arc), icones Papirus, cursor DMZ, fonte Noto Sans, papel de parede e tela de login do ACDA OS
- Bootlogo ACDA OS (menu de boot + animacao Plymouth)
- Chromium (com uBlock Origin, em modo de baixo consumo), LibreOffice (Writer, Calc, Impress), VLC, leitor de PDF, impressao (CUPS/HPLIP)
- Icones SVG renderizados corretamente (librsvg), usuario live criado pelo user-setup
- Wi-Fi e rede (NetworkManager), audio (PipeWire), suporte a NTFS/exFAT
- Instalador grafico (Calamares) com particionamento, instalacao ao lado do Windows (dual boot) e criacao de usuario
- Otimizacoes para pouca RAM: zram (swap comprimida), earlyoom, ajustes de kernel, compositor de janelas sem tremor, squashfs em zstd (sessao live mais agil)
- Idioma pt-BR, teclado ABNT2 e fuso de Sao Paulo por padrao

## Como construir a ISO
Voce precisa de um **Linux Debian 12 ou 13** (maquina virtual, outro PC ou WSL2 no Windows), com internet,
pelo menos 15 GB livres (ideal 20 GB) e 4 GB de RAM.

> **Ubuntu nao serve** para construir: o live-build do Ubuntu e uma versao antiga e diferente.
> No Windows, a forma mais facil e abrir o PowerShell e rodar `wsl --install -d Debian`.

1. Descompacte o zip e entre na pasta `acda-os` (a que contem o `construir.sh`). **Nao rode em /mnt/c** (disco do Windows).
   Nomes de pasta com espaco ou parenteses, como `acda-os-projeto (1)`, sao copiados automaticamente
   para `~/acda-os-build` (o live-build nao aceita espacos).
2. Entre na pasta e execute:

        sudo sh construir.sh

   O script confere o ambiente, corrige finais de linha e permissoes (caso os arquivos tenham passado
   pelo Windows), instala as ferramentas e constroi a ISO.
3. Ao final, a ISO aparece na propria pasta (arquivo `*.iso`). O log fica em `build.log`.

## Testar
1. Crie uma VM no VirtualBox (Linux > Debian 64-bit, 2 GB de RAM, 1 ou 2 CPUs, disco de 20 GB) e use a ISO.
2. Na sessao live, o usuario e `user` e a senha e `live`. Use o icone **Instalar o ACDA OS** na area de trabalho.
3. Depois de testar, grave em pendrive com Rufus, balenaEtcher ou `dd`.

## Instalar ao lado do Windows (dual boot)
- Faca backup, diminua a particao C: no Windows (Gerenciamento de disco) e desative a inicializacao rapida.
- No instalador escolha "Instalar ao lado" ou "Particionamento manual" (ext4 em `/`; em UEFI reaproveite a
  particao EFI existente em `/boot/efi` sem formatar). Nunca use "Apagar disco".
- O menu de boot do sistema instalado detecta o Windows automaticamente.

## PCs antigos com HD (Pentium/Core 2, 2 GB)
- O HD mecanico e o maior gargalo: abrir varios apps ao mesmo tempo (navegador + LibreOffice) causa pausas.
  Um SSD barato de 120 GB muda totalmente a experiencia, e e o upgrade que mais compensa.
- Evite deixar muitas abas abertas. Com 2 GB, prefira um app pesado por vez.
- Atualizacoes automaticas do apt rodam com prioridade minima para nao competir com voce pelo disco.
- Se a placa de video nao tiver aceleracao, o sistema desliga o compositor sozinho no primeiro login e as
  janelas passam a ser arrastadas como contorno (sem rastro). Para mudar: Ajustes do gerenciador de janelas > Compositor.
  Nesse caso o Chromium tambem passa a usar renderizacao por software (`--disable-gpu`), que e mais estavel em video integrado antigo.

## Se a ISO nao iniciar
- **Secure Boot**: a ISO nao e assinada. Se o PC nao iniciar, desative o Secure Boot na BIOS/UEFI.
- Em PC antigo, escolha o modo de boot do pendrive (UEFI ou Legacy/CSM) no menu de boot do fabricante.

## Se algo der errado (login, instalador, visual)
Na sessao live ha um icone **Coletar logs de diagnostico** na area de trabalho. Dois cliques gera um arquivo
`acda-logs-*.tar.gz` (tambem na pasta pessoal) com o log do instalador (Calamares), do login (LightDM/Xorg),
do boot e dos pacotes. Envie esse arquivo para quem estiver dando suporte. Sem a interface, rode no terminal:
`acda-coletar-logs`.

## Estrutura do projeto
- `construir.sh` - script que constroi a ISO
- `auto/config` - configuracao principal (versao, idioma, boot, nome da ISO)
- `config/package-lists/` - pacotes instalados (base, desktop, apps, otimizacao, firmware, instalador)
- `config/includes.chroot/` - arquivos copiados para dentro do sistema (temas, paineis, otimizacoes, branding)
- `config/hooks/normal/` - ajustes finais feitos na construcao (nome do sistema, Plymouth, idioma, servicos)
- `config/bootloaders-splash/` - imagem do menu de boot da ISO
- `assets-originais/` - bootlogo original enviada

## Personalizar
- Trocar o papel de parede: substitua `config/includes.chroot/usr/share/backgrounds/acda/acda-wallpaper.png`
- Adicionar ou remover programas: edite os arquivos em `config/package-lists/`
- Mudar a aparencia da barra de tarefas: `config/includes.chroot/etc/skel/.config/xfce4/`

## Observacoes
- Ao entrar pela primeira vez, o sistema confere se a barra de tarefas ficou embaixo e corrige sozinho se precisar.
- O visual e inspirado no Windows 10, mas usa nome, logo, icones e papel de parede proprios,
  sem marcas nem arquivos da Microsoft.
- O usuario/senha da sessao live (`user` / `live`) valem so para a ISO. No sistema instalado voce cria o seu.
