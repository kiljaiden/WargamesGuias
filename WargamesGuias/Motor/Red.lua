--[[ Comunidad: compartir guías entre jugadores.
     · Red Wargames: canal oculto «Wargames», común a los addons Wargames (Canal.lua). Por él solo viaja el catálogo (qué guías hay, de quién y sus votos):
         WGG1;A;id;ver;cat;votos;titulo   anuncio de una guía (solo la anuncia su autor)
         WGG1;Q                            ¿qué guías hay? (los autores contestan con sus anuncios)
         WGG1;V;id                         «me gusta»
     · La guía en sí viaja por mensajes de addon (prefijo WGG), invisibles en el chat:
         P;id                              pídeme esta guía
         O;id;ver;titulo;autor             te ofrezco esta guía (hermandad, grupo, banda o susurro)
         D;id;i;n;trozo                    trozo i de n de la guía pedida
     Las guías que llegan solo son datos: se comprueban (Biblioteca:Limpiar) y se muestran como texto.
     Solo se aceptan trozos de una guía que tú has pedido. ]]
local _, ns = ...
local G = ns.G
local R = { canal = WargamesCanal.nombre, prefijo = "WGG" }
G.Red = R

-------------------------------------------------------------------------------
-- Canal oculto
-------------------------------------------------------------------------------
local C, QUIEN = WargamesCanal, "WargamesGuias"
function R:EsSuCanal(nombre) return C:EsSuCanal(nombre) end
function R:Indice() return C:Indice() end
function R:Unirse() if G.db.red then C:Usar(QUIEN) else C:Soltar(QUIEN) end end
function R:Salir() C:Soltar(QUIEN) end

-------------------------------------------------------------------------------
-- Colas de envío (sin saturar el chat)
-------------------------------------------------------------------------------
local colaAddon = {}
local function EnviarCanal(msg) if G.db.red then C:Enviar(msg) end end
local function EnviarAddon(msg, tipo, destino) colaAddon[#colaAddon + 1] = { msg, tipo, destino } end
G:AlEntrar(function()
	G:Every(0.15, function()
		local m = table.remove(colaAddon, 1)
		if m then SendAddonMessage(R.prefijo, m[1], m[2], m[3]) end
	end)
end)
function R:Pendiente() return #colaAddon end

local function Limpio(s, max) return (tostring(s or ""):gsub("[;|\n]", " "):sub(1, max or 80)) end
local function Campos(msg)
	local c = {}
	for x in (msg .. ";"):gmatch("([^;]*);") do c[#c + 1] = x end
	return c
end
local function SinReino(n) return n and (n:gsub("%-.*$", "")) end

-- Freno contra quien manda demasiado
local cuenta = {}
local function Abuso(quien, max)
	local ahora = GetTime()
	local c = cuenta[quien]
	if not c or ahora - c.desde > 60 then c = { desde = ahora, n = 0 }; cuenta[quien] = c end
	c.n = c.n + 1
	return c.n > (max or 40)
end

-------------------------------------------------------------------------------
-- Catálogo y votos
-------------------------------------------------------------------------------
function R:Votos(id)
	local n = 0
	for _ in pairs(G.db.votos[id] or {}) do n = n + 1 end
	local c = G.db.catalogo[id]
	return math.max(n, c and c.votos or 0)
end

function R:Anunciar(g)
	if not g or not G.db.red then return end
	EnviarCanal(table.concat({ "WGG1", "A", Limpio(g.id, 60), g.ver or 1, g.cat or "util", self:Votos(g.id), Limpio(g.titulo, 80) }, ";"))
end
function R:AnunciarTodas()
	for id in pairs(G.db.publicadas) do
		local g = G.db.propias[id]
		if g then self:Anunciar(g) else G.db.publicadas[id] = nil end
	end
end
function R:Publicar(id, on)
	G.db.publicadas[id] = on and true or nil
	if on then self:Anunciar(G.db.propias[id]); G:Print("tu guía se anuncia en la Red Wargames. Cualquiera con el addon puede bajarla.") end
	G:Avisar("comunidad")
end

local ultimaPregunta = 0
function R:Preguntar()
	if not G.db.red or GetTime() - ultimaPregunta < 60 then return end
	ultimaPregunta = GetTime()
	EnviarCanal("WGG1;Q")
end

function R:Votar(id)
	if G.db.misVotos[id] then return end
	G.db.misVotos[id] = true
	G.db.votos[id] = G.db.votos[id] or {}
	G.db.votos[id][G.player] = true
	EnviarCanal("WGG1;V;" .. Limpio(id, 60))
	G:Avisar("comunidad")
end

local respondido = 0
local function RecibirCanal(msg, quien)
	if not msg or msg:sub(1, 5) ~= "WGG1;" then return end
	quien = SinReino(quien)
	if not quien or quien == G.player or Abuso(quien, 30) then return end
	local c = Campos(msg)
	if c[2] == "A" then
		local id = c[3]
		-- el id de una guía empieza por el nombre de su autor: nadie anuncia guías ajenas
		if not id or id:sub(1, #quien + 1) ~= quien .. "-" then return end
		G.db.catalogo[id] = { id = id, ver = tonumber(c[4]) or 1, cat = c[5], votos = tonumber(c[6]) or 0,
			titulo = c[7] or "?", autor = quien, visto = time() }
		G:AvisarLuego("comunidad", 1)
	elseif c[2] == "V" and c[3] then
		G.db.votos[c[3]] = G.db.votos[c[3]] or {}
		G.db.votos[c[3]][quien] = true
		G:AvisarLuego("comunidad", 1)
	elseif c[2] == "Q" then
		if next(G.db.publicadas) and GetTime() - respondido > 120 then
			respondido = GetTime()
			G:After(2 + math.random() * 6, function() R:AnunciarTodas() end)
		end
	end
end
G:On("CHAT_MSG_CHANNEL", function(msg, autor, _, _, _, _, _, _, nombre)
	if R:EsSuCanal(nombre) then RecibirCanal(msg, autor) end
end)

-------------------------------------------------------------------------------
-- Envío y descarga de guías
-------------------------------------------------------------------------------
local TROZO = 170   -- con el id y la cabecera cabe en los 254 caracteres de un mensaje de addon
local pedidas = {}    -- [id] = { de = jugador, cuando }
local buzon = {}      -- [quien .. id] = { n, partes, cuantas }

-- Una guía que tengas (tuya o bajada) lista para enviar
local function Tengo(id) return G.db.propias[id] or G.db.comunidad[id] end

function R:EnviarGuia(id, a)
	local g = Tengo(id)
	if not g then return end
	local datos = G.Serial.Escapar(G.Serial.Escribir(g))
	local n = math.ceil(#datos / TROZO)
	for i = 1, n do
		EnviarAddon(table.concat({ "D", Limpio(id, 60), i, n, datos:sub((i - 1) * TROZO + 1, i * TROZO) }, ";"), "WHISPER", a)
	end
end

function R:Pedir(id, a)
	if not id or not a then return end
	pedidas[id] = { de = a, cuando = GetTime() }
	EnviarAddon("P;" .. Limpio(id, 60), "WHISPER", a)
	G:Print(("pidiendo la guía a %s..."):format(a))
	G:Avisar("comunidad")
end
function R:Bajando(id) return pedidas[id] and GetTime() - pedidas[id].cuando < 90 end

-- Ofrecer una guía: canal = "GUILD", "RAID", "PARTY" o el nombre de un jugador
function R:Ofrecer(id, canal)
	local g = Tengo(id)
	if not g then return end
	local msg = table.concat({ "O", Limpio(id, 60), g.ver or 1, Limpio(g.titulo, 80), Limpio(g.autor, 40) }, ";")
	if canal == "GUILD" or canal == "RAID" or canal == "PARTY" then EnviarAddon(msg, canal)
	else EnviarAddon(msg, "WHISPER", canal) end
end

local function Guardar(g, de)
	local limpia, err = G.Biblioteca:Limpiar(g)
	if not limpia then G:Print("la guía que ha llegado de " .. de .. " no vale: " .. (err or "?")) return end
	limpia.comunidad = true
	limpia.compartida = de
	limpia.bajada = time()
	if G.db.propias[limpia.id] then return end
	G.db.comunidad[limpia.id] = limpia
	G.db.ofertas[limpia.id] = nil
	G.Biblioteca:Poner(limpia)
	G:Print(("guía recibida: |cffffffff%s|r de %s. Está en Comunidad."):format(G.Seguro(limpia.titulo), G.Seguro(limpia.autor or de)))
	G:Avisar("comunidad")
end

G:On("CHAT_MSG_ADDON", function(prefijo, msg, tipo, quien)
	if prefijo ~= R.prefijo or not msg then return end
	quien = SinReino(quien)
	if not quien or quien == G.player then return end
	local tipoMsg = msg:sub(1, 2)
	if tipoMsg == "P;" then
		if Abuso(quien, 10) then return end
		local id = msg:sub(3)
		if Tengo(id) then R:EnviarGuia(id, quien) end
	elseif tipoMsg == "O;" then
		if Abuso(quien, 20) then return end
		local c = Campos(msg)
		local id = c[2]
		if not id or Tengo(id) or G.db.ocultas[id] then return end
		G.db.ofertas[id] = { id = id, ver = tonumber(c[3]) or 1, titulo = c[4] or "?", autor = c[5] or quien, de = quien,
			canal = tipo, cuando = time() }
		G:Print(("%s te ofrece la guía |cffffffff%s|r. Ábrela en Comunidad para bajarla."):format(quien, G.Seguro(c[4] or "?")))
		G:Avisar("comunidad")
	elseif tipoMsg == "D;" then
		local id, i, n, trozo = msg:match("^D;([^;]+);(%d+);(%d+);(.*)$")
		i, n = tonumber(i), tonumber(n)
		local p = pedidas[id]
		if not id or not p or p.de ~= quien or not i or not n or n > 330 or i > n then return end
		local k = quien .. "\001" .. id
		local b = buzon[k]
		if not b or b.n ~= n then b = { n = n, partes = {}, cuantas = 0 }; buzon[k] = b end
		if not b.partes[i] then b.partes[i] = trozo; b.cuantas = b.cuantas + 1 end
		p.cuando = GetTime()
		if b.cuantas == n then
			buzon[k] = nil
			pedidas[id] = nil
			local g = G.Serial.Leer(G.Serial.Desescapar(table.concat(b.partes)))
			if g then Guardar(g, quien) else G:Print("la guía de " .. quien .. " ha llegado rota. Prueba otra vez.") end
		end
	end
end)

-------------------------------------------------------------------------------
-- Arranque
-------------------------------------------------------------------------------
G:AlCargar(function()
	for id, g in pairs(G.db.propias) do g.propia = true; G.Biblioteca:Poner(g) end
	for id, g in pairs(G.db.comunidad) do g.comunidad = true; G.Biblioteca:Poner(g) end
	-- lo anunciado hace más de 2 semanas se olvida
	for id, c in pairs(G.db.catalogo) do if time() - (c.visto or 0) > 14 * 86400 then G.db.catalogo[id] = nil end end
end)
G:AlEntrar(function()
	G:After(10, function() R:Unirse() end)
	G:After(25, function() R:AnunciarTodas() end)
	G:Every(900, function() R:AnunciarTodas() end)
end)
