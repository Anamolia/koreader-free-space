--[[
Mostra o espaço livre no rodapé da pasta de livros do KOReader:

    Página 1 de 1179 · 3,0 GB livres

Funciona na lista e no mosaico de capas, e também no histórico e nas coleções.
O espaço é o do disco da pasta aberta (no Kindle, /mnt/us; no Android, /sdcard).
O valor vem de util.diskUsage (statvfs) e é guardado por 30 segundos, para não deixar a troca de página mais lenta.

Instalação: copie este arquivo para koreader/patches/ e reinicie o KOReader.
]]

local Menu = require("ui/widget/menu")
local lfs = require("libs/libkoreader-lfs")
local util = require("util")

local VALIDADE = 30 -- segundos que um valor lido continua valendo
local cache = {}    -- [pasta] = { texto = "3,0 GB livres", quando = os.time() }

local function formatar(bytes)
    local valor, unidade
    if bytes >= 1000 * 1000 * 1000 then
        valor, unidade = bytes / (1000 * 1000 * 1000), "GB"
    else
        valor, unidade = bytes / (1000 * 1000), "MB"
    end
    local numero = string.format("%.1f", valor):gsub("%.", ",")
    return numero .. " " .. unidade .. " livres"
end

local function espacoLivre(pasta)
    if not pasta or lfs.attributes(pasta, "mode") ~= "directory" then
        -- Pastas virtuais (como a Kindle Library) usam a pasta inicial
        -- No Android (Bigme B6) home_dir pode não estar definida: usa a do aparelho (/sdcard)
        pasta = G_reader_settings:readSetting("home_dir") or require("device").home_dir
        if not pasta or lfs.attributes(pasta, "mode") ~= "directory" then return end
    end
    local agora = os.time()
    local guardado = cache[pasta]
    if guardado and agora - guardado.quando < VALIDADE then
        return guardado.texto
    end
    local uso = util.diskUsage(pasta)
    local texto = uso and uso.available and formatar(uso.available) or nil
    cache[pasta] = { texto = texto, quando = agora }
    return texto
end

local updatePageInfo_original = Menu.updatePageInfo

function Menu:updatePageInfo(select_number)
    updatePageInfo_original(self, select_number)
    -- Só nas listas de arquivos (pasta de livros, histórico, coleções)
    local botao = self.page_info_text
    if not botao or not self.page_num then return end
    local eh_lista_de_arquivos = self.path ~= nil
        or self.name == "history" or self.name == "collections"
        or (self.ui and self.ui.file_chooser == self)
    if not eh_lista_de_arquivos then return end
    local texto = botao.text
    if not texto or texto == "" then return end
    local ok, livre = pcall(espacoLivre, self.path)
    if ok and livre then
        botao:setText(texto .. " · " .. livre)
    end
end
