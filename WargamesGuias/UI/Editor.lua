--[[ Editor de guías: datos de la guía arriba y el contenido escrito como texto sencillo debajo.
     Formato del contenido (una cosa por línea):
       # Apartado              - punto de lista          ! aviso destacado
       @ https://... texto     obj: 2589, 4306           [rangos]
       75-100: Qué hacer x20 ; dónde ; nota      (tramo de profesión)
       + 2 Paño de lino, 1 #2320                 (materiales del tramo de arriba; #número = objeto)
       {r1234} / {o1234} en un tramo: receta u objeto por su número
       Cualquier otra línea es un párrafo; una línea en blanco empieza otro. ]]
local _, ns = ...
local G = ns.G
local K = G.K
local C = K.C
local E = {}
G.Editor = E

local ICONOS = {
	"INV_Misc_Book_09", "INV_Misc_Note_05", "INV_Scroll_03", "INV_Misc_Map_01", "Trade_Alchemy", "Trade_BlackSmithing",
	"Trade_Engraving", "Trade_Engineering", "INV_Inscription_Tradeskill01", "INV_Misc_Gem_01", "Trade_LeatherWorking",
	"Trade_Tailoring", "Trade_Mining", "Trade_Herbalism", "INV_Misc_Food_15", "Trade_Fishing", "Spell_Holy_SealOfSacrifice",
	"INV_Misc_TabardSummer01", "Ability_Mount_RidingHorse", "INV_Misc_Coin_01", "Spell_Holy_HolyBolt", "Ability_Warrior_DefensiveStance",
	"Spell_Nature_HealingTouch", "Ability_DualWield", "Achievement_Boss_LichKing", "INV_Misc_Bag_10", "Spell_Arcane_PortalDalaran",
	"INV_Misc_QuestionMark",
}

local CATS = {
	{ texto = "Profesiones", valor = "prof" }, { texto = "Clases", valor = "clase" },
	{ texto = "Reputaciones", valor = "rep" }, { texto = "Útiles", valor = "util" },
}

-------------------------------------------------------------------------------
-- Texto <-> bloques
-------------------------------------------------------------------------------
local function Trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

function E.ATexto(g)
	local out = {}
	local function L(s) out[#out + 1] = s end
	for _, b in ipairs(g.bloques or {}) do
		local t = b[1]
		if t == "t" then if #out > 0 then L("") end; L("# " .. b[2])
		elseif t == "st" then L("## " .. b[2])
		elseif t == "tabla" then for _, x in ipairs(b[2]) do L("* " .. (x[1] or "") .. " = " .. (x[2] or "")) end
		elseif t == "p" then L(b[2]); L("")
		elseif t == "l" then for _, x in ipairs(b[2]) do L("- " .. x) end
		elseif t == "aviso" then L("! " .. b[2])
		elseif t == "url" then L("@ " .. (b[3] or "") .. " " .. (b[2] ~= b[3] and b[2] or ""))
		elseif t == "obj" then L("obj: " .. table.concat(b[2], ", ") .. (b[3] and (" ; " .. b[3]) or ""))
		elseif t == "rangos" then L("[rangos]")
		elseif t == "pasos" then
			for _, p in ipairs(b[2]) do
				local nombre = p.t or ""
				if p.s then nombre = "{r" .. p.s .. "} " .. nombre
				elseif p.i then nombre = "{o" .. p.i .. "} " .. nombre
				elseif nombre == "" then nombre = p.r or "" end
				if p.n and p.n > 0 then nombre = nombre .. " x" .. p.n end
				local linea = (p[1] or 0) .. "-" .. (p[2] or 0) .. ": " .. Trim(nombre)
				if p.d or p.x then linea = linea .. " ; " .. (p.d or "") end
				if p.x then linea = linea .. " ; " .. p.x end
				L(linea)
				if p.m and #p.m > 0 then
					local ms = {}
					for _, m in ipairs(p.m) do
						ms[#ms + 1] = (m[2] or 0) .. " " .. (type(m[1]) == "number" and ("#" .. m[1]) or tostring(m[1]))
					end
					L("+ " .. table.concat(ms, ", "))
				end
			end
		end
	end
	return table.concat(out, "\n")
end

function E.ABloques(texto)
	local bl = {}
	local lista, parrafo, pasos, tabla
	local function Cerrar()
		if parrafo then bl[#bl + 1] = { "p", table.concat(parrafo, " ") }; parrafo = nil end
		if lista then bl[#bl + 1] = { "l", lista }; lista = nil end
		if tabla then bl[#bl + 1] = { "tabla", tabla }; tabla = nil end
	end
	local function CerrarPasos() if pasos then bl[#bl + 1] = { "pasos", pasos }; pasos = nil end end
	for linea in (texto .. "\n"):gmatch("([^\n]*)\n") do
		linea = Trim(linea)
		local a, b, resto = linea:match("^(%d+)%s*%-%s*(%d+)%s*:%s*(.*)$")
		if linea == "" then Cerrar()
		elseif a then
			Cerrar()
			pasos = pasos or {}
			local partes = {}
			for x in (resto .. ";"):gmatch("([^;]*);") do partes[#partes + 1] = Trim(x) end
			local nombre = partes[1] or ""
			local p = { tonumber(a), tonumber(b) }
			local r = nombre:match("{r(%d+)}"); local o = nombre:match("{o(%d+)}")
			nombre = Trim(nombre:gsub("{[ro]%d+}", ""))
			local n = nombre:match("%s[xX](%d+)$")
			if n then p.n = tonumber(n); nombre = Trim(nombre:gsub("%s[xX]%d+$", "")) end
			p.s = tonumber(r); p.i = tonumber(o)
			if nombre ~= "" then p.t = nombre end
			if partes[2] and partes[2] ~= "" then p.d = partes[2] end
			if partes[3] and partes[3] ~= "" then p.x = partes[3] end
			pasos[#pasos + 1] = p
		elseif linea:sub(1, 1) == "+" and pasos and #pasos > 0 then
			local p = pasos[#pasos]
			p.m = p.m or {}
			for trozo in (linea:sub(2) .. ","):gmatch("([^,]*),") do
				local q, cosa = Trim(trozo):match("^(%d+)%s+(.+)$")
				if q then
					local id = cosa:match("^#(%d+)$")
					p.m[#p.m + 1] = { id and tonumber(id) or cosa, tonumber(q) }
				end
			end
		else
			CerrarPasos()
			if linea:sub(1, 2) == "##" then Cerrar(); bl[#bl + 1] = { "st", Trim(linea:sub(3)) }
			elseif linea:sub(1, 1) == "#" then Cerrar(); bl[#bl + 1] = { "t", Trim(linea:sub(2)) }
			elseif linea:sub(1, 1) == "*" and linea:find("=", 1, true) then
				if parrafo or lista then Cerrar() end
				local a, b = linea:sub(2):match("^([^=]*)=(.*)$")
				tabla = tabla or {}; tabla[#tabla + 1] = { Trim(a), Trim(b) }
			elseif linea:sub(1, 1) == "-" then
				if parrafo or tabla then Cerrar() end
				lista = lista or {}; lista[#lista + 1] = Trim(linea:sub(2))
			elseif linea:sub(1, 1) == "!" then Cerrar(); bl[#bl + 1] = { "aviso", Trim(linea:sub(2)) }
			elseif linea:sub(1, 1) == "@" then
				Cerrar()
				local url, txt = Trim(linea:sub(2)):match("^(%S+)%s*(.*)$")
				if url then bl[#bl + 1] = { "url", txt ~= "" and txt or url, url } end
			elseif linea:lower():match("^obj:") then
				Cerrar()
				local cuerpo, tit = linea:sub(5):match("^([^;]*);?(.*)$")
				local ids = {}
				for id in cuerpo:gmatch("%d+") do ids[#ids + 1] = tonumber(id) end
				if #ids > 0 then bl[#bl + 1] = { "obj", ids, Trim(tit or "") ~= "" and Trim(tit) or nil } end
			elseif linea:lower() == "[rangos]" then Cerrar(); bl[#bl + 1] = { "rangos" }
			else
				if lista or tabla then Cerrar() end
				parrafo = parrafo or {}; parrafo[#parrafo + 1] = linea
			end
		end
	end
	Cerrar(); CerrarPasos()
	return bl
end

-------------------------------------------------------------------------------
-- Ventana
-------------------------------------------------------------------------------
local F
local function Etiqueta(p, t) local f = K.Texto(p, 11, C.tenue, K.FT); f:SetText(t); return f end

local function Crear()
	F = K.Emergente("WargamesGuiasEditor", 900, 640, "Escribir una guía")
	F:SetFrameStrata("DIALOG")
	F.datos = { cat = "util", ver = 0 } -- los selectores leen F.datos al crearse
	local x0 = 16
	-- fila 1: nombre y apartado
	local e1 = Etiqueta(F, "NOMBRE DE LA GUÍA"); e1:SetPoint("TOPLEFT", x0, -48)
	F.titulo = K.Edit(F, 360, 24, "Ej.: Ruta de minería por Rasganorte"); F.titulo:SetPoint("TOPLEFT", e1, "BOTTOMLEFT", 0, -4)
	local e2 = Etiqueta(F, "CATEGORÍA"); e2:SetPoint("TOPLEFT", F.titulo, "TOPRIGHT", 12, 16)
	F.cat = K.Selector(F, 140, CATS, function() return F.datos.cat end, function(v) F.datos.cat = v end)
	F.cat:SetPoint("TOPLEFT", e2, "BOTTOMLEFT", 0, -4)
	local e3 = Etiqueta(F, "APARTADO"); e3:SetPoint("TOPLEFT", F.cat, "TOPRIGHT", 12, 16)
	F.sub = K.Edit(F, 180, 24, "Ej.: Recolección"); F.sub:SetPoint("TOPLEFT", e3, "BOTTOMLEFT", 0, -4)
	-- fila 2: resumen
	local e4 = Etiqueta(F, "RESUMEN (UNA O DOS FRASES)"); e4:SetPoint("TOPLEFT", F.titulo, "BOTTOMLEFT", 0, -10)
	F.resumen = K.Edit(F, 704, 24, "Para qué sirve la guía"); F.resumen:SetPoint("TOPLEFT", e4, "BOTTOMLEFT", 0, -4)
	-- fila 3: profesión y facción
	local e5 = Etiqueta(F, "PROFESIÓN QUE SIGUE (OPCIONAL)"); e5:SetPoint("TOPLEFT", F.resumen, "BOTTOMLEFT", 0, -10)
	local profs = { { texto = "Ninguna", valor = "" } }
	for _, p in ipairs(G.PROFESIONES) do profs[#profs + 1] = { texto = G.NombreProf(p.key), valor = p.key } end
	F.prof = K.Selector(F, 200, profs, function() return F.datos.prof or "" end, function(v) F.datos.prof = v ~= "" and v or nil end)
	F.prof:SetPoint("TOPLEFT", e5, "BOTTOMLEFT", 0, -4)
	K.Ayuda(F.prof, { "Profesión", "Si la eliges, los tramos «desde-hasta» se comparan con tu nivel y puedes seguir la guía con el rastreador." })
	local e6 = Etiqueta(F, "FACCIÓN (OPCIONAL, PARA ENSEÑAR TU REPUTACIÓN)"); e6:SetPoint("TOPLEFT", F.prof, "TOPRIGHT", 12, 16)
	F.faccion = K.Edit(F, 240, 24, "Ej.: Hijos de Hodir"); F.faccion:SetPoint("TOPLEFT", e6, "BOTTOMLEFT", 0, -4)
	-- icono
	local e7 = Etiqueta(F, "ICONO"); e7:SetPoint("TOPLEFT", F.faccion, "TOPRIGHT", 12, 16)
	F.icono = CreateFrame("Button", nil, F); F.icono:SetSize(24, 24); F.icono:SetPoint("TOPLEFT", e7, "BOTTOMLEFT", 0, -4)
	F.icono.i = F.icono:CreateTexture(nil, "ARTWORK"); F.icono.i:SetAllPoints(); F.icono.i:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	F.icono:SetBackdrop({ edgeFile = K.W8, edgeSize = 1 }); F.icono:SetBackdropBorderColor(C.oro[1], C.oro[2], C.oro[3], 1)
	F.iconos = CreateFrame("Frame", nil, F); F.iconos:SetSize(7 * 26 + 12, 4 * 26 + 12); F.iconos:SetFrameLevel(F:GetFrameLevel() + 20)
	F.iconos:SetPoint("TOPLEFT", F.icono, "BOTTOMLEFT", 0, -4); K.Fondo(F.iconos, C.panel2, 1, C.borde2); F.iconos:Hide()
	for i, nombre in ipairs(ICONOS) do
		local b = CreateFrame("Button", nil, F.iconos); b:SetSize(24, 24)
		b:SetPoint("TOPLEFT", 6 + ((i - 1) % 7) * 26, -6 - math.floor((i - 1) / 7) * 26)
		local t = b:CreateTexture(nil, "ARTWORK"); t:SetAllPoints(); t:SetTexture("Interface\\Icons\\" .. nombre); t:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		b:SetScript("OnClick", function() F.datos.icono = "Interface\\Icons\\" .. nombre; F.icono.i:SetTexture(F.datos.icono); F.iconos:Hide() end)
	end
	F.icono:SetScript("OnClick", function() if F.iconos:IsShown() then F.iconos:Hide() else F.iconos:Show() end end)

	-- contenido
	local e8 = Etiqueta(F, "CONTENIDO"); e8:SetPoint("TOPLEFT", F.prof, "BOTTOMLEFT", 0, -12)
	F.texto = K.EditLargo(F, 560, 330); F.texto:SetPoint("TOPLEFT", e8, "BOTTOMLEFT", 0, -4)
	-- ayuda del formato
	local ay = CreateFrame("Frame", nil, F); ay:SetPoint("TOPLEFT", F.texto, "TOPRIGHT", 12, 0); ay:SetPoint("BOTTOMRIGHT", F, "BOTTOMRIGHT", -16, 60)
	K.Fondo(ay, C.panel, 1, C.borde)
	local at = K.Texto(ay, 12, C.oro, K.FT); at:SetPoint("TOPLEFT", 10, -10); at:SetText("Cómo se escribe")
	local ab = K.Texto(ay, 11, C.texto); ab:SetPoint("TOPLEFT", at, "BOTTOMLEFT", 0, -8); ab:SetPoint("RIGHT", -10, 0); ab:SetJustifyV("TOP")
	local o = "|cfff2bd52"
	ab:SetText(o .. "# Título|r  apartado\n" .. o .. "## Título|r  subtítulo\n" .. o .. "* Golpe = 263|r  fila de tabla\n" .. o .. "{s1943}|r  hechizo con su nombre e icono\n" .. o .. "- texto|r  punto de lista\n" .. o .. "! texto|r  aviso destacado\n" ..
		o .. "@ https://... texto|r  enlace\n" .. o .. "obj: 2589, 4306|r  objetos por número\n" .. o .. "[rangos]|r  tabla de rangos\n\n" ..
		"Tramos de profesión:\n" .. o .. "1-50: Vendas de lino x30 ; Instructor ; nota|r\n" ..
		o .. "+ 1 Paño de lino, 2 #2589|r  materiales del tramo (# = número de objeto)\n" ..
		o .. "{r3275}|r  receta por su número de hechizo\n\n" ..
		"Las demás líneas son párrafos. Una línea en blanco empieza uno nuevo.\n\n" ..
		"Consejo: copia una guía de serie con «Copiar y editar» para ver ejemplos.")

	F.estado = K.Texto(F, 12, C.tenue); F.estado:SetPoint("BOTTOMLEFT", 16, 22); F.estado:SetWidth(460)
	F.guardar = K.Boton(F, "Guardar", 120, 28, "primario", function() E:Guardar() end)
	F.guardar:SetPoint("BOTTOMRIGHT", -16, 16)
	F.ver = K.Boton(F, "Guardar y publicar", 150, 28, "suave", function() E:Guardar(true) end)
	F.ver:SetPoint("RIGHT", F.guardar, "LEFT", -8, 0)
	K.Ayuda(F.ver, { "Guardar y publicar", "La anuncia en la Red Wargames para que cualquiera con el addon pueda bajarla." })
	F.exportar = K.Boton(F, "Copiar como texto", 140, 28, "suave", function()
		local g = E:Construir(); if g then G.UI:Exportar(g) end
	end)
	F.exportar:SetPoint("RIGHT", F.ver, "LEFT", -8, 0)
	if ns.Letra then ns.Letra:Add("WargamesGuiasEditor") end
	F.listo = true
end

-- Abre el editor. g = guía a editar (tuya) o a copiar (copia = true). Sin g, guía nueva.
function E:Abrir(g, copia)
	if not (F and F.listo) then Crear() end
	local d = {}
	if g then
		d.cat = g.cat == "comu" and "util" or g.cat
		d.prof, d.icono, d.faccion = g.prof, g.icono, g.faccion
		d.id = (g.propia and not copia) and g.id or nil
		d.ver = (g.propia and not copia) and g.ver or 0
		d.original = copia and g.titulo or nil
	else
		d.cat = "util"; d.ver = 0
	end
	F.datos = d
	F.titulo:SetText(g and ((copia and not g.propia) and (g.titulo .. " (mi versión)") or g.titulo) or "")
	F.sub:SetText(g and g.sub or "")
	F.resumen:SetText(g and g.resumen or "")
	F.faccion:SetText(g and g.faccion and (g.faccion:gsub("=", "")) or "")
	F.texto:Texto(g and E.ATexto(g) or "# Lo que necesitas\n- \n\n# Paso a paso\n")
	F.icono.i:SetTexture(d.icono or "Interface\\Icons\\INV_Misc_Book_09")
	F.cat:Pintar(); F.prof:Pintar()
	F.estado:SetText(d.id and ("Editando tu guía (versión " .. (d.ver or 1) .. ")") or (copia and "Copia de «" .. g.titulo .. "»: se guardará como guía tuya." or "Guía nueva"))
	F.titulo:SetCursorPosition(0)
	F:Show()
end

function E:Construir()
	local d = F.datos
	local titulo = Trim(F.titulo:GetText())
	if titulo == "" then F.estado:SetText("|cffff6060Ponle un nombre a la guía.|r") return end
	local bloques = E.ABloques(F.texto:Texto())
	if #bloques == 0 then F.estado:SetText("|cffff6060La guía está vacía.|r") return end
	local faccion = Trim(F.faccion:GetText())
	local g = {
		id = d.id or (G.player .. "-" .. time()), cat = d.cat or "util", sub = Trim(F.sub:GetText()), titulo = titulo,
		resumen = Trim(F.resumen:GetText()), icono = d.icono, prof = d.prof, faccion = faccion ~= "" and faccion or nil,
		autor = G.player, ver = (d.ver or 0) + 1, creada = time(), bloques = bloques,
	}
	if g.sub == "" then g.sub = "Mis guías" end
	local limpia, err = G.Biblioteca:Limpiar(g)
	if not limpia then F.estado:SetText("|cffff6060No se puede guardar: " .. (err or "?") .. "|r") return end
	return limpia
end

function E:Guardar(publicar)
	local g = self:Construir()
	if not g then return end
	g.propia = true
	F.datos.id, F.datos.ver = g.id, g.ver
	G.db.propias[g.id] = g
	G.Biblioteca:Poner(g)
	if publicar or G.db.publicadas[g.id] then G.Red:Publicar(g.id, true) end
	G:Print(("guía guardada: |cffffffff%s|r (versión %d)."):format(G.Seguro(g.titulo), g.ver))
	F:Hide()
	G:Avisar("comunidad")
	G.UI:AbrirGuia(g.id)
end
