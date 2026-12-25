--[[ Builds alternativas: especializaciones poco comunes o híbridas, aparte de las guías de clase.
     Cada una dice de dónde sale y cuándo conviene (y cuándo no). Habilidades por número: {s123} / {n123}. ]]
local _, ns = ...
local G = ns.G
local FORO = "https://foro.ultimowow.com/topic/"

local function Build(def)
	local bl = {}
	if def.aviso then bl[#bl + 1] = { "aviso", def.aviso } end
	bl[#bl + 1] = { "p", def.intro }
	if def.reparto then bl[#bl + 1] = { "p", "Reparto de talentos: " .. def.reparto } end
	for _, s in ipairs(def.secciones) do
		bl[#bl + 1] = { "t", s[1] }
		for i = 2, #s do bl[#bl + 1] = s[i] end
	end
	if def.enlaces then
		bl[#bl + 1] = { "t", "De dónde sale" }
		for _, e in ipairs(def.enlaces) do bl[#bl + 1] = { "url", e[1], e[2] } end
	end
	G:Guia({ id = "build-" .. def.id, cat = "clase", sub = "Builds alternativas", clase = def.clase, titulo = def.titulo,
		icono = def.icono, resumen = def.resumen, fuentes = def.fuentes, bloques = bl })
end

-------------------------------------------------------------------------------
-- Caballero de la Muerte Sangre DPS
-------------------------------------------------------------------------------
Build({
	id = "dk-sangre-dps", clase = "DEATHKNIGHT", titulo = "Caballero de la Muerte Sangre DPS",
	icono = "Interface\\Icons\\Spell_Deathknight_BloodPresence",
	resumen = "El cuerpo a cuerpo «del que pocos hablan»: Sangre para hacer daño a base de {n55050} y {n49028}. Pide mucho equipo y mucha penetración de armadura.",
	fuentes = { { "Kraes", FORO .. "19420-el-melee-definitivo-del-que-pocos-hablan-gu%C3%ADa-dk-sangre-dps-pve/" } },
	aviso = "No es para empezar: según la guía del foro hace falta un equipo de unos 6600 de GearScore para superar a un Escarcha o un Profano. Con menos equipo, juega Escarcha o Profano.",
	intro = "Tu daño sale de {s55050} en cadena: con {s49467} las runas de Escarcha y Profanas se vuelven runas de muerte, y puedes encadenar cuatro {n55050} seguidos. {s49028} copia tus golpes durante unos segundos, y {s49023} hace que tus críticos peguen mucho más. Por eso vive del crítico y de la penetración de armadura.",
	secciones = {
		{ "Talentos clave",
			{ "l", {
				"{s49467}: el más importante. Sin él no hay build.",
				"{s49023}: más daño de tus críticos.",
				"{s49028} y {s49016}: tus dos reutilizaciones de daño.",
				"{s49219}, {s49004}, {s53137}, {s48988} y {s49018}: daño, poder rúnico y Espirales de la muerte gratis.",
				"{s61154}: 10 % de penetración de armadura mientras tengas más del 75 % de vida.",
				"{s50365} se puede cambiar por {s55233} si la banda va justa de sanación.",
				"Como rama secundaria, muchos jugadores del foro usan Profano en lugar de Escarcha.",
			} },
		},
		{ "Tus números",
			{ "tabla", {
				{ "Golpe", "8 % = 263 de índice (más si quieres que no fallen {n45477} y las enfermedades: 17 % con hechizos)" },
				{ "Pericia", "26 = 214 de índice" },
				{ "Penetración de armadura", "89-90 % desde el equipo, unos 1250 de índice: el 10 % que falta lo pone {n61154}" },
				{ "Crítico (con beneficios de banda)", "35 % como mínimo; 40 % es lo recomendado" },
				{ "Celeridad", "sin tope; poco valor" },
			} },
			{ "p", "Equipo: la guía recomienda una mezcla de Fuerza y Agilidad (2-3 piezas de Agilidad) por el crítico. Profesiones: Joyería, Sastrería o Herrería." },
		},
		{ "Apertura",
			{ "l", {
				"10 s antes: {s48265} y {s42650}. 6 s antes: {s48266}. 1 s antes: {s57330} y poción de velocidad.",
				"{s45477}, {s45462}, abalorios de uso y {s49016}.",
				"{s49998}, {s55050} ×2, {s46584} y {s49028}.",
				"{s47568}, {n49998}, {n55050} ×2, {s45529} y {n55050} ×4.",
				"{s50842} para refrescar las enfermedades y {s47541} para gastar el poder rúnico.",
			} },
		},
		{ "Rotación (por prioridad)",
			{ "l", {
				"Mantén {n45477} y {n45462}; renuévalas con {n50842} en lugar de volver a ponerlas.",
				"{n49998} con cada par de runa de Escarcha y Profana.",
				"{n55050} con las runas de Sangre y de muerte: es tu relleno.",
				"{n47541} cuando tengas poder rúnico de sobra (o gratis con {n49018}).",
				"{n49028} y {n49016} cada vez que estén listos, a la vez si puedes.",
				"{n45529} y {n47568} para tener más runas en las ventanas de daño.",
			} },
		},
		{ "Varios objetivos",
			{ "l", {
				"Con 5 enemigos o más, {s48721} en lugar de {n55050}.",
				"{n50842} para extender las enfermedades a todos.",
			} },
		},
		{ "Glifos",
			{ "tabla", {
				{ "Mayores", "{n49998}, {n49028} y Enfermedad" },
				{ "Menores", "{n45529} y {n57330}" },
			} },
			{ "p", "El glifo de {n55050} no compensa contra jefes." },
		},
		{ "Consumibles",
			{ "l", { "Frasco de ira sin fin.", "Poción de velocidad en la apertura y cuando tengas {n49016}." } },
		},
	},
	enlaces = {
		{ "Guía del foro de UltimoWoW (Kraes)", FORO .. "19420-el-melee-definitivo-del-que-pocos-hablan-gu%C3%ADa-dk-sangre-dps-pve/" },
		{ "Guía en inglés (wowtbc.gg)", "https://wowtbc.gg/wotlk/class-guides/blood-dps-death-knight/" },
	},
})

-------------------------------------------------------------------------------
-- Chamán Mejora de hechizos (Spellhance)
-------------------------------------------------------------------------------
Build({
	id = "chaman-spellhance", clase = "SHAMAN", titulo = "Chamán Mejora de hechizos (Spellhance)",
	icono = "Interface\\Icons\\Spell_Shaman_MaelstromWeapon",
	resumen = "Mejora que hace gran parte de su daño con {n403} y {n421} gracias a {n51528}. Mismos talentos que Mejora, cambian el equipo y la forma de jugar.",
	reparto = "19/52/0 (Elemental 19, Mejora 52).",
	intro = "Es la versión «de hechizos» de Mejora: cada golpe puede dar una carga de {s51528}, y con 5 cargas lanzas {n403} o {n421} al instante. Como gran parte de tu daño son hechizos, el golpe con hechizos y el poder de ataque (que con {s30814} se convierte en poder con hechizos) valen más que en un Mejora normal.",
	secciones = {
		{ "Talentos clave",
			{ "l", {
				"Elemental (19): Conmoción, Llamada de llamas, Devastación elemental, {s16164} y Furia elemental.",
				"Mejora (52): Embate (Flurry), {s30802}, Especialización en doble empuñadura, {s17364}, {s51527}, {s60103}, {s30814}, {s30823}, {s51528} y {s51533}.",
			} },
		},
		{ "Tus números",
			{ "tabla", {
				{ "Golpe con hechizos", "17 % = 446 de índice (368 con Infortunio o Fuego feérico mejorado en el jefe)" },
				{ "Golpe cuerpo a cuerpo", "con Especialización en doble empuñadura (6 %): 2 % = 66; con el golpe de hechizos ya lo tienes" },
				{ "Pericia", "26 = 214 de índice" },
				{ "Celeridad", "sin tope: 25,2 de índice por cada 1 %; más golpes = más cargas de {n51528}" },
			} },
		},
		{ "Rotación (por prioridad)",
			{ "l", {
				"{n51528} con 5 cargas: {s403} (o {s421} con varios enemigos).",
				"{s17364}.",
				"{s8050} si no está en el objetivo; si está, Choque de tierra.",
				"{s60103}.",
				"Mantén {s8190} o {s2894} y {s1535} con varios enemigos.",
				"{s51533} y {s30823} en las ventanas de daño; {n30823} también te devuelve maná.",
			} },
		},
		{ "Glifos",
			{ "tabla", {
				{ "Mayores", "{n8232}, {n8050} y {n60103}" },
				{ "Menores", "Vida renovada, Caminar sobre el agua y Respiración acuática" },
			} },
		},
		{ "Cuándo conviene",
			{ "l", {
				"Cuando tienes equipo con mucho golpe con hechizos o hay Infortunio en la banda.",
				"En peleas con muchos enemigos juntos, por {n421} y {n1535}.",
				"Con poco equipo, juega Mejora normal (guía de Chamán): da más daño seguro.",
			} },
		},
	},
	enlaces = { { "Talentos en realnibba (en inglés)", "https://realnibba.online/talents/shaman-spellhance/" } },
})

-------------------------------------------------------------------------------
-- Chamán Restauración con Mejora (híbrido sanador)
-------------------------------------------------------------------------------
Build({
	id = "chaman-resto-mejora", clase = "SHAMAN", titulo = "Chamán sanador híbrido (Restauración con Mejora)",
	icono = "Interface\\Icons\\Spell_Nature_MagicImmunity",
	resumen = "Sanador con puntos en Mejora: más aguante y movilidad. Bueno en mazmorras, en JcJ y para quien sana solo a un grupo; en banda, mejor el sanador normal.",
	reparto = "0/19/52 (Mejora 19, Restauración 52). El sanador de banda normal es 0/13/58.",
	aviso = "Este híbrido es el que más se usa en arenas y mazmorras. Para sanar en banda (ICC), quédate con el reparto 0/13/58 de la guía de Chamán: los puntos de Restauración que pierdes aquí son sanación de banda.",
	intro = "Sigues siendo un sanador de Restauración: {s974} en el tanque, {s61295} cada vez que esté listo, {s51562} para acelerar tus Olas y {s1064} para el grupo. Los 19 puntos de Mejora te dan aguante y movilidad a cambio de algo de sanación en banda.",
	secciones = {
		{ "Talentos clave de Restauración",
			{ "l", {
				"{s974} (con su versión mejorada), {s61295}, {s51562}, Despertar ancestral, {s16188} y {s16190}.",
				"{s51730} en tu arma.",
			} },
		},
		{ "Tus números",
			{ "tabla", {
				{ "Golpe", "no hace falta" },
				{ "Celeridad", "hasta 1 s de tiempo global con beneficios; luego poder con hechizos" },
				{ "Maná cada 5 s", "lo que traiga tu equipo (con {s57960})" },
			} },
		},
		{ "Cómo sanar",
			{ "l", {
				"{n61295} en quien recibe daño; el siguiente {n331} o {n8004} sale más rápido con {n51562}.",
				"{n1064} cuando varios del grupo tienen daño.",
				"{n16188} + {n331} para salvar a alguien.",
				"{n16190} con poco maná, y {s58774} siempre puesto.",
			} },
		},
	},
	enlaces = { { "Builds populares de Chamán (wowcalc, en inglés)", "https://wowcalc.net/en/wotlk/talents/most-popular/shaman" } },
})

-------------------------------------------------------------------------------
-- Guerrero tanque UA (Asalto inexorable)
-------------------------------------------------------------------------------
local VIDEO_UA = "https://www.youtube.com/watch?v=7AwLC7G-t7s"
Build({
	id = "guerrero-ua", clase = "WARRIOR", titulo = "Guerrero tanque UA (Asalto inexorable)",
	icono = "Interface\\Icons\\Ability_Warrior_Revenge",
	resumen = "«La build prohibida»: tanque con talentos de Armas hasta {n46859}. Mucha más amenaza y daño a base de {n6572} y {n78}, a cambio de algo de defensa y de control.",
	fuentes = { { "La Taberna del Enano", VIDEO_UA } },
	aviso = "Funciona mejor como segundo tanque, o con un paladín o caballero de la Muerte al lado que cargue con los grupos grandes. Pierdes {n47294}, que pesa mucho al final de la expansión.",
	intro = "Es un guerrero Protección que baja por Armas hasta {s46859}: ese talento quita 2 s a la reutilización de {n6572} y {n7384} y les sube el daño un 20 %. Tu habilidad principal pasa a ser {s6572} (casi cada tiempo global), con {s78} para gastar la ira que sobra. Además llevas {s12294} y {s46854}, así que la banda ya no necesita a un guerrero Armas para esos dos efectos.",
	reparto = "unos 35 puntos en Armas (lo que pide {n46859}) y el resto en Protección. El vídeo enseña los talentos en pantalla pero no dice el reparto exacto en voz.",
	secciones = {
		{ "Qué ganas y qué pierdes",
			{ "tabla", {
				{ "Ganas", "{n46859}, {n12294} con {n46854}, {n12328}, {s12700} (crítico con hachas) y {s46865} (Fuerza, aguante y 4 de pericia)" },
				{ "Mantienes", "{s12298}, {s12297}, {s29593}, {s12797}, {s29598} y {s12311}" },
				{ "Pierdes", "{n47294}, {n20243}, {n57499} (cargar e interceptar en actitud defensiva), {n46951}, {n50720}, {n46968} y el daño reflejado de Escudo de daño" },
				{ "Cambia", "{n6343} mejorado se va: para varios enemigos usas {n12328} con {n845}" },
			} },
		},
		{ "Tus números",
			{ "tabla", {
				{ "Defensa", "540 = 689 de índice (igual que cualquier tanque)" },
				{ "Golpe", "8 % = 263 de índice" },
				{ "Pericia contra esquivas", "con {n46865} (4 de pericia): 22 = 181 de índice" },
				{ "Pericia contra paradas", "con {n46865}: 52 = 427 de índice" },
				{ "Gemas", "aguante, y pericia hasta el tope; un poco de defensa si te falta" },
			} },
			{ "p", "Con {n46865} el tope de paradas queda en 52 de pericia y no en 56: de ahí sale el «52» que se oye para este guerrero." },
		},
		{ "Rotación (por prioridad)",
			{ "l", {
				"{s6572} cada vez que esté lista: es tu amenaza y tu daño.",
				"{s78} con la ira que sobre ({s845} con varios enemigos).",
				"{s12294} para mantener {n46854} (más daño de sangrado para la banda) y reducir la sanación del objetivo.",
				"{s7386} y {s1160} en el jefe si nadie los pone; {s6343} para bajarle la velocidad de ataque.",
				"{s23922}: pocas veces (en el vídeo, unas 3 por combate), sobre todo para el glifo de bloqueo.",
				"Varios enemigos: {s12328} + {n845} y {n6343}.",
			} },
		},
		{ "Defensivos",
			{ "l", {
				"{s871} y {s12975}, más el bonus de 4 piezas del conjunto de T10, para encadenar defensivos tú solo.",
				"Con equipo de Naxxramas se pueden quitar los puntos que acortan {n871}; en ICC vuelven a hacer falta.",
				"{s2565} contra golpes grandes.",
			} },
		},
		{ "Glifos",
			{ "tabla", {
				{ "Los que prefiere el vídeo", "{n845}, {n12328} y {n6572}" },
				{ "Los que se suelen ver", "{n2565}, {n6572} y {n12975}" },
			} },
			{ "p", "Según el vídeo, los de {n871} y {n12975} rinden poco porque solo los usarás una vez por combate." },
		},
		{ "Lo que dicen los registros",
			{ "p", "En el vídeo, un guerrero UA tanquea Remendejo junto a un DK Sangre y un paladín Protección, y hace unos 1000 DPS más que un guerrero Protección normal (más de 5000 en los mejores registros, unos 4000 de media)." },
		},
	},
	enlaces = { { "Vídeo: «La build prohibida: Warrior UA» (La Taberna del Enano)", VIDEO_UA } },
})

-------------------------------------------------------------------------------
-- Guerrero «Fiery» (Arma ígnea + Heridas profundas)
-------------------------------------------------------------------------------
local VIDEO_FIERY = "https://www.youtube.com/watch?v=CjhTtu5kNEQ"
Build({
	id = "guerrero-fiery", clase = "WARRIOR", titulo = "Guerrero «Fiery» (Arma ígnea y Heridas profundas)",
	icono = "Interface\\Icons\\Spell_Fire_Immolation",
	resumen = "No es un reparto de talentos, es un truco de encantamiento: {n13898} en vez de {n59621}, para que sus críticos activen {n12834}. En WotLK Classic se arregló: compruébalo en tu servidor antes de gastar oro.",
	fuentes = { { "La Taberna del Enano", VIDEO_FIERY } },
	aviso = "En WotLK Classic lo arreglaron el mismo día en que salió el vídeo: los críticos de fuego del arma dejaron de activar {n12834}. En UltimoWoW (3.3.5) no se sabe hasta probarlo: haz la prueba de abajo antes de encantar tus armas buenas.",
	intro = "{s12834} hace sangrar al objetivo cada vez que haces un crítico: el sangrado es un 48 % del daño medio de tu arma (con 3/3) y escala con el equipo, los abalorios y la penetración de armadura. La idea del «Fiery» es poner {s13898} (un encantamiento antiguo que añade daño de fuego a tus golpes): cada golpe de fuego es una tirada más de crítico, así que {n12834} saltaría casi siempre. Con un Furia de dos armas de dos manos salen aún más golpes.",
	secciones = {
		{ "Lo que prometía",
			{ "l", {
				"En el simulador que enseña el vídeo, un Furia con todo el equipo de ICC hacía unos 7400 DPS con {n59621} en las dos armas, y unos 50 DPS más con {n13898}.",
				"{n13898} es mucho más barato: unas 100-300 piezas de oro, y los materiales (4 Fragmentos radiantes pequeños y 1 Esencia de fuego) son fáciles de conseguir. Dos {n59621} cuestan unas 2000 de oro cada uno.",
				"La misma idea se probó con Aceite de inmolación y con la poción de Gorro de llamas.",
			} },
		},
		{ "Cómo comprobar si funciona en tu servidor",
			{ "l", {
				"Pon {n13898} en un arma barata y pega a un muñeco de entrenamiento.",
				"Fíjate en el registro de combate: cuando el fuego del arma sale crítico SIN que tu golpe blanco sea crítico, ¿se reinicia el sangrado de {n12834}?",
				"Si se reinicia, el truco funciona en tu servidor. Si solo se reinicia con tus golpes blancos o tus habilidades, no funciona: quédate con {n59621}.",
			} },
		},
		{ "Lo que sí sigue valiendo",
			{ "l", {
				"{n12834} es el talento que más escala con el equipo: más daño de arma, abalorios y {n12292} hacen sangrados más fuertes.",
				"La penetración de armadura también sube ese sangrado: es la base del daño del guerrero en ICC.",
				"Cada crítico nuevo sustituye al sangrado que ya había (no se acumulan): lo que cuenta es cuántos críticos haces.",
			} },
		},
	},
	enlaces = { { "Vídeo: «¿El Fiery Warrior es una realidad?» (La Taberna del Enano)", VIDEO_FIERY } },
})
