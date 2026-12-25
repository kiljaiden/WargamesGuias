--[[ Escribir una guía (o una parte) en el chat de banda, hermandad, grupo u oficiales.
     Respeta el límite del juego: 255 bytes por línea, sin partir enlaces; una línea cada 1,3 s para no saltar
     el antispam. Los hechizos de la guía salen como enlaces del juego ({s123}) y los objetos como enlaces de objeto.
     Cualquier otro código «|» se quita, para que el servidor no corte el mensaje. ]]
local _, ns = ...
local G = ns.G
local Ch = {}
G.Chat = Ch

local MAX = 250          -- un poco por debajo de 255 por seguridad
local PAUSA = 1.3
local cola, canal, siguiente = {}, nil, 0

local CANALES = {
	{ texto = "Chat de banda", valor = "RAID", puede = function() return GetNumRaidMembers() > 0 end, falta = "no estás en una banda." },
	{ texto = "Chat de hermandad", valor = "GUILD", puede = function() return IsInGuild() end, falta = "no estás en una hermandad." },
	{ texto = "Chat de oficiales", valor = "OFFICER", puede = function() return IsInGuild() end, falta = "no estás en una hermandad." },
	{ texto = "Chat de grupo", valor = "PARTY", puede = function() return GetNumPartyMembers() > 0 or GetNumRaidMembers() > 0 end, falta = "no estás en un grupo." },
	{ texto = "Decir (a los de alrededor)", valor = "SAY", puede = function() return true end },
}

-- Texto de la guía listo para el chat: sin códigos y con enlaces
local function Limpio(s)
	s = tostring(s or ""):gsub("|", "")
	return G.Fichas(s, "chat")
end

-- Parte un texto en líneas de MAX bytes sin cortar enlaces
local function Partir(texto, out, prefijo)
	prefijo = prefijo or ""
	local trozos = {}
	local pos = 1
	while pos <= #texto do
		local a, b = texto:find("|c%x%x%x%x%x%x%x%x|H.-|h.-|h|r", pos)
		if a then
			for w in texto:sub(pos, a - 1):gmatch("%S+") do trozos[#trozos + 1] = w end
			trozos[#trozos + 1] = texto:sub(a, b)
			pos = b + 1
		else
			for w in texto:sub(pos):gmatch("%S+") do trozos[#trozos + 1] = w end
			break
		end
	end
	local linea = prefijo
	for _, w in ipairs(trozos) do
		if #w > MAX - #prefijo then w = w:sub(1, MAX - #prefijo - 3) .. "..." end
		local cand = (linea == prefijo) and (linea .. w) or (linea .. " " .. w)
		if #cand > MAX then
			out[#out + 1] = linea
			linea = prefijo .. w
		else linea = cand end
	end
	if linea ~= prefijo then out[#out + 1] = linea end
end

local function Bloque(b, out, g)
	local t = b[1]
	if t == "t" then out[#out + 1] = "== " .. Limpio(b[2]) .. " =="
	elseif t == "st" then Partir(Limpio(b[2]) .. ":", out)
	elseif t == "p" then Partir(Limpio(b[2]), out)
	elseif t == "aviso" then Partir("(!) " .. Limpio(b[2]), out)
	elseif t == "l" then for _, x in ipairs(b[2] or {}) do Partir(Limpio(x), out, "- ") end
	elseif t == "tabla" then for _, x in ipairs(b[2] or {}) do Partir(Limpio(x[1]) .. ": " .. Limpio(x[2]), out, "- ") end
	elseif t == "url" then Partir(Limpio(b[2]) .. ": " .. (b[3] or ""):gsub("|", ""), out)
	elseif t == "obj" then
		local s = (b[3] and Limpio(b[3]) .. ": " or "")
		for _, id in ipairs(b[2] or {}) do s = s .. (G.PJ:EnlaceObjeto(id) or G.PJ:NombreObjeto(id)) .. " " end
		Partir(s, out)
	elseif t == "rangos" then
		out[#out + 1] = "Rangos: Aprendiz 1-75 (nivel 5), Oficial 50-150 (10), Experto 125-225 (20), Artesano 200-300 (35), Maestro 275-375 (50), Gran maestro 350-450 (65)."
	elseif t == "pasos" then
		for _, p in ipairs(b[2] or {}) do Ch.LineaPaso(p, out) end
	end
end

function Ch.LineaPaso(p, out)
	local nombre
	if p.t then nombre = Limpio(p.t)
	elseif p.s and GetSpellLink then nombre = GetSpellLink(p.s) or G.Progreso:NombrePaso(p)
	elseif p.i then nombre = G.PJ:EnlaceObjeto(p.i) or G.PJ:NombreObjeto(p.i)
	else nombre = Limpio(p.r or "?") end
	local s = (p[1] or 0) .. "-" .. (p[2] or 0) .. ": " .. nombre .. ((p.n and p.n > 0) and (" x" .. p.n) or "")
	local mats = {}
	for _, m in ipairs(p.m or {}) do
		if (m[2] or 0) > 0 then mats[#mats + 1] = m[2] .. " " .. (type(m[1]) == "number" and G.PJ:NombreObjeto(m[1]) or Limpio(m[1])) end
	end
	if #mats > 0 then s = s .. " (" .. table.concat(mats, ", ") .. ")" end
	if p.d then s = s .. " - " .. Limpio(p.d) end
	Partir(s, out)
end

-- Líneas de la guía entera o de un apartado (desde su «t» hasta el siguiente)
function Ch.Lineas(g, apartado, soloResumen)
	local out = {}
	Partir("[Guías Wargames] " .. Limpio(g.titulo) .. (apartado and (" - " .. Limpio(apartado)) or ""), out)
	if soloResumen or not apartado then if g.resumen and g.resumen ~= "" then Partir(Limpio(g.resumen), out) end end
	if soloResumen then return out end
	local dentro = not apartado
	for _, b in ipairs(g.bloques or {}) do
		if b[1] == "t" and apartado then
			if dentro then break end
			dentro = b[2] == apartado
		elseif dentro then Bloque(b, out, g) end
	end
	return out
end

-- Solo el tramo en el que vas (guías de profesión)
function Ch.LineasTramo(g)
	local i, estado = G.Progreso:Actual(g)
	local pasos = G.Progreso:Pasos(g)
	if not i or not pasos or estado == "hecha" then return nil end
	local out = {}
	Partir("[Guías Wargames] " .. Limpio(g.titulo) .. " - voy por aquí:", out)
	Ch.LineaPaso(pasos[i], out)
	if pasos[i + 1] then Ch.LineaPaso(pasos[i + 1], out) end
	return out
end

-------------------------------------------------------------------------------
-- Envío
-------------------------------------------------------------------------------
local reloj = CreateFrame("Frame")
reloj:Hide()
reloj:SetScript("OnUpdate", function(self)
	if GetTime() < siguiente then return end
	local l = table.remove(cola, 1)
	if not l then self:Hide(); canal = nil; return end
	SendChatMessage(l, canal)
	siguiente = GetTime() + PAUSA
end)

function Ch:Enviando() return #cola > 0 end
function Ch:Parar()
	local n = #cola
	wipe(cola); reloj:Hide(); canal = nil
	if n > 0 then G:Print("envío al chat parado (" .. n .. " líneas sin mandar).") end
end

function Ch:Enviar(lineas, destino)
	if not lineas or #lineas == 0 then return end
	if self:Enviando() then G:Print("ya estoy escribiendo otra guía en el chat. Espera o páralo desde «Al chat».") return end
	for _, l in ipairs(lineas) do cola[#cola + 1] = l end
	canal = destino
	siguiente = 0
	reloj:Show()
end

local function NombreCanal(v) for _, c in ipairs(CANALES) do if c.valor == v then return c.texto:lower() end end return v end

-- Pide confirmación si es largo y lo manda
function Ch:Confirmar(lineas, destino)
	if not lineas or #lineas == 0 then G:Print("no hay nada que escribir.") return end
	local function Ya() self:Enviar(lineas, destino) end
	if #lineas <= 6 then Ya() return end
	G.UI:Confirmar(("Se van a escribir %d líneas en el %s (una cada %.1f s, unos %d segundos). Puedes pararlo desde «Al chat». ¿Seguro?")
		:format(#lineas, NombreCanal(destino), PAUSA, math.ceil(#lineas * PAUSA)), Ya)
end

-- Menú del botón «Al chat»: primero el canal, luego qué parte
function Ch:Menu(boton, g)
	local K = G.K
	if self:Enviando() then
		K.Menu(boton, { { texto = "Parar el envío (" .. #cola .. " líneas en cola)", valor = "parar" } }, function() self:Parar() end)
		return
	end
	K.Menu(boton, CANALES, function(c)
		if not c.puede() then G:Print(c.falta) return end
		local partes = {}
		partes[#partes + 1] = { texto = "Solo el título y el resumen", f = function() return Ch.Lineas(g, nil, true) end }
		if G.Progreso:Pasos(g) and G.Progreso:Nivel(g) then
			partes[#partes + 1] = { texto = "El tramo en el que voy", f = function() return Ch.LineasTramo(g) end }
		end
		local n = 0
		for _, b in ipairs(g.bloques or {}) do
			if b[1] == "t" and n < 10 then
				n = n + 1
				local nombre = b[2]
				partes[#partes + 1] = { texto = "Apartado: " .. G.Fichas((tostring(nombre):gsub("|", "")), "plano"), f = function() return Ch.Lineas(g, nombre) end }
			end
		end
		local toda = Ch.Lineas(g)
		partes[#partes + 1] = { texto = ("Toda la guía (%d líneas)"):format(#toda), f = function() return toda end }
		K.Menu(boton, partes, function(it) self:Confirmar(it.f(), c.valor) end)
	end)
end

G:On("PLAYER_LEAVING_WORLD", function() if Ch:Enviando() then Ch:Parar() end end)
