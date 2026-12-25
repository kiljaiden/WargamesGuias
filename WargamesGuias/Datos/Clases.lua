--[[ Guías de clase para la 3.3.5 (JcE de banda, nivel 80): por especialización, topes (caps), estadísticas,
     rotación, reutilizaciones, glifos y consejos. Las habilidades van por número de hechizo: {s123} pone icono y nombre
     tal como los tiene tu cliente; {n123} solo el nombre. Las guías completas del foro de UltimoWoW van al final. ]]
local _, ns = ...
local G = ns.G
local T = "https://foro.ultimowow.com/topic/"

-- Topes a nivel 80 contra un jefe (nivel 83)
local GOLPE8 = { "Golpe cuerpo a cuerpo y a distancia (8 %)", "263 de índice de golpe" }
local PERICIA26 = { "Pericia (que no te esquiven)", "26 de pericia = 214 de índice" }
local DEFENSA = { "Defensa (que no te den críticos)", "540 de defensa = 689 de índice" }
local PENETRACION = { "Penetración de armadura (tope)", "1400 de índice (100 %)" }
local DRAENEI = "Un draenei en tu grupo ({s28878}): 1 % de golpe menos (26 de índice con hechizos, 33 cuerpo a cuerpo)."
local MISERIA = "En banda, {s33191} (sacerdote Sombra) o {s33600} (druida Equilibrio) en el jefe: 3 % menos de golpe con hechizos (79 de índice)."

-- Números concretos de cada especialización, además de los topes: qué cifra buscar en la hoja de personaje (C)
-- con equipo de banda de nivel 80. Lo que no tiene tope se dice tal cual: «sin tope», y qué hacer con ello.
local SIN = "sin tope"
local NUMEROS = {
	["DEATHKNIGHT:Escarcha"] = {
		{ "Pericia si pegas de frente (no lo haces)", "56 = 460 de índice: no hace falta" },
		{ "Penetración de armadura", "solo con equipo de ICC; si no, Fuerza" },
		{ "Celeridad", SIN .. ": 25,2 de índice por cada 1 % (te da runas antes)" },
		{ "Crítico", SIN .. ": 45,9 de índice por cada 1 %" },
	},
	["DEATHKNIGHT:Profano"] = {
		{ "Golpe con hechizos (enfermedades)", "con {n48962}: 14 % = 368; no hace falta llegar" },
		{ "Celeridad", SIN .. ": tu mejor estadística tras el golpe; 25,2 por cada 1 %" },
		{ "Penetración de armadura", "no la apiles (Profano escala con Fuerza y celeridad)" },
	},
	["DEATHKNIGHT:Sangre"] = {
		{ "Pericia contra paradas (amenaza y menos «golpes rápidos» del jefe)", "56 = 460 de índice" },
		{ "Esquivar y parar", "45,25 de índice por cada 1 %" },
		{ "Vida sin beneficios", "unos 40 000 para ICC 10; 45 000+ para ICC 25" },
	},
	["DRUID:Equilibrio"] = {
		{ "Celeridad", SIN .. ": 32,8 por cada 1 %; tras el golpe, la mejor" },
		{ "Crítico", SIN .. ": 45,9 por cada 1 % (alarga {n48518})" },
		{ "Poder con hechizos", SIN .. ": todo lo que puedas" },
	},
	["DRUID:Feral (felino)"] = {
		{ "Penetración de armadura", "apílala hasta 1400 cuando el equipo lo permita (ICC)" },
		{ "Crítico", SIN .. ": 45,9 por cada 1 %; da puntos de combo con {n37117}" },
		{ "Celeridad", "poco valor en felino" },
	},
	["DRUID:Feral (oso)"] = {
		{ "Pericia contra paradas", "56 = 460 de índice; con {n48409}, 46 = 378" },
		{ "Esquivar", "45,25 de índice por cada 1 %; el oso no puede parar" },
		{ "Armadura y vida", SIN .. ": tu defensa son la armadura, la Agilidad y la vida" },
	},
	["DRUID:Restauración"] = {
		{ "Celeridad", "hasta 1 s de tiempo global ({n774}) con beneficios de banda; luego Espíritu" },
		{ "Poder con hechizos", SIN },
		{ "Espíritu", "lo que dé tu equipo: tu maná sale de él" },
	},
	["HUNTER:Puntería"] = {
		{ "Penetración de armadura", "tu estadística principal: hasta 1400 (contando el abalorio activo)" },
		{ "Crítico", SIN .. ": 45,9 por cada 1 %" },
		{ "Celeridad", "poca: la da tu carcaj o {n3045}" },
	},
	["HUNTER:Supervivencia"] = {
		{ "Agilidad", SIN .. ": tu estadística principal" },
		{ "Crítico", SIN .. ": 45,9 por cada 1 %" },
		{ "Penetración de armadura", "no la apiles en Supervivencia" },
	},
	["HUNTER:Bestias"] = {
		{ "Penetración de armadura", "hasta 1400 si llegas; si no, Agilidad" },
		{ "Golpe de la mascota", "va con el tuyo: con 263 de índice tu mascota tampoco falla" },
	},
	["MAGE:Fuego"] = {
		{ "Crítico", SIN .. ": tu estadística principal tras el golpe ({n44457}, {n11129})" },
		{ "Celeridad", SIN .. ": 32,8 por cada 1 %" },
		{ "Poder con hechizos", SIN },
	},
	["MAGE:Arcano"] = {
		{ "Celeridad", SIN .. ": tu mejor estadística tras el golpe" },
		{ "Espíritu e Intelecto", "útiles para el maná ({n44401})" },
	},
	["MAGE:Escarcha"] = {
		{ "Celeridad", SIN .. ": 32,8 por cada 1 %" },
		{ "Crítico", SIN .. ": 45,9 por cada 1 %" },
	},
	["PALADIN:Sagrado"] = {
		{ "Celeridad (tiempo global de 1 s)", "676 de índice con {n53671}, {n3738} y un aura del 3 % (Reprensión o lechúcico); 794 sin esa aura" },
		{ "Crítico", SIN .. ": 45,9 por cada 1 %; devuelve maná con {n20210}" },
		{ "Poder con hechizos e Intelecto", SIN },
	},
	["PALADIN:Protección"] = {
		{ "Pericia contra paradas", "56 = 460; con {n31858} y glifo de {n31801}: 40 = 328" },
		{ "Esquivar y parar", "45,25 de índice por cada 1 %" },
		{ "Bloqueo", "16,4 de índice por cada 1 %" },
		{ "Vida sin beneficios", "unos 40 000 para ICC 10; 45 000+ para ICC 25" },
	},
	["PALADIN:Reprensión"] = {
		{ "Pericia sin el glifo", "26 = 214 de índice" },
		{ "Pericia de un humano con maza o espada (y glifo)", "13 = 107 de índice" },
		{ "Pericia de un enano con maza (y glifo)", "11 = 91 de índice" },
		{ "Celeridad", SIN .. ": 25,2 de índice por cada 1 % (los paladines la aprovechan más)" },
		{ "Crítico", SIN .. ": 45,9 por cada 1 %" },
		{ "Penetración de armadura", "no la apiles; Fuerza primero" },
	},
	["PRIEST:Sombra"] = {
		{ "Celeridad", SIN .. ": tu mejor estadística tras el golpe" },
		{ "Crítico", SIN .. ": tus DoT pueden ser críticos con {n15473}" },
		{ "Poder con hechizos", SIN },
	},
	["PRIEST:Disciplina"] = {
		{ "Celeridad", "hasta 1 s de tiempo global con beneficios de banda; luego poder con hechizos" },
		{ "Crítico", SIN .. ": refuerza {n47753}" },
	},
	["PRIEST:Sagrado"] = {
		{ "Celeridad", SIN .. ": acelera tus sanaciones de área" },
		{ "Espíritu", "lo que traiga tu equipo" },
	},
	["ROGUE:Combate"] = {
		{ "Golpe de ataques blancos (dos armas)", "22 % con {n13705}: no llegues, pero el golpe hasta 315 sigue sirviendo" },
		{ "Penetración de armadura", "tu estadística principal con equipo de ICC: hasta 1400" },
		{ "Celeridad", SIN .. ": 32,8 por cada 1 %" },
	},
	["ROGUE:Asesinato"] = {
		{ "Pericia", "26 = 214 de índice (sin talento de pericia en Asesinato)" },
		{ "Agilidad y Poder de ataque", SIN },
		{ "Celeridad", SIN .. ": 32,8 por cada 1 % (más energía y venenos)" },
		{ "Penetración de armadura", "poco valor en Asesinato" },
	},
	["SHAMAN:Elemental"] = {
		{ "Celeridad", SIN .. ": tu mejor estadística tras el golpe" },
		{ "Crítico", SIN .. ": activa {n16164}" },
		{ "Poder con hechizos", SIN },
	},
	["SHAMAN:Mejora"] = {
		{ "Celeridad", SIN .. ": 25,2 de índice por cada 1 %" },
		{ "Poder de ataque", "también te da poder con hechizos ({n30814})" },
		{ "Penetración de armadura", "no la apiles en Mejora" },
	},
	["SHAMAN:Restauración"] = {
		{ "Celeridad", "hasta 1 s de tiempo global con beneficios de banda; luego poder con hechizos" },
		{ "Maná cada 5 s", "lo que traiga tu equipo (el chamán no usa Espíritu)" },
	},
	["WARLOCK:Aflicción"] = {
		{ "Celeridad", SIN .. ": 32,8 por cada 1 % (más tics de tus DoT)" },
		{ "Poder con hechizos", SIN .. ": tu estadística principal" },
	},
	["WARLOCK:Demonología"] = {
		{ "Poder con hechizos", SIN .. ": tu estadística principal" },
		{ "Celeridad", SIN .. ": 32,8 por cada 1 %" },
	},
	["WARLOCK:Destrucción"] = {
		{ "Crítico", SIN .. ": refuerza {n47258}" },
		{ "Celeridad", SIN .. ": 32,8 por cada 1 %" },
	},
	["WARRIOR:Furia"] = {
		{ "Golpe de ataques blancos (dos armas)", "24 % con talento: no merece la pena" },
		{ "Penetración de armadura", "tu estadística principal con equipo de ICC: hasta 1400" },
		{ "Crítico", SIN .. ": 45,9 por cada 1 %" },
	},
	["WARRIOR:Armas"] = {
		{ "Penetración de armadura", "tu estadística principal con equipo de ICC: hasta 1400" },
		{ "Crítico", SIN .. ": 45,9 por cada 1 %" },
	},
	["WARRIOR:Protección"] = {
		{ "Pericia contra paradas", "56 = 460; con {n29140}: 50 = 410" },
		{ "Esquivar y parar", "45,25 de índice por cada 1 %" },
		{ "Bloqueo", "16,4 de índice por cada 1 %" },
		{ "Vida sin beneficios", "unos 40 000 para ICC 10; 45 000+ para ICC 25" },
	},
}

local function Clase(def)
	local bl = {
		{ "aviso", "Lo esencial para bandas a nivel 80. Las habilidades salen con el nombre que tienen en tu cliente. Las guías completas del foro están al final." },
		{ "p", def.intro },
	}
	for _, s in ipairs(def.specs) do
		bl[#bl + 1] = { "t", s.nombre .. " · " .. s.rol }
		if s.idea then bl[#bl + 1] = { "p", s.idea } end
		if s.talentos then bl[#bl + 1] = { "p", "Reparto habitual de talentos: " .. s.talentos } end
		local filas = {}
		for _, x in ipairs(s.topes or {}) do filas[#filas + 1] = x end
		for _, x in ipairs(NUMEROS[def.clase .. ":" .. s.nombre] or {}) do filas[#filas + 1] = x end
		if #filas > 0 then bl[#bl + 1] = { "st", "Tus números (topes exactos y qué buscar)" }; bl[#bl + 1] = { "tabla", filas } end
		if s.bajan then bl[#bl + 1] = { "st", "Qué te baja los topes" }; bl[#bl + 1] = { "l", s.bajan } end
		if s.stats then bl[#bl + 1] = { "st", "Estadísticas, de más a menos" }; bl[#bl + 1] = { "l", s.stats } end
		if s.rotacion then bl[#bl + 1] = { "st", "Rotación (por prioridad)" }; bl[#bl + 1] = { "l", s.rotacion } end
		if s.aoe then bl[#bl + 1] = { "st", "Varios objetivos" }; bl[#bl + 1] = { "l", s.aoe } end
		if s.cds then bl[#bl + 1] = { "st", "Reutilizaciones y defensivos" }; bl[#bl + 1] = { "l", s.cds } end
		if s.glifos then bl[#bl + 1] = { "st", "Glifos mayores" }; bl[#bl + 1] = { "l", s.glifos } end
		if s.consejos then bl[#bl + 1] = { "st", "Consejos" }; bl[#bl + 1] = { "l", s.consejos } end
	end
	bl[#bl + 1] = { "t", "Guías del foro" }
	for _, f in ipairs(def.foro) do bl[#bl + 1] = { "url", f[1], T .. f[2] } end
	local fuentes = {}
	for _, f in ipairs(def.foro) do if f[3] then fuentes[#fuentes + 1] = { f[3], T .. f[2] } end end
	G:Guia({ id = "clase-" .. def.clase:lower(), cat = "clase", sub = "Clases", clase = def.clase, titulo = def.titulo,
		icono = def.icono, resumen = def.resumen, fuentes = fuentes, bloques = bl })
end

-------------------------------------------------------------------------------
-- Guía general de topes
-------------------------------------------------------------------------------
G:Guia({
	id = "util-topes", cat = "util", sub = "Clases", orden = 1, titulo = "Topes (caps) a nivel 80", icono = "Interface\\Icons\\Ability_Marksmanship",
	resumen = "Cuánto golpe, pericia, defensa y penetración de armadura necesitas contra un jefe, y qué te los baja.",
	bloques = {
		{ "p", "Un jefe de banda cuenta como nivel 83. Estos son los topes con los que ya no fallas, no te esquivan o no te dan críticos. Pasarte no sirve de nada: lo que sobre, cámbialo por otra estadística con gemas o piezas distintas." },
		{ "tabla", {
			{ "Golpe cuerpo a cuerpo y a distancia", "8 % = 263 de índice (32,8 por cada 1 %)" },
			{ "Golpe con dos armas (ataques blancos)", "27 %: no merece la pena llegar" },
			{ "Golpe con hechizos", "17 % = 446 de índice (26,2 por cada 1 %)" },
			{ "Pericia (esquivar)", "26 de pericia = 214 de índice (8,2 por punto)" },
			{ "Pericia (parar, solo tanques)", "56 de pericia = 460 de índice" },
			{ "Defensa (tanques)", "540 = 689 de índice (4,9 por punto)" },
			{ "Penetración de armadura", "1400 de índice = 100 % (14 por cada 1 %)" },
			{ "Celeridad", "32,8 de índice por cada 1 %" },
			{ "Golpe crítico", "45,9 de índice por cada 1 %" },
		} },
		{ "t", "Pericia: ¿26 o 56?" },
		{ "p", "Cada punto de pericia quita un 0,25 % de esquivar y de parar. Un jefe esquiva el 6,5 % de tus golpes y para el 14 %, pero solo para lo que le pegas de frente." },
		{ "tabla", {
			{ "Pegas por detrás o de lado hacia atrás (todo el daño cuerpo a cuerpo: Sindragosa, el Rey Exánime, Putricidio...)", "26 de pericia = 214 de índice. Más no sirve" },
			{ "Pegas de frente (tanques)", "56 de pericia = 460 de índice. De 26 a 56 solo quitas paradas" },
		} },
		{ "p", "La pericia que ves en la hoja de personaje ya suma talentos, glifos y raza; el índice que te falta es (26 − esa cifra) × 8,2." },
		{ "st", "Pericia que te da la raza" },
		{ "tabla", {
			{ "Humano con espadas o mazas", "3 de pericia" },
			{ "Enano con mazas", "5 de pericia" },
			{ "Orco con hachas o armas de puño", "5 de pericia" },
		} },
		{ "t", "Cuánto índice es un 1 %" },
		{ "tabla", {
			{ "Golpe cuerpo a cuerpo y a distancia", "32,79" },
			{ "Golpe con hechizos", "26,23" },
			{ "Crítico (cuerpo a cuerpo, distancia y hechizos)", "45,91" },
			{ "Celeridad con hechizos y a distancia", "32,79" },
			{ "Celeridad cuerpo a cuerpo de caballero de la Muerte, paladín, chamán y druida", "25,22 (un 30 % más de provecho)" },
			{ "Pericia", "8,2 por punto (1 punto = 0,25 %)" },
			{ "Penetración de armadura", "13,99 (1400 = 100 % de la armadura que se puede quitar)" },
			{ "Defensa", "4,92 por punto (25 puntos = 1 % contra críticos)" },
			{ "Esquivar y parar", "45,25" },
			{ "Bloqueo", "16,4" },
		} },
		{ "aviso", "Crítico, celeridad, poder con hechizos, Fuerza o Agilidad no tienen tope en la práctica: súbelos en el orden de tu guía de clase. Los únicos topes duros son golpe, pericia, defensa (tanques) y penetración de armadura." },
		{ "st", "Lo que baja los topes" },
		{ "l", {
			DRAENEI,
			MISERIA,
			"Talentos de cada clase: están en la guía de tu clase, en «Qué te baja los topes».",
			"Druidas en forma de oso: no necesitan defensa gracias a {s33853}.",
		} },
		{ "aviso", "Mira tus números en la hoja de personaje (C): pasa el ratón por «Índice de golpe», «Pericia» o «Defensa» para ver el porcentaje exacto." },
	},
})

-------------------------------------------------------------------------------
-- Caballero de la Muerte
-------------------------------------------------------------------------------
Clase({
	clase = "DEATHKNIGHT", titulo = "Caballero de la Muerte", icono = "Interface\\Icons\\Spell_Deathknight_ClassIcon",
	resumen = "Escarcha y Profano para daño, Sangre para tanque. Todo gira en torno a runas, enfermedades y poder rúnico.",
	intro = "Tienes seis runas (dos de sangre, dos de escarcha y dos profanas) que vuelven en 10 segundos, y poder rúnico que ganas al gastarlas. Las enfermedades ({s45477} pone Fiebre de Escarcha y {s45462} pone Peste de sangre) son la base de tu daño: no las dejes caer nunca. Para hacer daño se juega en {s48266}.",
	specs = {
		{ nombre = "Escarcha", rol = "daño (dos armas de una mano)", talentos = "0/53/18 con dos armas",
			idea = "Mucho daño en un objetivo con {s49020} y {s49143}. Con dos armas de una mano rindes más que con una de dos.",
			topes = { { "Golpe (con {n49226})", "5 % = 164 de índice" }, PERICIA26, PENETRACION },
			bajan = { "{s49226}: 3 % de golpe si llevas dos armas.", DRAENEI, "Los hechizos ({n45477}, {n49184}) piden 17 %: no te molestes en llegar." },
			stats = { "Golpe hasta 164.", "Pericia hasta 214.", "Penetración de armadura (en equipo de ICC, hasta 1400); antes, fuerza.", "Fuerza.", "Golpe crítico y celeridad." },
			rotacion = {
				"{s45477} y {s45462} al empezar; vuelve a ponerlas antes de que caigan.",
				"{s49020} con las runas de escarcha y profanas.",
				"{s45902} con las de sangre (o {s50842} si van a caer las enfermedades).",
				"{s49143} para gastar poder rúnico, sobre todo con {s51123}.",
				"{s49184} gratis cuando salte {s49188}.",
				"{s57330} cuando no tengas otra cosa (da fuerza y agilidad a la banda).",
			},
			aoe = { "{s50842} para extender enfermedades.", "{s49184} y {s43265}." },
			cds = { "{s51271} al empezar y cada vez que esté lista (también es tu defensivo).", "{s47568} para recargar todas las runas.", "{s45529} para convertir runas de sangre en runas de muerte.", "{s48792} y {s48707} para los golpes fuertes.", "{s47528} para cortar hechizos." },
			glifos = { "Glifo de {n49143}.", "Glifo de {n49020}.", "Glifo de {n49184} o de {n45477}." },
			consejos = { "Las runas que no gastas se desperdician: no te quedes con las seis llenas.", "Guarda {n47568} para cuando las seis runas estén gastadas." } },
		{ nombre = "Profano", rol = "daño (arma de dos manos)", talentos = "0/17/54",
			idea = "Daño que crece con el tiempo: enfermedades, {s55090} y tu necrófago. Fuerte en combates largos.",
			topes = { GOLPE8, PERICIA26 },
			bajan = { "{s48962}: 3 % de golpe con hechizos (ayuda a tus enfermedades).", DRAENEI },
			stats = { "Golpe hasta 263.", "Fuerza.", "Celeridad.", "Golpe crítico.", "Pericia hasta 214.", "Penetración de armadura (poca)." },
			rotacion = {
				"{s45477} y {s45462} siempre activas.",
				"{s55090} con las runas profanas y de escarcha.",
				"{s45902} con las de sangre.",
				"{s47541} para gastar poder rúnico.",
				"{s57330} entre medias.",
			},
			aoe = { "{s50842} y {s43265}.", "{s48721} con las runas de sangre." },
			cds = { "{s49206} con Ansia de sangre o Heroísmo: es tu mayor golpe.", "{s42650} antes del jefe (tarda 4 s en salir).", "{s63560} para tu necrófago.", "{s49222} siempre activo.", "{s47568} para una segunda tanda de runas." },
			glifos = { "Glifo de {n55090}.", "Glifo de {n47541}.", "Glifo de enfermedad ({n50842} renueva las enfermedades)." },
			consejos = { "Pon a tu necrófago ({s46584}) a atacar al jefe y deja su ataque automático.", "No pierdas el {n49222}: lo vuelves a poner fuera de combate." } },
		{ nombre = "Sangre", rol = "tanque", talentos = "51/0/20 (o Escarcha tanque 0/53/18)",
			idea = "Te curas con {s49998} y mitigas con {s55233}, {s48792} y {s49028}. Como tanque se juega en {s48263}.",
			topes = { DEFENSA, { "Golpe (para la amenaza)", "263 de índice" }, { "Pericia (amenaza)", "26 = 214 de índice" } },
			bajan = { DRAENEI },
			stats = { "Defensa hasta 689.", "Aguante.", "Armadura.", "Esquivar y parar.", "Golpe y pericia para la amenaza." },
			rotacion = {
				"{s45477} y {s45462} para poner las enfermedades.",
				"{s55050} con las runas de sangre.",
				"{s49998} con las de escarcha y profanas (te cura).",
				"{s56815} cuando lo tengas (tras esquivar o parar).",
				"{s47541} para el poder rúnico sobrante.",
			},
			aoe = { "{s43265} y {s50842}.", "{s48721}." },
			cds = { "{s55233} y {s48792} para los golpes fuertes.", "{s48707} contra la magia.", "{s49028} para la amenaza y parar más.", "{s49016} a un compañero que haga daño." },
			glifos = { "Glifo de {n55050}.", "Glifo de {n49998}.", "Glifo de {n49028}." },
			consejos = { "Usa {s49576} para atraer y {s56222} para provocar.", "Guarda una reutilización defensiva para cada fase dura del jefe." } },
	},
	foro = {
		{ "DK Escarcha DPS JcE (por Gnimo)", "22781-gu%C3%ADa-dk-escarcha-dps-pve-335a-por-gnimo/", "Hezion" },
		{ "Unholy Bible: compendio del DK Profano", "29512-gu%C3%ADa-unholy-bible-compendio-del-dk-profano-pve-335a/", "Zhiker" },
		{ "El Poder de la Sangre: DK tanque avanzado", "27299-el-poder-de-la-sangre-gu%C3%ADa-avanzada-de-caballero-de-la-muerte-tanque-335a/", "Vannhoy" },
		{ "Guía BiS de Caballero de la Muerte", "13053-gu%C3%ADa-bis-de-caballero-de-la-muerte/", "Ryuzaki" },
		{ "Cadena de misiones inicial", "9571-cadena-de-misiones-inicial/" },
		{ "DK Profano JcJ", "9712-gu%C3%ADa-dk-profano-pvp/" },
	},
})

-------------------------------------------------------------------------------
-- Druida
-------------------------------------------------------------------------------
Clase({
	clase = "DRUID", titulo = "Druida", icono = "Interface\\Icons\\INV_Misc_MonsterClaw_04",
	resumen = "La clase que hace de todo: Equilibrio y Feral para daño, Feral oso para tanque y Restauración para sanar.",
	intro = "Cada papel se juega en su forma: {s24858} para Equilibrio, forma felina u osuna para Feral y {s33891} para Restauración. Todos llevan {s29166} para dar maná a un sanador.",
	specs = {
		{ nombre = "Equilibrio", rol = "daño a distancia", talentos = "58/0/13",
			idea = "Alternas entre {s5176} y {s2912} según el eclipse que salte. Das a la banda un 5 % de crítico con hechizos y {s33600}.",
			topes = { { "Golpe con hechizos (con {n33592})", "13 % = 341 de índice" }, { "Con Miseria o Fuego feérico mejorado", "10 % = 263 de índice" } },
			bajan = { "{s33592}: 4 %.", MISERIA, DRAENEI },
			stats = { "Golpe hasta tu tope.", "Poder con hechizos.", "Celeridad.", "Golpe crítico.", "Espíritu (con tus talentos da poder con hechizos)." },
			rotacion = {
				"{s770} si nadie más lo pone.",
				"{s5570} y {s8921} siempre activos.",
				"{s5176} hasta que salte Eclipse lunar; entonces {s2912} todo el eclipse.",
				"Con Eclipse solar, {s5176}.",
				"{s48505} cada vez que esté lista.",
			},
			aoe = { "{s16914} y {s48505}.", "{s50516} para apartar adds." },
			cds = { "{s33831} (los ents) con Ansia de sangre o Heroísmo.", "{s29166} a un sanador con poco maná.", "{s22812} contra el daño." },
			glifos = { "Glifo de {n2912}.", "Glifo de {n8921}.", "Glifo de {n48505}." },
			consejos = { "No cortes un eclipse: aprovéchalo entero.", "Muévete con {n8921} para no perder daño." } },
		{ nombre = "Feral (felino)", rol = "daño cuerpo a cuerpo", talentos = "0/55/16",
			idea = "Mantienes efectos: {s52610}, {s1079}, {s1822} y {s33876}, y rellenas con {s5221} por la espalda.",
			topes = { GOLPE8, { "Pericia (con {n48409})", "16 = 132 de índice" }, PENETRACION },
			bajan = { "{s48409}: 10 de pericia.", DRAENEI },
			stats = { "Penetración de armadura (lo mejor en equipo alto, hasta 1400).", "Agilidad.", "Golpe hasta 263.", "Pericia hasta 132.", "Fuerza, crítico y celeridad." },
			rotacion = {
				"{s16857} y {s33876} si nadie más pone el sangrado.",
				"{s52610} siempre activo.",
				"{s1079} con 5 puntos de combo.",
				"{s1822} siempre activo.",
				"{s5221} para hacer puntos de combo (desde la espalda).",
				"{s22568} solo con {n52610} y {n1079} largos.",
			},
			aoe = { "{s62078} con energía de sobra." },
			cds = { "{s5217} cuando te quede poca energía.", "{s50334} con Ansia de sangre.", "{s61336} para sobrevivir." },
			glifos = { "Glifo de {n5221}.", "Glifo de {n1079}.", "Glifo de {n52610}." },
			consejos = { "Ataca siempre por la espalda.", "En un apuro: {s61336} y {s22812}." } },
		{ nombre = "Feral (oso)", rol = "tanque", talentos = "0/55/16",
			idea = "Mucha vida y armadura. No necesitas defensa gracias a {s33853}.",
			topes = { { "Defensa", "no hace falta ({n33853})" }, { "Golpe (amenaza)", "263 de índice" }, { "Pericia (con {n48409})", "16 = 132 de índice" } },
			bajan = { "{s33853}: inmune a críticos sin defensa.", "{s48409}: 10 de pericia." },
			stats = { "Aguante.", "Armadura y agilidad.", "Esquivar.", "Golpe y pericia para la amenaza." },
			rotacion = {
				"{s33878} cada vez que esté lista.",
				"{s16857} entre golpes.",
				"{s33745} hasta 5 veces y mantenlo.",
				"{s6807} para gastar ira de sobra.",
				"{s99} para bajar el daño del jefe.",
			},
			aoe = { "{s779} y {s6807}." },
			cds = { "{s61336}, {s22812} y {s22842} para los golpes fuertes.", "{s5229} para ganar ira al empezar.", "{s6795} para provocar." },
			glifos = { "Glifo de {n33878}.", "Glifo de {n61336}.", "Glifo de {n6807}." } },
		{ nombre = "Restauración", rol = "sanador", talentos = "14/0/57",
			idea = "Sanador de curas en el tiempo: tienes a toda la banda con efectos puestos.",
			topes = { { "Golpe", "no hace falta" } },
			stats = { "Celeridad (lo mejor).", "Poder con hechizos.", "Espíritu.", "Intelecto.", "Golpe crítico." },
			rotacion = {
				"{s33763} en el tanque (tres veces y renuévalo).",
				"{s48438} cada vez que esté lista si hay daño en grupo.",
				"{s774} en quien reciba daño.",
				"{s50464} para curas rápidas sobre quien ya tiene tus efectos.",
				"{s18562} en un apuro.",
			},
			cds = { "{s17116} y luego {s5185} para salvar a alguien.", "{s740} contra el daño a toda la banda.", "{s29166} a ti mismo si te quedas sin maná." },
			glifos = { "Glifo de {n48438}.", "Glifo de {n18562}.", "Glifo de {n50464}." } },
	},
	foro = {
		{ "Druida Equilibrio JcE (Elitist Jerks)", "25785-gu%C3%ADa-druida-equilibrio-pve-335a-de-los-elitist-jerks/", "Hezion" },
		{ "Druida Feral DPS JcE", "29304-gu%C3%ADa-druida-feral-dps-pve-335a/", "Hezion" },
		{ "Feral tanque (por Raenel)", "22221-gu%C3%ADa-feral-tanque-335a-por-raenel/", "Hezion" },
		{ "Druida Restauración JcE (por Funky)", "24349-gu%C3%ADa-druida-restauraci%C3%B3n-pve-335a-por-funky/", "Hezion" },
		{ "Guía BiS de Druida", "12689-gu%C3%ADa-bis-de-druida/", "Ryuzaki" },
		{ "Forma de vuelo presto", "15268-gu%C3%ADa-de-forma-de-vuelo-presto/" },
		{ "Druida Equilibrio JcJ", "43528-gu%C3%ADa-druida-equilibrio-pvp-335a/" },
	},
})

-------------------------------------------------------------------------------
-- Cazador
-------------------------------------------------------------------------------
Clase({
	clase = "HUNTER", titulo = "Cazador", icono = "Interface\\Icons\\INV_Weapon_Bow_07",
	resumen = "Daño a distancia con mascota. Puntería y Supervivencia son las más usadas en banda; Bestias, para la mascota.",
	intro = "Todo cazador lleva {s1130} en el jefe, {s61846} mientras hace daño y {s34074} solo para recuperar maná. Al empezar, {s34477} al tanque para no quitarle la amenaza.",
	specs = {
		{ nombre = "Puntería", rol = "daño a distancia", talentos = "7/57/7",
			idea = "{s53209} y {s19434} con {s53221}. Da {s19506} a la banda.",
			topes = { { "Golpe a distancia (con {n53620})", "5 % = 164 de índice" }, PENETRACION },
			bajan = { "{s53620}: 3 %.", DRAENEI },
			stats = { "Golpe hasta 164.", "Penetración de armadura (hasta 1400 en equipo alto).", "Agilidad.", "Poder de ataque.", "Golpe crítico." },
			rotacion = {
				"{s1978} siempre activa.",
				"{s53351} cuando el objetivo esté por debajo del 20 %.",
				"{s53209} cada vez que esté lista (renueva la picadura).",
				"{s19434} cada vez que esté lista.",
				"{s3044} si tienes maná de sobra.",
				"{s56641} para rellenar.",
			},
			aoe = { "{s2643} y {s1510}.", "{s13813} con adds juntos." },
			cds = { "{s3045} y luego {s23989}: con {n23989} vuelves a tener todo.", "{s34490} para cortar.", "{s5384} si le quitas la amenaza al tanque." },
			glifos = { "Glifo de {n56641}.", "Glifo de {n53209}.", "Glifo de {n1978}." } },
		{ nombre = "Supervivencia", rol = "daño a distancia", talentos = "0/15/56",
			idea = "Daño mágico con {s53301} y {s3674}. Con {s56342} el disparo explosivo sale gratis.",
			topes = { { "Golpe a distancia (con {n53620})", "5 % = 164 de índice" }, { "Sin ese talento", "8 % = 263 de índice" } },
			bajan = { "{s53620}: 3 % (si lo coges).", DRAENEI },
			stats = { "Golpe hasta el tope.", "Agilidad (lo mejor).", "Golpe crítico.", "Poder de ataque.", "Penetración de armadura (poca)." },
			rotacion = {
				"{s53301} cada vez que esté listo (y dos veces con {n56342}).",
				"{s3674} siempre activa.",
				"{s1978} siempre activa.",
				"{s53351} por debajo del 20 %.",
				"{s19434} y {s56641} para rellenar.",
			},
			aoe = { "{s13813} y {s1510}.", "{s2643}." },
			cds = { "{s3045} con Ansia de sangre.", "{s34477} al tanque al empezar." },
			glifos = { "Glifo de {n53301}.", "Glifo de {n1978}.", "Glifo de {n53351}." } },
		{ nombre = "Bestias", rol = "daño con mascota", talentos = "53/18/0",
			idea = "Tu mascota exótica pega muy fuerte. Más fácil de llevar, algo menos daño que las otras en equipo alto.",
			topes = { { "Golpe a distancia (con {n53620})", "5 % = 164 de índice" }, PENETRACION },
			stats = { "Golpe hasta el tope (también le sirve a la mascota).", "Penetración de armadura.", "Agilidad.", "Golpe crítico." },
			rotacion = {
				"{s34026} cada vez que esté lista.",
				"{s1978} siempre activa.",
				"{s53351} por debajo del 20 %.",
				"{s3044} y {s56641}.",
			},
			cds = { "{s19574} junto con {s3045}.", "{s34477} al tanque." },
			glifos = { "Glifo de {n19574}.", "Glifo de {n56641}.", "Glifo de {n1978}." } },
	},
	foro = {
		{ "Cazador Puntería JcE (mEOnGG y DarkenedHue)", "22368-gu%C3%ADa-cazador-punter%C3%ADa-pve-335a-por-meongg-y-darkenedhue/", "Hezion" },
		{ "Guía para cazador JcE", "36451-guia-para-cazador-pve/", "Slipkno" },
		{ "Habilidades de mascota", "10458-gu%C3%ADa-de-habilidades-de-mascota/", "Ryuzaki" },
		{ "Guía BiS de Cazador", "12690-gu%C3%ADa-bis-de-cazador/", "Ryuzaki" },
		{ "Cazador Supervivencia JcJ", "36815-guia-para-cazador-pvp-survival/" },
	},
})

-------------------------------------------------------------------------------
-- Mago
-------------------------------------------------------------------------------
Clase({
	clase = "MAGE", titulo = "Mago", icono = "Interface\\Icons\\INV_Staff_13",
	resumen = "Daño a distancia: Fuego es el más usado en banda, Arcano pega fuerte con equipo alto y Escarcha es la más segura.",
	intro = "Antes del jefe: {s30482} (o {s6117} si te falta maná), {s54646} a otro lanzador y una gema de maná. Lleva siempre {s2139} para cortar.",
	specs = {
		{ nombre = "Fuego", rol = "daño a distancia", talentos = "18/53/0",
			idea = "Todo gira en torno a {s44445}: dos críticos seguidos y tu próximo {s11366} es instantáneo.",
			topes = { { "Golpe con hechizos (con {n29438})", "14 % = 368 de índice" }, { "Con Miseria o Fuego feérico mejorado", "11 % = 289 de índice" } },
			bajan = { "{s29438}: 3 %.", MISERIA, DRAENEI },
			stats = { "Golpe hasta tu tope.", "Poder con hechizos.", "Celeridad.", "Golpe crítico.", "Intelecto." },
			rotacion = {
				"{s44457} siempre activa (también en otros objetivos).",
				"{s11366} solo cuando salte {n44445} (instantáneo).",
				"{s133} para rellenar.",
				"{s2948} si nadie mantiene el 5 % de crítico ({s11095}).",
			},
			aoe = { "{s44457} en varios objetivos.", "{s2120} y {s1449}." },
			cds = { "{s11129} con mucho crítico.", "{s55342} al empezar.", "{s45438} para salvarte." },
			glifos = { "Glifo de {n133}.", "Glifo de {n44457}.", "Glifo de {n30482}." } },
		{ nombre = "Arcano", rol = "daño a distancia", talentos = "57/3/11",
			idea = "Apilas {s30451} hasta 4 y gastas con {s5143}. Mucho daño, pero hay que vigilar el maná.",
			topes = { { "Golpe con hechizos (con {n11222})", "14 % = 368 de índice" }, { "Con Miseria o Fuego feérico mejorado", "11 % = 289 de índice" } },
			bajan = { "{s11222}: 3 % con hechizos arcanos.", MISERIA, DRAENEI },
			stats = { "Golpe hasta tu tope.", "Celeridad.", "Poder con hechizos.", "Golpe crítico.", "Intelecto y espíritu." },
			rotacion = {
				"{s30451} hasta 4 cargas.",
				"{s5143} cuando salte la ráfaga de proyectiles.",
				"Si te baja el maná, gasta las cargas con {n5143} antes de volver a apilar.",
				"{s44425} en movimiento.",
			},
			aoe = { "{s1449} de cerca.", "{s10} de lejos." },
			cds = { "{s12042} y {s12043} juntos.", "{s55342} al empezar.", "{s12051} con poco maná." },
			glifos = { "Glifo de {n5143}.", "Glifo de {n30451}.", "Glifo de {n6117}." } },
		{ nombre = "Escarcha", rol = "daño a distancia (o Fuego de escarcha)", talentos = "0/53/18 (Fuego de escarcha) o 18/0/53",
			idea = "Muy segura, con {s31687} y mucho control. En bandas se usa más el Fuego de escarcha con {s44614}.",
			topes = { { "Golpe con hechizos (con {n29438})", "14 % = 368 de índice" }, { "Con Miseria o Fuego feérico mejorado", "11 % = 289 de índice" } },
			bajan = { "{s29438}: 3 %.", MISERIA, DRAENEI },
			stats = { "Golpe hasta tu tope.", "Poder con hechizos.", "Celeridad.", "Golpe crítico." },
			rotacion = {
				"{s116} (o {s44614}) para rellenar.",
				"{s30455} con {s44543}.",
				"{s44572} cada vez que esté listo.",
				"Con {s44546}, {s44614} o {s133} instantáneo.",
			},
			cds = { "{s12472} y {s31687}.", "{s45438} para salvarte." },
			glifos = { "Glifo de {n116}.", "Glifo de {n31687}.", "Glifo de {n30455}." } },
	},
	foro = {
		{ "Mago Fuego JcE (por Tinyball)", "25658-gu%C3%ADa-mago-fuego-pve-335a-por-tinyball/", "Hezion" },
		{ "Mago Fuego JcE", "9566-guia-mago-fuego-pve-335a/", "Bhaal" },
		{ "Guía BiS de Mago", "13054-gu%C3%ADa-bis-de-mago/", "Ryuzaki" },
		{ "Bonus de T9 y Armadura de arrabio", "23556-bonus-de-t9-armadura-de-arrabio/" },
	},
})

-------------------------------------------------------------------------------
-- Paladín
-------------------------------------------------------------------------------
Clase({
	clase = "PALADIN", titulo = "Paladín", icono = "Interface\\Icons\\Spell_Holy_HolyBolt",
	resumen = "Sagrado para sanar al tanque, Protección para tanquear muchos enemigos y Reprensión para daño cuerpo a cuerpo.",
	intro = "Llevas una bendición para la banda, un aura y un sello. Pon tu juicio en cada jefe ({s20271} o {s53408}) para que la banda recupere vida o maná.",
	specs = {
		{ nombre = "Sagrado", rol = "sanador", talentos = "51/5/15",
			idea = "El mejor sanador de tanques: {s53563} en un tanque y curas al otro.",
			topes = { { "Golpe", "no hace falta" }, { "Celeridad (con {n53671} y beneficios de banda)", "676 de índice para tiempo global de 1 s" } },
			bajan = { "{s53671}: 15 % de celeridad (mantenlo con un juicio cada minuto)." },
			stats = { "Intelecto.", "Celeridad hasta 676.", "Poder con hechizos.", "Golpe crítico (te devuelve maná).", "Maná cada 5 s." },
			rotacion = {
				"{s53563} en un tanque y {s53601} en el otro.",
				"{s635} en el tanque que más daño recibe.",
				"{s20473} cada vez que esté listo.",
				"{s19750} para daños pequeños o en movimiento ({s53569}).",
				"Un juicio cada minuto para mantener {n53671}.",
			},
			cds = { "{s31842} y {s20216} en los momentos de más daño.", "{s54428} con poco maná (cura menos mientras dura).", "{s31821} con el aura de concentración o de resistencia.", "{s633} y {s6940} para salvar a alguien." },
			glifos = { "Glifo de {n20473}.", "Glifo de {n53563}.", "Glifo de {n54428}." } },
		{ nombre = "Protección", rol = "tanque", talentos = "0/53/18",
			idea = "El mejor tanque contra muchos enemigos. Mantén {s25780} siempre.",
			topes = { DEFENSA, { "Golpe (amenaza)", "263 de índice" }, { "Pericia (con {n31858})", "20 = 164 de índice" } },
			bajan = { "{s31858}: 6 de pericia.", "Glifo de {n31801}: 10 de pericia.", DRAENEI },
			stats = { "Defensa hasta 689.", "Aguante.", "Armadura.", "Esquivar y parar.", "Golpe y pericia para la amenaza." },
			rotacion = {
				"Rotación 9-6-9-6: alterna {s53600} y {s53595} (6 s) con {s20925}, {s26573} y el juicio (9 s).",
				"{s31935} para atraer adds desde lejos.",
			},
			cds = { "{s498}: la mitad de daño durante unos segundos.", "{s31850} te salva solo cuando te queda poca vida.", "{s62124} y {s31789} para provocar." },
			glifos = { "Glifo de {n53595}.", "Glifo de {n31801}.", "Glifo de {n31935}." } },
		{ nombre = "Reprensión", rol = "daño cuerpo a cuerpo", talentos = "5/11/55",
			idea = "Prioridades, no rotación fija. Da a la banda un 3 % de celeridad.",
			topes = { GOLPE8, { "Pericia (con glifo de {n31801})", "16 = 132 de índice" } },
			bajan = { "Glifo de {n31801}: 10 de pericia.", DRAENEI },
			stats = { "Golpe hasta 263.", "Pericia hasta 132.", "Fuerza.", "Golpe crítico.", "Celeridad.", "Penetración de armadura (poca)." },
			rotacion = {
				"El juicio cada vez que esté listo.",
				"{s24275} por debajo del 20 %.",
				"{s35395}.",
				"{s53385}.",
				"{s26573}.",
				"{s879} solo cuando salte {s53486} (instantáneo).",
			},
			cds = { "{s31884} con Ansia de sangre.", "{s54428} cuando te falte maná.", "Sello: {s31801} (o {s53736}) en un objetivo, {s20375} con muchos." },
			glifos = { "Glifo de {n35395}.", "Glifo de {n31801}.", "Glifo de {n26573}." } },
	},
	foro = {
		{ "Paladín Sagrado JcE", "24226-gu%C3%ADa-palad%C3%ADn-sagrado-pve-335a/", "Hezion" },
		{ "Compendio del Paladín Protección", "18690-gu%C3%ADa-compendio-del-palad%C3%ADn-protecci%C3%B3n-tanque-wotlk-335a/", "Alanthor" },
		{ "Paladín Reprensión JcE (Selaya y Arikah)", "28116-gu%C3%ADa-palad%C3%ADn-reprensi%C3%B3n-pve-335a-por-selaya-y-arikah/", "Hezion" },
		{ "Paladín Represión JcE", "19035-gu%C3%ADa-palad%C3%ADn-represi%C3%B3n-pve/", "Alundra" },
		{ "Guía BiS de Paladín", "13061-gu%C3%ADa-bis-de-palad%C3%ADn/", "Ryuzaki" },
		{ "Paladín PREG JcJ", "47665-gu%C3%ADa-completa-palad%C3%ADn-preg-pvp/" },
	},
})

-------------------------------------------------------------------------------
-- Sacerdote
-------------------------------------------------------------------------------
Clase({
	clase = "PRIEST", titulo = "Sacerdote", icono = "Interface\\Icons\\INV_Staff_30",
	resumen = "Disciplina previene el daño con escudos, Sagrado cura a toda la banda y Sombra hace daño y da maná.",
	intro = "Antes del jefe: Entereza, Espíritu divino y Protección contra las Sombras para toda la banda.",
	specs = {
		{ nombre = "Sombra", rol = "daño a distancia", talentos = "13/0/58",
			idea = "Daño de efectos en el tiempo. Tu {s34914} da maná a la banda y {s33191} da golpe con hechizos a todos.",
			topes = { { "Golpe con hechizos (con {n15260} y {n33191})", "11 % = 289 de índice" }, { "Con un draenei en el grupo", "10 % = 263 de índice" } },
			bajan = { "{s15260}: 3 %.", "{s33191}: 3 % (lo pones tú).", DRAENEI },
			stats = { "Golpe hasta tu tope.", "Poder con hechizos.", "Celeridad.", "Golpe crítico.", "Espíritu." },
			rotacion = {
				"{s15473} siempre.",
				"{s34914} siempre activo.",
				"{s2944} siempre activa.",
				"{s589} una vez: {n15407} la renueva sola.",
				"{s8092} cada vez que esté listo.",
				"{s15407} para rellenar.",
				"{s32379} en movimiento.",
			},
			aoe = { "{s48045} con muchos adds." },
			cds = { "{s34433} con poco maná o con Ansia de sangre.", "{s47585} para recuperar maná o salvarte.", "{s15286} para curar a tu grupo." },
			glifos = { "Glifo de {n15407}.", "Glifo de {n589}.", "Glifo de {n15473}." } },
		{ nombre = "Disciplina", rol = "sanador (prevención)", talentos = "57/14/0",
			idea = "Escudos antes del daño y {s47540}. El mejor sanador de tanques junto al paladín.",
			stats = { "Poder con hechizos.", "Intelecto.", "Celeridad.", "Golpe crítico.", "Espíritu." },
			rotacion = {
				"{s17} en el tanque y en quien vaya a recibir daño.",
				"{s47540} cada vez que esté lista.",
				"{s33076} cada vez que esté lista.",
				"{s2061} para curar rápido con {s52795}.",
			},
			cds = { "{s33206} en el tanque en un golpe fuerte.", "{s10060} a un compañero (o a ti).", "{s64901} y {s64843}." },
			glifos = { "Glifo de {n17}.", "Glifo de {n47540}.", "Glifo de {n2061}." } },
		{ nombre = "Sagrado", rol = "sanador de banda", talentos = "14/57/0",
			idea = "Curas a todo el grupo a la vez. Muy bueno cuando el daño cae sobre toda la banda.",
			stats = { "Poder con hechizos.", "Celeridad.", "Intelecto.", "Espíritu.", "Golpe crítico." },
			rotacion = {
				"{s34861} cada vez que esté listo.",
				"{s33076} cada vez que esté lista.",
				"{s139} en quien reciba daño.",
				"{s2061} para cargar {s63730}; luego {s2060} o {s596}.",
			},
			cds = { "{s47788} en el tanque.", "{s64843} con mucho daño a la banda.", "{s64901} para el maná de todos." },
			glifos = { "Glifo de {n34861}.", "Glifo de {n596}.", "Glifo de {n139}." } },
	},
	foro = {
		{ "Sacerdote Disciplina JcE (por Nemmish)", "20503-gu%C3%ADa-sacerdote-disciplina-pve-335a-por-nemmish/", "Zhiker" },
		{ "Sacerdote Sagrado JcE (por Iqui)", "24977-gu%C3%ADa-sacerdote-sagrado-pve-335a-por-iqui/", "Hezion" },
		{ "Sacerdote Sombra JcE (por Zhinn)", "22313-gu%C3%ADa-sacerdote-sombra-pve-335a-por-zhinn/", "Hezion" },
		{ "Sacerdote Sagrado avanzado", "32811-gu%C3%ADa-avanzada-sacerdote-sagrado-pve/", "Kover11" },
		{ "Guía BiS de Sacerdote", "13063-gu%C3%ADa-bis-de-sacerdote/", "Ryuzaki" },
		{ "Sacerdote Disciplina JcJ", "21373-gu%C3%ADa-sacerdote-disciplina-pvp/" },
	},
})

-------------------------------------------------------------------------------
-- Pícaro
-------------------------------------------------------------------------------
Clase({
	clase = "ROGUE", titulo = "Pícaro", icono = "Interface\\Icons\\INV_ThrowingKnife_04",
	resumen = "Combate con espadas o puños y Asesinato con dagas. Los dos hacen mucho daño en un objetivo.",
	intro = "Venenos: {s8679} en la mano principal y {s2823} en la secundaria. Al empezar, {s57934} al tanque o a otro que haga daño.",
	specs = {
		{ nombre = "Combate", rol = "daño cuerpo a cuerpo", talentos = "7/51/13",
			idea = "Mantienes {s5171} y {s1943} y rellenas con {s1752}. Brillas en peleas con varios enemigos.",
			topes = { { "Golpe de ataques especiales (con {n13705})", "3 % = 99 de índice" }, { "Golpe de venenos (con {n13705})", "12 % = 315 de índice" }, { "Pericia (con {n30919})", "16 = 132 de índice" }, PENETRACION },
			bajan = { "{s13705}: 5 %.", "{s30919}: 10 de pericia.", DRAENEI },
			stats = { "Golpe hasta 315.", "Penetración de armadura (lo mejor en equipo alto).", "Pericia hasta 132.", "Agilidad.", "Poder de ataque, crítico y celeridad." },
			rotacion = {
				"{s5171} siempre activo.",
				"{s1943} con 5 puntos de combo si el combate dura.",
				"{s8647} si nadie más baja la armadura.",
				"{s1752} para hacer puntos de combo.",
				"{s2098} si te sobran puntos y lo demás está activo.",
			},
			aoe = { "{s13877} con 2 objetivos.", "{s51723} con muchos." },
			cds = { "{s13750} cuando te quede poca energía.", "{s51690} sin moverte del jefe.", "{s1856} y {s1966} para soltar amenaza." },
			glifos = { "Glifo de {n1752}.", "Glifo de {n13750}.", "Glifo de {n13877}." } },
		{ nombre = "Asesinato", rol = "daño cuerpo a cuerpo (dagas)", talentos = "51/18/2",
			idea = "{s1329} con dos dagas y {s32645} para gastar. Más fácil de llevar que Combate.",
			topes = { { "Golpe de venenos (con {n13705})", "12 % = 315 de índice" }, { "Golpe de ataques especiales", "3 % = 99 de índice" } },
			bajan = { "{s13705}: 5 %.", DRAENEI },
			stats = { "Golpe hasta 315.", "Poder de ataque y agilidad.", "Celeridad.", "Golpe crítico.", "Pericia." },
			rotacion = {
				"{s51662} siempre activo (necesita un sangrado en el objetivo).",
				"{s5171} siempre activo.",
				"{s1943} si nadie pone otro sangrado.",
				"{s1329} para hacer puntos.",
				"{s32645} con 4 o 5 puntos.",
			},
			cds = { "{s14177} antes de un {n32645}.", "{s1856} para activar {s58426}." },
			glifos = { "Glifo de {n1329}.", "Glifo de {n51662}.", "Glifo de {n1943}." } },
	},
	foro = {
		{ "Pícaro Combate JcE (por Fluffy)", "22520-gu%C3%ADa-p%C3%ADcaro-combate-pve-335a-por-fluffy/", "Hezion" },
		{ "Pícaro Asesinato", "14424-gu%C3%ADa-p%C3%ADcaro-asesinato-335/", "Poisoned" },
		{ "Pícaro Combate JcE", "9567-guia-picaro-combate-pve-335a/", "Bhaal" },
		{ "Guía BiS de Pícaro", "13064-gu%C3%ADa-bis-de-p%C3%ADcaro/", "Ryuzaki" },
		{ "Pícaro Sutileza JcJ", "20502-gu%C3%ADa-p%C3%ADcaro-sutileza-pvp-335/" },
		{ "Macro de Secretos del oficio", "43675-macro-de-secretos-del-oficio/" },
	},
})

-------------------------------------------------------------------------------
-- Chamán
-------------------------------------------------------------------------------
Clase({
	clase = "SHAMAN", titulo = "Chamán", icono = "Interface\\Icons\\Spell_Nature_BloodLust",
	resumen = "Elemental y Mejora hacen daño y dan mucho a la banda con sus tótems; Restauración cura en cadena.",
	intro = "Tus tótems son para la banda: ponlos en cada jefe. Un chamán del grupo lleva {s2825} o {s32182}: úsalo cuando lo pida el líder. Corta hechizos con {s57994}.",
	specs = {
		{ nombre = "Elemental", rol = "daño a distancia", talentos = "57/14/0",
			idea = "{s8050} y {s51505} siempre que estén, y {s403} para rellenar. Tu {s30706} da poder con hechizos a la banda.",
			topes = { { "Golpe con hechizos (con {n30672})", "14 % = 368 de índice" }, { "Con Miseria o Fuego feérico mejorado", "11 % = 289 de índice" } },
			bajan = { "{s30672}: 3 %.", MISERIA, DRAENEI },
			stats = { "Golpe hasta tu tope.", "Poder con hechizos.", "Celeridad.", "Golpe crítico.", "Intelecto." },
			rotacion = {
				"{s8050} siempre activo (sin él, {n51505} no es crítico seguro).",
				"{s51505} cada vez que esté listo.",
				"{s421} cada vez que esté lista (también con un solo objetivo).",
				"{s403} para rellenar.",
			},
			aoe = { "{s421}, {s1535} y {s8190}." },
			cds = { "{s16166} con {n51505}.", "{s2894} con Ansia de sangre.", "{s51490} para maná y apartar adds." },
			glifos = { "Glifo de {n51505}.", "Glifo de {n8050}.", "Glifo de {n403}." } },
		{ nombre = "Mejora", rol = "daño cuerpo a cuerpo", talentos = "19/52/0",
			idea = "Dos armas con {s8232} y {s8024}. Con 5 cargas de {s51528}, {s403} o {s421} instantáneos.",
			topes = { { "Golpe cuerpo a cuerpo (con {n30816})", "2 % = 66 de índice" }, { "Golpe con hechizos (rayos y choques)", "446 de índice; 368 con Miseria" }, PERICIA26 },
			bajan = { "{s30816}: 6 % de golpe cuerpo a cuerpo.", MISERIA, DRAENEI },
			stats = { "Golpe hasta 368 (ayuda a los hechizos).", "Poder de ataque y agilidad.", "Pericia hasta 214.", "Celeridad.", "Golpe crítico." },
			rotacion = {
				"Con 5 cargas de {n51528}: {s403} (o {s421} con varios).",
				"{s17364} cada vez que esté listo.",
				"{s8050} siempre activo; si no, {s8042}.",
				"{s60103}.",
				"{s324} siempre activo.",
			},
			aoe = { "{s1535} y {s8190}.", "{s421} con {n51528}." },
			cds = { "{s51533} con Ansia de sangre.", "{s30823} para maná y defensa." },
			glifos = { "Glifo de {n17364}.", "Glifo de {n60103}.", "Glifo de {n51533}." } },
		{ nombre = "Restauración", rol = "sanador", talentos = "0/14/57",
			idea = "{s1064} cura a varios a la vez; {s974} en el tanque siempre.",
			stats = { "Poder con hechizos.", "Celeridad.", "Intelecto.", "Maná cada 5 s.", "Golpe crítico." },
			rotacion = {
				"{s974} en el tanque siempre.",
				"{s61295} cada vez que esté listo (activa {s51562}).",
				"{s1064} para el daño de grupo.",
				"{s8004} para curas rápidas.",
			},
			cds = { "{s16188} y luego una cura grande.", "{s55198} para críticos seguros.", "{s16190} con poco maná." },
			glifos = { "Glifo de {n1064}.", "Glifo de {n974}.", "Glifo de {n61295}." } },
	},
	foro = {
		{ "Chamán Elemental JcE (por Rexarjr)", "25078-gu%C3%ADa-cham%C3%A1n-elemental-pve-335a-por-rexarjr/", "Hezion" },
		{ "Chamán Mejora JcE", "32221-gu%C3%ADa-de-cham%C3%A1n-mejora-pve-335/", "Ernestico" },
		{ "Chamán Restauración JcE (por Teamy)", "22924-gu%C3%ADa-cham%C3%A1n-restauraci%C3%B3n-pve-335a-por-teamy/", "Hezion" },
		{ "Guía BiS de Chamán", "12686-gu%C3%ADa-bis-de-cham%C3%A1n/", "Ryuzaki" },
		{ "Tótem de tierra", "15251-gu%C3%ADa-de-t%C3%B3tem-de-tierra/" },
		{ "Tótem de fuego", "15250-gu%C3%ADa-de-t%C3%B3tem-de-fuego/" },
		{ "Tótem de agua", "15249-gu%C3%ADa-de-t%C3%B3tem-de-agua/" },
		{ "Tótem de aire", "15248-gu%C3%ADa-de-t%C3%B3tem-de-aire/" },
	},
})

-------------------------------------------------------------------------------
-- Brujo
-------------------------------------------------------------------------------
Clase({
	clase = "WARLOCK", titulo = "Brujo", icono = "Interface\\Icons\\Spell_Nature_FaerieFire",
	resumen = "Daño a distancia con demonios: Aflicción con efectos en el tiempo, Demonología con metamorfosis y Destrucción con golpes grandes.",
	intro = "Usa {s28176} siempre y recupera maná con {s1454}. Una maldición por brujo: pon {s1490} si nadie más la lleva.",
	specs = {
		{ nombre = "Aflicción", rol = "daño a distancia", talentos = "56/0/15",
			idea = "Muchos efectos a la vez y {s1120} por debajo del 25 %.",
			topes = { { "Golpe con hechizos (con {n18174})", "14 % = 368 de índice" }, { "Con Miseria o Fuego feérico mejorado", "11 % = 289 de índice" } },
			bajan = { "{s18174}: 3 %.", MISERIA, DRAENEI },
			stats = { "Golpe hasta tu tope.", "Poder con hechizos.", "Celeridad.", "Golpe crítico.", "Espíritu." },
			rotacion = {
				"{s48181} cada vez que esté lista.",
				"{s30108} siempre activa.",
				"{s172} siempre activa.",
				"{s980} (o {n1490}) siempre activa.",
				"{s686} para rellenar; por debajo del 25 %, {s1120}.",
			},
			aoe = { "{s27243} en varios." },
			cds = { "{s1454} con el maná bajo.", "{s29858} si le quitas la amenaza al tanque." },
			glifos = { "Glifo de {n48181}.", "Glifo de {n30108}.", "Glifo de {n1454}." } },
		{ nombre = "Demonología", rol = "daño a distancia", talentos = "0/56/15",
			idea = "Tu guardia vil ({s30146}) y {s47241}. Da a la banda un 10 % de poder con hechizos.",
			topes = { { "Golpe con hechizos", "17 % = 446 de índice" }, { "Con Miseria o Fuego feérico mejorado", "14 % = 368 de índice" } },
			bajan = { MISERIA, DRAENEI },
			stats = { "Golpe hasta tu tope.", "Poder con hechizos.", "Celeridad.", "Golpe crítico." },
			rotacion = {
				"{s172} y {s348} siempre activos.",
				"{s29722} con {s47245}.",
				"{s6353} con {s63156} (por debajo del 35 %).",
				"{s686} para rellenar.",
			},
			cds = { "{s47241} con Ansia de sangre; dentro, {s50589} si hay adds.", "{s47193} a tu demonio." },
			glifos = { "Glifo de {n47241}.", "Glifo de {n29722}.", "Glifo de {n172}." } },
		{ nombre = "Destrucción", rol = "daño a distancia", talentos = "0/13/58",
			idea = "Golpes grandes de fuego: {s50796} y {s17962}.",
			topes = { { "Golpe con hechizos", "17 % = 446 de índice" }, { "Con Miseria o Fuego feérico mejorado", "14 % = 368 de índice" } },
			bajan = { MISERIA, DRAENEI },
			stats = { "Golpe hasta tu tope.", "Poder con hechizos.", "Celeridad.", "Golpe crítico." },
			rotacion = {
				"{s348} siempre activo.",
				"{s17962} cada vez que esté listo (activa {s47258}).",
				"{s50796} cada vez que esté listo.",
				"{s29722} para rellenar.",
			},
			cds = { "{s1454} con el maná bajo.", "Tu diablillo ({s688}) da el mejor daño." },
			glifos = { "Glifo de {n17962}.", "Glifo de {n29722}.", "Glifo de {n688}." } },
	},
	foro = {
		{ "Compendio del Brujo Aflicción (DarkenedHue)", "21950-gu%C3%ADa-compendio-del-brujo-aflicci%C3%B3n-pve-335a-por-darkenedhue/", "Hezion" },
		{ "Brujo Demonología (Ceomerlin y Warlocomotif)", "25902-gu%C3%ADa-brujo-demonolog%C3%ADa-pve-335a-de-ceomerlin-y-warlocomotif/", "Hezion" },
		{ "Brujo Demonología JcE", "9563-guia-brujo-demonologia-pve-335a/", "Bhaal" },
		{ "Brujo aflicción JcE", "14510-guia-brujo-aflicci%C3%B3n-pve-335a/", "SebastianMarin" },
		{ "Guía BiS de Brujo", "13052-gu%C3%ADa-bis-de-brujo/", "Ryuzaki" },
		{ "Invocar manáfago, súcubo, abisario e Inferno", "15208-gu%C3%ADa-de-invocar-man%C3%A1fago/" },
	},
})

-------------------------------------------------------------------------------
-- Guerrero
-------------------------------------------------------------------------------
Clase({
	clase = "WARRIOR", titulo = "Guerrero", icono = "Interface\\Icons\\INV_Sword_27",
	resumen = "Furia con dos armas de dos manos, Armas con una sola y Protección como tanque. Todo gira en torno a la ira.",
	intro = "Un guerrero de la banda pone {s6673} o {s469} (la que falte) y otro mantiene {s7386} si no hay pícaro con {n8647}. Corta con {s6552} o {s72}.",
	specs = {
		{ nombre = "Furia", rol = "daño cuerpo a cuerpo", talentos = "18/53/0",
			idea = "Con {s46917} llevas dos armas de dos manos. {s23881} y {s1680} cada vez que estén.",
			topes = { { "Golpe (con {n29590})", "5 % = 164 de índice" }, PERICIA26, PENETRACION },
			bajan = { "{s29590}: 3 %.", DRAENEI },
			stats = { "Golpe hasta 164.", "Pericia hasta 214.", "Penetración de armadura (hasta 1400 en equipo alto).", "Golpe crítico.", "Fuerza." },
			rotacion = {
				"{s23881} cada vez que esté lista.",
				"{s1680} cada vez que esté listo.",
				"{s1464} solo cuando salte {s46913} (instantáneo).",
				"{s5308} por debajo del 20 %.",
				"{s78} (o {s845} con varios) con ira de sobra.",
			},
			cds = { "{s12292} y {s1719} con Ansia de sangre.", "{s18499} y {s2687} para ganar ira.", "{s64382} en los jefes con escudos." },
			glifos = { "Glifo de {n1680}.", "Glifo de {n78}.", "Glifo de {n23881}." } },
		{ nombre = "Armas", rol = "daño cuerpo a cuerpo", talentos = "51/18/2",
			idea = "{s12294} y {s7384} con {s56636}. Da a la banda más daño de sangrado.",
			topes = { GOLPE8, { "Pericia (con {n20504})", "18 = 148 de índice" }, PENETRACION },
			bajan = { "{s20504}: 2 % menos de esquivar (8 de pericia).", DRAENEI },
			stats = { "Penetración de armadura (lo mejor, hasta 1400).", "Golpe hasta 263.", "Pericia hasta 148.", "Golpe crítico.", "Fuerza." },
			rotacion = {
				"{s772} siempre activo.",
				"{s7384} cuando salte {n56636}.",
				"{s12294} cada vez que esté listo.",
				"{s5308} con {s29723} o por debajo del 20 %.",
				"{s1464} para rellenar.",
			},
			aoe = { "{s12328} y {s46924}.", "{s845}." },
			cds = { "{s46924} con Ansia de sangre si no tienes que moverte.", "{s1719} y {s2687}." },
			glifos = { "Glifo de {n772}.", "Glifo de {n12294}.", "Glifo de {n7384}." } },
		{ nombre = "Protección", rol = "tanque", talentos = "15/5/51",
			idea = "El tanque con más reutilizaciones defensivas. Pon {s50720} en el que más daño hace.",
			topes = { DEFENSA, { "Golpe (amenaza)", "263 de índice" }, { "Pericia (con {n29140})", "20 = 164 de índice" } },
			bajan = { "{s29140}: 6 de pericia.", DRAENEI },
			stats = { "Defensa hasta 689.", "Aguante.", "Armadura.", "Valor de bloqueo, esquivar y parar.", "Golpe y pericia para la amenaza." },
			rotacion = {
				"{s23922} cada vez que esté listo.",
				"{s6572} cada vez que salte.",
				"{s20243} para rellenar (también aplica {n7386}).",
				"{s46968} y {s12809} cada vez que estén.",
				"{s78} o {s845} con ira de sobra.",
			},
			aoe = { "{s6343}, {s46968} y {s845}." },
			cds = { "{s871} y {s12975} para los golpes fuertes.", "{s2565} para bloquear.", "{s23920} contra hechizos.", "{s355} para provocar." },
			glifos = { "Glifo de {n20243}.", "Glifo de {n6572}.", "Glifo de {n871}." } },
	},
	foro = {
		{ "Guerrero Furia: manual de supervivencia en banda", "27122-gu%C3%ADa-guerrero-furia-335a-manual-de-supervivencia-en-raid-del-guerrero/", "Zhiker" },
		{ "Guerrero Armas JcE", "32397-gu%C3%ADa-guerrero-armas-pve-335/", "Wakaba" },
		{ "Guerrero Protección JcE (por Jendah)", "21803-gu%C3%ADa-guerrero-protecci%C3%B3n-pve-335a-por-jendah/", "Hezion" },
		{ "Guía BiS de Guerrero", "12691-gu%C3%ADa-bis-de-guerrero/", "Ryuzaki" },
		{ "Guerrero Furia", "9564-gu%C3%ADa-del-guerrero-furia-335a/", "Solcito" },
	},
})
