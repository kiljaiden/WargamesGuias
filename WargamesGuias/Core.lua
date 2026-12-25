--[[ Guías Wargames - núcleo
     Biblioteca de guías dentro del juego: profesiones (con la guía que te sigue mientras subes), clases,
     reputaciones y útiles, más una comunidad para escribir guías y compartirlas entre todos.
     Las guías de serie están hechas a partir de las guías del foro de UltimoWoW (con su autor y enlace) y
     reescritas en el formato del addon.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local ADDON, ns = ...
local G = { version = GetAddOnMetadata(ADDON, "Version") or "1.0.0" }
ns.G = G
WargamesGuias = G

G.DEFAULTS = {
	red = true,               -- Red Wargames de guías (canal oculto)
	rastreador = { activo = true, conProfesion = true, pos = nil, bloqueado = false },
	minimapa = { angulo = 228, oculto = false },
	ventana = {},
	letra = { font = "", letra = 1, escala = 1 },
	ayudanteSubasta = true,   -- al abrir la subasta, lista de lo que te falta para la guía que sigues
	compraTramos = 3,         -- tramos que cuenta el ayudante de compra (0 = hasta el final)
	favoritas = {},           -- [id] = true
	propias = {},             -- [id] = guía escrita por ti
	comunidad = {},           -- [id] = guía bajada de otro jugador
	catalogo = {},            -- [id] = { id, ver, cat, titulo, autor, votos, visto }  (lo anunciado en la Red)
	ofertas = {},             -- [id] = { id, ver, titulo, autor, canal, cuando }      (te la ofrecieron por hermandad/grupo/susurro)
	votos = {},               -- [id] = { [jugador] = true }
	misVotos = {},            -- [id] = true
	ocultas = {},             -- [id] = true (guías de la comunidad que no quieres ver)
	publicadas = {},          -- [id] = true (tus guías que se anuncian en la Red)
	ultima = nil,             -- última guía abierta
}
G.PJ_DEFAULTS = {
	seguida = nil,            -- id de la guía de profesión que sigue el rastreador
	hechos = {},              -- [id] = { [paso] = true }
}

local function Merge(dst, src)
	for k, v in pairs(src) do
		if type(v) == "table" then
			if type(dst[k]) ~= "table" then dst[k] = {} end
			Merge(dst[k], v)
		elseif dst[k] == nil then dst[k] = v end
	end
	return dst
end

-------------------------------------------------------------------------------
-- Eventos, temporizadores y avisos internos
-------------------------------------------------------------------------------
local frame = CreateFrame("Frame")
local handlers = {}
function G:On(ev, fn)
	if not handlers[ev] then handlers[ev] = {}; frame:RegisterEvent(ev) end
	table.insert(handlers[ev], fn)
end
frame:SetScript("OnEvent", function(_, ev, ...)
	for _, fn in ipairs(handlers[ev]) do
		local ok, err = pcall(fn, ...)
		if not ok then geterrorhandler()(err) end
	end
end)

local timers = {}
function G:After(sec, fn)
	local t = { at = GetTime() + sec, fn = fn }
	timers[#timers + 1] = t
	function t:Cancel() self.dead = true end
	return t
end
function G:Every(sec, fn)
	local t = { at = GetTime() + sec, every = sec, fn = fn }
	timers[#timers + 1] = t
	function t:Cancel() self.dead = true end
	return t
end
frame:SetScript("OnUpdate", function()
	local now = GetTime()
	for i = #timers, 1, -1 do
		local t = timers[i]
		if t.dead then table.remove(timers, i)
		elseif now >= t.at then
			if t.every then t.at = now + t.every else table.remove(timers, i) end
			local ok, err = pcall(t.fn)
			if not ok then geterrorhandler()(err) end
		end
	end
end)

local oyentes = {}
function G:Escuchar(nombre, fn) oyentes[nombre] = oyentes[nombre] or {}; table.insert(oyentes[nombre], fn) end
function G:Avisar(nombre, ...)
	for _, fn in ipairs(oyentes[nombre] or {}) do
		local ok, err = pcall(fn, ...)
		if not ok then geterrorhandler()(err) end
	end
end

-- Aviso agrupado: varias llamadas seguidas producen un solo aviso
local agrupados = {}
function G:AvisarLuego(nombre, seg)
	if agrupados[nombre] then return end
	agrupados[nombre] = true
	self:After(seg or 0.3, function() agrupados[nombre] = nil; G:Avisar(nombre) end)
end

-------------------------------------------------------------------------------
-- Utilidades
-------------------------------------------------------------------------------
G.ACENTO = "|cfff2bd52"
function G:Print(msg) DEFAULT_CHAT_FRAME:AddMessage(G.ACENTO .. "Guías Wargames:|r " .. tostring(msg)) end

local TILDES = { ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ü"] = "u", ["ñ"] = "n",
                 ["Á"] = "a", ["É"] = "e", ["Í"] = "i", ["Ó"] = "o", ["Ú"] = "u", ["Ü"] = "u", ["Ñ"] = "n" }
-- Sin tildes ni mayúsculas ni signos (para buscar y comparar nombres)
function G.Plano(s)
	s = tostring(s or ""):gsub("[\195][\128-\191]", function(c) return TILDES[c] or c end)
	return s:lower()
end

-- Texto de otro jugador: sin códigos de color, enlaces ni texturas (se ve tal cual)
function G.Seguro(s)
	return (tostring(s or ""):gsub("|", "||"))
end

-- Letra de los textos que pinta el lector: tamaño y fuente de Letra (el texto queda marcado para que Letra no lo toque)
function G.Fuente(fs, size, face)
	local d = G.db and G.db.letra
	local nf = d and d.font ~= "" and d.font or face or "Fonts\\ARIALN.TTF"
	local nsz = math.max(6, (size or 12) * (d and d.letra or 1))
	fs:SetFont(nf, nsz)
	if not fs:GetFont() then fs:SetFont(face or "Fonts\\ARIALN.TTF", nsz) end
	fs.letraPropia = true
end

-- Fichas en el texto de las guías: {s123} hechizo con icono, {n123} solo el nombre del hechizo, {o123} objeto con icono.
-- modo "ui" (lector), "chat" (enlaces para el chat) o "plano" (solo texto)
function G.Fichas(s, modo)
	if not s or not s:find("{", 1, true) then return s end
	return (s:gsub("{([sno])(%d+)}", function(tipo, id)
		id = tonumber(id)
		if tipo == "o" then
			local nombre = G.PJ:NombreObjeto(id)
			if modo == "chat" then return G.PJ:EnlaceObjeto(id) or nombre end
			if modo == "plano" then return nombre end
			return "|T" .. G.PJ:IconoObjeto(id) .. ":0|t |cff8cc8ff" .. nombre .. "|r"
		end
		local nombre, _, icono = GetSpellInfo(id)
		if not nombre then return "?" end
		if modo == "chat" then return (tipo == "s" and GetSpellLink and GetSpellLink(id)) or nombre end
		if modo == "plano" or tipo == "n" then return modo == "ui" and ("|cffffe08a" .. nombre .. "|r") or nombre end
		return "|T" .. (icono or "Interface\\Icons\\INV_Misc_QuestionMark") .. ":0|t |cffffe08a" .. nombre .. "|r"
	end))
end

-- Precio de mercado por unidad (Casa de Subastas o Auctionator), en cobre, o nil
function G.Precio(cosa)
	local nombre = type(cosa) == "number" and (GetItemInfo(cosa)) or cosa
	if not nombre then return nil end
	local cs = _G.CasaDeSubastas
	if cs and type(cs.PrecioMercado) == "function" then
		local ok, p = pcall(cs.PrecioMercado, nombre)
		if ok and type(p) == "number" and p > 0 then return p end
	end
	if type(_G.Atr_GetAuctionBuyout) == "function" then
		local ok, p = pcall(_G.Atr_GetAuctionBuyout, nombre)
		if ok and type(p) == "number" and p > 0 then return p end
	end
end
function G.Dinero(c)
	if not c then return "" end
	local o, p = math.floor(c / 10000), math.floor(c % 10000 / 100)
	if o > 0 then return o .. "|cffffd700o|r " .. p .. "|cffc7c7cfp|r" end
	return p .. "|cffc7c7cfp|r " .. (c % 100) .. "|cffeda55fc|r"
end

function G.Hace(ts)
	local s = time() - (ts or time())
	if s < 60 then return "ahora" end
	if s < 3600 then return ("hace %d min"):format(s / 60) end
	if s < 86400 then return ("hace %d h"):format(s / 3600) end
	return ("hace %d d"):format(s / 86400)
end

function G.ColorClase(cls)
	local c = cls and RAID_CLASS_COLORS[cls]
	if not c then return "|cffd9d9d9" end
	return ("|cff%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255)
end
function G.NombreClase(cls)
	return (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[cls]) or cls or ""
end

-------------------------------------------------------------------------------
-- Carga
-------------------------------------------------------------------------------
local alCargar, alEntrar = {}, {}
function G:AlCargar(fn) alCargar[#alCargar + 1] = fn end
function G:AlEntrar(fn) alEntrar[#alEntrar + 1] = fn end

G:On("ADDON_LOADED", function(name)
	if name ~= ADDON then return end
	WargamesGuiasDB = Merge(WargamesGuiasDB or {}, G.DEFAULTS)
	WargamesGuiasPJ = Merge(WargamesGuiasPJ or {}, G.PJ_DEFAULTS)
	G.db, G.pj = WargamesGuiasDB, WargamesGuiasPJ
	if ns.Letra then ns.Letra.hayBarras = true; ns.Letra:Init(function() return G.db.letra end) end
	for _, fn in ipairs(alCargar) do fn() end
end)
G:On("PLAYER_LOGIN", function()
	G.player = UnitName("player")
	G.clase = select(2, UnitClass("player"))
	for _, fn in ipairs(alEntrar) do fn() end
	G:Print("cargado. Escribe |cffffffff/guias|r para abrirlo. Creado por Don Arequipa - Líder de la Comunidad Wargames.")
end)

SLASH_WARGAMESGUIAS1, SLASH_WARGAMESGUIAS2, SLASH_WARGAMESGUIAS3 = "/guias", "/guia", "/wgg"
SlashCmdList.WARGAMESGUIAS = function(msg)
	local orden = G.Plano(msg or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if orden == "" then G.UI:Toggle()
	elseif orden == "rastreador" or orden == "seguir" then G.Rastreador:Alternar()
	elseif orden == "compra" or orden == "lista" then G.UI:ListaCompra()
	elseif orden == "comunidad" then G.UI:Abrir("comunidad")
	elseif orden == "mias" or orden == "mis guias" then G.UI:Abrir("mias")
	elseif orden == "nueva" then G.UI:Abrir("mias"); G.Editor:Abrir()
	elseif orden == "ajustes" then G.UI:Abrir("ajustes")
	else
		-- /guias <texto>: busca y abre la primera guía que coincida
		local g = G.Biblioteca:Buscar(orden)[1]
		if g then G.UI:AbrirGuia(g.id)
		else G:Print("órdenes: /guias, /guias rastreador, /guias compra, /guias comunidad, /guias mias, /guias nueva, /guias ajustes, /guias <buscar>") end
	end
end
