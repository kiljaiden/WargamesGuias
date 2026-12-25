--[[ Guías útiles: equitación, cambios de especialización de profesiones y trucos. ]]
local _, ns = ...
local G = ns.G
local FORO = "https://foro.ultimowow.com/topic/"

G:Guia({
	id = "util-equitacion", cat = "util", sub = "Profesiones", prof = "equitacion", orden = 1,
	titulo = "Equitación: niveles, precios e instructores", icono = "Interface\\Icons\\Ability_Mount_RidingHorse",
	resumen = "Cuándo puedes aprender cada nivel de equitación, cuánto cuesta con cada reputación y dónde se aprende.",
	fuentes = { { "Ryuzaki, BrankHassan y AmitSna", FORO .. "18318-gu%C3%ADa-de-equitaci%C3%B3n-335a/" } },
	bloques = {
		{ "t", "Niveles" },
		{ "l", {
			"75 · Aprendiz (nivel 20): monturas de tierra normales (+60 %). 4 de oro.",
			"150 · Oficial (nivel 40): monturas de tierra épicas (+100 %). 50 de oro.",
			"225 · Experto (nivel 60): monturas voladoras (+150 %). 250 de oro.",
			"300 · Artesano (nivel 77): voladoras épicas (+280 %). 5000 de oro.",
			"Vuelo en clima frío (nivel 77): volar en Rasganorte. 1000 de oro, sin descuento. Desde nivel 68 si un personaje de nivel 80 de tu cuenta te manda el Manual de vuelo en clima frío.",
		} },
		{ "t", "Descuentos por reputación" },
		{ "p", "Amistoso 5 %, Honorable 10 %, Venerado 15 %, Exaltado 20 %. Aprendiz y Oficial: con la reputación de la raza del instructor. Experto: Bastión del Honor (Alianza) o Thrallmar (Horda), con Ventormenta u Orgrimmar. Artesano: también con Expedición de Denuedo u Ofensiva Grito de Guerra. Dalaran no hace descuento." },
		{ "t", "Clases con montura propia" },
		{ "l", {
			"Paladín y brujo: su montura de clase les enseña Aprendiz a nivel 20.",
			"Druida: la Forma de vuelo presto incluye el vuelo épico si ya tiene Oficial.",
			"Caballero de la Muerte: empieza con Oficial.",
		} },
		{ "t", "Dónde aprender" },
		{ "l", {
			"Aprendiz y Oficial: el instructor de equitación de tu raza (te llega una carta a nivel 20 y 40 que lo marca en el mapa).",
			"Todo (también volar): Península del Fuego Infernal, Valle Sombraluna y Tundra Boreal, cada facción el suyo.",
			"Vuelo en clima frío: Dalaran y los instructores de Rasganorte.",
			"Monturas voladoras: 50 de oro las normales y 100 las épicas (con descuento por reputación), en esas mismas zonas y en Dalaran.",
		} },
		{ "t", "Más velocidad" },
		{ "p", "Aura del cruzado (paladín), talentos de paladín y caballero de la muerte, Espuelas de mitril, Encantar guantes: equitación y Encantar botas: velocidad menor. Normalmente no se suman entre sí." },
	},
})

G:Guia({
	id = "util-alquimia-espec", cat = "util", sub = "Profesiones", orden = 10,
	titulo = "Alquimia: cambio de especialización", icono = "Interface\\Icons\\Trade_Alchemy",
	resumen = "Cómo pasar de maestro en pociones, elixires o transmutación a otra especialización.",
	fuentes = { { "Bhaal", FORO .. "10469-alqu%C3%ADmia-cambio-de-especializaci%C3%B3n-335a/" } },
	bloques = {
		{ "l", {
			"Primero tienes que haber hecho la cadena de misiones de alguna especialización (misiones 10905 pociones, 10906 elixires y 10907 transmutación). Empiezan con el Alquimista Gribble (Alianza) o el Boticario Antonivich (Horda), en la Península del Fuego Infernal.",
			"Para quitar tu especialización habla con su maestro y paga 150 de oro: elixires con Lorokeem (Shattrath), pociones con Lauranna Thar'well y transmutación con Zarevhi.",
			"Luego aprende la nueva con su maestro.",
		} },
		{ "aviso", "Algún jugador dice que la opción de pagar no le salió tras la cadena de transmutación: si te pasa, avisa a un MJ." },
	},
})

G:Guia({
	id = "util-ingenieria-espec", cat = "util", sub = "Profesiones", orden = 11,
	titulo = "Ingeniería: cambio de especialización", icono = "Interface\\Icons\\Trade_Engineering",
	resumen = "Cómo pasar de ingeniero gnómico a goblin o al revés.",
	fuentes = { { "Bhaal", FORO .. "10378-ingenier%C3%ADa-cambio-de-especializaci%C3%B3n-335a/" } },
	bloques = {
		{ "l", {
			"Tienes que haber terminado la cadena de tu especialización (gnómica o goblin).",
			"Ve a Puerto Bonvapor, en Tanaris. En una casa, en el piso de arriba, hay un libro sobre una mesa («Adivinar el futuro para torpes»).",
			"La primera vez te deja quitar tu especialización pagando una tarifa. Vuelve a usarlo para aprender la otra.",
		} },
		{ "aviso", "Algún jugador no encontró el libro tras abandonar la cadena, y otro dice que Nixx Muellepiñón no le enseñó recetas goblin tras el cambio." },
	},
})

G:Guia({
	id = "util-forjador-armaduras", cat = "util", sub = "Profesiones", orden = 12,
	titulo = "Herrería: forjador de armaduras", icono = "Interface\\Icons\\INV_Chest_Plate16",
	resumen = "La cadena para ser forjador de armaduras (herrería 215, nivel 45). El cuello de botella son las barras de mitril.",
	fuentes = { { "Lyonn", FORO .. "15981-gu%C3%ADa-de-profesi%C3%B3n-herrer%C3%ADa-forjador-de-armaduras/" } },
	bloques = {
		{ "p", "Empieza en Forjaz (Alianza, misión 5283, en 50;42) u Orgrimmar (Horda, misión 5301, en 79;24). Te piden estas piezas, que aprendes en la cadena:" },
		{ "obj", { 7937, 7937, 7937, 7937, 7936, 7936, 7935 }, "Lo que entregas al final" },
		{ "t", "La cadena" },
		{ "l", {
			"Alianza: misión 2758 en Ventormenta (63;36): seis Brazales de escamas doradas (cada uno 5 barras de acero y 2 piedras de pulir pesadas).",
			"Horda: misión 2756 en Orgrimmar (80;23).",
			"Las dos facciones siguen en Bahía del Botín (29;75, misión 2760) y junto a la entrada de Zul'Gurub (50;20).",
			"Tres misiones de entrega de barras de mitril (2762, 2763 y 2761), y luego 2764 te manda a Gadgetzan (Tanaris).",
			"En Gadgetzan, las misiones 2771, 2772 y 2773 te enseñan una pieza cada una.",
			"Entrega las piezas en la misión del principio y eres forjador de armaduras.",
		} },
		{ "t", "Materiales" },
		{ "obj", { 3860, 6037, 3859, 3575, 3486, 7966, 3864, 7909, 4304, 4338, 7077 }, "Mitril, veraplata, acero, hierro, piedras de pulir, citrino, aguamarina, cuero grueso, tejido mágico y núcleo de fuego" },
		{ "p", "El núcleo de fuego (7077) cae de los elementales de fuego, por ejemplo en el volcán del Cráter de Un'Goro (alrededor del 5 %). El tejido mágico, de humanoides de nivel 38-52 (Zul'Farrak va bien)." },
	},
})

G:Guia({
	id = "util-nucleo-tierra", cat = "util", sub = "Profesiones", orden = 20,
	titulo = "Dónde sacar núcleos de tierra", icono = "Interface\\Icons\\INV_Stone_05",
	resumen = "Elementales de tierra que dejan núcleos de tierra sin entrar al Núcleo de Magma.",
	fuentes = { { "Elyoneth", FORO .. "31925-n%C3%BAcleo-de-tierra/" } },
	bloques = {
		{ "obj", { 7075, 7076 }, "Núcleo y esencia de tierra" },
		{ "l", {
			"Elementales obsidianos (nivel 55-57) y Estruendores del desierto (nivel 58).",
			"Con un personaje de 80 puedes entrar al Núcleo de Magma tras la misión «El legado de los Hierro Negro»; la Llave Sombratiniebla abre las puertas de Profundidades de Roca Negra.",
			"Tarda: en unas horas salió 1 núcleo y 5 esencias. En la subasta llega a pagarse caro.",
		} },
	},
})

G:Guia({
	id = "util-dos-profesiones", cat = "util", sub = "Profesiones", orden = 21,
	titulo = "Subir dos profesiones de fabricación a la vez", icono = "Interface\\Icons\\INV_Misc_Map_01",
	resumen = "El truco de tener un personaje recolector que surte al principal.",
	fuentes = { { "Arthas105", FORO .. "22519-manera-facil-subir-dos-profesiones-disparejas-q-necesitan-miner%C3%ADa-y-herborister%C3%ADa/" } },
	bloques = {
		{ "l", {
			"Tu personaje principal lleva dos profesiones de fabricación (por ejemplo Joyería y Herrería).",
			"Un segundo personaje lleva Minería y Herboristería y le manda todo por correo.",
			"Apunta los sitios de las vetas y hierbas en un addon de mapa; así cualquiera de tus personajes las encuentra.",
			"Un caballero de la muerte es muy cómodo para esto porque empieza a nivel 55.",
		} },
	},
})

G:Guia({
	id = "util-rangos", cat = "util", sub = "Profesiones", orden = 0,
	titulo = "Rangos de las profesiones", icono = "Interface\\Icons\\INV_Misc_Book_09",
	resumen = "Qué rango aprender, a qué nivel de personaje y cuánto cuesta.",
	bloques = {
		{ "rangos" },
		{ "p", "Puedes tener dos profesiones principales (alquimia, herrería, encantamiento, ingeniería, inscripción, joyería, peletería, sastrería, minería, herboristería y desuello) y todas las secundarias (cocina, pesca y primeros auxilios)." },
		{ "p", "Maestro se aprende en Terrallende o Rasganorte y Gran maestro solo en Rasganorte o Dalaran." },
		{ "t", "Colores de las recetas" },
		{ "l", {
			"Naranja: siempre sube un punto.",
			"Amarilla: sube casi siempre.",
			"Verde: sube a veces.",
			"Gris: ya no sube.",
		} },
	},
})

G:Guia({
	id = "util-armas", cat = "util", sub = "Clases", orden = 1,
	titulo = "Habilidades e instructores de armas", icono = "Interface\\Icons\\INV_Sword_04",
	resumen = "Los 11 maestros de armas: dónde están (con coordenadas), qué armas enseña cada uno y qué armas puede usar tu clase.",
	fuentes = { { "Ryuzaki", FORO .. "17953-gu%C3%ADa-de-habilidades-e-instructores-de-armas/" } },
	bloques = {
		{ "aviso", "Cada arma se aprende UNA vez en un maestro de armas (10 de plata). Luego la habilidad sube usándola, hasta 5 puntos por nivel de personaje (400 a nivel 80). Sube la que vayas a usar antes de una banda: con la habilidad baja fallas mucho más." },
		{ "t", "Alianza" },
		{ "st", "Woo Ping · Ventormenta, Distrito de los Enanos (63,9, 69,1)" },
		{ "p", "{s200}, {s201}, {s202}, {s227}, {s1180}, {s5011}." },
		{ "st", "Buliwyf Petramano · Forjaz, Barrio Militar (61,2, 89,5)" },
		{ "p", "{s196}, {s197}, {s198}, {s199}, {s266}, {s15590}." },
		{ "st", "Bixi Tambaleapié · Forjaz, Barrio Militar (62,2, 89,6)" },
		{ "p", "{s1180}, {s2567}, {s5011}." },
		{ "st", "Ilyenia Fuegolunar · Darnassus, Terraza del Guerrero (57,6, 46,7)" },
		{ "p", "{s227}, {s264}, {s1180}, {s2567}, {s15590}." },
		{ "st", "Handiir · El Exodar, Sala de los Vindicadores (53,4, 85,8)" },
		{ "p", "{s198}, {s199}, {s201}, {s202}, {s1180}, {s5011}." },
		{ "t", "Horda" },
		{ "st", "Hanashi · Orgrimmar, Valle del Honor (81,5, 19,6)" },
		{ "p", "{s196}, {s197}, {s227}, {s264}, {s2567}." },
		{ "st", "Sayoc · Orgrimmar, Valle del Honor (81,7, 19,6)" },
		{ "p", "{s196}, {s197}, {s264}, {s1180}, {s2567}, {s15590}." },
		{ "st", "Ansekhwa · Cima del Trueno, bajo la Cima de los Cazadores (40,9, 62,7)" },
		{ "p", "{s198}, {s199}, {s227}, {s266}." },
		{ "st", "Archibald · Entrañas, Barrio de la Guerra (57,3, 32,8)" },
		{ "p", "{s200}, {s201}, {s202}, {s1180}, {s5011}." },
		{ "st", "Ileda · Lunargenta, Paseo del Errante (91,2, 38,8)" },
		{ "p", "{s200}, {s201}, {s202}, {s264}, {s1180}, {s2567}." },
		{ "st", "Duelista Larenis · Bosque Canción Eterna, Aguja de Paso del Halcón (48,3, 46,0)" },
		{ "p", "{s200}, {s201}, {s202}, {s264}, {s1180}, {s2567}." },
		{ "t", "¿Dónde aprendo cada arma?" },
		{ "tabla", {
			{ "{s196} y {s197}", "Forjaz (Buliwyf) · Orgrimmar (Hanashi, Sayoc)" },
			{ "{s198} y {s199}", "Forjaz (Buliwyf) · El Exodar · Cima del Trueno" },
			{ "{s201} y {s202}", "Ventormenta · El Exodar · Entrañas · Lunargenta" },
			{ "{s200}", "Ventormenta · Entrañas · Lunargenta" },
			{ "{s227}", "Ventormenta · Darnassus · Orgrimmar (Hanashi) · Cima del Trueno" },
			{ "{s1180}", "Todas menos Cima del Trueno y Hanashi" },
			{ "{s15590}", "Forjaz (Buliwyf) · Darnassus · Orgrimmar (Sayoc)" },
			{ "{s264}", "Darnassus · Orgrimmar · Lunargenta" },
			{ "{s5011}", "Ventormenta · Forjaz (Bixi) · El Exodar · Entrañas" },
			{ "{s266}", "Forjaz (Buliwyf) · Cima del Trueno" },
			{ "{s2567}", "Forjaz (Bixi) · Darnassus · Orgrimmar · Lunargenta" },
		} },
		{ "t", "Qué armas puede usar cada clase" },
		{ "tabla", {
			{ "Guerrero", "Todas menos varitas" },
			{ "Paladín", "Hachas, mazas y espadas (una y dos manos), armas de asta" },
			{ "Caballero de la Muerte", "Hachas, mazas y espadas (una y dos manos), armas de asta" },
			{ "Cazador", "Hachas y espadas (una y dos manos), armas de asta, bastones, dagas, armas de puño, arcos, ballestas, armas de fuego, arrojadizas" },
			{ "Pícaro", "Dagas, armas de puño, espadas, mazas y hachas de una mano, arcos, ballestas, armas de fuego, arrojadizas" },
			{ "Chamán", "Hachas y mazas (una y dos manos), dagas, bastones, armas de puño" },
			{ "Druida", "Mazas (una y dos manos), dagas, bastones, armas de puño, armas de asta" },
			{ "Sacerdote", "Mazas de una mano, dagas, bastones, varitas" },
			{ "Mago", "Espadas de una mano, dagas, bastones, varitas" },
			{ "Brujo", "Espadas de una mano, dagas, bastones, varitas" },
		} },
		{ "l", {
			"Las varitas no hacen falta aprenderlas: sacerdotes, magos y brujos ya las saben.",
			"Algunas armas vienen aprendidas según la raza y la clase (por ejemplo, el arma con la que empiezas).",
			"Si un arma sale en rojo en tu bolsa, o no la sabe tu clase o aún no la has aprendido.",
			"Para subir la habilidad rápido: pega a enemigos de tu nivel o un poco menos, no a enemigos muy bajos.",
		} },
		{ "url", "Guía completa en el foro", FORO .. "17953-gu%C3%ADa-de-habilidades-e-instructores-de-armas/" },
	},
})
