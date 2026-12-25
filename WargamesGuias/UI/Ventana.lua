--[[ Ventana principal: barra lateral con las secciones, buscador, tarjeta de la guía que sigues y cabecera. ]]
local _, ns = ...
local G = ns.G
local K = G.K
local C = K.C
local UI = { paginas = {}, orden = {} }
G.UI = UI

local ANCHO, ALTO, LADO = 1000, 660, 190

function UI:Pagina(def)
	self.paginas[def.key] = def
	table.insert(self.orden, def)
	table.sort(self.orden, function(a, b) return (a.orden or 99) < (b.orden or 99) end)
end

local F
local function Crear()
	F = CreateFrame("Frame", "WargamesGuiasVentana", UIParent)
	F:SetSize(ANCHO, ALTO)
	F:SetFrameStrata("HIGH")
	F:SetToplevel(true)
	F:SetClampedToScreen(true)
	K.Fondo(F, C.fondo, 0.97, C.borde2)
	F:EnableMouse(true); F:SetMovable(true)
	F:RegisterForDrag("LeftButton")
	F:SetScript("OnDragStart", function(self) self:StartMoving() end)
	F:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local p, _, rp, x, y = self:GetPoint()
		G.db.ventana = { p, rp, x, y }
	end)
	local v = G.db.ventana
	if v and v[1] then F:SetPoint(v[1], UIParent, v[2], v[3], v[4]) else F:SetPoint("CENTER") end
	tinsert(UISpecialFrames, "WargamesGuiasVentana")

	-- barra lateral
	local lado = CreateFrame("Frame", nil, F)
	lado:SetPoint("TOPLEFT", 1, -1); lado:SetPoint("BOTTOMLEFT", 1, 1); lado:SetWidth(LADO)
	K.Fondo(lado, C.panel, 1, C.borde)
	local linea = K.Tex(lado, "OVERLAY", C.oro, 0.9); linea:SetHeight(2); linea:SetPoint("TOPLEFT"); linea:SetPoint("TOPRIGHT")
	local anillo = CreateFrame("Frame", nil, lado); anillo:SetSize(46, 46); anillo:SetPoint("TOPLEFT", 14, -14)
	K.Fondo(anillo, C.panel2, 1, C.oro)
	local logo = anillo:CreateTexture(nil, "ARTWORK"); logo:SetPoint("TOPLEFT", 3, -3); logo:SetPoint("BOTTOMRIGHT", -3, 3)
	logo:SetTexture("Interface\\AddOns\\WargamesGuias\\Media\\Emblema"); logo:SetTexCoord(0, 1, 0, 1)
	local t1 = K.Texto(lado, 11, C.oro, K.FT); t1:SetPoint("TOPLEFT", anillo, "TOPRIGHT", 10, -4); t1:SetText("WARGAMES")
	local t2 = K.Texto(lado, 16, C.texto, K.FT); t2:SetPoint("TOPLEFT", t1, "BOTTOMLEFT", 0, -3); t2:SetText("Guías")
	local t3 = K.Texto(lado, 11, C.tenue, K.FB); t3:SetPoint("TOPLEFT", t2, "BOTTOMLEFT", 0, -1); t3:SetText("Biblioteca  " .. G.version)

	F.nav = {}
	local i = 0
	for _, def in ipairs(UI.orden) do if not def.oculta then
		i = i + 1
		local b = CreateFrame("Button", nil, lado)
		b:SetSize(LADO - 16, 32); b:SetPoint("TOPLEFT", 8, -78 - (i - 1) * 34)
		b.fondo = K.Tex(b, "BACKGROUND", C.hover); b.fondo:SetAllPoints(); b.fondo:Hide()
		b.marca = K.Tex(b, "OVERLAY", C.oro); b.marca:SetWidth(3); b.marca:SetPoint("TOPLEFT"); b.marca:SetPoint("BOTTOMLEFT"); b.marca:Hide()
		b.ico = b:CreateTexture(nil, "ARTWORK"); b.ico:SetSize(20, 20); b.ico:SetPoint("LEFT", 12, 0)
		b.ico:SetTexture(def.icono); b.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		b.t = K.Texto(b, 13, C.texto, K.FT); b.t:SetPoint("LEFT", b.ico, "RIGHT", 10, 0); b.t:SetText(def.titulo)
		b.n = K.Texto(b, 11, C.oro, K.FB, "RIGHT"); b.n:SetPoint("RIGHT", -10, 0)
		b:SetScript("OnEnter", function(self) if UI.actual ~= def.key then self.fondo:Show() end end)
		b:SetScript("OnLeave", function(self) if UI.actual ~= def.key then self.fondo:Hide() end end)
		b:SetScript("OnClick", function() PlaySound("igMainMenuOptionCheckBoxOn"); UI:Abrir(def.key) end)
		b.def = def
		F.nav[def.key] = b
	end end

	-- tarjeta de la guía que sigues
	local sg = CreateFrame("Button", nil, lado)
	sg:SetPoint("BOTTOMLEFT", 8, 8); sg:SetPoint("BOTTOMRIGHT", -8, 8); sg:SetHeight(96)
	K.Fondo(sg, C.panel2, 1, C.borde)
	sg.cab = K.Texto(sg, 10, C.tenue, K.FT); sg.cab:SetPoint("TOPLEFT", 10, -8); sg.cab:SetText("SIGUIENDO")
	sg.ico = sg:CreateTexture(nil, "ARTWORK"); sg.ico:SetSize(26, 26); sg.ico:SetPoint("TOPLEFT", 10, -24); sg.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	sg.t = K.Texto(sg, 12, C.texto, K.FT); sg.t:SetPoint("TOPLEFT", sg.ico, "TOPRIGHT", 8, 0); sg.t:SetPoint("RIGHT", -8, 0)
	sg.n = K.Texto(sg, 11, C.oro); sg.n:SetPoint("TOPLEFT", sg.t, "BOTTOMLEFT", 0, -3)
	sg.barra = K.Barra(sg, 4, C.oro); sg.barra:SetPoint("TOPLEFT", 10, -58); sg.barra:SetPoint("RIGHT", -10, 0)
	sg.p = K.Texto(sg, 11, C.tenue); sg.p:SetPoint("TOPLEFT", sg.barra, "BOTTOMLEFT", 0, -6); sg.p:SetPoint("RIGHT", -8, 0)
	sg.p:SetHeight(14)
	sg:SetScript("OnClick", function() local g = G.Biblioteca:Get(G.pj.seguida); if g then UI:AbrirGuia(g.id) end end)
	K.Ayuda(sg, { "Guía que sigues", "Clic: abrirla. El rastreador la enseña en pantalla mientras subes (/guias rastreador)." })
	F.seguida = sg

	-- cabecera
	local cab = CreateFrame("Frame", nil, F)
	cab:SetPoint("TOPLEFT", lado, "TOPRIGHT", 0, 0); cab:SetPoint("TOPRIGHT", -1, -1); cab:SetHeight(52)
	F.titulo = K.Texto(cab, 18, C.texto, K.FT); F.titulo:SetPoint("TOPLEFT", 18, -10)
	F.sub = K.Texto(cab, 12, C.tenue); F.sub:SetPoint("TOPLEFT", F.titulo, "BOTTOMLEFT", 0, -3)
	local cerrar = K.Boton(cab, "X", 26, 24, "suave", function() F:Hide() end); cerrar:SetPoint("TOPRIGHT", -10, -12)
	local ancla = cerrar
	if ns.Letra then
		local aa = ns.Letra:Button(cab, { fondo = C.panel2, acento = C.oro }, true, "Letra de las guías"); aa:SetPoint("RIGHT", cerrar, "LEFT", -6, 0)
		ancla = aa
	end
	-- buscador de toda la biblioteca
	F.buscar = K.Edit(cab, 220, 24, "Buscar en todas las guías...")
	F.buscar:SetPoint("RIGHT", ancla, "LEFT", -10, 0)
	F.buscar.alCambiar = function(self)
		local t = self:GetText()
		if t ~= "" then UI.busqueda = t; UI:Abrir("buscar") elseif UI.actual == "buscar" then UI:Abrir("inicio") end
	end
	local sep = K.Tex(cab, "OVERLAY", C.borde); sep:SetHeight(1); sep:SetPoint("BOTTOMLEFT", 0, 0); sep:SetPoint("BOTTOMRIGHT", 0, 0)

	F.zona = CreateFrame("Frame", nil, F)
	F.zona:SetPoint("TOPLEFT", cab, "BOTTOMLEFT", 14, -10); F.zona:SetPoint("BOTTOMRIGHT", -12, 12)
	F.marcos = {}

	if ns.Letra then ns.Letra:Add("WargamesGuiasVentana", { escala = true }) end
	F:SetScript("OnShow", function() UI:Refrescar() end)
	F:Hide()
end

function UI:PintarSeguida()
	local sg = F.seguida
	local g = G.Biblioteca:Get(G.pj.seguida)
	if not g then
		sg.ico:SetTexture("Interface\\Icons\\INV_Misc_Book_08")
		sg.t:SetText("Ninguna")
		sg.n:SetText("")
		sg.barra:Valor(0)
		sg.p:SetText("Abre una guía de profesión y pulsa «Seguir».")
		return
	end
	sg.ico:SetTexture(g.icono or "Interface\\Icons\\INV_Misc_Book_08")
	sg.t:SetText(g.titulo)
	local nivel, max = G.Progreso:Nivel(g)
	if nivel then
		sg.n:SetText(("%d / %d"):format(nivel, max or 450))
		sg.barra:Valor(nivel / 450)
		local i, estado = G.Progreso:Actual(g)
		local p = i and G.Progreso:Pasos(g)[i]
		if estado == "hecha" then sg.p:SetText("¡Guía terminada!")
		elseif p then sg.p:SetText(G.Progreso:NombrePaso(p)) end
	else
		sg.n:SetText("No tienes esta profesión")
		sg.barra:Valor(0)
		sg.p:SetText("")
	end
end

function UI:Abrir(key)
	if not F then Crear() end
	key = key or self.actual or "inicio"
	local def = self.paginas[key]
	if not def then return end
	self.actual = key
	for k, m in pairs(F.marcos) do if k ~= key then m:Hide() end end
	local m = F.marcos[key]
	if not m then
		m = CreateFrame("Frame", nil, F.zona); m:SetAllPoints()
		F.marcos[key] = m
		def.crear(m)
	end
	m:Show()
	for k, b in pairs(F.nav) do
		local on = k == key
		if on then b.fondo:Show(); b.marca:Show(); b.t:SetTextColor(C.oro[1], C.oro[2], C.oro[3])
		else b.fondo:Hide(); b.marca:Hide(); b.t:SetTextColor(C.texto[1], C.texto[2], C.texto[3]) end
	end
	if key ~= "buscar" and F.buscar:GetText() ~= "" then F.buscar:SetText("") end
	F.titulo:SetText(def.titulo)
	F.sub:SetText(def.sub or "")
	F:Show()
	self:Refrescar()
end

-- Abre una guía en su sección
function UI:AbrirGuia(id)
	local g = G.Biblioteca:Get(id)
	if not g then return end
	local key = g.propia and "mias" or (g.comunidad and "comunidad") or g.cat
	if not self.paginas[key] then key = "util" end
	self.elegida = self.elegida or {}
	self.elegida[key] = id
	G.db.ultima = id
	self:Abrir(key)
end

function UI:Toggle()
	if F and F:IsShown() then F:Hide() else self:Abrir() end
end
function UI:Visible() return F and F:IsShown() end
function UI:Marco() return F end

function UI:Refrescar()
	if not F or not F:IsShown() then return end
	self:PintarSeguida()
	for _, b in pairs(F.nav) do
		local n = b.def.cuenta and b.def.cuenta()
		b.n:SetText(n and n > 0 and tostring(n) or "")
	end
	local def = self.paginas[self.actual]
	if def and def.mostrar and F.marcos[self.actual] then def.mostrar(F.marcos[self.actual]) end
	if def and def.subtitulo then F.sub:SetText(def.subtitulo()) end
end

for _, aviso in ipairs({ "personaje", "progreso", "comunidad", "objetos", "bolsas" }) do
	G:Escuchar(aviso, function() if UI:Visible() then UI:Refrescar() end end)
end
