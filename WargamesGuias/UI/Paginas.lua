--[[ Páginas: Inicio, Profesiones, Clases, Reputaciones, Útiles, Comunidad, Mis guías, Ajustes y búsqueda. ]]
local _, ns = ...
local G = ns.G
local K = G.K
local C = K.C
local UI = G.UI

local function Hex(c) return ("|cff%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255) end

-------------------------------------------------------------------------------
-- Línea secundaria de cada guía en las listas
-------------------------------------------------------------------------------
local function Detalle(g)
	if g.prof and g.cat == "prof" then
		local p = G.PJ:Prof(g.prof)
		if p then
			local i, estado = G.Progreso:Actual(g)
			if estado == "hecha" then return Hex(C.verde) .. p.nivel .. "/" .. p.max .. " · terminada|r" end
			return Hex(C.oro) .. p.nivel .. "/" .. p.max .. "|r" .. (i and (" · tramo " .. i) or "")
		end
		return Hex(C.apagado) .. "no la tienes|r"
	end
	if g.faccion then
		local r = G.PJ:Rep(g.faccion)
		if r then return Hex(G.COLOR_REP[r.nivel] or C.texto) .. (G.NIVELES_REP[r.nivel] or "") .. "|r" end
		return Hex(C.apagado) .. "sin conocer|r"
	end
	if g.clase then return g.clase == G.clase and (G.ColorClase(g.clase) .. "tu clase|r") or Hex(C.tenue) .. G.NombreClase(g.clase) .. "|r" end
	if g.comunidad or g.propia then
		return Hex(C.tenue) .. "por " .. G.Seguro(g.autor or "?") .. " · " .. G.Red:Votos(g.id) .. " me gusta|r"
	end
	return Hex(C.tenue) .. (g.sub or "") .. "|r"
end

-------------------------------------------------------------------------------
-- Lista de guías a la izquierda + lector a la derecha
-------------------------------------------------------------------------------
local function FilaLista(L)
	local f = CreateFrame("Button", nil, L)
	f.fondo = K.Tex(f, "BACKGROUND", C.panel2); f.fondo:SetAllPoints()
	f.marca = K.Tex(f, "OVERLAY", C.oro); f.marca:SetWidth(3); f.marca:SetPoint("TOPLEFT"); f.marca:SetPoint("BOTTOMLEFT")
	f.ico = f:CreateTexture(nil, "ARTWORK"); f.ico:SetSize(28, 28); f.ico:SetPoint("LEFT", 8, 0); f.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	f.t = K.Texto(f, 12, C.texto, K.FT); f.t:SetPoint("TOPLEFT", f.ico, "TOPRIGHT", 8, -1); f.t:SetPoint("RIGHT", -18, 0); f.t:SetHeight(14)
	f.d = K.Texto(f, 11, C.tenue); f.d:SetPoint("BOTTOMLEFT", f.ico, "BOTTOMRIGHT", 8, 1); f.d:SetPoint("RIGHT", -8, 0); f.d:SetHeight(13)
	f.fav = K.Texto(f, 12, C.oro, K.FT, "RIGHT"); f.fav:SetPoint("TOPRIGHT", -6, -6)
	f.cab = K.Texto(f, 10, C.tenue, K.FT); f.cab:SetPoint("BOTTOMLEFT", 6, 4)
	f:SetScript("OnEnter", function(self) if self.dato and not self.dato.cab then self.fondo:SetVertexColor(C.hover[1], C.hover[2], C.hover[3]) end end)
	f:SetScript("OnLeave", function(self) self:GetScript("OnShow")(self) end)
	f:SetScript("OnShow", function(self)
		local d = self.dato
		if not d then return end
		if d.cab then self.fondo:SetVertexColor(C.fondo[1], C.fondo[2], C.fondo[3]) else
			local sel = L.sel == d.id
			local c = sel and C.hover or C.panel2
			self.fondo:SetVertexColor(c[1], c[2], c[3])
		end
	end)
	return f
end

local function PintarFila(L, f, d)
	if d.cab then
		f.ico:Hide(); f.t:SetText(""); f.d:SetText(""); f.fav:SetText(""); f.marca:Hide()
		f.cab:SetText(d.cab:upper())
		f.fondo:SetVertexColor(C.fondo[1], C.fondo[2], C.fondo[3])
		return
	end
	f.cab:SetText("")
	f.ico:Show(); f.ico:SetTexture(d.icono or "Interface\\Icons\\INV_Misc_Book_09")
	f.t:SetText((d.comunidad or d.propia or d.remota) and G.Seguro(d.titulo or "?") or d.titulo)
	f.d:SetText(d.detalle or Detalle(d))
	f.fav:SetText(G.db.favoritas[d.id] and "*" or (G.pj.seguida == d.id and ">" or ""))
	local sel = L.sel == d.id
	if sel then f.marca:Show() else f.marca:Hide() end
	local c = sel and C.hover or C.panel2
	f.fondo:SetVertexColor(c[1], c[2], c[3])
end

-- Construye la página. opts: { datos = function() -> lista, alElegir = function(d) (opcional), arriba = alto extra }
local function ListaYLector(m, opts)
	local lado = CreateFrame("Frame", nil, m)
	lado:SetPoint("TOPLEFT", 0, -(opts.arriba or 0)); lado:SetPoint("BOTTOMLEFT"); lado:SetWidth(280)
	local filtro = K.Edit(lado, 280, 24, "Filtrar...")
	filtro:SetPoint("TOPLEFT")
	local L
	L = K.Lista(lado, 46, FilaLista, function(f, d) PintarFila(L, f, d) end)
	L:SetPoint("TOPLEFT", filtro, "BOTTOMLEFT", 0, -8); L:SetPoint("BOTTOMRIGHT")
	local lector = G.Lector:Crear(m)
	lector:SetPoint("TOPLEFT", lado, "TOPRIGHT", 12, 0); lector:SetPoint("BOTTOMRIGHT")
	m.lista, m.lector, m.filtro = L, lector, filtro

	function m:Pintar()
		local todas = opts.datos()
		local txt = G.Plano(filtro:GetText())
		local r = {}
		for _, d in ipairs(todas) do
			if d.cab or txt == "" or G.Plano((d.titulo or "") .. " " .. (d.sub or "") .. " " .. (d.autor or "")):find(txt, 1, true) then r[#r + 1] = d end
		end
		-- sin cabeceras vacías
		local limpio = {}
		for i, d in ipairs(r) do
			if not d.cab or (r[i + 1] and not r[i + 1].cab) then limpio[#limpio + 1] = d end
		end
		-- la guía elegida: la que se pidió abrir, la de antes o la primera
		local pedida = UI.elegida and UI.elegida[m.key]
		if pedida then L.sel = pedida; UI.elegida[m.key] = nil end
		local hay
		for _, d in ipairs(limpio) do if d.id == L.sel then hay = d end end
		if not hay then for _, d in ipairs(limpio) do if not d.cab then hay = d; L.sel = d.id; break end end end
		L:Datos(limpio)
		if pedida then
			for i, d in ipairs(limpio) do if d.id == pedida then L.barra:SetValue(math.max(0, i - 3)) end end
		end
		if opts.alElegir and hay then opts.alElegir(hay, lector) else lector:Mostrar(hay and not hay.cab and G.Biblioteca:Get(hay.id) or nil) end
	end
	L.alClic = function(d)
		if d.cab then return end
		L.sel = d.id
		m:Pintar()
	end
	filtro.alCambiar = function() m:Pintar() end
	-- clic en las filas
	hooksecurefunc(L, "Pintar", function(self)
		for _, f in ipairs(self.filas) do
			if not f.conClic then
				f.conClic = true
				f:SetScript("OnClick", function(fr) if fr.dato then PlaySound("igMainMenuOptionCheckBoxOn"); L.alClic(fr.dato) end end)
			end
		end
	end)
	return lado
end

-- Guías de una categoría con cabeceras por apartado (las de tu clase o profesiones primero)
local function DatosCategoria(cat)
	local lista = G.Biblioteca:DeCategoria(cat)
	local r, ultima = {}, nil
	-- arriba: las favoritas y las tuyas
	local tuyas = {}
	for _, g in ipairs(lista) do
		local mia = G.db.favoritas[g.id] or (g.clase and g.clase == G.clase) or (g.prof and g.cat == "prof" and g.principal and G.PJ:Prof(g.prof))
		if mia then tuyas[#tuyas + 1] = g end
	end
	if #tuyas > 0 then
		r[#r + 1] = { cab = cat == "clase" and "Tu clase y favoritas" or (cat == "prof" and "Tus profesiones y favoritas" or "Favoritas") }
		for _, g in ipairs(tuyas) do r[#r + 1] = g end
	end
	for _, g in ipairs(lista) do
		if g.sub ~= ultima then r[#r + 1] = { cab = g.sub or "Otras" }; ultima = g.sub end
		r[#r + 1] = g
	end
	return r
end

local function PaginaCategoria(key, titulo, icono, orden, sub)
	UI:Pagina({
		key = key, titulo = titulo, icono = icono, orden = orden, sub = sub,
		cuenta = function() return #G.Biblioteca:DeCategoria(key) end,
		crear = function(m) m.key = key; ListaYLector(m, { datos = function() return DatosCategoria(key) end }) end,
		mostrar = function(m) m:Pintar() end,
	})
end

PaginaCategoria("prof", "Profesiones", "Interface\\Icons\\Trade_BlackSmithing", 2, "De 1 a 450, tramo a tramo, con tus materiales. Pulsa «Seguir» para llevarla en pantalla.")
PaginaCategoria("clase", "Clases", "Interface\\Icons\\INV_Misc_Book_11", 3, "Lo esencial de cada especialización para bandas, y las guías completas del foro.")
PaginaCategoria("rep", "Reputaciones", "Interface\\Icons\\INV_Misc_TabardSummer01", 4, "Cómo empezar, cómo subir y qué recompensas dan, con tu reputación de ahora.")
PaginaCategoria("util", "Útiles", "Interface\\Icons\\INV_Misc_Note_05", 5, "Equitación, especializaciones de profesión y trucos.")

-------------------------------------------------------------------------------
-- Inicio
-------------------------------------------------------------------------------
local function Panel(p, titulo)
	local f = CreateFrame("Frame", nil, p)
	K.Fondo(f, C.panel, 1, C.borde)
	f.t = K.Texto(f, 13, C.oro, K.FT); f.t:SetPoint("TOPLEFT", 12, -10); f.t:SetText(titulo)
	f.filas = {}
	function f:Fila(i)
		local b = self.filas[i]
		if not b then
			b = CreateFrame("Button", nil, self)
			b:SetHeight(36); b:SetPoint("TOPLEFT", 8, -32 - (i - 1) * 38); b:SetPoint("RIGHT", -8, 0)
			b.fondo = K.Tex(b, "BACKGROUND", C.panel2); b.fondo:SetAllPoints()
			b.ico = b:CreateTexture(nil, "ARTWORK"); b.ico:SetSize(26, 26); b.ico:SetPoint("LEFT", 6, 0); b.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			b.t = K.Texto(b, 12, C.texto, K.FT); b.t:SetPoint("TOPLEFT", b.ico, "TOPRIGHT", 8, 0); b.t:SetPoint("RIGHT", -90, 0); b.t:SetHeight(14)
			b.d = K.Texto(b, 11, C.tenue); b.d:SetPoint("BOTTOMLEFT", b.ico, "BOTTOMRIGHT", 8, 0); b.d:SetPoint("RIGHT", -8, 0); b.d:SetHeight(13)
			b.v = K.Texto(b, 12, C.oro, K.FT, "RIGHT"); b.v:SetPoint("TOPRIGHT", -8, -4)
			b.barra = K.Barra(b, 2, C.oro); b.barra:SetPoint("BOTTOMLEFT", 0, 0); b.barra:SetPoint("BOTTOMRIGHT", 0, 0)
			b:SetScript("OnEnter", function(s) s.fondo:SetVertexColor(C.hover[1], C.hover[2], C.hover[3]) end)
			b:SetScript("OnLeave", function(s) s.fondo:SetVertexColor(C.panel2[1], C.panel2[2], C.panel2[3]) end)
			b:SetScript("OnClick", function(s) if s.id then UI:AbrirGuia(s.id) elseif s.alClic then s.alClic() end end)
			self.filas[i] = b
		end
		b:Show()
		return b
	end
	function f:Vaciar() for _, b in ipairs(self.filas) do b:Hide() end end
	f.nada = K.Texto(f, 12, C.tenue); f.nada:SetPoint("TOPLEFT", 14, -36); f.nada:SetPoint("RIGHT", -14, 0)
	return f
end

UI:Pagina({
	key = "inicio", titulo = "Inicio", icono = "Interface\\Icons\\INV_Misc_Book_09", orden = 1,
	sub = "Lo que te sirve ahora: tus profesiones, tu clase y tus reputaciones.",
	crear = function(m)
		m.prof = Panel(m, "Tus profesiones"); m.prof:SetPoint("TOPLEFT"); m.prof:SetPoint("BOTTOMRIGHT", m, "BOTTOM", -6, 150)
		m.clase = Panel(m, "Tu clase"); m.clase:SetPoint("TOPLEFT", m.prof, "BOTTOMLEFT", 0, -10); m.clase:SetPoint("BOTTOMRIGHT", m, "BOTTOM", -6, 0)
		m.rep = Panel(m, "Reputaciones de Rasganorte"); m.rep:SetPoint("TOPLEFT", m, "TOP", 6, 0); m.rep:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", 0, 190)
		m.comu = Panel(m, "Comunidad"); m.comu:SetPoint("TOPLEFT", m.rep, "BOTTOMLEFT", 0, -10); m.comu:SetPoint("BOTTOMRIGHT")
		local nueva = K.Boton(m.comu, "Escribir una guía", 140, 24, "primario", function() UI:Abrir("mias"); G.Editor:Abrir() end)
		nueva:SetPoint("BOTTOMLEFT", 12, 12)
		local red = K.Boton(m.comu, "Ver la Red Wargames", 150, 24, "suave", function() UI:Abrir("comunidad") end)
		red:SetPoint("LEFT", nueva, "RIGHT", 8, 0)
	end,
	mostrar = function(m)
		-- profesiones
		m.prof:Vaciar()
		local n = 0
		for _, pdef in ipairs(G.PROFESIONES) do
			local p = G.PJ:Prof(pdef.key)
			local g = p and G.Biblioteca:DeProfesion(pdef.key)
			if g and n < 8 then
				n = n + 1
				local b = m.prof:Fila(n)
				b.id = g.id
				b.ico:SetTexture(g.icono)
				b.t:SetText(p.nombre)
				local i, estado = G.Progreso:Actual(g)
				local paso = i and G.Progreso:Pasos(g) and G.Progreso:Pasos(g)[i]
				b.d:SetText(estado == "hecha" and "Terminada" or (paso and ("Ahora: " .. G.Progreso:NombrePaso(paso)) or "Abre la guía"))
				b.v:SetText(p.nivel .. "/" .. p.max)
				b.barra:Valor(p.nivel / 450)
			end
		end
		m.prof.nada:SetText(n == 0 and "No tienes profesiones todavía. Mira la categoría Profesiones para elegir." or "")
		-- clase
		m.clase:Vaciar()
		local gc = G.Biblioteca:Get("clase-" .. tostring(G.clase):lower())
		if gc then
			local b = m.clase:Fila(1)
			b.id = gc.id; b.ico:SetTexture(gc.icono); b.t:SetText(G.ColorClase(G.clase) .. gc.titulo .. "|r")
			b.d:SetText(gc.resumen or ""); b.v:SetText(""); b.barra:Valor(0)
		end
		-- reputaciones
		m.rep:Vaciar()
		n = 0
		for _, g in ipairs(G.Biblioteca:DeCategoria("rep")) do
			if g.sub == "Rasganorte" and n < 9 then
				local r = G.PJ:Rep(g.faccion)
				if not r or r.nivel < 8 then
					n = n + 1
					local b = m.rep:Fila(n)
					b.id = g.id; b.ico:SetTexture(g.icono); b.t:SetText(g.titulo)
					if r then
						local c = G.COLOR_REP[r.nivel] or C.texto
						b.d:SetText(Hex(c) .. (G.NIVELES_REP[r.nivel] or "") .. "|r  " .. (r.valor - r.min) .. " / " .. (r.max - r.min))
						b.barra:Valor((r.max - r.min) > 0 and (r.valor - r.min) / (r.max - r.min) or 0, c)
					else b.d:SetText("Aún no la conoces"); b.barra:Valor(0) end
					b.v:SetText("")
				end
			end
		end
		m.rep.nada:SetText(n == 0 and "¡Todas en Exaltado!" or "")
		-- comunidad
		m.comu:Vaciar()
		local enRed, ofertas, bajadas = 0, 0, 0
		for id in pairs(G.db.catalogo) do if not G.db.comunidad[id] and not G.db.ocultas[id] then enRed = enRed + 1 end end
		for _ in pairs(G.db.ofertas) do ofertas = ofertas + 1 end
		for _ in pairs(G.db.comunidad) do bajadas = bajadas + 1 end
		local propias = 0
		for _ in pairs(G.db.propias) do propias = propias + 1 end
		m.comu.nada:SetText(("%d guías nuevas en la Red Wargames · %d que te han ofrecido · %d bajadas · %d escritas por ti.\n\nEscribe tus propias guías (rutas, estrategias, trucos) y compártelas con tu hermandad, tu banda o con todos los que tengan el addon."):format(enRed, ofertas, bajadas, propias))
	end,
})

-------------------------------------------------------------------------------
-- Búsqueda (desde la cabecera)
-------------------------------------------------------------------------------
UI:Pagina({
	key = "buscar", titulo = "Búsqueda", icono = "Interface\\Icons\\INV_Misc_Spyglass_02", orden = 90, oculta = true,
	subtitulo = function() return "Resultados para «" .. (UI.busqueda or "") .. "»" end,
	crear = function(m)
		m.key = "buscar"
		ListaYLector(m, { datos = function()
			local r = G.Biblioteca:Buscar(UI.busqueda or "")
			local out, ultima = {}, nil
			table.sort(r, function(a, b) if a.cat ~= b.cat then return (a.cat or "") < (b.cat or "") end return (a.titulo or "") < (b.titulo or "") end)
			for _, g in ipairs(r) do
				local cat = g.propia and "Mis guías" or (g.comunidad and "Comunidad" or (G.CAT[g.cat] and G.CAT[g.cat].titulo or "Otras"))
				if cat ~= ultima then out[#out + 1] = { cab = cat }; ultima = cat end
				out[#out + 1] = g
			end
			return out
		end })
	end,
	mostrar = function(m) m:Pintar() end,
})

-------------------------------------------------------------------------------
-- Comunidad
-------------------------------------------------------------------------------
local function DatosComunidad()
	local r = {}
	local ofertas = {}
	for id, o in pairs(G.db.ofertas) do
		if not G.db.comunidad[id] and not G.db.propias[id] then
			ofertas[#ofertas + 1] = { id = id, remota = true, titulo = o.titulo, autor = o.autor, de = o.de, ver = o.ver, oferta = true,
				icono = "Interface\\Icons\\INV_Letter_15", detalle = Hex(C.ambar) .. "te la ofrece " .. G.Seguro(o.de) .. "|r" }
		end
	end
	if #ofertas > 0 then
		r[#r + 1] = { cab = "Te las han ofrecido" }
		for _, d in ipairs(ofertas) do r[#r + 1] = d end
	end
	local red = {}
	for id, c in pairs(G.db.catalogo) do
		local tengo = G.db.comunidad[id]
		if not G.db.ocultas[id] and not G.db.propias[id] and (not tengo or (tengo.ver or 1) < (c.ver or 1)) then
			red[#red + 1] = { id = id, remota = true, titulo = c.titulo, autor = c.autor, de = c.autor, ver = c.ver, cat = c.cat,
				icono = G.CAT[c.cat] and G.CAT[c.cat].icono or "Interface\\Icons\\INV_Misc_Book_09",
				detalle = Hex(C.tenue) .. "por " .. G.Seguro(c.autor) .. " · " .. G.Red:Votos(id) .. " me gusta" .. (tengo and (" · " .. Hex(C.verde) .. "versión nueva") or "") .. "|r",
				votos = G.Red:Votos(id), actualiza = tengo and true or nil }
		end
	end
	table.sort(red, function(a, b) if a.votos ~= b.votos then return a.votos > b.votos end return (a.titulo or "") < (b.titulo or "") end)
	if #red > 0 then
		r[#r + 1] = { cab = "En la Red Wargames" }
		for _, d in ipairs(red) do r[#r + 1] = d end
	end
	local bajadas = G.Biblioteca:DeCategoria("comu")
	if #bajadas > 0 then
		r[#r + 1] = { cab = "En tu biblioteca" }
		for _, g in ipairs(bajadas) do r[#r + 1] = g end
	end
	return r
end

local function FichaRemota(m)
	local f = CreateFrame("Frame", nil, m.lector)
	f:SetPoint("TOPLEFT", 1, -1); f:SetPoint("BOTTOMRIGHT", -1, 1)
	K.Fondo(f, C.panel, 1, C.panel)
	f.ico = f:CreateTexture(nil, "ARTWORK"); f.ico:SetSize(52, 52); f.ico:SetPoint("TOPLEFT", 24, -24); f.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	f.t = K.Texto(f, 18, C.texto, K.FT); f.t:SetPoint("TOPLEFT", f.ico, "TOPRIGHT", 14, -2); f.t:SetPoint("RIGHT", -20, 0)
	f.d = K.Texto(f, 12, C.tenue); f.d:SetPoint("TOPLEFT", f.t, "BOTTOMLEFT", 0, -6); f.d:SetPoint("RIGHT", -20, 0)
	f.info = K.Texto(f, 12, C.texto); f.info:SetPoint("TOPLEFT", f.ico, "BOTTOMLEFT", 0, -20); f.info:SetPoint("RIGHT", -20, 0)
	f.bajar = K.Boton(f, "Descargar", 140, 28, "primario", function()
		if f.dato then G.Red:Pedir(f.dato.id, f.dato.de); G:After(0.2, function() UI:Refrescar() end) end
	end)
	f.bajar:SetPoint("TOPLEFT", f.info, "BOTTOMLEFT", 0, -16)
	f.ocultar = K.Boton(f, "No me interesa", 130, 28, "suave", function()
		if f.dato then G.db.ocultas[f.dato.id] = true; G.db.ofertas[f.dato.id] = nil; UI:Refrescar() end
	end)
	f.ocultar:SetPoint("LEFT", f.bajar, "RIGHT", 8, 0)
	f:Hide()
	return f
end

UI:Pagina({
	key = "comunidad", titulo = "Comunidad", icono = "Interface\\Icons\\INV_Letter_15", orden = 6,
	sub = "Guías escritas por otros jugadores: bájalas, vota las mejores y compártelas.",
	cuenta = function()
		local n = 0
		for id in pairs(G.db.ofertas) do if not G.db.comunidad[id] then n = n + 1 end end
		return n
	end,
	crear = function(m)
		m.key = "comunidad"
		local barra = CreateFrame("Frame", nil, m); barra:SetPoint("TOPLEFT"); barra:SetPoint("TOPRIGHT"); barra:SetHeight(28)
		local preguntar = K.Boton(barra, "Buscar guías en la Red", 170, 24, "primario", function()
			if not G.db.red then G:Print("la Red Wargames está apagada en Ajustes.") return end
			G.Red:Unirse(); G.Red:Preguntar(); G:Print("preguntando en la Red Wargames qué guías hay. Las respuestas llegan en unos segundos.")
		end)
		preguntar:SetPoint("LEFT")
		local importar = K.Boton(barra, "Importar texto", 120, 24, "suave", function() UI:Importar() end)
		importar:SetPoint("LEFT", preguntar, "RIGHT", 8, 0)
		m.estado = K.Texto(barra, 11, C.tenue, K.FB, "RIGHT"); m.estado:SetPoint("RIGHT")
		ListaYLector(m, { arriba = 36, datos = DatosComunidad, alElegir = function(d, lector)
			if d.remota then
				lector:Mostrar(nil)
				m.ficha = m.ficha or FichaRemota(m)
				local f = m.ficha
				f.dato = d
				f.ico:SetTexture(d.icono)
				f.t:SetText(G.Seguro(d.titulo))
				f.d:SetText("Por " .. G.Seguro(d.autor or "?") .. " · versión " .. (d.ver or 1) .. (d.cat and G.CAT[d.cat] and (" · " .. G.CAT[d.cat].titulo) or ""))
				local bajando = G.Red:Bajando(d.id)
				f.info:SetText((d.oferta and (G.Seguro(d.de) .. " te ha ofrecido esta guía.") or "Guía anunciada en la Red Wargames.") ..
					"\n\nAl descargarla se la pides a " .. G.Seguro(d.de or "?") .. ": tiene que estar conectado." ..
					(d.actualiza and "\n\nYa tienes una versión anterior: se cambiará por la nueva." or "") ..
					"\n\nLas guías de otros jugadores se ven como texto: no pueden ejecutar nada en tu juego.")
				f.bajar.t:SetText(bajando and "Descargando..." or (d.actualiza and "Actualizar" or "Descargar"))
				if bajando then f.bajar:Disable() else f.bajar:Enable() end
				f:Show()
			else
				if m.ficha then m.ficha:Hide() end
				lector:Mostrar(G.Biblioteca:Get(d.id))
			end
		end })
	end,
	mostrar = function(m)
		if m.ficha then m.ficha:Hide() end
		m.estado:SetText(G.db.red and (G.Red:Indice() and Hex(C.verde) .. "Conectado a la Red Wargames|r" or Hex(C.ambar) .. "Conectando a la Red...|r") or Hex(C.rojo) .. "Red Wargames apagada|r")
		m:Pintar()
	end,
})

-------------------------------------------------------------------------------
-- Mis guías
-------------------------------------------------------------------------------
UI:Pagina({
	key = "mias", titulo = "Mis guías", icono = "Interface\\Icons\\INV_Feather_05", orden = 7,
	sub = "Las guías que escribes tú. Publícalas en la Red o pásaselas a tu hermandad.",
	cuenta = function() local n = 0; for _ in pairs(G.db.propias) do n = n + 1 end; return n end,
	crear = function(m)
		m.key = "mias"
		local barra = CreateFrame("Frame", nil, m); barra:SetPoint("TOPLEFT"); barra:SetPoint("TOPRIGHT"); barra:SetHeight(28)
		local nueva = K.Boton(barra, "Nueva guía", 120, 24, "primario", function() G.Editor:Abrir() end)
		nueva:SetPoint("LEFT")
		local importar = K.Boton(barra, "Importar texto", 120, 24, "suave", function() UI:Importar() end)
		importar:SetPoint("LEFT", nueva, "RIGHT", 8, 0)
		local ayuda = K.Texto(barra, 11, C.tenue, K.FB, "RIGHT"); ayuda:SetPoint("RIGHT")
		ayuda:SetText("También puedes copiar cualquier guía y cambiarla a tu gusto (botón «Copiar y editar»).")
		ListaYLector(m, { arriba = 36, datos = function()
			local r = G.Biblioteca:DeCategoria("mias")
			if #r == 0 then return {} end
			return r
		end })
		m.vacio = K.Texto(m, 13, C.tenue, K.FT, "CENTER"); m.vacio:SetPoint("CENTER", m.lista, "CENTER", 0, 40); m.vacio:SetWidth(250)
		m.vacio:SetText("Aún no has escrito ninguna guía.\n\nPulsa «Nueva guía».")
	end,
	mostrar = function(m)
		m:Pintar()
		if next(G.db.propias) then m.vacio:Hide() else m.vacio:Show() end
	end,
})

-------------------------------------------------------------------------------
-- Ajustes
-------------------------------------------------------------------------------
UI:Pagina({
	key = "ajustes", titulo = "Ajustes", icono = "Interface\\Icons\\Trade_Engineering", orden = 8,
	sub = "Red Wargames, rastreador, botón del minimapa y letra.",
	crear = function(m)
		local col = CreateFrame("Frame", nil, m); col:SetPoint("TOPLEFT"); col:SetPoint("BOTTOMRIGHT", m, "BOTTOM", -10, 0)
		K.Fondo(col, C.panel, 1, C.borde)
		local y = -14
		local function Cab(t) local f = K.Texto(col, 13, C.oro, K.FT); f:SetPoint("TOPLEFT", 14, y); f:SetText(t); y = y - 26 end
		local function Inter(t, get, set, ayuda)
			local i = K.Interruptor(col, t, get, set, 400); i:SetPoint("TOPLEFT", 14, y); y = y - 26
			if ayuda then K.Ayuda(i, { t, ayuda }) end
			return i
		end
		Cab("Red Wargames")
		Inter("Conectar a la Red Wargames", function() return G.db.red end, function(v)
			G.db.red = v
			if v then G.Red:Unirse() else G.Red:Salir() end
		end, "Canal oculto por el que se anuncian las guías de la comunidad. Sin él solo puedes compartir por hermandad, grupo o susurro.")
		y = y - 8
		Cab("Rastreador")
		Inter("Enseñar el rastreador de la guía que sigues", function() return G.db.rastreador.activo end, function(v) G.db.rastreador.activo = v; G.Rastreador:Pintar() end)
		Inter("Abrirlo solo al abrir la ventana de profesión", function() return G.db.rastreador.conProfesion end, function(v) G.db.rastreador.conProfesion = v; G.Rastreador:Pintar() end,
			"Si está encendido, el rastreador se ve solo mientras tienes abierta la ventana de tu profesión (o la sigues en recolección).")
		Inter("Bloquear su posición", function() return G.db.rastreador.bloqueado end, function(v) G.db.rastreador.bloqueado = v end)
		y = y - 8
		Cab("Ayudante de compra")
		Inter("Abrir la lista de la compra junto a la subasta", function() return G.db.ayudanteSubasta end, function(v) G.db.ayudanteSubasta = v end,
			"Si sigues una guía de profesión y te faltan materiales, al abrir la casa de subastas sale la lista al lado, con precios y «Buscar el siguiente».")
		y = y - 8
		Cab("Minimapa")
		Inter("Ocultar el botón del minimapa", function() return G.db.minimapa.oculto end, function(v) G.db.minimapa.oculto = v; G.Minimapa:Pintar() end)
		y = y - 8
		Cab("Letra")
		if ns.Letra then ns.Letra:Controls(col, 14, y, { fondo = C.panel2, acento = C.oro, texto = C.texto, tenue = C.tenue }, true, 380) end

		local der = CreateFrame("Frame", nil, m); der:SetPoint("TOPLEFT", m, "TOP", 10, 0); der:SetPoint("BOTTOMRIGHT")
		K.Fondo(der, C.panel, 1, C.borde)
		local t = K.Texto(der, 13, C.oro, K.FT); t:SetPoint("TOPLEFT", 14, -14); t:SetText("Órdenes")
		local o = K.Texto(der, 12, C.texto); o:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -8); o:SetPoint("RIGHT", -14, 0)
		o:SetText("/guias  abrir o cerrar\n/guias <texto>  buscar y abrir una guía\n/guias rastreador  enseñar u ocultar el rastreador\n/guias compra  lista de la compra de la guía que sigues\n/guias comunidad  guías de otros jugadores\n/guias nueva  escribir una guía\n/guias ajustes  esta página")
		local t2 = K.Texto(der, 13, C.oro, K.FT); t2:SetPoint("TOPLEFT", o, "BOTTOMLEFT", 0, -18); t2:SetText("Créditos")
		local cr = K.Texto(der, 12, C.texto); cr:SetPoint("TOPLEFT", t2, "BOTTOMLEFT", 0, -8); cr:SetPoint("RIGHT", -14, 0)
		cr:SetText("Creado por Don Arequipa - Líder de la Comunidad Wargames.\n\nLas guías de serie están hechas a partir de las guías del foro de UltimoWoW: cada guía nombra a su autor y enlaza la original. Gracias a Hezion, Ryuzaki, Lyonn, Silver666, Tawny, HECTOR, Bhaal, Razor, Piki, Elyoneth, Arthas105 y a todos los que escriben guías en el foro.")
		local url = K.Edit(der, 300, 22, "")
		url:SetPoint("TOPLEFT", cr, "BOTTOMLEFT", 0, -10); url:SetPoint("RIGHT", -14, 0)
		url:SetText("https://foro.ultimowow.com/forum/115-gu%C3%ADas/")
		url:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
		url:SetScript("OnTextChanged", function(self) if self:GetText() ~= "https://foro.ultimowow.com/forum/115-gu%C3%ADas/" then self:SetText("https://foro.ultimowow.com/forum/115-gu%C3%ADas/") end end)
	end,
})
