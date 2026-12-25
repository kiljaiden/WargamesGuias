--[[ Ventanitas: confirmar, pedir un nombre, exportar / importar como texto y lista de la compra. ]]
local _, ns = ...
local G = ns.G
local K = G.K
local C = K.C
local UI = G.UI

local function Hex(c) return ("|cff%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255) end

-------------------------------------------------------------------------------
-- Confirmar y pedir texto
-------------------------------------------------------------------------------
local conf
function UI:Confirmar(texto, si)
	if not conf then
		conf = K.Emergente("WargamesGuiasConfirmar", 380, 140, "¿Seguro?")
		conf.t = K.Texto(conf, 12, C.texto); conf.t:SetPoint("TOPLEFT", 16, -44); conf.t:SetPoint("RIGHT", -16, 0)
		conf.si = K.Boton(conf, "Sí", 100, 26, "peligro", function() conf:Hide(); if conf.fn then conf.fn() end end)
		conf.si:SetPoint("BOTTOMRIGHT", -16, 14)
		conf.no = K.Boton(conf, "Cancelar", 100, 26, "suave", function() conf:Hide() end)
		conf.no:SetPoint("RIGHT", conf.si, "LEFT", -8, 0)
	end
	conf.t:SetText(texto); conf.fn = si
	conf:Show()
end

local pedir
function UI:Pedir(titulo, texto, fn)
	if not pedir then
		pedir = K.Emergente("WargamesGuiasPedir", 380, 150, "")
		pedir.t = K.Texto(pedir, 12, C.texto); pedir.t:SetPoint("TOPLEFT", 16, -44); pedir.t:SetPoint("RIGHT", -16, 0)
		pedir.e = K.Edit(pedir, 348, 24, "Nombre"); pedir.e:SetPoint("TOPLEFT", 16, -72)
		local function Ok()
			local v = (pedir.e:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
			if v ~= "" then pedir:Hide(); if pedir.fn then pedir.fn(v) end end
		end
		pedir.e.alAceptar = Ok
		pedir.ok = K.Boton(pedir, "Aceptar", 100, 26, "primario", Ok); pedir.ok:SetPoint("BOTTOMRIGHT", -16, 14)
	end
	pedir.titulo:SetText(titulo); pedir.t:SetText(texto); pedir.fn = fn
	pedir.e:SetText(UnitExists("target") and UnitIsPlayer("target") and UnitName("target") or "")
	pedir:Show(); pedir.e:SetFocus()
end

-------------------------------------------------------------------------------
-- Exportar e importar
-------------------------------------------------------------------------------
local caja
local function Caja()
	if caja then return caja end
	caja = K.Emergente("WargamesGuiasTexto", 560, 380, "")
	caja.t = K.Texto(caja, 12, C.tenue); caja.t:SetPoint("TOPLEFT", 16, -42); caja.t:SetPoint("RIGHT", -16, 0)
	caja.ed = K.EditLargo(caja, 528, 240); caja.ed:SetPoint("TOPLEFT", 16, -72)
	caja.estado = K.Texto(caja, 12, C.tenue); caja.estado:SetPoint("BOTTOMLEFT", 16, 22); caja.estado:SetWidth(300)
	caja.ok = K.Boton(caja, "Importar", 120, 26, "primario", function() if caja.fn then caja.fn(caja.ed:Texto()) end end)
	caja.ok:SetPoint("BOTTOMRIGHT", -16, 14)
	return caja
end

function UI:Exportar(g)
	local c = Caja()
	c.titulo:SetText("Copiar como texto")
	c.t:SetText("Pulsa Ctrl+C para copiarlo y pégalo en Discord o en el foro. Otro jugador lo pega en «Importar texto».")
	local limpia = G.Biblioteca:Limpiar(g) or g
	c.ed:Texto(G.Serial.Exportar(limpia))
	c.estado:SetText(""); c.ok:Hide(); c.fn = nil
	c:Show()
	c.ed.edit:SetFocus(); c.ed.edit:HighlightText()
end

function UI:Importar()
	local c = Caja()
	c.titulo:SetText("Importar una guía")
	c.t:SetText("Pega aquí (Ctrl+V) el texto que empieza por WGG1: y pulsa «Importar».")
	c.ed:Texto(""); c.estado:SetText(""); c.ok:Show()
	c.fn = function(texto)
		local g, err = G.Serial.Importar(texto)
		local limpia
		if g then limpia, err = G.Biblioteca:Limpiar(g) end
		if not limpia then c.estado:SetText(Hex(C.rojo) .. "No vale: " .. (err or "?") .. "|r") return end
		if G.db.propias[limpia.id] then c.estado:SetText(Hex(C.ambar) .. "Esa guía es tuya: ya la tienes.|r") return end
		-- una guía de serie exportada se guarda con un número nuevo para no pisar la original
		if G.Biblioteca:Get(limpia.id) and not G.db.comunidad[limpia.id] then limpia.id = (limpia.autor or "importada") .. "-" .. time() end
		limpia.comunidad = true; limpia.compartida = "texto"; limpia.bajada = time()
		G.db.comunidad[limpia.id] = limpia
		G.db.ocultas[limpia.id] = nil
		G.Biblioteca:Poner(limpia)
		c:Hide()
		G:Print("guía importada: |cffffffff" .. G.Seguro(limpia.titulo) .. "|r.")
		G:Avisar("comunidad")
		UI:AbrirGuia(limpia.id)
	end
	c:Show(); c.ed.edit:SetFocus()
end

-------------------------------------------------------------------------------
-- Lista de la compra
-------------------------------------------------------------------------------
local LC
local function CrearCompra()
	LC = K.Emergente("WargamesGuiasCompra", 420, 480, "Lista de la compra")
	LC.sub = K.Texto(LC, 12, C.tenue); LC.sub:SetPoint("TOPLEFT", 16, -40); LC.sub:SetPoint("RIGHT", -16, 0)
	LC.chips = {}
	local opciones = { { "Tramo actual", 1 }, { "3 tramos", 3 }, { "Hasta el final", 0 } }
	for i, o in ipairs(opciones) do
		local ch = K.Chip(LC, o[1], 120, function() G.db.compraTramos = o[2]; UI:ListaCompra(LC.guia); G.UI:Refrescar() end)
		ch:SetPoint("TOPLEFT", 16 + (i - 1) * 126, -62)
		ch.valor = o[2]
		LC.chips[i] = ch
	end
	LC.lista = K.Lista(LC, 30, function(L)
		local f = CreateFrame("Button", nil, L)
		f.fondo = K.Tex(f, "BACKGROUND", C.panel2); f.fondo:SetAllPoints()
		f.i = f:CreateTexture(nil, "ARTWORK"); f.i:SetSize(24, 24); f.i:SetPoint("LEFT", 4, 0); f.i:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		f.t = K.Texto(f, 12, C.texto); f.t:SetPoint("TOPLEFT", f.i, "TOPRIGHT", 8, 0); f.t:SetPoint("RIGHT", -110, 0); f.t:SetHeight(14)
		f.p = K.Texto(f, 11, C.tenue); f.p:SetPoint("BOTTOMLEFT", f.i, "BOTTOMRIGHT", 8, 0); f.p:SetPoint("RIGHT", -110, 0); f.p:SetHeight(12)
		f.n = K.Texto(f, 12, C.texto, K.FT, "RIGHT"); f.n:SetPoint("RIGHT", -8, 0)
		f:SetScript("OnEnter", function(self) if self.dato then G.TooltipCosa(self, self.dato.cosa, "Clic con la subasta abierta: buscarlo · Mayús+clic: enlazar") end end)
		f:SetScript("OnLeave", function() GameTooltip:Hide() end)
		f:SetScript("OnClick", function(self)
			local d = self.dato; if not d then return end
			if IsModifiedClick() and type(d.cosa) == "number" then
				local link = G.PJ:EnlaceObjeto(d.cosa); if link then HandleModifiedItemClick(link) end
			else G.Progreso:BuscarSubasta(G.PJ:NombreObjeto(d.cosa)) end
		end)
		return f
	end, function(f, d)
		f.i:SetTexture(G.PJ:IconoObjeto(d.cosa))
		f.t:SetText(G.PJ:NombreObjeto(d.cosa))
		f.p:SetText(d.precio and (G.Dinero(d.precio) .. " cada uno" .. (d.falta > 0 and ("  ·  " .. G.Dinero(d.precio * d.falta)) or "")) or "")
		if d.falta == 0 then f.n:SetText(Hex(C.verde) .. "Lo tienes|r") else
			f.n:SetText(Hex(d.tienes > 0 and C.ambar or C.texto) .. d.tienes .. "/" .. d.total .. "|r  " .. Hex(C.oro) .. "faltan " .. d.falta .. "|r")
		end
	end)
	LC.lista:SetPoint("TOPLEFT", 16, -94); LC.lista:SetPoint("BOTTOMRIGHT", -16, 64)
	LC.vacio = K.Texto(LC, 12, C.tenue, K.FT, "CENTER"); LC.vacio:SetPoint("CENTER", LC.lista, "CENTER"); LC.vacio:SetWidth(320)
	LC.sig = K.Boton(LC, "Buscar el siguiente", 140, 26, "primario", function()
		local hay = {}
		for _, d in ipairs(LC.datos or {}) do if d.falta > 0 then hay[#hay + 1] = d end end
		if #hay == 0 then G:Print("ya tienes todo lo de esta lista.") return end
		LC.paso = (LC.paso or 0) % #hay + 1
		local d = hay[LC.paso]
		G.Progreso:BuscarSubasta(G.PJ:NombreObjeto(d.cosa))
		LC.subasta:SetText(("Buscando %d de %d: %s"):format(LC.paso, #hay, G.PJ:NombreObjeto(d.cosa)))
	end)
	LC.sig:SetPoint("BOTTOMRIGHT", -16, 14)
	K.Ayuda(LC.sig, { "Buscar el siguiente", "Con la subasta abierta, busca uno a uno los materiales que te faltan." })
	LC.chat = K.Boton(LC, "Escribirla en mi chat", 150, 26, "suave", function()
		for _, d in ipairs(LC.datos or {}) do
			if d.falta > 0 then
				local nombre = type(d.cosa) == "number" and (G.PJ:EnlaceObjeto(d.cosa) or G.PJ:NombreObjeto(d.cosa)) or d.cosa
				DEFAULT_CHAT_FRAME:AddMessage("  " .. d.falta .. " x " .. nombre)
			end
		end
	end)
	LC.chat:SetPoint("BOTTOMLEFT", 16, 14)
	LC.subasta = K.Texto(LC, 11, C.tenue); LC.subasta:SetPoint("BOTTOMLEFT", 16, 46); LC.subasta:SetPoint("RIGHT", -16, 0)
	LC.total = K.Texto(LC, 12, C.texto, K.FT, "RIGHT"); LC.total:SetPoint("TOPRIGHT", -16, -40)
	if ns.Letra then ns.Letra:Add("WargamesGuiasCompra") end
end

function UI:ListaCompra(g, junto)
	g = g or G.Biblioteca:Get(G.pj.seguida)
	if not g or not G.Progreso:Pasos(g) then G:Print("sigue primero una guía de profesión (botón «Seguir»).") return end
	if not LC then CrearCompra() end
	LC.guia = g
	local tramos = G.db.compraTramos or 3
	for _, ch in ipairs(LC.chips) do ch:Marcar(ch.valor == tramos) end
	local datos = G.Progreso:Compra(g, tramos > 0 and tramos or nil)
	local total, sin = 0, false
	for _, d in ipairs(datos) do
		d.precio = G.Precio(d.cosa)
		if d.falta > 0 then if d.precio then total = total + d.precio * d.falta else sin = true end end
	end
	LC.total:SetText(total > 0 and ("Coste: " .. G.Dinero(total) .. (sin and "*" or "")) or "")
	if junto and AuctionFrame then
		LC:ClearAllPoints(); LC:SetPoint("TOPLEFT", AuctionFrame, "TOPRIGHT", 0, -12)
		LC.auto = true
	end
	table.sort(datos, function(a, b) if (a.falta > 0) ~= (b.falta > 0) then return a.falta > 0 end return a.falta > b.falta end)
	LC.datos = datos
	LC.lista:Datos(datos)
	local nivel = G.Progreso:Nivel(g)
	LC.sub:SetText(g.titulo .. (nivel and ("  ·  vas por " .. nivel) or "  ·  no tienes esta profesión"))
	LC.vacio:SetText(#datos == 0 and "Nada que comprar en estos tramos." or "")
	LC.subasta:SetText(AuctionFrame and AuctionFrame:IsShown() and "Clic en un material (o «Buscar el siguiente») para buscarlo en la subasta." or "Abre la subasta y haz clic en un material para buscarlo.")
	LC:Show()
end

for _, aviso in ipairs({ "bolsas", "objetos", "personaje", "progreso" }) do
	G:Escuchar(aviso, function() if LC and LC:IsShown() then UI:ListaCompra(LC.guia) end end)
end

-- Ayudante de subasta: al abrir la casa de subastas, la lista de lo que falta para la guía que sigues
G:On("AUCTION_HOUSE_SHOW", function()
	if not G.db.ayudanteSubasta then return end
	local g = G.Biblioteca:Get(G.pj.seguida)
	if not g or not G.Progreso:Pasos(g) or not G.Progreso:Nivel(g) then return end
	local tramos = G.db.compraTramos or 3
	for _, d in ipairs(G.Progreso:Compra(g, tramos > 0 and tramos or nil)) do
		if d.falta > 0 then G:After(0.3, function() UI:ListaCompra(g, true) end) return end
	end
end)
G:On("AUCTION_HOUSE_CLOSED", function()
	if LC and LC.auto then LC.auto = nil; LC:Hide(); LC:ClearAllPoints(); LC:SetPoint("CENTER") end
end)
