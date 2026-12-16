# Espaço livre no rodapé do KOReader

User patch do KOReader que mostra o **espaço livre** no rodapé da pasta de livros, ao lado do número da página:

![Rodapé da pasta de livros com "Página 1 de 1179 · 3,2 GB livres"](rodape.png)

## ✅ Aparelhos testados

| Aparelho | Firmware | KOReader | Resultado |
|---|---|---|---|
| **Kindle Colorsoft Signature Edition** | 5.20.1 | v2026.07.2 | ✅ Espaço livre no rodapé da pasta de livros (mosaico), junto com o plugin SimpleUI |
| **Bigme B6** (e-ink, Android 14) | — | v2026.07.2 | ✅ "Página 1 de 1530 · 12,9 GB livres" no rodapé da Biblioteca, junto com o plugin SimpleUI |

*Testes feitos em novembro (Kindle) e dezembro (Bigme B6) de 2026.*

## Instalação

1. Copie `patches/2-espaco-livre.lua` para a pasta `koreader/patches/` do aparelho (crie a pasta se ela não existir). No Kindle, o caminho é `/mnt/us/koreader/patches/`; no Android (como o Bigme B6), `/sdcard/koreader/patches/`.
2. Reinicie o KOReader (**Menu → Sair → Reiniciar KOReader**).
3. Abra a pasta de livros: o espaço livre aparece no rodapé.

## Como funciona

- **Onde aparece:** no rodapé da pasta de livros, em lista ou mosaico, e também no histórico e nas coleções (estes dois ainda não foram testados).
- **De qual disco:** o da pasta aberta. Em pastas que não existem de verdade, como a "Kindle Library" do plugin [kindle.koplugin](https://github.com/kaikozlov/kindle.koplugin), mostra o espaço da pasta inicial (ou, se ela não estiver definida, da pasta padrão do aparelho, como `/sdcard` no Android).
- **Atualização:** o valor é lido pelo próprio KOReader (`util.diskUsage`, que usa `statvfs`) e guardado por 30 segundos, para a troca de página não ficar mais lenta. Depois de copiar ou apagar arquivos, o número pode levar até meio minuto para mudar.
- **Unidade:** 1 GB = 1.000 MB, como no Mac e na Amazon. Por isso o número é um pouco maior que o da tela "Estatísticas do sistema" do KOReader, que conta 1 GB como 1.024 MB.
- **Idioma:** o texto "livres" é fixo, em português.

## Desinstalar

Apague `koreader/patches/2-espaco-livre.lua` e reinicie o KOReader.

## English summary

KOReader user patch that appends the free disk space to the file browser footer ("Página 1 de 1179 · 3,2 GB livres"). It wraps `Menu.updatePageInfo`, reads free space with KOReader's `util.diskUsage` (cached for 30 s) for the current folder (falling back to the home folder for virtual folders), and only touches file lists (file browser, history, collections). Copy `patches/2-espaco-livre.lua` to `koreader/patches/` and restart KOReader. The label is in Portuguese. Tested on a Kindle Colorsoft Signature Edition (FW 5.20.1, KOReader v2026.07.2) and a Bigme B6 (Android 14, KOReader v2026.07.2, path `/sdcard/koreader/patches/`), both alongside the SimpleUI plugin.
