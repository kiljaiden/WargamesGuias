--[[ Lector de guías: cabecera con botones según el tipo de guía, tu barra de profesión o de reputación,
     el ayudante de compra (guías de profesión) y el contenido: apartados, subtítulos, párrafos, listas, tablas,
     avisos, enlaces, objetos, rangos y tramos con tus materiales.
     Todos los textos se miden con la letra y el tamaño de Letra ya puestos (G.Fuente), para que nada se corte. ]]
local _, ns = ...
local G = ns.G
local K = G.K
local C = K.C
local Lector = {}
G.Lector = Lector

local RANGOS = {
	{ "Aprendiz", 5, "1-75", "10 de cobre" },
	{ "Oficial", 10, "50-150", "5 de plata" },
	{ "Experto", 20, "125-225", "50 de plata" },
	{ "Artesano", 35, "200-300", "5 de oro" },
	{ "Maestro", 50, "275-375", "10 de oro" },
	{ "Gran maestro", 65, "350-450", "35 de oro" },
}

local function Hex(c) return ("|cff%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255) end
local function Color(fs, c) fs:SetTextColor(c[1], c[2], c[3]) end

local function TooltipCosa(owner, cosa, extra)
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	if type(cosa) == "number" then GameTooltip:SetHyperlink("item:" .. cosa .. ":0:0:0:0:0:0:0")
	else GameTooltip:SetText(tostring(cosa), 1, 1, 1) end
	if extra then GameTooltip:AddLine(extra, 0.7, 0.75, 0.85, true) end
	GameTooltip:Show()
end
G.TooltipCosa = TooltipCosa

local function ClicCosa(cosa)
	if type(cosa) == "number" and IsModifiedClick() then
		local link = G.PJ:EnlaceObjeto(cosa)
		if link then HandleModifiedItemClick(link) end
	end
end

-- Texto de una guía: las de otros jugadores se enseñan como texto (sin códigos), y luego se ponen las fichas
local function Txt(g, s)
	if not s then return "" end
	if g.comunidad or g.propia then s = G.Seguro(s) end
	return G.Fichas(s, "ui")
end

-------------------------------------------------------------------------------
-- Piezas reutilizables (se esconden y se vuelven a usar en cada guía)
-------------------------------------------------------------------------------
local function Pool(crear)
	local p = { libres = {}, usados = {} }
	function p:Dar(padre)
		local o = table.remove(self.libres) or crear(padre)
		o:SetParent(padre); o:ClearAllPoints(); o:Show()
		self.usados[#self.usados + 1] = o
		return o
	end
	function p:Soltar()
		for _, o in ipairs(self.usados) do o:Hide(); self.libres[#self.libres + 1] = o end
		wipe(self.usados)
	end
	return p
end

function Lector:Crear(padre, opciones)
	local L = CreateFrame("Frame", nil, padre)
	L.opc = opciones or {}
	K.Fondo(L, C.panel, 1, C.borde)

	-- cabecera (su alto depende del resumen)
	local cab = CreateFrame("Frame", nil, L)
	cab:SetPoint("TOPLEFT", 1, -1); cab:SetPoint("TOPRIGHT", -1, -1); cab:SetHeight(104)
	local cf = K.Tex(cab, "BACKGROUND", C.panel2); cf:SetAllPoints()
	L.ico = cab:CreateTexture(nil, "ARTWORK"); L.ico:SetSize(44, 44); L.ico:SetPoint("TOPLEFT", 14, -12); L.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	local marcoIco = CreateFrame("Frame", nil, cab); marcoIco:SetPoint("TOPLEFT", L.ico, -2, 2); marcoIco:SetPoint("BOTTOMRIGHT", L.ico, 2, -2)
	marcoIco:SetBackdrop({ edgeFile = K.W8, edgeSize = 1 }); marcoIco:SetBackdropBorderColor(C.oro[1], C.oro[2], C.oro[3], 1)
	L.titulo = K.Texto(cab, 17, C.texto, K.FT); L.titulo:SetPoint("TOPLEFT", L.ico, "TOPRIGHT", 12, -1); L.titulo:SetPoint("RIGHT", -14, 0)
	L.meta = K.Texto(cab, 11, C.tenue); L.meta:SetPoint("TOPLEFT", L.titulo, "BOTTOMLEFT", 0, -4); L.meta:SetPoint("RIGHT", -14, 0)
	L.resumen = K.Texto(cab, 12, C.texto); L.resumen:SetPoint("TOPLEFT", L.ico, "BOTTOMLEFT", 0, -8)
	L.resumen:SetJustifyV("TOP")
	L.cab = cab
	-- botones de la cabecera
	L.botones = {}
	L.barraBotones = CreateFrame("Frame", nil, L)
	L.barraBotones:SetPoint("TOPLEFT", cab, "BOTTOMLEFT", 10, -6); L.barraBotones:SetPoint("TOPRIGHT", cab, "BOTTOMRIGHT", -10, -6); L.barraBotones:SetHeight(24)
	-- barra de profesión o reputación
	local est = CreateFrame("Frame", nil, L)
	est:SetPoint("TOPLEFT", L.barraBotones, "BOTTOMLEFT", 0, -8); est:SetPoint("TOPRIGHT", L.barraBotones, "BOTTOMRIGHT", 0, -8); est:SetHeight(18)
	est.t = K.Texto(est, 12, C.texto); est.t:SetPoint("LEFT")
	est.v = K.Texto(est, 11, C.tenue, K.FB, "RIGHT"); est.v:SetPoint("RIGHT")
	est.barra = K.Barra(est, 5, C.oro); est.barra:SetPoint("BOTTOMLEFT", 0, -6); est.barra:SetPoint("BOTTOMRIGHT", 0, -6)
	L.est = est

	-- contenido
	L.sf, L.hijo = K.Scroll(L)
	L.sf:SetPoint("TOPLEFT", est, "BOTTOMLEFT", 0, -14); L.sf:SetPoint("BOTTOMRIGHT", -8, 8)

	L.vacio = K.Texto(L, 13, C.tenue, K.FT, "CENTER"); L.vacio:SetPoint("CENTER"); L.vacio:SetText("Elige una guía de la lista")

	L.textos = Pool(function(p) return K.Texto(p, 12, C.texto) end)
	L.lineas = Pool(function(p) return K.Tex(p, "ARTWORK", C.borde) end)
	L.avisos = Pool(function(p)
		local f = CreateFrame("Frame", nil, p)
		f:SetBackdrop({ bgFile = K.W8, edgeFile = K.W8, edgeSize = 1 })
		f:SetBackdropColor(C.arcano[1] * 0.16, C.arcano[2] * 0.16, C.arcano[3] * 0.16, 1)
		f:SetBackdropBorderColor(C.arcano[1] * 0.6, C.arcano[2] * 0.6, C.arcano[3] * 0.6, 1)
		local m = K.Tex(f, "OVERLAY", C.arcano); m:SetWidth(3); m:SetPoint("TOPLEFT"); m:SetPoint("BOTTOMLEFT")
		f.t = K.Texto(f, 12, C.texto); f.t:SetPoint("TOPLEFT", 12, -8)
		return f
	end)
	L.urls = Pool(function(p)
		local e = K.Edit(p, 200, 22, "")
		e:SetScript("OnEditFocusGained", function(self) self:HighlightText(); self:SetBackdropBorderColor(C.oro[1], C.oro[2], C.oro[3], 1) end)
		e:SetScript("OnTextChanged", function(self) if self.fijo and self:GetText() ~= self.fijo then self:SetText(self.fijo); self:HighlightText() end end)
		K.Ayuda(e, { "Enlace", "Clic y Ctrl+C para copiarlo. Ábrelo en tu navegador." })
		return e
	end)
	L.iconos = Pool(function(p)
		local b = CreateFrame("Button", nil, p)
		b:SetSize(30, 30)
		b.i = b:CreateTexture(nil, "ARTWORK"); b.i:SetAllPoints(); b.i:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		b:SetBackdrop({ edgeFile = K.W8, edgeSize = 1 }); b:SetBackdropBorderColor(C.borde2[1], C.borde2[2], C.borde2[3], 1)
		b:SetScript("OnEnter", function(self) TooltipCosa(self, self.cosa, self.extra) end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		b:SetScript("OnClick", function(self) ClicCosa(self.cosa) end)
		return b
	end)
	L.mats = Pool(function(p)
		local b = CreateFrame("Button", nil, p)
		b:SetSize(120, 18)
		b.i = b:CreateTexture(nil, "ARTWORK"); b.i:SetSize(16, 16); b.i:SetPoint("LEFT"); b.i:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		b.t = K.Texto(b, 11, C.texto); b.t:SetPoint("LEFT", b.i, "RIGHT", 4, 0)
		b:SetScript("OnEnter", function(self) TooltipCosa(self, self.cosa, self.extra) end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		b:SetScript("OnClick", function(self)
			if IsModifiedClick() then ClicCosa(self.cosa)
			else G.Progreso:BuscarSubasta(G.PJ:NombreObjeto(self.cosa)) end
		end)
		return b
	end)
	L.filas = Pool(function(p)
		local f = CreateFrame("Frame", nil, p)
		f:SetBackdrop({ bgFile = K.W8, edgeFile = K.W8, edgeSize = 1 })
		f.rango = CreateFrame("Button", nil, f); f.rango:SetSize(62, 24); f.rango:SetPoint("TOPLEFT", 8, -8)
		f.rango:SetBackdrop({ bgFile = K.W8, edgeFile = K.W8, edgeSize = 1 })
		f.rango.t = K.Texto(f.rango, 12, C.oro, K.FT, "CENTER"); f.rango.t:SetPoint("CENTER")
		f.ok = K.Texto(f, 11, C.verde, K.FT, "CENTER"); f.ok:SetPoint("TOP", f.rango, "BOTTOM", 0, -3); f.ok:SetWidth(62)
		f.ico = CreateFrame("Button", nil, f); f.ico:SetSize(28, 28); f.ico:SetPoint("TOPLEFT", 80, -6)
		f.ico.i = f.ico:CreateTexture(nil, "ARTWORK"); f.ico.i:SetAllPoints(); f.ico.i:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		f.ico:SetScript("OnEnter", function(self)
			local p = self:GetParent().paso
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			if p.s then GameTooltip:SetHyperlink("spell:" .. p.s)
			elseif p.i then GameTooltip:SetHyperlink("item:" .. p.i .. ":0:0:0:0:0:0:0")
			else GameTooltip:SetText(G.Progreso:NombrePaso(p), 1, 1, 1) end
			GameTooltip:AddLine("Clic: buscarla en tu ventana de profesión", 0.7, 0.75, 0.85)
			GameTooltip:Show()
		end)
		f.ico:SetScript("OnLeave", function() GameTooltip:Hide() end)
		f.ico:SetScript("OnClick", function(self) G.Progreso:BuscarReceta(G.Progreso:NombreReceta(self:GetParent().paso)) end)
		f.nombre = K.Texto(f, 13, C.texto, K.FT); f.nombre:SetPoint("TOPLEFT", f.ico, "TOPRIGHT", 10, -1)
		f.donde = K.Texto(f, 11, C.tenue); f.donde:SetPoint("TOPLEFT", f.nombre, "BOTTOMLEFT", 0, -3)
		f.nota = K.Texto(f, 11, C.arcano)
		f.rango:SetScript("OnClick", function(self)
			local fila = self:GetParent()
			G.Progreso:MarcarHecho(fila.guia, fila.indice, not G.Progreso:Hecho(fila.guia, fila.indice))
		end)
		K.Ayuda(f.rango, { "Tramo", "Clic: marcarlo como hecho (o quitar la marca)." })
		return f
	end)
	L.otros = Pool(function(p) return CreateFrame("Frame", nil, p) end)
	L.botonesC = Pool(function(p) return K.Boton(p, "", 100, 22, "suave") end)

	function L:Mostrar(g) Lector.Mostrar(self, g) end
	L:SetScript("OnSizeChanged", function(self) if self.guia and self:IsShown() then G:After(0, function() Lector.Mostrar(self, self.guia) end) end end)
	Lector.todos = Lector.todos or {}
	table.insert(Lector.todos, L)
	return L
end

-- Si cambias la letra en «Aa», los lectores abiertos se vuelven a pintar con el tamaño nuevo
if ns.Letra then
	hooksecurefunc(ns.Letra, "Set", function()
		for _, L in ipairs(Lector.todos or {}) do if L:IsVisible() and L.guia then Lector.Mostrar(L, L.guia) end end
	end)
end

-------------------------------------------------------------------------------
-- Botones de la cabecera
-------------------------------------------------------------------------------
local function Botones(L, lista)
	for _, b in ipairs(L.botones) do b:Hide() end
	local x = 0
	for i, d in ipairs(lista) do
		local b = L.botones[i]
		if not b then b = K.Boton(L.barraBotones, "", 100, 24, "suave"); L.botones[i] = b end
		b.t:SetText(d[1])
		b:SetWidth(math.max(64, b.t:GetStringWidth() + 20))
		b:Estilo(d.estilo or "suave")
		b:SetScript("OnClick", function(self) PlaySound("igMainMenuOptionCheckBoxOn"); d[2](self) end)
		b:ClearAllPoints(); b:SetPoint("LEFT", x, 0)
		b:Show()
		x = x + b:GetWidth() + 6
	end
end

local function MenuCompartir(boton, g)
	local items = {
		{ texto = "Mandar la guía a la hermandad (con el addon)", valor = "GUILD" },
		{ texto = "Mandarla a la banda (con el addon)", valor = "RAID" },
		{ texto = "Mandarla al grupo (con el addon)", valor = "PARTY" },
		{ texto = "Mandarla a un jugador...", valor = "WHISPER" },
		{ texto = "Copiar como texto (Discord o el foro)", valor = "EXPORTAR" },
	}
	K.Menu(boton, items, function(it)
		if it.valor == "EXPORTAR" then G.UI:Exportar(g)
		elseif it.valor == "WHISPER" then
			G.UI:Pedir("Compartir guía", "¿A quién se la mandas? (tiene que tener Guías Wargames)", function(nombre)
				G.Red:Ofrecer(g.id, nombre); G:Print("guía ofrecida a " .. nombre .. ".")
			end)
		else
			if it.valor == "GUILD" and not IsInGuild() then G:Print("no estás en una hermandad.") return end
			if it.valor == "RAID" and GetNumRaidMembers() == 0 then G:Print("no estás en una banda.") return end
			if it.valor == "PARTY" and GetNumPartyMembers() == 0 then G:Print("no estás en un grupo.") return end
			G.Red:Ofrecer(g.id, it.valor)
			G:Print("guía ofrecida. Quien tenga Guías Wargames la verá en Comunidad.")
		end
	end)
end

function Lector.BotonesDe(L, g)
	local b = {}
	local pasos = G.Progreso:Pasos(g)
	if g.prof and pasos then
		local siguiendo = G.pj.seguida == g.id
		b[#b + 1] = { siguiendo and "Dejar de seguir" or "Seguir", estilo = siguiendo and "suave" or "primario", function()
			G.Rastreador:Seguir(not siguiendo and g.id or nil)
		end }
		b[#b + 1] = { "Lista de la compra", function() G.UI:ListaCompra(g) end }
	end
	b[#b + 1] = { G.db.favoritas[g.id] and "Quitar favorita" or "Favorita", function()
		G.db.favoritas[g.id] = not G.db.favoritas[g.id] or nil
		G.UI:Refrescar()
	end }
	b[#b + 1] = { "Al chat", function(self) G.Chat:Menu(self, g) end }
	if g.propia then
		b[#b + 1] = { "Editar", estilo = "primario", function() G.Editor:Abrir(g) end }
		b[#b + 1] = { G.db.publicadas[g.id] and "Quitar de la Red" or "Publicar en la Red", function() G.Red:Publicar(g.id, not G.db.publicadas[g.id]) end }
		b[#b + 1] = { "Compartir", function(self) MenuCompartir(self, g) end }
		b[#b + 1] = { "Borrar", estilo = "peligro", function()
			G.UI:Confirmar("¿Borrar la guía «" .. g.titulo .. "»? No se puede deshacer.", function()
				G.db.propias[g.id] = nil; G.db.publicadas[g.id] = nil
				G.Biblioteca:Quitar(g.id)
				if G.pj.seguida == g.id then G.Rastreador:Seguir(nil) end
				G:Avisar("comunidad")
			end)
		end }
	elseif g.comunidad then
		local yaVote = G.db.misVotos[g.id]
		b[#b + 1] = { (yaVote and "Te gusta" or "Me gusta") .. " (" .. G.Red:Votos(g.id) .. ")", estilo = yaVote and "suave" or "primario", function() G.Red:Votar(g.id) end }
		b[#b + 1] = { "Compartir", function(self) MenuCompartir(self, g) end }
		b[#b + 1] = { "Copiar y editar", function() G.Editor:Abrir(g, true) end }
		b[#b + 1] = { "Quitar", estilo = "peligro", function()
			G.UI:Confirmar("¿Quitar la guía «" .. g.titulo .. "» de tu biblioteca?", function()
				G.db.comunidad[g.id] = nil; G.db.ocultas[g.id] = true
				G.Biblioteca:Quitar(g.id)
				G:Avisar("comunidad")
			end)
		end }
	else
		b[#b + 1] = { "Compartir", function(self) MenuCompartir(self, g) end }
		b[#b + 1] = { "Copiar y editar", function() G.Editor:Abrir(g, true) end }
	end
	Botones(L, b)
end

-------------------------------------------------------------------------------
-- Estado: tu profesión, tu reputación o tu clase
-------------------------------------------------------------------------------
local function Estado(L, g)
	local est = L.est
	G.Fuente(est.t, 12); G.Fuente(est.v, 11)
	est:Show(); est.barra:Show()
	if g.prof then
		local p = G.PJ:Prof(g.prof)
		if p then
			est.t:SetText(G.NombreProf(g.prof) .. ": " .. Hex(C.oro) .. p.nivel .. "|r de " .. p.max)
			est.v:SetText(p.max < 450 and p.nivel >= p.max - 5 and Hex(C.ambar) .. "¡Aprende el siguiente rango en el instructor!|r" or "")
			est.barra:Valor(p.nivel / 450, C.oro)
		else
			est.t:SetText(Hex(C.tenue) .. "No tienes " .. G.NombreProf(g.prof) .. ".|r")
			est.v:SetText("")
			est.barra:Valor(0)
		end
	elseif g.faccion then
		local r = G.PJ:Rep(g.faccion)
		if r then
			local c = G.COLOR_REP[r.nivel] or C.texto
			local actual, tope = r.valor - r.min, r.max - r.min
			est.t:SetText(r.nombre .. ": " .. Hex(c) .. (G.NIVELES_REP[r.nivel] or "?") .. "|r")
			est.v:SetText(r.nivel < 8 and (actual .. " / " .. tope) or "")
			est.barra:Valor(r.nivel >= 8 and 1 or (tope > 0 and actual / tope or 0), c)
		else
			est.t:SetText(Hex(C.tenue) .. "Aún no conoces esta facción.|r")
			est.v:SetText(""); est.barra:Valor(0)
		end
	elseif g.clase then
		local tuya = g.clase == G.clase
		est.t:SetText(tuya and (G.ColorClase(g.clase) .. "Es tu clase|r") or (Hex(C.tenue) .. G.NombreClase(g.clase) .. "|r"))
		est.v:SetText(""); est.barra:Hide()
	else
		est.t:SetText(""); est.v:SetText(""); est.barra:Hide()
	end
end

-------------------------------------------------------------------------------
-- Contenido
-------------------------------------------------------------------------------
function Lector.Mostrar(L, g)
	L.guia = g
	for _, pool in ipairs({ L.textos, L.lineas, L.avisos, L.urls, L.iconos, L.mats, L.filas, L.otros, L.botonesC }) do pool:Soltar() end
	if not g then
		L.cab:Hide(); L.barraBotones:Hide(); L.est:Hide(); L.sf:Hide(); L.vacio:Show()
		return
	end
	L.vacio:Hide(); L.cab:Show(); L.barraBotones:Show(); L.sf:Show()

	-- cabecera: el alto crece con el resumen
	local anchoCab = math.max(200, L:GetWidth() - 30)
	L.ico:SetTexture(g.icono or (G.CAT[g.cat] and G.CAT[g.cat].icono) or "Interface\\Icons\\INV_Misc_Book_09")
	G.Fuente(L.titulo, 17, K.FT); G.Fuente(L.meta, 11); G.Fuente(L.resumen, 12)
	L.titulo:SetText(Txt(g, g.titulo or "?"))
	local meta = {}
	if g.comunidad or g.propia then
		meta[#meta + 1] = "Por " .. G.Seguro(g.autor or "?")
		if g.compartida and g.compartida ~= g.autor then meta[#meta + 1] = "te la pasó " .. G.Seguro(g.compartida) end
		meta[#meta + 1] = "versión " .. (g.ver or 1)
		if g.propia and G.db.publicadas[g.id] then meta[#meta + 1] = Hex(C.verde) .. "publicada en la Red|r" end
	else
		meta[#meta + 1] = "Guías Wargames"
		if g.fuentes and #g.fuentes > 0 then
			local a = {}
			for _, f in ipairs(g.fuentes) do a[#a + 1] = f[1] end
			meta[#meta + 1] = "basada en las guías del foro de " .. table.concat(a, ", ")
		end
	end
	L.meta:SetText(table.concat(meta, "  ·  "))
	L.resumen:SetWidth(anchoCab)
	L.resumen:SetHeight(0)
	L.resumen:SetText(Txt(g, g.resumen or ""))
	local hR = (g.resumen and g.resumen ~= "") and L.resumen:GetStringHeight() or 0
	L.resumen:SetHeight(math.max(1, hR))
	L.cab:SetHeight(12 + 44 + (hR > 0 and (8 + hR) or 0) + 10)
	Lector.BotonesDe(L, g)
	Estado(L, g)

	local hijo = L.hijo
	local W = math.max(200, L.sf:GetWidth() - 14)
	local y = 0
	local function Texto(s, size, col, font, sangria, padre, x0, ancho)
		local t = L.textos:Dar(padre or hijo)
		G.Fuente(t, size or 12, font or K.FB)
		Color(t, col or C.texto)
		t:SetJustifyH("LEFT"); t:SetJustifyV("TOP")
		t:SetWidth(ancho or (W - (sangria or 0)))
		t:SetHeight(0)
		t:SetText(s)
		t:SetPoint("TOPLEFT", (x0 or 0) + (sangria or 0), -y)
		local h = t:GetStringHeight()
		t:SetHeight(h)
		return t, h
	end

	local nivel = G.Progreso:Nivel(g)
	local actual = G.Progreso:Actual(g, nivel)

	-- ayudante de compra en las guías de profesión
	if g.prof and G.Progreso:Pasos(g) and nivel then
		local tramos = G.db.compraTramos or 3
		local lista = G.Progreso:Compra(g, tramos > 0 and tramos or nil)
		local faltan, total, sinPrecio = {}, 0, false
		for _, d in ipairs(lista) do
			if d.falta > 0 then
				faltan[#faltan + 1] = d
				local p = G.Precio(d.cosa)
				d.precio = p
				if p then total = total + p * d.falta else sinPrecio = true end
			end
		end
		local caja = L.otros:Dar(hijo)
		caja:SetBackdrop({ bgFile = K.W8, edgeFile = K.W8, edgeSize = 1 })
		caja:SetBackdropColor(C.oro[1] * 0.08, C.oro[2] * 0.08, C.oro[3] * 0.08, 1)
		caja:SetBackdropBorderColor(C.oro[1] * 0.55, C.oro[2] * 0.55, C.oro[3] * 0.55, 1)
		caja:SetPoint("TOPLEFT", 0, -y); caja:SetWidth(W)
		local y0 = y
		y = 8
		local cabT = (tramos > 0 and ("Lo que te falta comprar para los próximos " .. tramos .. " tramos") or "Lo que te falta comprar hasta el final")
		local _, h1 = Texto(cabT, 13, C.oro, K.FT, nil, caja, 10, W - 20)
		y = y + h1 + 6
		if #faltan == 0 then
			local _, h2 = Texto(Hex(C.verde) .. "Llevas todo lo que piden estos tramos.|r", 12, C.texto, nil, nil, caja, 10, W - 20)
			y = y + h2 + 8
		else
			local col = 0
			local anchoCol = math.floor((W - 30) / 2)
			for i, d in ipairs(faltan) do
				if i > 10 then break end
				local mb = L.mats:Dar(caja)
				mb.cosa = d.cosa
				mb.extra = "Clic: buscarlo en la subasta · Mayús+clic: enlazar"
				mb.i:SetTexture(G.PJ:IconoObjeto(d.cosa))
				G.Fuente(mb.t, 11)
				mb.t:SetText(Hex(C.oro) .. d.falta .. "|r " .. G.PJ:NombreObjeto(d.cosa) .. (d.precio and ("  " .. Hex(C.tenue) .. G.Dinero(d.precio * d.falta) .. "|r") or ""))
				mb:SetWidth(anchoCol); mb.t:SetWidth(anchoCol - 22)
				mb:SetHeight(18)
				mb:SetPoint("TOPLEFT", 10 + col * (anchoCol + 10), -y)
				col = col + 1
				if col == 2 then col = 0; y = y + 20 end
			end
			if col == 1 then y = y + 20 end
			local pie = (#faltan > 10 and ("y " .. (#faltan - 10) .. " más.  ") or "")
				.. (total > 0 and ("Coste aproximado: " .. G.Dinero(total) .. (sinPrecio and " (faltan precios de algunos)" or "")) or "Sin precios: escanea la subasta con Casa de Subastas.")
			y = y + 4
			local _, h3 = Texto(pie, 11, C.tenue, nil, nil, caja, 10, W - 150)
			local bl = L.botonesC:Dar(caja)
			bl.t:SetText("Lista completa"); bl:SetWidth(120)
			bl:SetScript("OnClick", function() G.UI:ListaCompra(g) end)
			bl:SetPoint("TOPRIGHT", -10, -(y - 3))
			y = y + math.max(h3, 22) + 6
		end
		caja:SetHeight(y + 2)
		y = y0 + y + 14
	end

	for _, b in ipairs(g.bloques or {}) do
		local tipo = b[1]
		if tipo == "t" then
			y = y + 10
			local _, h = Texto(Txt(g, b[2]), 14, C.oro, K.FT)
			y = y + h + 4
			local l = L.lineas:Dar(hijo); l:SetHeight(1); l:SetPoint("TOPLEFT", 0, -y); l:SetWidth(W); l:SetVertexColor(C.borde[1], C.borde[2], C.borde[3])
			y = y + 8
		elseif tipo == "st" then
			y = y + 4
			local _, h = Texto(Txt(g, b[2]), 12, C.ambar, K.FT)
			y = y + h + 4
		elseif tipo == "p" then
			local _, h = Texto(Txt(g, b[2]), 12, C.texto)
			y = y + h + 8
		elseif tipo == "l" then
			for _, item in ipairs(b[2] or {}) do
				local pt = L.textos:Dar(hijo); G.Fuente(pt, 12, K.FT); Color(pt, C.oro)
				pt:SetText("•"); pt:SetPoint("TOPLEFT", 4, -y); pt:SetWidth(10); pt:SetHeight(14)
				local _, h = Texto(Txt(g, item), 12, C.texto, nil, 16)
				y = y + h + 5
			end
			y = y + 4
		elseif tipo == "tabla" then
			local izq = math.floor(W * 0.46)
			for i, fila in ipairs(b[2] or {}) do
				local fondo = L.otros:Dar(hijo)
				fondo:SetBackdrop({ bgFile = K.W8 })
				local col = i % 2 == 1 and C.panel2 or C.panel
				fondo:SetBackdropColor(col[1], col[2], col[3], 1)
				fondo:SetPoint("TOPLEFT", 0, -y); fondo:SetWidth(W)
				local yy = y
				y = 4
				local _, h1 = Texto(Txt(g, fila[1] or ""), 12, C.texto, nil, nil, fondo, 8, izq - 14)
				local _, h2 = Texto(Hex(C.oro) .. Txt(g, fila[2] or "") .. "|r", 12, C.texto, K.FT, nil, fondo, izq, W - izq - 8)
				local h = math.max(h1, h2) + 8
				fondo:SetHeight(h)
				y = yy + h
			end
			y = y + 10
		elseif tipo == "aviso" then
			local f = L.avisos:Dar(hijo)
			f:SetPoint("TOPLEFT", 0, -y); f:SetWidth(W)
			G.Fuente(f.t, 12)
			f.t:SetWidth(W - 24); f.t:SetHeight(0); f.t:SetJustifyV("TOP"); f.t:SetJustifyH("LEFT"); f.t:SetText(Txt(g, b[2]))
			local hT = f.t:GetStringHeight()
			f.t:SetHeight(hT)
			local h = hT + 16
			f:SetHeight(h)
			y = y + h + 10
		elseif tipo == "url" then
			local _, h = Texto(Txt(g, b[2] or "Enlace"), 12, C.azul)
			y = y + h + 3
			local e = L.urls:Dar(hijo)
			e:SetPoint("TOPLEFT", 0, -y); e:SetWidth(W); e:SetHeight(22)
			e.fijo = b[3]; e:SetText(b[3] or ""); e:SetCursorPosition(0)
			y = y + 30
		elseif tipo == "obj" then
			if b[3] then local _, h = Texto(Txt(g, b[3]), 12, C.tenue); y = y + h + 4 end
			local x = 0
			for _, id in ipairs(b[2] or {}) do
				local ic = L.iconos:Dar(hijo)
				ic.cosa = id; ic.extra = "Mayús+clic: enlazar en el chat"
				ic.i:SetTexture(G.PJ:IconoObjeto(id))
				if x + 34 > W then x = 0; y = y + 34 end
				ic:SetPoint("TOPLEFT", x, -y)
				x = x + 34
			end
			y = y + 42
		elseif tipo == "rangos" then
			for i, r in ipairs(RANGOS) do
				local fondo = L.otros:Dar(hijo)
				fondo:SetPoint("TOPLEFT", 0, -y); fondo:SetSize(W, 22)
				fondo:SetBackdrop({ bgFile = K.W8 })
				local col = i % 2 == 1 and C.panel2 or C.panel
				fondo:SetBackdropColor(col[1], col[2], col[3], 1)
				local yy = y
				y = 4
				Texto(r[1], 12, C.oro, K.FT, nil, fondo, 8, W * 0.27)
				Texto("nivel " .. r[2], 12, C.texto, nil, nil, fondo, W * 0.28, W * 0.18)
				Texto("habilidad " .. r[3], 12, C.texto, nil, nil, fondo, W * 0.47, W * 0.28)
				Texto(r[4], 12, C.tenue, nil, nil, fondo, W * 0.76, W * 0.23)
				y = yy + 22
			end
			y = y + 12
		elseif tipo == "pasos" then
			for i, p in ipairs(b[2] or {}) do
				local f = L.filas:Dar(hijo)
				f.guia, f.indice, f.paso = g, i, p
				f:SetPoint("TOPLEFT", 0, -y); f:SetWidth(W)
				local hecho = G.Progreso:Hecho(g, i) or (nivel and nivel >= (p[2] or 0))
				local esActual = actual == i
				local fondo = esActual and C.hover or C.panel2
				f:SetBackdropColor(fondo[1], fondo[2], fondo[3], 1)
				local borde = esActual and C.oro or C.borde
				f:SetBackdropBorderColor(borde[1], borde[2], borde[3], 1)
				G.Fuente(f.rango.t, 12, K.FT); G.Fuente(f.ok, 11, K.FT)
				f.rango.t:SetText((p[1] or 0) .. "-" .. (p[2] or 0))
				f.rango:SetBackdropColor(C.panel[1], C.panel[2], C.panel[3], 1)
				f.rango:SetBackdropBorderColor(borde[1], borde[2], borde[3], 1)
				f.ok:SetText(hecho and "HECHO" or (esActual and "|cfff2bd52AHORA|r" or ""))
				f.ico.i:SetTexture(G.Progreso:IconoPaso(p, g))
				local nom = Txt(g, G.Progreso:NombrePaso(p))
				if p.n and p.n > 0 then nom = nom .. "  " .. Hex(C.tenue) .. "x" .. p.n .. "|r" end
				G.Fuente(f.nombre, 13, K.FT); G.Fuente(f.donde, 11); G.Fuente(f.nota, 11)
				f.nombre:SetJustifyH("LEFT"); f.donde:SetJustifyH("LEFT"); f.nota:SetJustifyH("LEFT")
				f.nombre:SetWidth(W - 100); f.nombre:SetHeight(0); f.nombre:SetText(nom)
				local hN = f.nombre:GetStringHeight()
				f.nombre:SetHeight(hN)
				f.donde:SetWidth(W - 100); f.donde:SetHeight(0); f.donde:SetText(p.d and Txt(g, p.d) or "")
				local hD = p.d and f.donde:GetStringHeight() or 0
				f.donde:SetHeight(math.max(1, hD))
				local hy = 8 + hN + (hD > 0 and hD + 3 or 0) + 6
				-- materiales con lo que llevas
				local mats = p.m or {}
				if #mats > 0 then
					local x = 0
					for _, m in ipairs(mats) do
						local mb = L.mats:Dar(f)
						mb.cosa = m[1]
						mb.extra = "Mayús+clic: enlazar · Clic con la subasta abierta: buscarlo"
						mb.i:SetTexture(G.PJ:IconoObjeto(m[1]))
						G.Fuente(mb.t, 11)
						local n = m[2] or 0
						local nombre = G.PJ:NombreObjeto(m[1])
						if n > 0 then
							local tienes = G.PJ:Cuantos(m[1])
							local col = tienes >= n and C.verde or (tienes > 0 and C.ambar or C.texto)
							mb.t:SetText(Hex(col) .. tienes .. "/" .. n .. "|r " .. Txt(g, nombre))
						else
							mb.t:SetText(Txt(g, nombre))
						end
						mb.t:SetWidth(0)
						local ancho = math.min(W - 100, mb.t:GetStringWidth() + 24)
						mb.t:SetWidth(ancho - 22)
						mb:SetWidth(ancho)
						if x > 0 and x + ancho > W - 100 then x = 0; hy = hy + 20 end
						mb:SetPoint("TOPLEFT", 80 + x, -hy)
						x = x + ancho + 10
					end
					hy = hy + 22
				end
				if p.x then
					f.nota:SetWidth(W - 100); f.nota:SetHeight(0); f.nota:SetText(Txt(g, p.x))
					f.nota:ClearAllPoints(); f.nota:SetPoint("TOPLEFT", 80, -hy)
					local hX = f.nota:GetStringHeight(); f.nota:SetHeight(hX)
					hy = hy + hX + 6
				else f.nota:SetText("") end
				local alto = math.max(48, hy + 4)
				f:SetHeight(alto)
				f:SetAlpha(hecho and not esActual and 0.6 or 1)
				y = y + alto + 4
			end
			y = y + 8
		end
	end
	-- fuentes al final
	if g.fuentes and #g.fuentes > 0 then
		y = y + 10
		local _, h = Texto("Guías del foro en las que se basa", 13, C.oro, K.FT)
		y = y + h + 6
		for _, f in ipairs(g.fuentes) do
			local _, h2 = Texto(f[1], 12, C.tenue); y = y + h2 + 2
			local e = L.urls:Dar(hijo)
			e:SetPoint("TOPLEFT", 0, -y); e:SetWidth(W); e:SetHeight(22)
			e.fijo = f[2]; e:SetText(f[2]); e:SetCursorPosition(0)
			y = y + 28
		end
	end
	L.sf:Alto(y + 10)
	if L.ultima ~= g.id then L.sf:Arriba(); L.ultima = g.id end
end
