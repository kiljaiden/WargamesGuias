--[[ Kit de la interfaz: piezas planas con la paleta «Biblioteca» (tinta añil + oro viejo + arcano). ]]
local _, ns = ...
local G = ns.G
local K = {}
G.K = K

local W8 = "Interface\\Buttons\\WHITE8X8"
K.W8 = W8
K.FT = "Fonts\\FRIZQT__.TTF"
K.FB = "Fonts\\ARIALN.TTF"
K.C = {
	fondo = { 0.04, 0.036, 0.06 }, panel = { 0.066, 0.06, 0.095 }, panel2 = { 0.095, 0.086, 0.13 }, hover = { 0.14, 0.125, 0.19 },
	borde = { 0.17, 0.155, 0.24 }, borde2 = { 0.27, 0.25, 0.36 },
	texto = { 0.93, 0.92, 0.95 }, tenue = { 0.6, 0.58, 0.68 }, apagado = { 0.4, 0.38, 0.47 },
	oro = { 0.95, 0.74, 0.32 }, verde = { 0.3, 0.84, 0.56 }, ambar = { 0.98, 0.66, 0.22 }, rojo = { 0.92, 0.36, 0.33 }, azul = { 0.42, 0.64, 0.98 },
	arcano = { 0.68, 0.52, 1 }, gris = { 0.5, 0.5, 0.5 },
}
local C = K.C

function K.Fondo(f, col, a, borde)
	f:SetBackdrop({ bgFile = W8, edgeFile = W8, edgeSize = 1 })
	col = col or C.panel
	f:SetBackdropColor(col[1], col[2], col[3], a or 1)
	local b = borde or C.borde
	f:SetBackdropBorderColor(b[1], b[2], b[3], 1)
end

function K.Texto(p, size, col, font, justify, layer)
	local t = p:CreateFontString(nil, layer or "OVERLAY")
	t:SetFont(font or K.FB, size or 12)
	col = col or C.texto
	t:SetTextColor(col[1], col[2], col[3])
	t:SetJustifyH(justify or "LEFT")
	return t
end

function K.Tex(p, layer, col, a)
	local t = p:CreateTexture(nil, layer or "ARTWORK")
	t:SetTexture(W8)
	if col then t:SetVertexColor(col[1], col[2], col[3], a or 1) end
	return t
end

function K.Ayuda(f, lineas)
	f:HookScript("OnEnter", function(self)
		local l = type(lineas) == "function" and lineas(self) or lineas
		if not l or #l == 0 then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(l[1], 1, 0.82, 0.3)
		for i = 2, #l do GameTooltip:AddLine(l[i], 0.9, 0.9, 0.9, true) end
		GameTooltip:Show()
	end)
	f:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

-- Botón plano. estilo: "primario" (oro), "suave" (oscuro), "peligro"
function K.Boton(p, texto, w, h, estilo, onClick)
	local b = CreateFrame("Button", nil, p)
	b:SetSize(w or 100, h or 24)
	b:SetBackdrop({ bgFile = W8, edgeFile = W8, edgeSize = 1 })
	b.t = K.Texto(b, 12, nil, K.FT, "CENTER"); b.t:SetPoint("CENTER", 0, 0); b.t:SetText(texto or "")
	function b:Estilo(e)
		self.estilo = e or "suave"
		if self.estilo == "primario" then
			self:SetBackdropColor(C.oro[1] * 0.85, C.oro[2] * 0.85, C.oro[3] * 0.85, 1); self:SetBackdropBorderColor(C.oro[1], C.oro[2], C.oro[3], 1)
			self.t:SetTextColor(0.08, 0.06, 0.02)
		elseif self.estilo == "peligro" then
			self:SetBackdropColor(0.25, 0.08, 0.08, 1); self:SetBackdropBorderColor(C.rojo[1], C.rojo[2], C.rojo[3], 1); self.t:SetTextColor(1, 0.85, 0.85)
		else
			self:SetBackdropColor(C.panel2[1], C.panel2[2], C.panel2[3], 1); self:SetBackdropBorderColor(C.borde2[1], C.borde2[2], C.borde2[3], 1)
			self.t:SetTextColor(C.texto[1], C.texto[2], C.texto[3])
		end
	end
	b:Estilo(estilo)
	b:SetScript("OnEnter", function(self)
		if not self:IsEnabled() then return end
		if self.estilo == "primario" then self:SetBackdropColor(C.oro[1], C.oro[2], C.oro[3], 1)
		else self:SetBackdropBorderColor(C.oro[1], C.oro[2], C.oro[3], 1) end
	end)
	b:SetScript("OnLeave", function(self) self:Estilo(self.estilo) end)
	b:SetScript("OnClick", function(self, btn) PlaySound("igMainMenuOptionCheckBoxOn"); if onClick then onClick(self, btn) end end)
	b:SetScript("OnDisable", function(self) self:SetAlpha(0.4) end)
	b:SetScript("OnEnable", function(self) self:SetAlpha(1) end)
	return b
end

-- Ficha (botón que se marca)
function K.Chip(p, texto, w, onClick)
	local b = CreateFrame("Button", nil, p)
	b:SetSize(w or 50, 20)
	b:SetBackdrop({ bgFile = W8, edgeFile = W8, edgeSize = 1 })
	b.t = K.Texto(b, 11, nil, K.FB, "CENTER"); b.t:SetPoint("CENTER"); b.t:SetText(texto)
	function b:Marcar(on)
		self.on = on
		if on then
			self:SetBackdropColor(C.oro[1] * 0.22, C.oro[2] * 0.22, C.oro[3] * 0.22, 1); self:SetBackdropBorderColor(C.oro[1], C.oro[2], C.oro[3], 1)
			self.t:SetTextColor(C.oro[1], C.oro[2], C.oro[3])
		else
			self:SetBackdropColor(C.panel[1], C.panel[2], C.panel[3], 1); self:SetBackdropBorderColor(C.borde[1], C.borde[2], C.borde[3], 1)
			self.t:SetTextColor(C.tenue[1], C.tenue[2], C.tenue[3])
		end
	end
	b:Marcar(false)
	b:SetScript("OnEnter", function(self) if not self.on then self:SetBackdropBorderColor(C.borde2[1], C.borde2[2], C.borde2[3], 1) end end)
	b:SetScript("OnLeave", function(self) self:Marcar(self.on) end)
	b:SetScript("OnClick", function(self, btn) PlaySound("igMainMenuOptionCheckBoxOn"); if onClick then onClick(self, btn) end end)
	return b
end

-- Interruptor con texto
function K.Interruptor(p, texto, get, set, ancho)
	local f = CreateFrame("Button", nil, p)
	f:SetSize(ancho or 220, 20)
	local pista = CreateFrame("Frame", nil, f); pista:SetSize(30, 14); pista:SetPoint("LEFT")
	K.Fondo(pista, C.panel2, 1, C.borde2)
	local bola = K.Tex(pista, "OVERLAY", C.tenue); bola:SetSize(10, 10)
	f.t = K.Texto(f, 12, C.texto); f.t:SetPoint("LEFT", pista, "RIGHT", 8, 0); f.t:SetText(texto)
	function f:Pintar()
		local on = get()
		bola:ClearAllPoints()
		if on then
			bola:SetPoint("RIGHT", -2, 0); bola:SetVertexColor(0.08, 0.06, 0.02)
			pista:SetBackdropColor(C.oro[1], C.oro[2], C.oro[3], 1); pista:SetBackdropBorderColor(C.oro[1], C.oro[2], C.oro[3], 1)
		else
			bola:SetPoint("LEFT", 2, 0); bola:SetVertexColor(C.tenue[1], C.tenue[2], C.tenue[3])
			pista:SetBackdropColor(C.panel2[1], C.panel2[2], C.panel2[3], 1); pista:SetBackdropBorderColor(C.borde2[1], C.borde2[2], C.borde2[3], 1)
		end
	end
	f:SetScript("OnClick", function(self) PlaySound("igMainMenuOptionCheckBoxOn"); set(not get()); self:Pintar() end)
	f:SetScript("OnShow", function(self) self:Pintar() end)
	f:Pintar()
	return f
end

-- Caja de texto con marcador
function K.Edit(p, w, h, marcador)
	local e = CreateFrame("EditBox", nil, p)
	e:SetSize(w or 160, h or 24)
	e:SetAutoFocus(false)
	e:SetFont(K.FB, 12)
	e:SetTextColor(C.texto[1], C.texto[2], C.texto[3])
	e:SetTextInsets(8, 8, 0, 0)
	K.Fondo(e, C.panel, 1, C.borde2)
	e.ph = K.Texto(e, 12, C.apagado); e.ph:SetPoint("LEFT", 8, 0); e.ph:SetText(marcador or "")
	local function ph(self) if self:GetText() == "" and not self:HasFocus() then self.ph:Show() else self.ph:Hide() end end
	e:SetScript("OnEditFocusGained", function(self) self:SetBackdropBorderColor(C.oro[1], C.oro[2], C.oro[3], 1); ph(self) end)
	e:SetScript("OnEditFocusLost", function(self) self:SetBackdropBorderColor(C.borde2[1], C.borde2[2], C.borde2[3], 1); ph(self) end)
	e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	e:SetScript("OnEnterPressed", function(self) self:ClearFocus(); if self.alAceptar then self.alAceptar(self) end end)
	e:HookScript("OnTextChanged", function(self, user) ph(self); if user and self.alCambiar then self.alCambiar(self) end end)
	return e
end

-- Menú desplegable sencillo
local menu
function K.Menu(anchor, items, alElegir)
	if not menu then
		menu = CreateFrame("Frame", nil, UIParent)
		menu:SetFrameStrata("FULLSCREEN_DIALOG")
		K.Fondo(menu, C.panel2, 0.98, C.borde2)
		menu.b = {}
		menu:EnableMouse(true)
		menu:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
	end
	for _, b in ipairs(menu.b) do b:Hide() end
	local w = math.max(anchor:GetWidth(), 140)
	for i, it in ipairs(items) do
		local b = menu.b[i]
		if not b then
			b = CreateFrame("Button", nil, menu); b:SetHeight(20)
			b.hl = K.Tex(b, "BACKGROUND", C.hover); b.hl:SetAllPoints(); b.hl:Hide()
			b.t = K.Texto(b, 12); b.t:SetPoint("LEFT", 8, 0)
			b:SetScript("OnEnter", function(self) self.hl:Show() end)
			b:SetScript("OnLeave", function(self) self.hl:Hide() end)
			menu.b[i] = b
		end
		b:SetPoint("TOPLEFT", 1, -1 - (i - 1) * 20); b:SetPoint("RIGHT", -1, 0)
		b.t:SetText(it.texto)
		b:SetScript("OnClick", function() menu:Hide(); PlaySound("igMainMenuOptionCheckBoxOn"); alElegir(it) end)
		w = math.min(420, math.max(w, b.t:GetStringWidth() + 20))
		b:Show()
	end
	menu:SetSize(w, #items * 20 + 2)
	menu:ClearAllPoints(); menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
	menu:Show()
	menu:SetScript("OnUpdate", function(self)
		if not self:IsMouseOver() and not anchor:IsMouseOver() and (IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton")) then self:Hide() end
	end)
end

-- Selector: botón con flecha que abre K.Menu
function K.Selector(p, w, items, get, set)
	local b = K.Boton(p, "", w, 24, "suave")
	b.t:ClearAllPoints(); b.t:SetPoint("LEFT", 8, 0); b.t:SetPoint("RIGHT", -18, 0); b.t:SetJustifyH("LEFT"); b.t:SetFont(K.FB, 12)
	local fl = K.Texto(b, 10, C.tenue, K.FB, "RIGHT"); fl:SetPoint("RIGHT", -7, 0); fl:SetText("v")
	function b:Pintar()
		local cur = get()
		for _, it in ipairs(type(items) == "function" and items() or items) do if it.valor == cur then self.t:SetText(it.texto) return end end
		self.t:SetText(tostring(cur or ""))
	end
	b:SetScript("OnClick", function(self)
		K.Menu(self, type(items) == "function" and items() or items, function(it) set(it.valor); self:Pintar() end)
	end)
	b:Pintar()
	return b
end

-- Deslizador fino
function K.Deslizador(p, w, minv, maxv, paso, get, set, fmt)
	local s = CreateFrame("Slider", nil, p)
	s:SetSize(w or 160, 14)
	s:SetOrientation("HORIZONTAL")
	s:SetMinMaxValues(minv, maxv); s:SetValueStep(paso)
	local pista = K.Tex(s, "BACKGROUND", C.panel2); pista:SetHeight(4); pista:SetPoint("LEFT"); pista:SetPoint("RIGHT")
	s:SetThumbTexture(W8)
	local th = s:GetThumbTexture(); th:SetSize(8, 14); th:SetVertexColor(C.oro[1], C.oro[2], C.oro[3])
	s.v = K.Texto(s, 11, C.oro, K.FB, "LEFT"); s.v:SetPoint("LEFT", s, "RIGHT", 8, 0)
	s:EnableMouseWheel(true)
	s:SetScript("OnMouseWheel", function(self, d) self:SetValue(self:GetValue() + d * paso) end)
	s:SetScript("OnValueChanged", function(self, v)
		v = math.floor(v / paso + 0.5) * paso
		self.v:SetText(fmt and fmt(v) or tostring(v))
		if self.listo then set(v) end
	end)
	s:SetValue(get()); s.v:SetText(fmt and fmt(get()) or tostring(get()))
	s.listo = true
	return s
end

-- Lista virtual: n filas visibles, rueda del ratón y barra fina
function K.Lista(p, alto, crear, pintar)
	local L = CreateFrame("Frame", nil, p)
	L.filas, L.datos, L.desde = {}, {}, 0
	L.alto = alto
	local barra = CreateFrame("Slider", nil, L)
	barra:SetWidth(4); barra:SetPoint("TOPRIGHT", 0, 0); barra:SetPoint("BOTTOMRIGHT", 0, 0)
	barra:SetOrientation("VERTICAL"); barra:SetThumbTexture(W8)
	barra:GetThumbTexture():SetSize(4, 30); barra:GetThumbTexture():SetVertexColor(C.borde2[1], C.borde2[2], C.borde2[3])
	local bfondo = K.Tex(barra, "BACKGROUND", C.panel); bfondo:SetAllPoints()
	barra:SetValueStep(1)
	barra:SetScript("OnValueChanged", function(_, v) L.desde = math.floor(v + 0.5); L:Pintar() end)
	L.barra = barra
	L:EnableMouseWheel(true)
	L:SetScript("OnMouseWheel", function(self, d) barra:SetValue(math.max(0, math.min(self.desde - d * 2, select(2, barra:GetMinMaxValues())))) end)
	function L:Visibles() return math.max(1, math.floor(self:GetHeight() / self.alto)) end
	function L:Pintar()
		local n = self:Visibles()
		for i = 1, n do
			local f = self.filas[i]
			if not f then
				f = crear(self, i)
				f:SetPoint("TOPLEFT", 0, -(i - 1) * self.alto); f:SetPoint("RIGHT", -8, 0); f:SetHeight(self.alto - 2)
				self.filas[i] = f
			end
			local d = self.datos[self.desde + i]
			f.dato, f.indice = d, self.desde + i
			if d then pintar(f, d); f:Show() else f:Hide() end
		end
		for i = n + 1, #self.filas do self.filas[i]:Hide() end
	end
	function L:Datos(lista)
		self.datos = lista or {}
		local max = math.max(0, #self.datos - self:Visibles())
		barra:SetMinMaxValues(0, max)
		if self.desde > max then self.desde = max end
		barra:SetValue(self.desde)
		if max == 0 then barra:Hide() else barra:Show() end
		self:Pintar()
	end
	L:SetScript("OnSizeChanged", function(self) self:Datos(self.datos) end)
	return L
end

-- Barra de progreso fina
function K.Barra(p, h, col)
	local f = CreateFrame("Frame", nil, p)
	f:SetHeight(h or 4)
	f.fondo = K.Tex(f, "BACKGROUND", C.panel2); f.fondo:SetAllPoints()
	f.v = K.Tex(f, "ARTWORK", col or C.oro); f.v:SetPoint("TOPLEFT"); f.v:SetPoint("BOTTOMLEFT")
	if ns.Letra and ns.Letra.Barra then ns.Letra:Barra(f.v) end
	function f:Valor(x, c)
		x = math.max(0, math.min(1, x or 0))
		self.v:SetWidth(math.max(0.01, self:GetWidth() * x))
		if c then self.v:SetVertexColor(c[1], c[2], c[3]) end
	end
	return f
end

-- Marco con desplazamiento vertical: devuelve el marco y su hijo (al que se le añade el contenido)
function K.Scroll(p)
	local sf = CreateFrame("ScrollFrame", nil, p)
	local hijo = CreateFrame("Frame", nil, sf)
	hijo:SetSize(10, 10)
	sf:SetScrollChild(hijo)
	local barra = CreateFrame("Slider", nil, sf)
	barra:SetWidth(4); barra:SetPoint("TOPRIGHT", 0, 0); barra:SetPoint("BOTTOMRIGHT", 0, 0)
	barra:SetOrientation("VERTICAL"); barra:SetThumbTexture(W8)
	barra:GetThumbTexture():SetSize(4, 40); barra:GetThumbTexture():SetVertexColor(C.borde2[1], C.borde2[2], C.borde2[3])
	local bf = K.Tex(barra, "BACKGROUND", C.panel); bf:SetAllPoints()
	barra:SetMinMaxValues(0, 0); barra:SetValueStep(1)
	barra:SetScript("OnValueChanged", function(_, v) sf:SetVerticalScroll(v) end)
	sf.barra, sf.hijo = barra, hijo
	sf:EnableMouseWheel(true)
	sf:SetScript("OnMouseWheel", function(self, d)
		local _, max = barra:GetMinMaxValues()
		barra:SetValue(math.max(0, math.min(max, barra:GetValue() - d * 48)))
	end)
	function sf:Alto(h)
		hijo:SetHeight(math.max(1, h))
		local max = math.max(0, h - self:GetHeight())
		barra:SetMinMaxValues(0, max)
		if barra:GetValue() > max then barra:SetValue(max) end
		if max > 0 then barra:Show() else barra:Hide() end
	end
	function sf:Arriba() barra:SetValue(0); self:SetVerticalScroll(0) end
	sf:SetScript("OnSizeChanged", function(self, w) hijo:SetWidth(math.max(10, w - 10)) end)
	return sf, hijo
end

-- Caja de texto de varias líneas con desplazamiento
function K.EditLargo(p, w, h)
	local marco = CreateFrame("Frame", nil, p)
	marco:SetSize(w or 300, h or 120)
	K.Fondo(marco, C.panel, 1, C.borde2)
	local sf = CreateFrame("ScrollFrame", nil, marco)
	sf:SetPoint("TOPLEFT", 6, -6); sf:SetPoint("BOTTOMRIGHT", -10, 6)
	local e = CreateFrame("EditBox", nil, sf)
	e:SetMultiLine(true); e:SetAutoFocus(false)
	e:SetFont(K.FB, 12); e:SetTextColor(C.texto[1], C.texto[2], C.texto[3])
	e:SetWidth((w or 300) - 18); e:SetHeight(10)
	sf:SetScrollChild(e)
	e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	e:SetScript("OnCursorChanged", function(self, _, y, _, ch)
		local arriba = -y
		local vis = sf:GetHeight()
		local off = sf:GetVerticalScroll()
		if arriba < off then sf:SetVerticalScroll(arriba)
		elseif arriba + ch > off + vis then sf:SetVerticalScroll(arriba + ch - vis) end
	end)
	sf:EnableMouseWheel(true)
	sf:SetScript("OnMouseWheel", function(self, d)
		local max = math.max(0, e:GetHeight() - self:GetHeight())
		self:SetVerticalScroll(math.max(0, math.min(max, self:GetVerticalScroll() - d * 36)))
	end)
	marco:EnableMouse(true)
	marco:SetScript("OnMouseDown", function() e:SetFocus() end)
	e:SetScript("OnEditFocusGained", function() marco:SetBackdropBorderColor(C.oro[1], C.oro[2], C.oro[3], 1) end)
	e:SetScript("OnEditFocusLost", function() marco:SetBackdropBorderColor(C.borde2[1], C.borde2[2], C.borde2[3], 1) end)
	marco:SetScript("OnSizeChanged", function(_, ww) e:SetWidth(math.max(20, ww - 18)) end)
	marco.edit, marco.sf = e, sf
	function marco:Texto(t) if t then e:SetText(t) else return e:GetText() end end
	return marco
end

-- Ventana emergente sencilla (título, cuerpo libre y botón de cerrar)
function K.Emergente(nombre, w, h, titulo)
	local f = CreateFrame("Frame", nombre, UIParent)
	f:SetSize(w, h); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:SetToplevel(true)
	f:SetClampedToScreen(true); f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", f.StartMoving); f:SetScript("OnDragStop", f.StopMovingOrSizing)
	K.Fondo(f, C.fondo, 0.98, C.borde2)
	local linea = K.Tex(f, "OVERLAY", C.oro, 0.9); linea:SetHeight(2); linea:SetPoint("TOPLEFT", 1, -1); linea:SetPoint("TOPRIGHT", -1, -1)
	f.titulo = K.Texto(f, 15, C.texto, K.FT); f.titulo:SetPoint("TOPLEFT", 16, -14); f.titulo:SetText(titulo or "")
	local x = K.Boton(f, "X", 24, 22, "suave", function() f:Hide() end); x:SetPoint("TOPRIGHT", -10, -10)
	if nombre then tinsert(UISpecialFrames, nombre) end
	f:Hide()
	return f
end
