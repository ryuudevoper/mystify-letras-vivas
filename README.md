# Letras Vivas para Mystify

Um comando que muda o [Mystify](https://github.com/Angelydapeely56/Mystify) oficial já instalado no seu PC. A tela de letras ganha cores que se movem com a música e tradução embaixo de cada verso.

![O fundo com cores diferentes, sempre com o preto do app aparecendo](imagens/fundo.png)

## O que muda

- **Fundo vivo:** manchas de cor da capa ou do vídeo da música, com o preto do app entre elas. Elas pulsam com o grave.
- **Partes sem voz:** a letra apaga um pouco e as cores ganham espaço até a voz voltar.
- **Troca de música:** as cores novas entram por um canto e se espalham.
- **Tradução:** aparece embaixo de cada verso, no idioma do app, quando alguém a escreveu na Musixmatch.
- **Letra com foco:** a palavra cantada brilha e os outros versos ficam desfocados.
- **Painel da música ao lado da letra**, com botão para esconder.
- **Mini player** com as mesmas cores.
- **Barra de tarefas:** um player pequeno e o verso cantado com a tradução, quando o Mystify está minimizado ou atrás de outra janela.
- **Ritmo:** quando a fonte não sabe a hora de cada palavra, o app escuta a música e acende as palavras quando são cantadas.
- **Seu ano em música:** os artistas e músicas mais ouvidos dos últimos 12 meses, no Histórico.

## Tudo é opcional

Em **Configurações > Áudio > Letras Vivas**, uma chave desliga tudo de uma vez e as letras voltam a ser como no Mystify oficial. As outras desligam cada parte separada.

![As chaves do Letras Vivas nas configurações do Mystify](imagens/opcoes.png)

## Como usar

Você precisa do Windows 10 ou 11 de 64 bits e do Mystify oficial na versão **0.10.3**.

A 0.9.2 também é aceita, mas sem a chave geral e com menos opções.

1. Baixe este projeto em **Code > Download ZIP** e extraia.
2. Abra `aplicar.cmd`.

Ou, no Prompt de Comando:

```bat
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/ryuudevoper/mystify-letras-vivas/main/instalar.ps1 | iex"
```

Esse comando baixa e executa um script. Se não conhece o projeto, leia antes o [`instalar.ps1`](instalar.ps1) e o [`letras-vivas.ps1`](letras-vivas.ps1).

Se você usa a versão portátil, diga onde ela está:

```bat
aplicar.cmd -Caminho "D:\Programas\Mystify-0.10.3-Portable.exe"
```

**Para voltar ao original**, abra `desfazer.cmd`.

## O que o comando faz

1. Acha o Mystify instalado e confere, pela soma SHA-256, se é o oficial de uma versão aceita. Se não for, para sem mudar nada.
2. Guarda o original em `%LOCALAPPDATA%\MystifyLetrasVivas\originais`.
3. Monta o programa modificado a partir do que está no seu PC, com a biblioteca `msdelta.dll` do próprio Windows, e confere a soma do resultado.
4. Troca o arquivo. Se o Mystify estiver aberto, pergunta antes de fechar.

Não pede permissão de administrador, não mexe na sua conta e não envia dados.

## Antes de instalar

- **Atualizações:** um ícone avisa quando sai uma versão nova, já adaptada ao Letras Vivas. Ao clicar, o app explica o que mudou e pergunta se você quer atualizar. Para conferir, ele lê a lista de versões deste repositório. Dá para desligar em **Configurações > Sistema > Atualizações**.
- **Antivírus:** um programa alterado e sem assinatura pode gerar alerta.
- **Tradução:** o app envia à Musixmatch o título, o artista, a duração e o código da música no Spotify. O acesso não é oficial e pode parar de funcionar.
- **Conta:** o Mystify é um cliente não oficial. Usá-lo, com ou sem este projeto, pode ir contra os termos do Spotify.

## Para quem programa

O código completo está no [fork do Mystify](https://github.com/ryuudevoper/Mystify), e `codigo/0.10.3.patch` traz só as mudanças. Para compilar:

```powershell
git clone --branch v0.10.3 https://github.com/Angelydapeely56/Mystify.git
cd Mystify
git apply ..\mystify-letras-vivas\codigo\0.10.3.patch
cargo build --locked --release -p mystify
```

Para publicar uma versão nova, adapte o patch, aumente a versão em `crates/mystify/src/adapted.rs`, compile, escreva o que mudou em `manutencao/novidades.json` e gere a diferença. Quem já usa o Letras Vivas recebe o aviso:

```powershell
.\manutencao\gerar.ps1 -Versao 0.10.3 -Modificacoes 1.7.0 -Original Mystify-0.10.3-Portable.exe -Modificado ..\Mystify\target\release\Mystify.exe
```

## Licença

As mudanças seguem a [licença MIT](LICENSE), a mesma do Mystify. As outras partes estão em [AVISOS.md](AVISOS.md).

Projeto independente, sem ligação com o Mystify, o Spotify ou a Musixmatch.
