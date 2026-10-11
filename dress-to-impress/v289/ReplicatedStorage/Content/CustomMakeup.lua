local _ = { Fem = "Feminine", Masc = "Masculine", Neutral = "Neutral" }
local makeupLayers = {
	{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
	{ ZIndex = 2 },
	{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" }
}
local CustomMakeup = {
	DefaultMakeupLayers = {
		Eyes = {
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 4 }
		},
		Lips = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 2 }
		},
		Eyebrows = {
			{ ZIndex = 2, ColorKey = 1, PieceName = "Eyebrows" },
			{ ZIndex = 3, ColorKey = 2, PieceName = "Eyebrows" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Eyebrows" },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Eyebrows" }
		},
		Contour = {
			{ ZIndex = -999, ColorKey = 1, PieceName = "Contour", Opacity = true },
			{ ZIndex = -998, ColorKey = 2, PieceName = "Contour 2", Opacity = true }
		},
		Touches = {
			{ ZIndex = -15, ColorKey = 1, PieceName = "Preview", Opacity = true },
			{ ZIndex = -14, ColorKey = 2, PieceName = "Preview", Opacity = true },
			{ ZIndex = -13, ColorKey = 3, PieceName = "Preview", Opacity = true },
			{ ZIndex = -12, ColorKey = 4, PieceName = "Preview", Opacity = true },
			{ ZIndex = -11, ColorKey = 5, PieceName = "Preview", Opacity = true }
		}
	},
	Features = {}
}
CustomMakeup.Features.Eyes = {
	{ Content = "rbxassetid://14997262551", Gender = "Feminine" },
	{
		Content = { "rbxassetid://14995360986", "rbxassetid://15003425521" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://15419001467", "rbxassetid://15419002517" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://15224267347", Gender = "Feminine" },
	{ Content = "rbxassetid://15224274511", Gender = "Feminine" },
	{ Content = "rbxassetid://15224285864", Gender = "Feminine" },
	{ Content = "rbxassetid://15224288079", Gender = "Feminine" },
	{ Content = "rbxassetid://15355513995", Gender = "Feminine" },
	{ Content = "rbxassetid://15355651051", Gender = "Feminine" },
	{
		Content = { "rbxassetid://15437839352", "rbxassetid://15437841397" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://15514197871", Gender = "Feminine" },
	{ Content = "rbxassetid://15525323443", Gender = "Feminine" },
	{ Content = "rbxassetid://15652007757", Gender = "Feminine" },
	{ Content = "rbxassetid://15773505675", Gender = "Masculine" },
	{ Content = "rbxassetid://15771918424", Gender = "Masculine" },
	{
		Content = { "rbxassetid://15652039087", "rbxassetid://15652042707" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://16017775602", Gender = "Feminine" },
	{
		Content = { "rbxassetid://16174145096", "rbxassetid://16174147722" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://16242506567", Gender = "Feminine" },
	{
		Content = { "rbxassetid://16242576119", "rbxassetid://16242580020" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://16330590104", Gender = "Feminine" },
	{ Content = "rbxassetid://16524013475", Gender = "Feminine" },
	{ Content = "rbxassetid://16544344322", Gender = "Feminine" },
	{ Content = "rbxassetid://16544413604", Gender = "Feminine" },
	{ Content = "rbxassetid://16671748145", Gender = "Feminine" },
	{ Content = "rbxassetid://16671756637", Gender = "Feminine" },
	{ Content = "rbxassetid://16671758510", Gender = "Feminine" },
	{ Content = "rbxassetid://16705893362", Gender = "Masculine" },
	{ Content = "rbxassetid://16715937810", Gender = "Feminine" },
	{ Content = "rbxassetid://16742515040", Gender = "Feminine" },
	{ Content = "rbxassetid://16856190848", Gender = "Feminine" },
	{ Content = "rbxassetid://16857587671", Gender = "Feminine" },
	{
		Content = { "rbxassetid://16857438430", "rbxassetid://16857447238" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://16912741978", "rbxassetid://16912744945" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://16925483018", "rbxassetid://16925491763" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://16929128056", Gender = "Feminine" },
	{ Content = "rbxassetid://17161658212", Gender = "Feminine" },
	{ Content = "rbxassetid://17162518798", Gender = "Masculine" },
	{
		Content = { "rbxassetid://17162608065", "rbxassetid://17162613384" },
		Gender = "Masculine"
	},
	{ Content = "rbxassetid://17429284471", Gender = "Feminine" },
	{ Content = "rbxassetid://17434578554", Gender = "Feminine" },
	{ Content = "rbxassetid://17438616483", Gender = "Feminine" },
	{
		Content = { "rbxassetid://17509525376", "rbxassetid://17509527827" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://17444076976", Gender = "Feminine" },
	{ Content = "rbxassetid://17481369478", Gender = "Feminine" },
	{
		Content = { "rbxassetid://17500339401", "rbxassetid://17500341709" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://17500371854", Gender = "Feminine" },
	{ Content = "rbxassetid://17500421214", Gender = "Feminine" },
	{
		Content = { "rbxassetid://17513150800", "rbxassetid://17513152682" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://17809993782", "rbxassetid://17809999168" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://17810049733", "rbxassetid://17810052258" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://18180674722", Gender = "Feminine" },
	{ Content = "rbxassetid://18235561990", Gender = "Masculine" },
	{
		Content = { "rbxassetid://18235604609", "rbxassetid://18235609721" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://18662490823", "rbxassetid://18662571877" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://18663022794", "rbxassetid://18663006980" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://18663114014", "rbxassetid://18663115523" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://18694642733", "" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://18679152814", "rbxassetid://18679154388" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://18727027614", "rbxassetid://18727032996" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://18727174825", "rbxassetid://18727179347" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://18727414214", "rbxassetid://18727418184" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://18727476397", "" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://18750894295", "rbxassetid://18750898651" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://18750927898", "rbxassetid://18750931132" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://18935280307", "" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://88319952187845", "rbxassetid://71760799607804" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://125956541041510", "rbxassetid://102233452002016" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://85451265433780", "" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://120913808215435", "" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://119902244188953", "" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://77164980343603", "" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://102562880888581", "rbxassetid://120464045293426" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://138057531494105", "rbxassetid://139614143677465" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://139106415400947", "rbxassetid://71976101380228" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://116485234040980", "rbxassetid://105368781262473" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://72508833995193", "rbxassetid://105368781262473" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://117590860410959", "rbxassetid://75048046394574" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://98954230850051", "rbxassetid://131258154234758" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://119192041825465", "rbxassetid://124736049189410" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://78839543725791", "rbxassetid://120383512293560" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://98814120539303", "" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://78466309602694", "rbxassetid://115215164015079" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://104406685186836", "rbxassetid://102185210282860" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://114739366758633", "rbxassetid://76673385780453" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://127666981855488", "" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://86727671649363", "" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://94877837928906", "rbxassetid://126290655919504" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://118189845032306", "rbxassetid://134749642741332" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://134915198317082", "rbxassetid://123683201875589" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://106587528670976", "rbxassetid://112552465503514" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://110683792151403", "rbxassetid://111426471114215" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://85365408425989", "" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://129796127677244", "rbxassetid://90631741483638" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://96724917892764", "rbxassetid://102184731615123" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://104224680344565", "rbxassetid://91258020687443" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://90987703928431", "rbxassetid://140715819274857" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://96793810079511", "rbxassetid://93323752444963" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://73474938189312", "rbxassetid://129990199611416" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://71604914462734", "rbxassetid://79333357641209" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://71458721063235", "rbxassetid://130384313241300" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://95640019712998", "rbxassetid://110191113120756" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://112355381051506", "" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://109967112273693", "rbxassetid://125647790922331" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://76201116052821", "rbxassetid://106824957254158" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://71300379517007", "rbxassetid://137295299626145" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://108417378488015", "rbxassetid://74082536970735" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://114747287568871", "rbxassetid://123445584619264" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://125743439233513", "rbxassetid://77446699321426" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://99210392831285", "rbxassetid://106019593806187", "rbxassetid://84182682489547" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://110276916378448", "rbxassetid://99020359549193", "rbxassetid://133217722885982" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://131600738352303", "rbxassetid://127492853852533", "rbxassetid://76500278009178" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://95884547624361", "rbxassetid://111336135992019", "rbxassetid://103402075432448" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://75650463226491", "rbxassetid://80574909637262", "rbxassetid://100839933751094" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://135502832606017", "rbxassetid://109321402795629", "rbxassetid://121985005036191" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://132535941482975", "rbxassetid://122916779057307", "rbxassetid://77323819089437" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://119722407130330", "rbxassetid://85863192701759", "rbxassetid://76763107403007" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://101672206114263", "rbxassetid://140391141580122", "rbxassetid://84006276378837" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://124772055016184", "rbxassetid://139767794338903", "rbxassetid://124965071247055" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://110709466491002", "rbxassetid://75730811509056", "rbxassetid://120616740640600" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://137868779635633", "rbxassetid://115721651285659", "rbxassetid://100416728047514" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://115137871337306", "rbxassetid://103811669107127", "rbxassetid://115985211465202" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://101230397794426", "rbxassetid://128911107912929", "rbxassetid://108685342096168" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://100563333366032", "rbxassetid://121662514974044", "rbxassetid://109376482780826" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://132143511822626", "rbxassetid://123001938393934", "rbxassetid://71942363653115" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://85262867147913", "rbxassetid://130139933051263", "rbxassetid://76213057669914" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://117931521449093", "rbxassetid://111178003438128", "rbxassetid://138099386808585" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://132518597720648",
			"rbxassetid://127734177873841",
			"rbxassetid://124859892432650",
			"rbxassetid://113491380312678"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Left Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Right Iris" },
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" }
		}
	},
	{
		Content = { "rbxassetid://111399549640816", "rbxassetid://135998084229781", "rbxassetid://99605029796021" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://106008816595414", "rbxassetid://137503541300171", "rbxassetid://92269548698789" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://135194170824644", "rbxassetid://123496936397485", "rbxassetid://77356101318433" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://133243937478401", "rbxassetid://109187287813814", "rbxassetid://112680028637211" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://100505853760563", "rbxassetid://117946950493563", "rbxassetid://94112993644040" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Y2K-Popstar"
	},
	{
		Content = { "rbxassetid://111643428815832", "rbxassetid://135044822362323", "rbxassetid://139417498356877" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Chic-Academia"
	},
	{
		Content = { "rbxassetid://103490504345254", "rbxassetid://101287472203993", "rbxassetid://92765075466542" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Dreamy-Sparkle"
	},
	{
		Content = { "rbxassetid://137544040503127", "rbxassetid://131815982622555", "rbxassetid://87740113781335" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Tropical-Summer"
	},
	{
		Content = { "rbxassetid://111928593498434", "rbxassetid://116018771787279", "rbxassetid://79178621812914" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Sweet-Romance"
	},
	{
		Content = { "rbxassetid://116983796036712", "rbxassetid://81409054144860", "rbxassetid://101162681480050" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Stardust-Softie"
	},
	{
		Content = { "rbxassetid://82636032196282", "rbxassetid://127476718896142", "rbxassetid://88402351015888" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Lovely-Valentine"
	},
	{
		Content = { "rbxassetid://71333694883895", "rbxassetid://84057087398824", "rbxassetid://99797270194818" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Gala-Girl"
	},
	{
		Content = { "rbxassetid://119975960127258", "rbxassetid://76186585020859", "rbxassetid://99797270194818" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Lana"
	},
	{
		Content = { "rbxassetid://121614815019997", "rbxassetid://101623313301223" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Lina"
	},
	{
		Content = { "rbxassetid://71430344834790", "rbxassetid://93386014053509" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Lina"
	},
	{
		Content = { "rbxassetid://126194722669160", "rbxassetid://88289936893437", "rbxassetid://88636390297392" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://133453311151767", "rbxassetid://132525273396298", "rbxassetid://125894944621245" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://113773726925875", "rbxassetid://71106241033860", "rbxassetid://132913899485643" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://129716095335942", "rbxassetid://100583402104488", "rbxassetid://97398044273002" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://132201062727039", "rbxassetid://76049547053225", "rbxassetid://124521949784457" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://112676976335849", "rbxassetid://71191483782734", "rbxassetid://72826466271491" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://91861593892586", "rbxassetid://134318625613105", "rbxassetid://98164224622035" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://100008044157244", "rbxassetid://127383955486561", "rbxassetid://110653198472896" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://87222978087238", "rbxassetid://71765643936884", "rbxassetid://82191398863662" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://110019249477165", "rbxassetid://132440392290427", "rbxassetid://129758081104870" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://78043036605287", "rbxassetid://132145133467501", "rbxassetid://88023435302750" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://80886675996561", "rbxassetid://74526057269464", "rbxassetid://126847381242128" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://76933085652157", "rbxassetid://133203848359567", "rbxassetid://90139245002320" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://104178986826871", "rbxassetid://84498254849154", "rbxassetid://94003785019649" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://127370622360092", "rbxassetid://127614011138114", "rbxassetid://127225472009665" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://125657654931941",
			"rbxassetid://72179370277500",
			"rbxassetid://106182763147455",
			"rbxassetid://71241666138180"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Left Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Right Iris" },
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" }
		}
	},
	{
		Content = {
			"rbxassetid://86418150512635",
			"rbxassetid://123312603225984",
			"rbxassetid://110960545574164",
			"rbxassetid://121860493888685"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Lashes" },
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" }
		}
	},
	{
		Content = {
			"rbxassetid://116535302332156",
			"rbxassetid://85226621429302",
			"rbxassetid://78228241102763",
			"rbxassetid://102825303707207"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 3, PieceName = "Eyewhites" },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" }
		}
	},
	{
		Content = { "rbxassetid://135400565485322", "rbxassetid://76393399419485", "rbxassetid://122801220931291" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://127608206292500", "rbxassetid://86805808019200" },
		Gender = "Feminine",
		Locked = "H25-Makeup-Corpse",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1, PieceName = "Eyeshadow" },
			{ ZIndex = 2 }
		}
	},
	{
		Content = { "rbxassetid://78584914952574", "rbxassetid://100910630390969", "rbxassetid://113949110727521" },
		Gender = "Masculine",
		Locked = "H25-Makeup-6-Eyes",
		MakeupLayers = {
			{ ZIndex = 2, ColorKey = 3, PieceName = "Eyewhites" },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" }
		}
	},
	{
		Content = {
			"rbxassetid://106512359957728",
			"rbxassetid://111145066532494",
			"rbxassetid://136029382545363",
			"rbxassetid://125211834147954"
		},
		Gender = "Feminine",
		Locked = "H25-Makeup-6-Eyes",
		MakeupLayers = {
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 3, PieceName = "Eyewhites" },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" }
		}
	},
	{
		Content = { "rbxassetid://76988044736972", "rbxassetid://88712164563681", "rbxassetid://138891787666421" },
		Gender = "Feminine",
		Locked = "H25-Makeup-Cyclops"
	},
	{
		Content = { "rbxassetid://84823009942745", "rbxassetid://71584352204768", "rbxassetid://99100275772568" },
		Gender = "Feminine",
		Locked = "H25-Makeup-Spider",
		MakeupLayers = {
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Eyewhites" },
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" }
		}
	},
	{
		Content = {
			"rbxassetid://81025286134215",
			"rbxassetid://93115887234049",
			"rbxassetid://119132930721636",
			"rbxassetid://104763649513015"
		},
		Gender = "Feminine",
		Locked = "H25-Makeup-Snake",
		MakeupLayers = {
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 3, PieceName = "Eyewhites" },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" }
		}
	},
	{
		Content = { "rbxassetid://121939875895004", "rbxassetid://75115905977062", "rbxassetid://115249070037035" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Mystic-Mermaid"
	},
	{
		Content = { "rbxassetid://104477588634809", "rbxassetid://128277582191414", "rbxassetid://102620747714344" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Magical-Girl"
	},
	{
		Content = { "rbxassetid://126385143457989", "rbxassetid://102240879696747", "rbxassetid://113395917636710" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Gothic-Romance"
	},
	{
		Content = { "rbxassetid://121608374646405", "rbxassetid://102636824808514", "rbxassetid://127291579525329" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Denim-Y2K"
	},
	{
		Content = { "rbxassetid://80290003197894", "rbxassetid://94550040355259", "rbxassetid://133029712085143" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Chic-Cowgirl"
	},
	{
		Content = { "rbxassetid://94178721496273", "rbxassetid://96239130415193", "rbxassetid://128448754107917" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Casual-Softie"
	},
	{
		Content = { "rbxassetid://134960479423053", "rbxassetid://122247480624999", "rbxassetid://106866728839399" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Bubblegum-Gal"
	},
	{
		Content = { "rbxassetid://114163268495211", "rbxassetid://140010612424380", "rbxassetid://78735314995929" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Stylish-Streetware"
	},
	{
		Content = { "rbxassetid://128577028023498", "rbxassetid://125562407636235", "rbxassetid://131095322963661" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Style-Showdown-Lana"
	},
	{
		Content = { "rbxassetid://134441545243389", "rbxassetid://86542529484310" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Style-Showdown-Lana",
		MakeupLayers = {
			{
				ZIndex = 2,
				ColorKey = 3,
				PieceName = "Lashes",
				DefaultColor = Color3.fromRGB(16, 16, 16)
			},
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" }
		}
	},
	{
		Content = { "rbxassetid://129236035604327", "rbxassetid://104759072549357", "rbxassetid://135540044722510" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Serena"
	},
	{
		Content = { "rbxassetid://99843315438630", "rbxassetid://135985008904868", "rbxassetid://87896720030732" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://72221081351476", "rbxassetid://84649327840003", "rbxassetid://139048738294870" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://136080274722612", "rbxassetid://119835152908407", "rbxassetid://107943376037766" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://76225767344545",
			"rbxassetid://130162307623341",
			"rbxassetid://131256272174962",
			"rbxassetid://101847454540316"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Lashes" },
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" }
		},
		Locked = "BubbleGamFashionDoll"
	},
	{
		Content = { "rbxassetid://108047732606776", "rbxassetid://95620653208644", "rbxassetid://82036670880051" },
		Gender = "Feminine",
		Locked = "Exclusive-DEV-FDX-Lana"
	},
	{
		Content = { "rbxassetid://114776396447491", "rbxassetid://131838547382895", "rbxassetid://93659254066932" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://133288904543650", "rbxassetid://131070813207987", "rbxassetid://128764434619449" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://85092593442626", "rbxassetid://120156825813622", "rbxassetid://106761038935457" },
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK"
	},
	{
		Content = {
			"rbxassetid://90976775535908",
			"rbxassetid://119918754386194",
			"rbxassetid://136196302182809",
			"rbxassetid://128591214758426",
			"rbxassetid://111284492204470"
		},
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK",
		MakeupLayers = {
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 3, ColorKey = 3, PieceName = "Eyewhites" },
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Lashes" }
		}
	},
	{
		Content = {
			"rbxassetid://79805003495060",
			"rbxassetid://104652060318762",
			"rbxassetid://88675548666940",
			"rbxassetid://86497933945393"
		},
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK",
		MakeupLayers = {
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 3, ColorKey = 3, PieceName = "Iris 2" },
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 }
		}
	},
	{
		Content = {
			"rbxassetid://127674942587490",
			"rbxassetid://81089029195645",
			"rbxassetid://133338344871299",
			"rbxassetid://116851544164347"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Lashes" }
		}
	},
	{
		Content = { "rbxassetid://73890479527762", "rbxassetid://140236977014557", "rbxassetid://96753469840044" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://105860320552979", "rbxassetid://115685159284418", "rbxassetid://80380247706294" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://117931629562534", "rbxassetid://131981400676130" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 }
		}
	},
	{
		Content = {
			"rbxassetid://133737945058232",
			"rbxassetid://126247872017374",
			"rbxassetid://97630318058242",
			"rbxassetid://88768877512913"
		},
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Lashes" }
		}
	},
	{
		Content = {
			"rbxassetid://110527947762602",
			"rbxassetid://102971923103027",
			"rbxassetid://130788805560939",
			"rbxassetid://119261819726210"
		},
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Lashes" }
		}
	},
	{
		Content = { "rbxassetid://138515198785040", "rbxassetid://83359471705793", "rbxassetid://90200422116222" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://117369011729123", "rbxassetid://86101297808309", "rbxassetid://74385099773040" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://93423907191742", "rbxassetid://104239266237967", "rbxassetid://94417970548085" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://89127563091995",
			"rbxassetid://116301517201210",
			"rbxassetid://96702663414005",
			"rbxassetid://103899678733665"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 3, ColorKey = 3, PieceName = "Gems" }
		}
	},
	{
		Content = { "rbxassetid://91683355365636", "rbxassetid://136793005220521", "rbxassetid://75065321347467" },
		Gender = "Feminine",
		Locked = "W25-Makeup-Cutesy"
	},
	{
		Content = {
			"rbxassetid://134967023388539",
			"rbxassetid://89859816353217",
			"rbxassetid://93668776911942",
			"rbxassetid://76002380653064"
		},
		Gender = "Feminine",
		Locked = "W25-Makeup-Candycane",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Lashes" }
		}
	},
	{
		Content = { "rbxassetid://128577028023498", "rbxassetid://125562407636235", "rbxassetid://131095322963661" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Style-Showndown-Lana"
	},
	{
		Content = { "rbxassetid://134441545243389", "rbxassetid://86542529484310" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Style-Showndown-Lana",
		MakeupLayers = {
			{
				ZIndex = 2,
				ColorKey = 3,
				PieceName = "Lashes",
				DefaultColor = Color3.fromRGB(16, 16, 16)
			},
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" }
		}
	},
	{
		Content = {
			"rbxassetid://83256024647378",
			"rbxassetid://81955014693696",
			"rbxassetid://107027811421632",
			"rbxassetid://139771006959776",
			"rbxassetid://77774625648049"
		},
		Gender = "Feminine",
		Locked = "Exclusive-5Star-FD-Stardust-Softie",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = " Right Lashes" },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Left Lashes" }
		}
	},
	{
		Content = {
			"rbxassetid://76171031221905",
			"rbxassetid://78268102996278",
			"rbxassetid://135791920874497",
			"rbxassetid://86067760412352"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2, ColorKey = 3, PieceName = "Shading Glitter" },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" }
		}
	},
	{
		Content = { "rbxassetid://110094500502658", "rbxassetid://98337938837955" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://107174653997474",
			"rbxassetid://95871181868536",
			"rbxassetid://121151593281732",
			"rbxassetid://133960334113026"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2, ColorKey = 3, PieceName = "Shading Glitter" },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" }
		}
	},
	{
		Content = { "rbxassetid://133311900939494", "rbxassetid://132544890668293" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://110302494555915", "rbxassetid://131475600849545", "rbxassetid://79553254276421" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://71668607204624", "rbxassetid://72134949092366", "rbxassetid://86299826508994" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://73433943615050", "rbxassetid://90238061013942", "rbxassetid://115627553976106" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = {
			"rbxassetid://139315566597205",
			"rbxassetid://77545611155488",
			"rbxassetid://101783930161657",
			"rbxassetid://106944512652156"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Iris 2" }
		}
	},
	{
		Content = { "rbxassetid://94089354191195", "rbxassetid://135615715329732", "rbxassetid://82764069660666" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://78301642115015", "rbxassetid://106609112066151", "rbxassetid://101096320827955" },
		Gender = "Masculine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://98486265373526", "rbxassetid://110165325860694", "rbxassetid://129697194838783" },
		Gender = "Masculine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://101502179164560", "rbxassetid://97663696837936", "rbxassetid://132217436375365" },
		Gender = "Masculine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://131792939492275", "rbxassetid://117303117596484", "rbxassetid://105749102069786" },
		Gender = "Masculine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://72366951076021", "rbxassetid://139341431816398", "rbxassetid://75946519821430" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = {
			"rbxassetid://132517917415224",
			"rbxassetid://139489942879390",
			"rbxassetid://97908003316741",
			"rbxassetid://122929009986109"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 3, PieceName = "Right Iris" },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Left Iris" }
		}
	},
	{
		Content = { "rbxassetid://101373842243481", "rbxassetid://126358157794020", "rbxassetid://125600387263552" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://113804340353747", "rbxassetid://133695972553115", "rbxassetid://81582466338579" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://128018560098437",
			"rbxassetid://78582178777789",
			"rbxassetid://113400894620321",
			"rbxassetid://85847156820593"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2, ColorKey = 3, PieceName = "Eyeliner" },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" }
		}
	},
	{
		Content = { "rbxassetid://91577330326130", "rbxassetid://83916823075703", "rbxassetid://98793781938796" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://133300377633139", "rbxassetid://72911410830447", "rbxassetid://86101791563803" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://109860218623135", "rbxassetid://124127688209274", "rbxassetid://86389375106128" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://123408750588717",
			"rbxassetid://124760921603982",
			"rbxassetid://75320197809197",
			"rbxassetid://127323610951117",
			"rbxassetid://127046217020067"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 4, PieceName = "Shading 2", Opacity = true },
			{ ZIndex = 2, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Eyeliner" },
			{ ZIndex = 5, ColorKey = 1, PieceName = "Iris" }
		}
	},
	{
		Content = {
			"rbxassetid://126886765579529",
			"rbxassetid://132576838267958",
			"rbxassetid://91185389676375",
			"rbxassetid://84390830314118",
			"rbxassetid://122090405861737"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 4, PieceName = "Eyelid Margin" },
			{ ZIndex = 2, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Eyeliner" },
			{ ZIndex = 5, ColorKey = 1, PieceName = "Iris" }
		}
	},
	{
		Content = {
			"rbxassetid://127910982557653",
			"rbxassetid://127100388426667",
			"rbxassetid://84106593794501",
			"rbxassetid://133068186783555"
		},
		Gender = "Feminine",
		Locked = "DEV-DPS-Chic-Boutique",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Lashes" }
		}
	},
	{
		Content = { "rbxassetid://106647221032445", "rbxassetid://123902248731060", "rbxassetid://96135078290260" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = {
			"rbxassetid://120346315050606",
			"rbxassetid://97216742872493",
			"rbxassetid://81861836164639",
			"rbxassetid://122146660200286"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" }
		}
	},
	{
		Content = { "rbxassetid://120629497097762", "rbxassetid://87595978634776", "rbxassetid://74311998079312" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://83992589113635", "rbxassetid://88317160629982", "rbxassetid://127460413856642" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://114160414285355", "rbxassetid://94968271985601", "rbxassetid://101162137578908" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://70518102847400", "rbxassetid://119485801676123", "rbxassetid://90806755727171" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://105312060903393", "rbxassetid://126335267175646", "rbxassetid://132384092346979" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = {
			"rbxassetid://131967321305400",
			"rbxassetid://75818876704271",
			"rbxassetid://131732846394562",
			"rbxassetid://99547293832060",
			"rbxassetid://123625404947957"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Lower Lashes" },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Upper Lashes" }
		}
	},
	{
		Content = { "rbxassetid://124415391779215", "rbxassetid://132650791279674", "rbxassetid://122469834346999" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://109178612929825", "rbxassetid://114898150094880", "rbxassetid://99096532168143" },
		Gender = "Masculine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://118155919760429", "rbxassetid://90558513796881", "rbxassetid://78314057675023" },
		Gender = "Masculine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://124529436165597", "rbxassetid://132097598876643", "rbxassetid://102170645858638" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://136179421967856", "rbxassetid://111830157459978", "rbxassetid://72098421586412" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://82633507186669", "rbxassetid://132101426543724", "rbxassetid://91774222766746" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://91303286356556",
			"rbxassetid://117329796737569",
			"rbxassetid://108077673842288",
			"rbxassetid://102911129546685"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" }
		}
	},
	{
		Content = { "rbxassetid://89940890261617", "rbxassetid://96519064722709", "rbxassetid://121888079227266" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://119732276349207", "rbxassetid://128026732008740", "rbxassetid://130964592524462" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://123633984944884",
			"rbxassetid://122301078021387",
			"rbxassetid://87881665283334",
			"rbxassetid://72031318476543"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Lashes" }
		}
	},
	{
		Content = {
			"rbxassetid://79641265302785",
			"rbxassetid://120774987490582",
			"rbxassetid://87281428570566",
			"rbxassetid://85658965842567"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Left Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Right Iris" }
		}
	},
	{
		Content = { "rbxassetid://77733914559713", "rbxassetid://110982695882198" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2, ColorKey = 3, PieceName = "Lashes" }
		}
	},
	{
		Content = { "rbxassetid://100754216641043", "rbxassetid://89714296654170", "rbxassetid://124075698287318" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 3 }
		}
	},
	{
		Content = { "rbxassetid://113260526705946", "rbxassetid://117385653508602", "rbxassetid://120045841233217" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://135577267501876", "rbxassetid://98379650199781", "rbxassetid://71492161248121" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://91724672563627", "rbxassetid://96626542865239", "rbxassetid://107404909607785" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://111306308810328",
			"rbxassetid://94165387897253",
			"rbxassetid://93034043411727",
			"rbxassetid://122942817541596"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2, ColorKey = 3, PieceName = "Kohl", Opacity = true },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" }
		}
	},
	{
		Content = { "rbxassetid://119646422302173", "rbxassetid://91252883181010", "rbxassetid://116879825022776" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://117297402880502", "rbxassetid://94317253827325", "rbxassetid://72350167306276" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://140461734129973", "rbxassetid://70378820963919", "rbxassetid://74489929734069" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://111456618519671", "rbxassetid://88935210173233", "rbxassetid://83153095199950" },
		Gender = "Feminine",
		MakeupLayers = makeupLayers
	},
	{
		Content = { "rbxassetid://119068312866231", "rbxassetid://81499532523792", "rbxassetid://134365402105306" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://124087392632003",
			"rbxassetid://124481634705817",
			"rbxassetid://101796023458490",
			"rbxassetid://112817281458032"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 4, PieceName = "Lashes" }
		}
	},
	{
		Content = {
			"rbxassetid://127564231965397",
			"rbxassetid://133949580442398",
			"rbxassetid://92508770203160",
			"rbxassetid://116998088159727"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 4, PieceName = "Lashes" }
		}
	},
	{
		Content = { "rbxassetid://80678955892782", "rbxassetid://110821641237199", "rbxassetid://99386415903583" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://100496304855484", "rbxassetid://95492395113694", "rbxassetid://95217992963002" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://104754285463286", "rbxassetid://84342449871334", "rbxassetid://127183070961196" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://83964640426097", "rbxassetid://102088341708680", "rbxassetid://89484277071423" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://93296825867087", "rbxassetid://79805672558363", "rbxassetid://110756910630736" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://98390019078066",
			"rbxassetid://124261818562122",
			"rbxassetid://131464351258917",
			"rbxassetid://77943289892663",
			"rbxassetid://83937442852292"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Left Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Right Iris" },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Lashes" }
		}
	},
	{
		Content = {
			"rbxassetid://128771134012592",
			"rbxassetid://131511788807926",
			"rbxassetid://85380023374722",
			"rbxassetid://98835072484109"
		},
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 3, PieceName = "Eyeliner" },
			{ ZIndex = 2, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" }
		}
	},
	{
		Content = {
			"rbxassetid://71818518285359",
			"rbxassetid://86616680071639",
			"rbxassetid://105069480056484",
			"rbxassetid://116035089342865",
			"rbxassetid://93154691791140"
		},
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Left Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Right Iris" },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Lashes" }
		}
	},
	{
		Content = { "rbxassetid://94406928918449", "rbxassetid://130570550335190", "rbxassetid://131345582494427" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://110323621342958", "rbxassetid://78789367688784", "rbxassetid://125409158290985" },
		Gender = "Feminine",
		Locked = "S26-Makeup-Carnival"
	},
	{
		Content = {
			"rbxassetid://139471172485621",
			"rbxassetid://82682608886290",
			"rbxassetid://104619128030384",
			"rbxassetid://119086339592538",
			"rbxassetid://95839722217371"
		},
		Gender = "Feminine",
		Locked = "S26-Makeup-Mermaid",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Inside Iris" },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Lashes" }
		}
	},
	{
		Content = {
			"rbxassetid://83335963947639",
			"rbxassetid://123224235390511",
			"rbxassetid://87382357655559",
			"rbxassetid://102700516695468"
		},
		Gender = "Feminine",
		Locked = "S26-Makeup-Ocean",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Eye Glow" }
		}
	},
	{
		Content = { "rbxassetid://107082865775975", "rbxassetid://140453556639078", "rbxassetid://123472317548353" },
		Gender = "Feminine",
		Locked = "Exclusive-5Star-FD-Winter-Rose"
	},
	{
		Content = {
			"rbxassetid://93056438127663",
			"rbxassetid://122312454709218",
			"rbxassetid://76881653722347",
			"rbxassetid://131329468292877"
		},
		Gender = "Feminine",
		Locked = "Exclusive-5Star-FD-Lovely-Hearts",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Eye Glow" }
		}
	},
	{
		Content = {
			"rbxassetid://71229932376501",
			"rbxassetid://73168723854583",
			"rbxassetid://113680812112299",
			"rbxassetid://101689699330820",
			"rbxassetid://127858926153315"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2, ColorKey = 3, PieceName = "Eyeliner", Opacity = true },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Lashes" }
		}
	},
	{
		Content = { "rbxassetid://120067189018007", "rbxassetid://81670994556167", "rbxassetid://98174481125770" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://116061419292211",
			"rbxassetid://110689312754819",
			"rbxassetid://71299468076102",
			"rbxassetid://104732892682429"
		},
		Gender = "Feminine",
		Locked = "Exclusive-5Star-FD-Sweet-Romance",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Highlights" }
		}
	},
	{
		Content = { "rbxassetid://132641359688873", "rbxassetid://72722934207256", "rbxassetid://94959912924972" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Acubi-Chic",
		MakeupLayers = makeupLayers
	},
	{
		Content = {
			"rbxassetid://76958354558124",
			"rbxassetid://80026565535597",
			"rbxassetid://106090994105216",
			"rbxassetid://78139484752791"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Choco-Sweetie",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Bottom Lashes" }
		}
	},
	{
		Content = { "rbxassetid://105597487737967", "rbxassetid://127219515498485", "rbxassetid://82464046006422" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Office-Siren"
	},
	{
		Content = {
			"rbxassetid://121163598504478",
			"rbxassetid://97660125471676",
			"rbxassetid://93656225799735",
			"rbxassetid://98934418923545"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Disco-Diva",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Eyeliner" }
		}
	},
	{
		Content = {
			"rbxassetid://113360231957733",
			"rbxassetid://73025208035862",
			"rbxassetid://101370670064429",
			"rbxassetid://133992833236801"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Decora-Cutie",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Top Lashes" }
		}
	},
	{
		Content = { "rbxassetid://123633363913283", "rbxassetid://89103512189888", "rbxassetid://92802141524953" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Scene-Gal"
	},
	{
		Content = { "rbxassetid://123282467987481", "rbxassetid://92930430592235", "rbxassetid://106372738611297" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Pastel-Goth"
	},
	{
		Content = {
			"rbxassetid://95712373002855",
			"rbxassetid://108119221472133",
			"rbxassetid://87773758169270",
			"rbxassetid://131858291875321"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Enchanted-Maiden",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Lashes" }
		}
	},
	{
		Content = {
			"rbxassetid://90387016290048",
			"rbxassetid://110684717617363",
			"rbxassetid://86627508712387",
			"rbxassetid://131533565492117"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Nurse-Julie",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2, PieceName = "Shading" },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Iris" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Bottom Lashes" }
		}
	},
	{
		Content = { "rbxassetid://100557135138504", "rbxassetid://119945782869940", "rbxassetid://134384549279919" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Nurse-Julie"
	},
	{
		Content = { "rbxassetid://140120607085700", "rbxassetid://128487148373550", "rbxassetid://86250470485502" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Nelly"
	}
}
CustomMakeup.Features.Lips = {
	{ Content = "rbxassetid://14997162666", Gender = "Feminine" },
	{ Content = "rbxassetid://15224257242", Gender = "Feminine" },
	{ Content = "rbxassetid://14995345003", Gender = "Feminine" },
	{
		Content = { "rbxassetid://15355371887", "rbxassetid://15355380804" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://15355635590", Gender = "Feminine" },
	{ Content = "rbxassetid://15437752325", Gender = "Feminine" },
	{ Content = "rbxassetid://15514011431", Gender = "Feminine" },
	{
		Content = { "rbxassetid://15514074614", "rbxassetid://15514077731" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://15525313890", Gender = "Feminine" },
	{ Content = "rbxassetid://15651998399", Gender = "Feminine" },
	{ Content = "rbxassetid://15771925844", Gender = "Masculine" },
	{ Content = "rbxassetid://15773578096", Gender = "Masculine" },
	{ Content = "rbxassetid://15652048418", Gender = "Feminine" },
	{ Content = "rbxassetid://15883882855", Gender = "Feminine" },
	{ Content = "rbxassetid://16017768321", Gender = "Feminine" },
	{ Content = "rbxassetid://16077160951", Gender = "Masculine" },
	{ Content = "rbxassetid://16340547912", Gender = "Feminine" },
	{ Content = "rbxassetid://16242497922", Gender = "Feminine" },
	{
		Content = { "rbxassetid://16330629414", "rbxassetid://16330624272" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://16523440816", "rbxassetid://16523447573" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://16544320003", Gender = "Feminine" },
	{
		Content = { "rbxassetid://16544338003", "rbxassetid://16544336907" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://16544446142", "rbxassetid://16544447050" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://16671785476", "rbxassetid://16671786427" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://16705881160", Gender = "Masculine" },
	{ Content = "rbxassetid://16742525804", Gender = "Feminine" },
	{ Content = "rbxassetid://16748892948", Gender = "Feminine" },
	{ Content = "rbxassetid://16856226756", Gender = "Feminine" },
	{
		Content = { "rbxassetid://16857600040", "rbxassetid://16857601814" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://16857600040", "rbxassetid://17104651096" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://16912748853", "rbxassetid://16912751638" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://16929123994", "rbxassetid://16929120202" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://17104954923", Gender = "Feminine" },
	{ Content = "rbxassetid://17161579966", Gender = "Feminine" },
	{
		Content = { "rbxassetid://16929123994", "rbxassetid://17161641082" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://17162484005", Gender = "Masculine" },
	{ Content = "rbxassetid://17217367966", Gender = "Feminine" },
	{ Content = "rbxassetid://17429304837", Gender = "Feminine" },
	{ Content = "rbxassetid://17434567045", Gender = "Feminine" },
	{ Content = "rbxassetid://17438609268", Gender = "Feminine" },
	{ Content = "rbxassetid://17509511381", Gender = "Feminine" },
	{ Content = "rbxassetid://17481392464", Gender = "Feminine" },
	{
		Content = { "rbxassetid://17500351056", "rbxassetid://17500354321" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://17500376860", "rbxassetid://17500378732" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://17500425060", Gender = "Feminine" },
	{ Content = "rbxassetid://17513156264", Gender = "Feminine" },
	{ Content = "rbxassetid://17809956308", Gender = "Feminine" },
	{ Content = "rbxassetid://17810003825", Gender = "Feminine" },
	{ Content = "rbxassetid://17810063063", Gender = "Feminine" },
	{ Content = "rbxassetid://18177858685", Gender = "Feminine" },
	{ Content = "rbxassetid://18191812417", Gender = "Feminine" },
	{ Content = "rbxassetid://18235578409", Gender = "Masculine" },
	{ Content = "rbxassetid://18235618526", Gender = "Masculine" },
	{
		Content = { "rbxassetid://18662573807", "rbxassetid://18662501781" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://18663009217", Gender = "Feminine" },
	{ Content = "rbxassetid://18663119075", Gender = "Feminine" },
	{
		Content = { "rbxassetid://18726988782", "rbxassetid://18727009155" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://18727522325", Gender = "Feminine" },
	{
		Content = { "rbxassetid://18749837833", "rbxassetid://18749840801" },
		Gender = "Masculine"
	},
	{ Content = "rbxassetid://18750872933", Gender = "Feminine" },
	{ Content = "rbxassetid://18935292899", Gender = "Feminine" },
	{ Content = "rbxassetid://18935351516", Gender = "Feminine" },
	{ Content = "rbxassetid://108588753720404", Gender = "Feminine" },
	{ Content = "rbxassetid://75988316364973", Gender = "Feminine" },
	{ Content = "rbxassetid://120193125817305", Gender = "Feminine" },
	{
		Content = { "rbxassetid://91492518537923", "rbxassetid://78282910127632" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://99616165016353", "rbxassetid://109997027914950" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://75003485157421", Gender = "Masculine" },
	{ Content = "rbxassetid://131656854234206", Gender = "Feminine" },
	{
		Content = { "rbxassetid://89887985447839", "rbxassetid://83466388400323" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://88770184499454", "rbxassetid://126711138772265" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://104418915348232", Gender = "Masculine" },
	{ Content = "rbxassetid://139916909459305", Gender = "Feminine" },
	{ Content = "rbxassetid://99916007813069", Gender = "Feminine" },
	{ Content = "rbxassetid://92270501562105", Gender = "Masculine" },
	{
		Content = { "rbxassetid://139255038982894", "rbxassetid://78569893181629" },
		Gender = "Masculine"
	},
	{ Content = "rbxassetid://133478306271335", Gender = "Masculine" },
	{ Content = "rbxassetid://109433506715783", Gender = "Feminine" },
	{ Content = "rbxassetid://81710530516110", Gender = "Feminine" },
	{ Content = "rbxassetid://111930992704995", Gender = "Feminine" },
	{
		Content = { "rbxassetid://114774583936070", "rbxassetid://112817064324419" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://122476732918654", Gender = "Feminine" },
	{
		Content = { "rbxassetid://114774583936070", "rbxassetid://77559789003514" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://133878404779630", Gender = "Feminine" },
	{ Content = "rbxassetid://78777840755204", Gender = "Feminine" },
	{
		Content = { "rbxassetid://120694757301515", "rbxassetid://83198727809753" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://116249838884488", Gender = "Feminine" },
	{
		Content = { "rbxassetid://127537679858380", "rbxassetid://89842602757769" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://71417619258866", Gender = "Masculine" },
	{ Content = "rbxassetid://128966029451832", Gender = "Masculine" },
	{
		Content = { "rbxassetid://122648372177564", "rbxassetid://94052321388854" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://106460452342372", "rbxassetid://86473039286384" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://119447470494101", "rbxassetid://92699789980019", "rbxassetid://93850878450268" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://116149432883003", "rbxassetid://72572425615239" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://125550905012179", "rbxassetid://102961764654016" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://120202369951429", "rbxassetid://134365997855960" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://103849875100530", "rbxassetid://120946281451505" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://86311589692398", "rbxassetid://140544574234707" },
		Gender = "Masculine"
	},
	{ Content = "rbxassetid://106095829121493", Gender = "Masculine" },
	{ Content = "rbxassetid://75133349182291", Gender = "Feminine" },
	{ Content = "rbxassetid://97724015884593", Gender = "Feminine" },
	{ Content = "rbxassetid://73222771091296", Gender = "Feminine" },
	{ Content = "rbxassetid://83931322100474", Gender = "Feminine" },
	{
		Content = { "rbxassetid://115047626323145", "rbxassetid://103037683467019", "rbxassetid://136507936978686" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://78402777811391", "rbxassetid://140588392949239", "rbxassetid://135470380052807" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://112182012256560", "rbxassetid://96447381878780", "rbxassetid://89182800566814" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Y2K-Popstar"
	},
	{
		Content = { "rbxassetid://96502443057054", "rbxassetid://77221349890403", "rbxassetid://107265627956114" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Chic-Academia"
	},
	{
		Content = { "rbxassetid://119552943870859", "rbxassetid://102323138781644", "rbxassetid://130915337211401" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Dreamy-Sparkle"
	},
	{
		Content = { "rbxassetid://96137001839010", "rbxassetid://123410042232586", "rbxassetid://138102296686237" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Tropical-Summer"
	},
	{
		Content = { "rbxassetid://72861282824820", "rbxassetid://135953037873165", "rbxassetid://139128614848124" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Sweet-Romance"
	},
	{
		Content = { "rbxassetid://122257048405448", "rbxassetid://119284136316497", "rbxassetid://122200019580460" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Stardust-Softie"
	},
	{
		Content = { "rbxassetid://76992873316893", "rbxassetid://113771882409653", "rbxassetid://111877482304550" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Lovely-Valentine"
	},
	{
		Content = { "rbxassetid://136517154653645", "rbxassetid://109825682647359", "rbxassetid://102516745078598" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Gala-Girl"
	},
	{
		Content = { "rbxassetid://75800997869031", "rbxassetid://124989014999420", "" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Lana"
	},
	{
		Content = { "rbxassetid://82157192599439", "rbxassetid://89313821473352", "rbxassetid://86432685004717" },
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Lina"
	},
	{
		Content = { "rbxassetid://135443337308009", "rbxassetid://137524073342592", "rbxassetid://128857689829520" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://137931055367533", "rbxassetid://72901374223328", "rbxassetid://121093996089934" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://91651442052581", "rbxassetid://132373650969685", "rbxassetid://131412508233164" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://108698973740766", "rbxassetid://71907732319912", "rbxassetid://73451641017878" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://78113284703824", "rbxassetid://119093475898351", "rbxassetid://95676631439215" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://122239127050631", "rbxassetid://136113808692405", "rbxassetid://104394687992388" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://99348083803161", "rbxassetid://108313863926831", "rbxassetid://118178602947313" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://93764100396725", "rbxassetid://109436427473098" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://117062740021715", "rbxassetid://106548410958067" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://91044032774666", "rbxassetid://71193167623991", "rbxassetid://112152571492521" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://83008691586736", "rbxassetid://74805329900998", "rbxassetid://75028663302900" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://139228213637612", "rbxassetid://77333820521411", "" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://79798948194924", "rbxassetid://124605223003934", "rbxassetid://92626693774871" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://93508899055253", "rbxassetid://120841494449625", "rbxassetid://76089784526278" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://105126349668886", "rbxassetid://120160568489285", "rbxassetid://105090181103630" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://90010434209273", "rbxassetid://88831810804179", "rbxassetid://91307085744426" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://115276978538791", "rbxassetid://76239401089389", "rbxassetid://75194603608870" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://134474566935354", "rbxassetid://96013504714467", "rbxassetid://108081230604734" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://108797048830748", "rbxassetid://112230682956885", "rbxassetid://137325587656627" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://126319079437842", "rbxassetid://75097117026476" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://71355152732462", "rbxassetid://71355152732462" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://71355152732462", "rbxassetid://71355152732462" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://86219970036105", "rbxassetid://119849907397296" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://86219970036105", "rbxassetid://119849907397296" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://137699265561768", "rbxassetid://101329330933969", "rbxassetid://96161933675675" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://85265010343088", "rbxassetid://78041800415432", "rbxassetid://102279683278422" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://88130696419005", "rbxassetid://110921630993965", "" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://96960304931654", "rbxassetid://103755705174664", "rbxassetid://115340295828945" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://135635088432110", "rbxassetid://106940590418148", "rbxassetid://138092716769705" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://106778661078186", "rbxassetid://98108783304577" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2 }
		}
	},
	{
		Content = { "rbxassetid://112767919659058", "rbxassetid://90132124921530" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2 }
		}
	},
	{ Content = "rbxassetid://111352368716488", Gender = "Masculine" },
	{ Content = "rbxassetid://82517415919610", Gender = "Masculine" },
	{
		Content = { "rbxassetid://93834625151611", "rbxassetid://82676922243093", "rbxassetid://118189312464045" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://100478591901194", "rbxassetid://84592951069240", "rbxassetid://131805553013531" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://135318032507708", "rbxassetid://85716407831764" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://126358990584149", "rbxassetid://114423631704061", "rbxassetid://90024820554987" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://94070284318660", "rbxassetid://128874260504799", "rbxassetid://77010011203713" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://132035981846528", "rbxassetid://73346144821306", "rbxassetid://117814778424390" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://134812891379601", "rbxassetid://79039847949543", "rbxassetid://110314519549469" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://104452856081804", "rbxassetid://90093880891544", "rbxassetid://134421728133368" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://80301350050186", "rbxassetid://79675635986744", "rbxassetid://136074626965200" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://111004515291969",
			"rbxassetid://124851415272996",
			"rbxassetid://87329555999826",
			"rbxassetid://96882608333036"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://114017306199576", "rbxassetid://91802138214162", "rbxassetid://130266758058153" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://86948511665654", "rbxassetid://93285128589024", "rbxassetid://118776273705417" },
		Gender = "Feminine",
		Locked = "H25-Makeup-Corpse"
	},
	{
		Content = {
			"rbxassetid://114574527061750",
			"rbxassetid://83670487141503",
			"rbxassetid://116141575172353",
			"rbxassetid://102466238431898"
		},
		Gender = "Feminine",
		Locked = "H25-Makeup-6-Eyes",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1, DefaultColor = Color3.fromRGB(215, 151, 143) },
			{ ZIndex = 3, ColorKey = 2, DefaultColor = Color3.fromRGB(127, 74, 65) },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://74284528294701", "rbxassetid://119636726658594", "rbxassetid://70750227688322" },
		Gender = "Feminine",
		Locked = "H25-Makeup-Cyclops"
	},
	{
		Content = { "rbxassetid://119213486635087", "rbxassetid://121070850111716", "rbxassetid://113718954817984" },
		Gender = "Feminine",
		Locked = "H25-Makeup-Spider"
	},
	{
		Content = { "rbxassetid://137269755821819", "rbxassetid://97217502472220", "rbxassetid://98634748416141" },
		Gender = "Feminine",
		Locked = "H25-Makeup-Snake"
	},
	{
		Content = { "rbxassetid://81076610997880", "rbxassetid://127430427004969", "rbxassetid://110117692548835" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Mystic-Mermaid"
	},
	{
		Content = { "rbxassetid://85381608335734", "rbxassetid://86185180031445", "rbxassetid://75805956363720" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Magical-Girl"
	},
	{
		Content = { "rbxassetid://134061506384192", "rbxassetid://85855108246434", "rbxassetid://73089833014696" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Gothic-Romance"
	},
	{
		Content = { "rbxassetid://90371713696837", "rbxassetid://109408009085277", "rbxassetid://130598050346692" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Denim-Y2K"
	},
	{
		Content = { "rbxassetid://118700234692411", "rbxassetid://96457729676625", "rbxassetid://82430794044575" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Chic-Cowgirl"
	},
	{
		Content = { "rbxassetid://101431943047072", "rbxassetid://93836997668023", "rbxassetid://81425766104767" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Casual-Softie"
	},
	{
		Content = { "rbxassetid://88639091609671", "rbxassetid://98720568738028", "rbxassetid://126803421162012" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Bubblegum-Gal"
	},
	{
		Content = { "rbxassetid://80768314440737", "rbxassetid://78732203093658", "rbxassetid://83001419957016" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Stylish-Streetware"
	},
	{
		Content = { "rbxassetid://108812665076959", "rbxassetid://93420900156510", "rbxassetid://90278086742167" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Style-Showdown-Lana"
	},
	{
		Content = { "rbxassetid://122676501893758", "rbxassetid://92430386453037", "rbxassetid://114847297869098" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Serena"
	},
	{
		Content = { "rbxassetid://113199085027176", "rbxassetid://135670348557040", "rbxassetid://99123738092371" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1, DefaultColor = Color3.fromHex("e67476") },
			{ ZIndex = 3 }
		}
	},
	{
		Content = { "rbxassetid://105971864120582", "rbxassetid://123401510063925", "rbxassetid://96428062550115" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1, DefaultColor = Color3.fromHex("657638") },
			{ ZIndex = 3 }
		}
	},
	{
		Content = { "rbxassetid://92988435454772", "rbxassetid://92003615238833", "rbxassetid://110731071033846" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://131791015774855",
			"rbxassetid://132340522495377",
			"rbxassetid://102963311923636",
			"rbxassetid://76478459790062"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4, ColorKey = 3 }
		},
		Locked = "BubbleGamFashionDoll"
	},
	{
		Content = {
			"rbxassetid://94847912879990",
			"rbxassetid://128103103106924",
			"rbxassetid://136695946072713",
			"rbxassetid://106109268114549"
		},
		Gender = "Feminine",
		Locked = "Exclusive-DEV-FDX-Lana",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 2 }
		}
	},
	{
		Content = { "rbxassetid://127523469243563", "rbxassetid://140167638179705" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://85979394442605", "rbxassetid://116086669363692" },
		Gender = "Masculine"
	},
	{
		Content = {
			"rbxassetid://80572011653830",
			"rbxassetid://111442511016257",
			"rbxassetid://125808449997071",
			"rbxassetid://116495435487509"
		},
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = {
			"rbxassetid://70912461414675",
			"rbxassetid://115427192249871",
			"rbxassetid://82959072874368",
			"rbxassetid://96039578627423"
		},
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://109309066401392", "rbxassetid://77002416374729", "rbxassetid://120588755857385" },
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK"
	},
	{
		Content = { "rbxassetid://109184372831789", "rbxassetid://124347034476184", "rbxassetid://93657305463343" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://103807027918664", "rbxassetid://103059582695656", "rbxassetid://71910016454314" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://121091306752332",
			"rbxassetid://74290278685877",
			"rbxassetid://97307458545419",
			"rbxassetid://133073086727962"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://94514517244271", "rbxassetid://86660741644374", "rbxassetid://72163926360460" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://133134994465690", "rbxassetid://70761502976534", "rbxassetid://135771082349140" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://124188887699502", "rbxassetid://100685081138279", "rbxassetid://126263548408641" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://118012255021333", "rbxassetid://112682794833184", "rbxassetid://88451050093508" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://134422120360927",
			"rbxassetid://86961537788354",
			"rbxassetid://110903483796023",
			"rbxassetid://71174249139987",
			"rbxassetid://93377491164447"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 3, ColorKey = 3 },
			{ ZIndex = 3, ColorKey = 4 }
		}
	},
	{
		Content = {
			"rbxassetid://80377850433150",
			"rbxassetid://101117835678155",
			"rbxassetid://86936241998982",
			"rbxassetid://95714998665340"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 3, ColorKey = 3 }
		}
	},
	{
		Content = {
			"rbxassetid://99734693512905",
			"rbxassetid://77225508845842",
			"rbxassetid://120634041306171",
			"rbxassetid://108511693960484"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 3, ColorKey = 3 }
		}
	},
	{
		Content = { "rbxassetid://105168800183590", "rbxassetid://72742030329580", "rbxassetid://79824504531694" },
		Gender = "Feminine",
		Locked = "W25-Makeup-Cutesy",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 3 }
		}
	},
	{
		Content = { "rbxassetid://107913156653671", "rbxassetid://85059596918261", "rbxassetid://94741632502789" },
		Gender = "Feminine",
		Locked = "W25-Makeup-Candycane"
	},
	{
		Content = { "rbxassetid://108812665076959", "rbxassetid://93420900156510", "rbxassetid://90278086742167" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Style-Showndown-Lana"
	},
	{
		Content = { "rbxassetid://134182839287721", "rbxassetid://104825196784227", "rbxassetid://139165375512671" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://139149753426976",
			"rbxassetid://131166238730920",
			"rbxassetid://96193173809063",
			"rbxassetid://95239657116362"
		},
		Gender = "Feminine",
		Locked = "Exclusive-5Star-FD-Stardust-Softie",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = {
			"rbxassetid://131212868173057",
			"rbxassetid://115669581368955",
			"rbxassetid://131155292767578",
			"rbxassetid://88988425466559",
			"rbxassetid://98851915382021"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4, ColorKey = 3 },
			{ ZIndex = 5 }
		}
	},
	{
		Content = { "rbxassetid://136848938224196", "rbxassetid://103051517686837", "rbxassetid://125948356910985" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://134762538960319",
			"rbxassetid://75496831683414",
			"rbxassetid://125403676291681",
			"rbxassetid://117935599597316"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://93450149172612", "rbxassetid://74375899439782", "rbxassetid://74740829789942" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2, ColorKey = 2 },
			{ ZIndex = 3 }
		}
	},
	{
		Content = { "rbxassetid://135237197432640", "rbxassetid://118045052015795", "rbxassetid://94505540917011" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://117565727801185", "rbxassetid://127748468140759", "rbxassetid://128363594673326" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://101408242236047", "rbxassetid://135232086357878" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2 }
		}
	},
	{
		Content = { "rbxassetid://104785373714752", "rbxassetid://110499356830845", "rbxassetid://110214403805307" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://94263921543250",
			"rbxassetid://94785865786695",
			"rbxassetid://137333498484541",
			"rbxassetid://71011712720641"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://96955706327303" },
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 }
		}
	},
	{
		Content = { "rbxassetid://113251882075401" },
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 }
		}
	},
	{
		Content = { "rbxassetid://122544004773143", "rbxassetid://113476181866745" },
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 }
		}
	},
	{
		Content = { "rbxassetid://101269935503907", "rbxassetid://105000440077687", "rbxassetid://91420597056901" },
		Gender = "Masculine"
	},
	{
		Content = {
			"rbxassetid://106437552597497",
			"rbxassetid://115326824951400",
			"rbxassetid://130441953507088",
			"rbxassetid://72564681880675"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://100841679910264", "rbxassetid://97302276944556", "rbxassetid://111075952933501" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://79773262202712",
			"rbxassetid://86567990536194",
			"rbxassetid://129738985963873",
			"rbxassetid://123575670828132"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4, ColorKey = 3 }
		}
	},
	{
		Content = {
			"rbxassetid://140414063958876",
			"rbxassetid://81230862940799",
			"rbxassetid://120794798791343",
			"rbxassetid://129412526540146"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 2, PieceName = "Grillz" },
			{ ZIndex = 3, ColorKey = 1, PieceName = "Lips" },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Gloss" }
		}
	},
	{
		Content = {
			"rbxassetid://135513285073797",
			"rbxassetid://104533930734939",
			"rbxassetid://112561403823581",
			"rbxassetid://75431471967008",
			"rbxassetid://131338197417325"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4, ColorKey = 3 },
			{ ZIndex = 5, ColorKey = 4 }
		}
	},
	{
		Content = { "rbxassetid://118076640628608", "rbxassetid://77587891962323", "rbxassetid://99042887395591" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://95029273570909", "rbxassetid://123741569600314", "rbxassetid://123859861389436" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://99748607832316",
			"rbxassetid://129579574885973",
			"rbxassetid://100847549836451",
			"rbxassetid://76064606721765"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4, ColorKey = 3, Opacity = true }
		}
	},
	{
		Content = {
			"rbxassetid://126633076743696",
			"rbxassetid://96246798817206",
			"rbxassetid://103722095496424",
			"rbxassetid://131838049774115"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4, ColorKey = 3, Opacity = true }
		}
	},
	{
		Content = {
			"rbxassetid://83212702104424",
			"rbxassetid://76749015914396",
			"rbxassetid://85750509876092",
			"rbxassetid://106578881483329"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4, ColorKey = 3, Opacity = true }
		}
	},
	{
		Content = {
			"rbxassetid://84069686202910",
			"rbxassetid://75640672134334",
			"rbxassetid://114887453090337",
			"rbxassetid://95701003012721",
			"rbxassetid://94362627703688"
		},
		Gender = "Feminine",
		Locked = "DEV-DPS-Chic-Boutique",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 },
			{ ZIndex = 5, ColorKey = 3, Opacity = true }
		}
	},
	{
		Content = {
			"rbxassetid://92262018138035",
			"rbxassetid://86638199744571",
			"rbxassetid://135312083201694",
			"rbxassetid://117546515547248"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://96724187629787", "rbxassetid://137566998746852", "rbxassetid://93869184455788" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://102150100299326", "rbxassetid://87147296789809", "rbxassetid://82404282535873" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://97760291158476", "rbxassetid://80483290019792" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2 }
		}
	},
	{
		Content = { "rbxassetid://107365148492870", "rbxassetid://89906382866859", "rbxassetid://123002155285355" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 2 }
		}
	},
	{
		Content = { "rbxassetid://138089447111811", "rbxassetid://111697752200576", "rbxassetid://125009476375888" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2 },
			{ ZIndex = 3 }
		}
	},
	{
		Content = {
			"rbxassetid://101533239196519",
			"rbxassetid://96394197616035",
			"rbxassetid://139049910854153",
			"rbxassetid://95101945065974"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 2 }
		}
	},
	{
		Content = { "rbxassetid://98156305243344", "rbxassetid://128370613199859", "rbxassetid://138561269011002" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://72774397612087", "rbxassetid://111197882965009" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2 }
		}
	},
	{
		Content = {
			"rbxassetid://130772134362959",
			"rbxassetid://77192363057033",
			"rbxassetid://91333379104715",
			"rbxassetid://129232868219678"
		},
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 2 }
		}
	},
	{
		Content = {
			"rbxassetid://95906231156775",
			"rbxassetid://71929258611886",
			"rbxassetid://78603909632315",
			"rbxassetid://71198368745685"
		},
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 2 }
		}
	},
	{
		Content = { "rbxassetid://91642383255156", "rbxassetid://111421291775914", "rbxassetid://72116757252481" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://70848637629510", "rbxassetid://123008798675713" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2 }
		}
	},
	{
		Content = { "rbxassetid://110072621233247", "rbxassetid://130581364435967" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2 }
		}
	},
	{
		Content = { "rbxassetid://87743923531599", "rbxassetid://73688400527662", "rbxassetid://133519853402403" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2 },
			{ ZIndex = 3 }
		}
	},
	{
		Content = { "rbxassetid://76384168139862", "rbxassetid://117569063462634", "rbxassetid://90397996429155" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://107912763430570", "rbxassetid://122458414288560", "rbxassetid://113602358684805" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://138148382495999",
			"rbxassetid://104280369647935",
			"rbxassetid://87082954025300",
			"rbxassetid://140450970286619"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4, ColorKey = 3 }
		}
	},
	{
		Content = { "rbxassetid://117290190393572", "rbxassetid://117103255599675", "rbxassetid://128741004355299" },
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK"
	},
	{
		Content = {
			"rbxassetid://86733515183037",
			"rbxassetid://84335013359067",
			"rbxassetid://120210307675853",
			"rbxassetid://89811999610044"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4, ColorKey = 3 }
		}
	},
	{
		Content = { "rbxassetid://139964999738323", "rbxassetid://79766924835698" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2 }
		}
	},
	{
		Content = { "rbxassetid://123506623510226", "rbxassetid://118515373056777", "rbxassetid://109878442983761" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2, ColorKey = 2 },
			{ ZIndex = 3, ColorKey = 3 }
		}
	},
	{
		Content = { "rbxassetid://113601146503485", "rbxassetid://128465519077278", "rbxassetid://111473951428165" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2, ColorKey = 2 },
			{ ZIndex = 3, ColorKey = 3 }
		}
	},
	{
		Content = {
			"rbxassetid://81352818330430",
			"rbxassetid://83880497253692",
			"rbxassetid://123455272743163",
			"rbxassetid://83499708640183"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://76195813260670", "rbxassetid://96773862036628", "rbxassetid://116970374772833" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://133143493761849", "rbxassetid://139852800428668", "rbxassetid://76636504628173" },
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2, ColorKey = 2 },
			{ ZIndex = 3, ColorKey = 3 }
		}
	},
	{
		Content = { "rbxassetid://130973322025928", "rbxassetid://101383538021673", "rbxassetid://71036465929752" },
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2, ColorKey = 2 },
			{ ZIndex = 3, ColorKey = 3 }
		}
	},
	{
		Content = { "rbxassetid://132693029462542", "rbxassetid://126110519409739", "rbxassetid://71327473345280" },
		Gender = "Masculine"
	},
	{
		Content = {
			"rbxassetid://94635872798216",
			"rbxassetid://96963498192610",
			"rbxassetid://104322857285886",
			"rbxassetid://118557141919951"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2, ColorKey = 2 },
			{ ZIndex = 3 }
		}
	},
	{
		Content = {
			"rbxassetid://104736311785355",
			"rbxassetid://111848450045611",
			"rbxassetid://139820938762265",
			"rbxassetid://127288897500228"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 2 },
			{ ZIndex = 2 },
			{ ZIndex = 3, ColorKey = 1 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://127171007056814", "rbxassetid://121034326784988", "rbxassetid://139087570228863" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://128194654750398", "rbxassetid://79082717178366", "rbxassetid://137202711031985" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://74424056451993", "rbxassetid://132516902336063", "rbxassetid://123202143710469" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://104637825533800", "rbxassetid://94426631405949", "rbxassetid://113971125169838" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://99061871430248",
			"rbxassetid://74324097398236",
			"rbxassetid://74336319196459",
			"rbxassetid://115464288994985"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://126931961221335", "rbxassetid://80515251420328", "rbxassetid://130405812753562" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://91611871550929", "rbxassetid://125088369535682", "rbxassetid://140465835577545" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://134817588641084", "rbxassetid://102355635015155", "rbxassetid://119393584088528" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://109243024858801", "rbxassetid://79799172343938", "rbxassetid://107948980470943" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://102867583297505",
			"rbxassetid://72411375700605",
			"rbxassetid://106201990167816",
			"rbxassetid://107066710736952"
		},
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 4 },
			{ ZIndex = 4, ColorKey = 3, Opacity = true }
		}
	},
	{
		Content = {
			"rbxassetid://103660492872477",
			"rbxassetid://122056264676849",
			"rbxassetid://121157690751669",
			"rbxassetid://139269845121482"
		},
		Gender = "Masculine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3, ColorKey = 2 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://130951497175259", "rbxassetid://83320178824298", "rbxassetid://99513916123256" },
		Gender = "Masculine"
	},
	{
		Content = {
			"rbxassetid://81326018304345",
			"rbxassetid://114147535320835",
			"rbxassetid://114842485085756",
			"rbxassetid://71445599765382"
		},
		Gender = "Feminine",
		Locked = "S26-Makeup-Carnival",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 3, Opacity = true }
		}
	},
	{
		Content = { "rbxassetid://130425990699824", "rbxassetid://88918273295121", "rbxassetid://112969706216491" },
		Gender = "Feminine",
		Locked = "S26-Makeup-Mermaid"
	},
	{
		Content = { "rbxassetid://135391293376605", "rbxassetid://106139820385836", "rbxassetid://124108440142205" },
		Gender = "Feminine",
		Locked = "S26-Makeup-Ocean"
	},
	{
		Content = {
			"rbxassetid://134852572718412",
			"rbxassetid://102401884518188",
			"rbxassetid://78208659547074",
			"rbxassetid://121947989961163"
		},
		Gender = "Feminine",
		Locked = "Exclusive-5Star-FD-Winter-Rose",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1 },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 3, Opacity = true }
		}
	},
	{
		Content = { "rbxassetid://92223541951807", "rbxassetid://93524979615887", "rbxassetid://112886387288037" },
		Gender = "Feminine",
		Locked = "Exclusive-5Star-FD-Lovely-Hearts"
	},
	{
		Content = { "rbxassetid://129726166508583", "rbxassetid://116077059185423" },
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1 },
			{ ZIndex = 2 }
		}
	},
	{
		Content = {
			"rbxassetid://102625790336955",
			"rbxassetid://106504401057126",
			"rbxassetid://90654653913004",
			"rbxassetid://130860353174505"
		},
		Gender = "Feminine",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 2, PieceName = "Teeth" },
			{ ZIndex = 3, ColorKey = 1 },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://118777126819374", "rbxassetid://131233934199474", "rbxassetid://120948715547466" },
		Gender = "Feminine"
	},
	{
		Content = {
			"rbxassetid://89980052837775",
			"rbxassetid://106903550504279",
			"rbxassetid://125180104519990",
			"rbxassetid://99924400141241",
			"rbxassetid://88412043246005"
		},
		Gender = "Feminine",
		Locked = "Exclusive-5Star-FD-Sweet-Romance",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1, PieceName = "Lips" },
			{ ZIndex = 3, ColorKey = 2, PieceName = "Heart Details 1", Opacity = true },
			{ ZIndex = 4, ColorKey = 3, PieceName = "Heart Details 2", Opacity = true },
			{ ZIndex = 5, ColorKey = 4, PieceName = "Gloss", Opacity = true }
		}
	},
	{
		Content = { "rbxassetid://77737676924757", "rbxassetid://81375551520138", "rbxassetid://113773738655633" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Acubi-Chic"
	},
	{
		Content = { "rbxassetid://84388524357988", "rbxassetid://120894494086086", "rbxassetid://129213836804924" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Choco-Sweetie"
	},
	{
		Content = {
			"rbxassetid://97139024567012",
			"rbxassetid://111441399114339",
			"rbxassetid://90564508858856",
			"rbxassetid://91922188407300"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Office-Siren",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1, PieceName = "Lips" },
			{ ZIndex = 3, ColorKey = 2, PieceName = "Leopard Print", Opacity = true },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://84720131125372", "rbxassetid://118635516102389", "rbxassetid://104469804016855" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Disco-Diva"
	},
	{
		Content = {
			"rbxassetid://124726357681089",
			"rbxassetid://119595719043379",
			"rbxassetid://116522500560941",
			"rbxassetid://121789650473102"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Decora-Cutie",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1, PieceName = "Lips" },
			{ ZIndex = 3, ColorKey = 2, PieceName = "Lips 2" },
			{ ZIndex = 4 }
		}
	},
	{
		Content = {
			"rbxassetid://127860953866740",
			"rbxassetid://127966718670360",
			"rbxassetid://94571635289281",
			"rbxassetid://112540615537935"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Scene-Gal",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1, PieceName = "Lips" },
			{ ZIndex = 3, ColorKey = 2, PieceName = "Piercing", Opacity = true },
			{ ZIndex = 4 }
		}
	},
	{
		Content = {
			"rbxassetid://124345448250379",
			"rbxassetid://97225072156111",
			"rbxassetid://131120831106323",
			"rbxassetid://109916195324874"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Pastel-Goth",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1, PieceName = "Lips" },
			{ ZIndex = 3 },
			{ ZIndex = 4, ColorKey = 2, PieceName = "Piercing", Opacity = true }
		}
	},
	{
		Content = { "rbxassetid://126413904991623", "rbxassetid://81565565769714", "rbxassetid://85388903580854" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Enchanted-Maiden"
	},
	{
		Content = {
			"rbxassetid://82978200935739",
			"rbxassetid://106263072100654",
			"rbxassetid://99380475599026",
			"rbxassetid://124571308721340"
		},
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Nurse-Julie",
		MakeupLayers = {
			{ ZIndex = 1 },
			{ ZIndex = 2, ColorKey = 1, PieceName = "Lips" },
			{ ZIndex = 3, ColorKey = 2, Opacity = true },
			{ ZIndex = 4 }
		}
	},
	{
		Content = { "rbxassetid://107740025099511", "rbxassetid://113092419646715", "rbxassetid://103868202326172" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Nelly",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1, PieceName = "Lips" },
			{ ZIndex = 2, ColorKey = 2, PieceName = "Lips 2" },
			{ ZIndex = 3 }
		}
	}
}
CustomMakeup.Features.Eyebrows = {
	{ Content = "rbxassetid://14997218168", Gender = "Feminine" },
	{ Content = "rbxassetid://15224260477", Gender = "Feminine" },
	{ Content = "rbxassetid://15355518425", Gender = "Feminine" },
	{ Content = "rbxassetid://15355646614", Gender = "Feminine" },
	{ Content = "rbxassetid://15437757933", Gender = "Feminine" },
	{ Content = "rbxassetid://15437933701", Gender = "Feminine" },
	{ Content = "rbxassetid://15437935481", Gender = "Feminine" },
	{ Content = "rbxassetid://15437938124", Gender = "Feminine" },
	{ Content = "rbxassetid://15525242142", Gender = "Feminine" },
	{ Content = "rbxassetid://15525319622", Gender = "Feminine" },
	{ Content = "rbxassetid://15773512606", Gender = "Masculine" },
	{ Content = "rbxassetid://15771941254", Gender = "Masculine" },
	{ Content = "rbxassetid://15652030617", Gender = "Feminine" },
	{ Content = "rbxassetid://16077069810", Gender = "Feminine" },
	{ Content = "rbxassetid://16077150832", Gender = "Feminine" },
	{ Content = "rbxassetid://16331520578", Gender = "Feminine" },
	{ Content = "rbxassetid://16524020750", Gender = "Feminine" },
	{ Content = "rbxassetid://16523513690", Gender = "Feminine" },
	{ Content = "rbxassetid://16544348524", Gender = "Feminine" },
	{ Content = "rbxassetid://16544451887", Gender = "Feminine" },
	{ Content = "rbxassetid://16671761907", Gender = "Feminine" },
	{ Content = "rbxassetid://16705891088", Gender = "Masculine" },
	{ Content = "rbxassetid://16716020932", Gender = "Feminine" },
	{ Content = "rbxassetid://16742522841", Gender = "Feminine" },
	{ Content = "rbxassetid://16748900748", Gender = "Feminine" },
	{ Content = "rbxassetid://16856151469", Gender = "Feminine" },
	{ Content = "rbxassetid://16857592136", Gender = "Feminine" },
	{ Content = "rbxassetid://16912755304", Gender = "Feminine" },
	{ Content = "rbxassetid://16925494362", Gender = "Feminine" },
	{ Content = "rbxassetid://16929141754", Gender = "Feminine" },
	{ Content = "rbxassetid://17161662353", Gender = "Feminine" },
	{ Content = "rbxassetid://17162510361", Gender = "Masculine" },
	{ Content = "rbxassetid://17217373239", Gender = "Feminine" },
	{ Content = "rbxassetid://17429286984", Gender = "Feminine" },
	{ Content = "rbxassetid://17434570780", Gender = "Feminine" },
	{ Content = "rbxassetid://17438619452", Gender = "Feminine" },
	{ Content = "rbxassetid://17444080757", Gender = "Feminine" },
	{ Content = "rbxassetid://17481383266", Gender = "Feminine" },
	{ Content = "rbxassetid://17500344717", Gender = "Feminine" },
	{ Content = "rbxassetid://17500429687", Gender = "Feminine" },
	{ Content = "rbxassetid://17809949237", Gender = "Feminine" },
	{ Content = "rbxassetid://17810008596", Gender = "Feminine" },
	{ Content = "rbxassetid://17810057443", Gender = "Feminine" },
	{ Content = "rbxassetid://18235569285", Gender = "Masculine" },
	{ Content = "rbxassetid://18235615167", Gender = "Masculine" },
	{ Content = "rbxassetid://18662486913", Gender = "Feminine" },
	{ Content = "rbxassetid://18663003569", Gender = "Feminine" },
	{ Content = "rbxassetid://18663109733", Gender = "Feminine" },
	{ Content = "rbxassetid://18727039164", Gender = "Feminine" },
	{ Content = "rbxassetid://18727442737", Gender = "Feminine" },
	{ Content = "rbxassetid://18749845387", Gender = "Masculine" },
	{ Content = "rbxassetid://18907129566", Gender = "Feminine" },
	{ Content = "rbxassetid://18935297930", Gender = "Feminine" },
	{ Content = "rbxassetid://74265244503559", Gender = "Feminine" },
	{ Content = "rbxassetid://78541821651791", Gender = "Feminine" },
	{ Content = "rbxassetid://110764648346854", Gender = "Feminine" },
	{ Content = "rbxassetid://122078878774355", Gender = "Feminine" },
	{ Content = "rbxassetid://103276024800820", Gender = "Feminine" },
	{ Content = "rbxassetid://75367686755986", Gender = "Feminine" },
	{ Content = "rbxassetid://119207778151357", Gender = "Masculine" },
	{ Content = "rbxassetid://106590686940902", Gender = "Feminine" },
	{ Content = "rbxassetid://85819397212519", Gender = "Feminine" },
	{ Content = "rbxassetid://126646661632221", Gender = "Feminine" },
	{ Content = "rbxassetid://99337170884659", Gender = "Masculine" },
	{ Content = "rbxassetid://95050311703401", Gender = "Feminine" },
	{ Content = "rbxassetid://75431844500842", Gender = "Feminine" },
	{ Content = "rbxassetid://122546280086175", Gender = "Masculine" },
	{ Content = "rbxassetid://93684866982046", Gender = "Feminine" },
	{ Content = "rbxassetid://105782137219831", Gender = "Masculine" },
	{ Content = "rbxassetid://74384250057540", Gender = "Feminine" },
	{ Content = "rbxassetid://79470945315494", Gender = "Feminine" },
	{ Content = "rbxassetid://76931567577725", Gender = "Feminine" },
	{ Content = "rbxassetid://116434113184715", Gender = "Feminine" },
	{ Content = "rbxassetid://126528943167457", Gender = "Feminine" },
	{ Content = "rbxassetid://89863613930844", Gender = "Feminine" },
	{ Content = "rbxassetid://125225683716994", Gender = "Feminine" },
	{ Content = "rbxassetid://107654345429156", Gender = "Feminine" },
	{ Content = "rbxassetid://90248426545852", Gender = "Feminine" },
	{ Content = "rbxassetid://79921230875593", Gender = "Masculine" },
	{ Content = "rbxassetid://114482076173387", Gender = "Masculine" },
	{ Content = "rbxassetid://132220022798497", Gender = "Feminine" },
	{ Content = "rbxassetid://76954422339062", Gender = "Feminine" },
	{ Content = "rbxassetid://75806160397904", Gender = "Feminine" },
	{ Content = "rbxassetid://114932340848893", Gender = "Feminine" },
	{ Content = "rbxassetid://135840537246877", Gender = "Feminine" },
	{ Content = "rbxassetid://97822578603952", Gender = "Feminine" },
	{ Content = "rbxassetid://76297394558161", Gender = "Masculine" },
	{ Content = "rbxassetid://117785146804716", Gender = "Masculine" },
	{ Content = "rbxassetid://79382233542956", Gender = "Masculine" },
	{ Content = "rbxassetid://90295112548553", Gender = "Feminine" },
	{ Content = "rbxassetid://111551573075936", Gender = "Feminine" },
	{ Content = "rbxassetid://130095796534696", Gender = "Feminine" },
	{ Content = "rbxassetid://117827142057597", Gender = "Feminine" },
	{ Content = "rbxassetid://120701796194422", Gender = "Feminine" },
	{ Content = "rbxassetid://73044111465068", Gender = "Feminine" },
	{ Content = "rbxassetid://100730041192314", Gender = "Feminine" },
	{ Content = "rbxassetid://136107276373802", Gender = "Feminine" },
	{ Content = "rbxassetid://136882640250426", Gender = "Feminine" },
	{ Content = "rbxassetid://134456123925336", Gender = "Feminine" },
	{ Content = "rbxassetid://83240194047599", Gender = "Feminine" },
	{ Content = "rbxassetid://121528110119598", Gender = "Feminine" },
	{ Content = "rbxassetid://130810576876646", Gender = "Feminine" },
	{ Content = "rbxassetid://94520724181166", Gender = "Feminine" },
	{ Content = "rbxassetid://136980197351125", Gender = "Feminine" },
	{ Content = "rbxassetid://95298305693058", Gender = "Feminine" },
	{ Content = "rbxassetid://70580585892627", Gender = "Feminine" },
	{ Content = "rbxassetid://113783243384937", Gender = "Feminine" },
	{ Content = "rbxassetid://113656243432546", Gender = "Feminine" },
	{ Content = "rbxassetid://74852621161562", Gender = "Feminine" },
	{ Content = "rbxassetid://136821685705854", Gender = "Feminine" },
	{ Content = "rbxassetid://98385827223827", Gender = "Feminine" },
	{ Content = "rbxassetid://133003862752743", Gender = "Feminine" },
	{ Content = "rbxassetid://103451364232022", Gender = "Feminine" },
	{ Content = "rbxassetid://126236282529914", Gender = "Feminine" },
	{ Content = "rbxassetid://92527154602348", Gender = "Feminine" },
	{ Content = "rbxassetid://127665330736279", Gender = "Feminine" },
	{
		Content = "rbxassetid://77602037748092",
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Y2K-Popstar"
	},
	{
		Content = "rbxassetid://130879595595644",
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Chic-Academia"
	},
	{
		Content = "rbxassetid://80799508891169",
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Dreamy-Sparkle"
	},
	{
		Content = "rbxassetid://80793385740281",
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Lovely-Valentine"
	},
	{
		Content = "rbxassetid://98462502379193",
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Gala-Girl"
	},
	{
		Content = "rbxassetid://138285688788983",
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Lana"
	},
	{
		Content = "rbxassetid://140263017902598",
		Gender = "Feminine",
		Locked = "Exclusive-S1-MuP-Lina"
	},
	{ Content = "rbxassetid://107645721269417", Gender = "Feminine" },
	{ Content = "rbxassetid://80578710278367", Gender = "Masculine" },
	{ Content = "rbxassetid://76415431864591", Gender = "Feminine" },
	{ Content = "rbxassetid://84314001940261", Gender = "Feminine" },
	{ Content = "rbxassetid://98024431548381", Gender = "Feminine" },
	{ Content = "rbxassetid://93171670506595", Gender = "Feminine" },
	{ Content = "rbxassetid://112020501961781", Gender = "Masculine" },
	{ Content = "rbxassetid://78106058612166", Gender = "Masculine" },
	{ Content = "rbxassetid://85563229883394", Gender = "Feminine" },
	{ Content = "rbxassetid://101053459931521", Gender = "Feminine" },
	{ Content = "rbxassetid://96066689630400", Gender = "Feminine" },
	{ Content = "rbxassetid://87358983418415", Gender = "Masculine" },
	{ Content = "rbxassetid://96224855585214", Gender = "Feminine" },
	{ Content = "rbxassetid://103744035782919", Gender = "Feminine" },
	{ Content = "rbxassetid://94146268972492", Gender = "Feminine", Locked = "H25-Makeup-Cyclops" },
	{ Content = "rbxassetid://113550634047323", Gender = "Feminine", Locked = "H25-Makeup-Snake" },
	{
		Content = "rbxassetid://91279078739792",
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Magical-Girl"
	},
	{
		Content = "rbxassetid://79841989501533",
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Serena"
	},
	{
		Content = "rbxassetid://121273772018815",
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Gothic-Romance"
	},
	{
		Content = "rbxassetid://135035461834253",
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Chic-Cowgirl"
	},
	{
		Content = "rbxassetid://115579643292039",
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Bubblegum-Gal"
	},
	{
		Content = "rbxassetid://98470625670003",
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Stylish-Streetware"
	},
	{ Content = "rbxassetid://119755329574541", Gender = "Feminine" },
	{ Content = "rbxassetid://124501531929370", Gender = "Feminine" },
	{ Content = "rbxassetid://134283035802920", Gender = "Feminine" },
	{
		Content = "rbxassetid://139363757866875",
		Gender = "Feminine",
		Locked = "BubbleGamFashionDoll"
	},
	{ Content = "rbxassetid://96650937493178", Gender = "Masculine" },
	{ Content = "rbxassetid://110188371930395", Gender = "Masculine" },
	{
		Content = "rbxassetid://103940079659490",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK"
	},
	{
		Content = "rbxassetid://112827758684771",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK"
	},
	{
		Content = "rbxassetid://92864777134750",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK"
	},
	{ Content = "rbxassetid://104194913153241", Gender = "Feminine" },
	{ Content = "rbxassetid://131811227156026", Gender = "Feminine" },
	{ Content = "rbxassetid://131860127224457", Gender = "Masculine" },
	{ Content = "rbxassetid://125385007749121", Gender = "Masculine" },
	{ Content = "rbxassetid://132297149308455", Gender = "Feminine" },
	{ Content = "rbxassetid://70902346931453", Gender = "Feminine" },
	{ Content = "rbxassetid://128170367958401", Gender = "Feminine", Locked = "W25-Makeup-Cutesy" },
	{
		Content = "rbxassetid://135549316172876",
		Gender = "Feminine",
		Locked = "W25-Makeup-Candycane"
	},
	{ Content = "rbxassetid://106569891297187", Gender = "Feminine" },
	{
		Content = "rbxassetid://129278252933884",
		Gender = "Feminine",
		Locked = "Exclusive-5Star-FD-Stardust-Softie"
	},
	{
		Content = { "rbxassetid://101740530715386", "rbxassetid://135466945788410" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://99862942164947", "rbxassetid://74057543135023" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://80065730203487", "rbxassetid://80311853224872" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://105975371084063", "rbxassetid://102311017723194" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://112905701762938", "rbxassetid://93835465794463" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://74858697022170", "rbxassetid://105372181491815" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://75168717095144", "rbxassetid://106904834697342" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://70784159302804", "rbxassetid://99939885223270" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://120282185752233", "rbxassetid://108398283146943" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://82558449741976", "rbxassetid://91755673924721" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://115252146305819", "rbxassetid://123569968471710" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://84367425655840", "rbxassetid://72679478916168" },
		Gender = "Masculine"
	},
	{ Content = "rbxassetid://72581804330247", Gender = "Feminine" },
	{ Content = "rbxassetid://110741718418454", Gender = "Feminine" },
	{
		Content = { "rbxassetid://117867750727265", "rbxassetid://109085746380566" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://138895176838610", "rbxassetid://116300347494250", "rbxassetid://108541537429132" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://111162911822082", Gender = "Masculine" },
	{ Content = "rbxassetid://110456502629660", Gender = "Feminine" },
	{ Content = "rbxassetid://134661794657636", Gender = "Feminine" },
	{ Content = "rbxassetid://105173848829755", Gender = "Feminine" },
	{
		Content = { "rbxassetid://111630895912257", "rbxassetid://77383838259172" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://119736305602200", "rbxassetid://122848752694137" },
		Gender = "Feminine",
		Locked = "DEV-DPS-Chic-Boutique"
	},
	{ Content = "rbxassetid://101279387477208", Gender = "Feminine" },
	{ Content = "rbxassetid://134732362263665", Gender = "Feminine" },
	{ Content = "rbxassetid://139467404931326", Gender = "Feminine" },
	{ Content = "rbxassetid://80855308815324", Gender = "Feminine" },
	{
		Content = { "rbxassetid://78333836191747", "rbxassetid://131313032270885", "rbxassetid://115393000612647" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://95952191886678", "rbxassetid://90640932733016" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://122325202359970", Gender = "Feminine" },
	{ Content = "rbxassetid://99592343981550", Gender = "Feminine" },
	{ Content = "rbxassetid://83055527696001", Gender = "Masculine" },
	{ Content = "rbxassetid://87229244685532", Gender = "Masculine" },
	{ Content = "rbxassetid://124475284325253", Gender = "Feminine" },
	{ Content = "rbxassetid://84769515660996", Gender = "Feminine" },
	{ Content = "rbxassetid://93920832803088", Gender = "Feminine" },
	{ Content = "rbxassetid://97909761783244", Gender = "Feminine" },
	{ Content = "rbxassetid://125346752878073", Gender = "Feminine" },
	{ Content = "rbxassetid://74128565165103", Gender = "Feminine" },
	{
		Content = "rbxassetid://78230606565313",
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK"
	},
	{
		Content = "rbxassetid://115698774191939",
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK"
	},
	{
		Content = "rbxassetid://128915477944175",
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK"
	},
	{ Content = "rbxassetid://88972424745107", Gender = "Feminine" },
	{ Content = "rbxassetid://89008752377379", Gender = "Feminine" },
	{ Content = "rbxassetid://134667064031629", Gender = "Feminine" },
	{ Content = "rbxassetid://130281238590380", Gender = "Feminine" },
	{ Content = "rbxassetid://136941317415607", Gender = "Masculine" },
	{ Content = "rbxassetid://103599335907019", Gender = "Masculine" },
	{ Content = "rbxassetid://106621171406404", Gender = "Feminine" },
	{ Content = "rbxassetid://129974794982086", Gender = "Feminine" },
	{ Content = "rbxassetid://122840227114567", Gender = "Feminine" },
	{ Content = "rbxassetid://81210126403565", Gender = "Feminine" },
	{ Content = "rbxassetid://99760326573918", Gender = "Feminine" },
	{
		Content = { "rbxassetid://81025084482403", "rbxassetid://135244735243159" },
		Gender = "Feminine"
	},
	{
		Content = { "rbxassetid://75534058982884", "rbxassetid://128313199747566" },
		Gender = "Feminine"
	},
	{ Content = "rbxassetid://81732185545671", Gender = "Masculine" },
	{ Content = "rbxassetid://137174717521086", Gender = "Masculine" },
	{
		Content = { "rbxassetid://134788586293204", "rbxassetid://100722074907837" },
		Gender = "Masculine"
	},
	{
		Content = { "rbxassetid://94478024866602", "rbxassetid://109969106868316" },
		Gender = "Feminine",
		Locked = "S26-Makeup-Ocean"
	},
	{ Content = "rbxassetid://92062837404324", Gender = "Feminine" },
	{ Content = "rbxassetid://114103853370821", Gender = "Feminine" },
	{ Content = "rbxassetid://124956571067863", Gender = "Feminine" },
	{
		Content = { "rbxassetid://130201290706879", "rbxassetid://115061162832829" },
		Gender = "Feminine",
		Locked = "Exclusive-5Star-FD-Sweet-Romance"
	},
	{
		Content = "rbxassetid://104503127619669",
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Acubi-Chic"
	},
	{
		Content = "rbxassetid://118500221363455",
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Choco-Sweetie"
	},
	{
		Content = "rbxassetid://105544984023551",
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Office-Siren"
	},
	{
		Content = { "rbxassetid://106827155523704", "rbxassetid://134801481391490" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Disco-Diva"
	},
	{
		Content = { "rbxassetid://74716465045600", "rbxassetid://111196266492376" },
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Decora-Cutie"
	},
	{
		Content = "rbxassetid://108857098198186",
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Scene-Gal"
	},
	{
		Content = "rbxassetid://76663408715253",
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Pastel-Goth"
	},
	{
		Content = "rbxassetid://118968597280078",
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Enchanted-Maiden"
	},
	{
		Content = "rbxassetid://125654180269843",
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Nurse-Julie"
	},
	{
		Content = "rbxassetid://72779775761059",
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Nurse-Julie"
	},
	{
		Content = "rbxassetid://82182887243642",
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Nelly"
	},
	{
		Content = "rbxassetid://74495267687951",
		Gender = "Feminine",
		Locked = "Exclusive-S3-DEV-MSD-Nelly"
	}
}
CustomMakeup.Features.Contour = {
	[1] = { Content = "rbxassetid://17898982546", Gender = "Feminine" },
	[2] = { Content = "rbxassetid://14997298294", Gender = "Feminine" },
	[3] = { Content = "rbxassetid://15771937512", Gender = "Masculine" },
	[4] = { Content = "rbxassetid://15652052951", Gender = "Feminine" },
	[5] = { Content = "rbxassetid://16077067248", Gender = "Feminine" },
	[6] = { Content = "rbxassetid://16242484030", Gender = "Feminine" },
	[7] = { Content = "rbxassetid://16523762930", Gender = "Feminine" },
	[8] = { Content = "rbxassetid://16616765156", Gender = "Feminine" },
	[9] = { Content = "rbxassetid://16671849143", Gender = "Feminine" },
	[10] = { Content = "rbxassetid://16705886669", Gender = "Masculine" },
	[11] = { Content = "rbxassetid://16715969690", Gender = "Masculine" },
	[12] = { Content = "rbxassetid://16742508153", Gender = "Feminine" },
	[13] = { Content = "rbxassetid://16856182948", Gender = "Feminine" },
	[14] = { Content = "rbxassetid://16857605460", Gender = "Feminine" },
	[15] = { Content = "rbxassetid://16912760321", Gender = "Feminine" },
	[16] = { Content = "rbxassetid://16925472845", Gender = "Feminine" },
	[17] = { Content = "rbxassetid://17438598764", Gender = "Neutral" },
	[18] = { Content = "rbxassetid://18235584498", Gender = "Masculine" },
	[19] = { Content = "rbxassetid://18235627776", Gender = "Masculine" },
	[20] = { Content = "rbxassetid://18662663201", Gender = "Feminine" },
	[21] = { Content = "rbxassetid://102269810237426", Gender = "Feminine" },
	[22] = { Content = "rbxassetid://130133963859983", Gender = "Feminine" },
	[23] = { Content = "rbxassetid://136329040521516", Gender = "Feminine" },
	[24] = { Content = "rbxassetid://140732609700213", Gender = "Feminine" },
	[25] = { Content = "rbxassetid://140654949298585", Gender = "Feminine" },
	[26] = { Content = "rbxassetid://126539954773448", Gender = "Feminine" },
	[27] = { Content = "rbxassetid://109644763667133", Gender = "Masculine" },
	[28] = { Content = "rbxassetid://128846629529940", Gender = "Feminine" },
	[29] = { Content = "rbxassetid://120977086838899", Gender = "Feminine" },
	[30] = { Content = "rbxassetid://108112581360956", Gender = "Feminine" },
	[31] = { Content = "rbxassetid://124300113998366", Gender = "Feminine" },
	[32] = { Content = "rbxassetid://119627823845225", Gender = "Feminine" },
	[33] = { Content = "rbxassetid://127911313083898", Gender = "Feminine" },
	[34] = { Content = "rbxassetid://136608250009645", Gender = "Feminine" },
	[35] = { Content = "rbxassetid://130719425231021", Gender = "Feminine" },
	[36] = { Content = "rbxassetid://74968571184755", Gender = "Feminine" },
	[37] = { Content = "rbxassetid://75773427780707", Gender = "Feminine" },
	[38] = { Content = "rbxassetid://134992602637206", Gender = "Feminine" },
	[39] = { Content = "rbxassetid://134992602637206", Gender = "Masculine" },
	[40] = { Content = "rbxassetid://107284773246828", Gender = "Masculine" },
	[41] = { Content = "rbxassetid://97909158135921", Gender = "Feminine" },
	[42] = { Content = "rbxassetid://78942034935197", Gender = "Feminine" },
	[43] = { Content = "rbxassetid://139377389813427", Gender = "Feminine" },
	[44] = { Content = "rbxassetid://81911030033675", Gender = "Feminine" },
	[45] = { Content = "rbxassetid://70625557393207", Gender = "Feminine" },
	[46] = { Content = "rbxassetid://99345081155819", Gender = "Masculine" },
	[47] = { Content = "rbxassetid://104593694836457", Gender = "Feminine" },
	[48] = { Content = "rbxassetid://106839916922781", Gender = "Feminine" },
	[49] = { Content = "rbxassetid://90305827149332", Gender = "Feminine" },
	[50] = { Content = "rbxassetid://134461932640210", Gender = "Feminine" },
	[51] = {
		Content = "rbxassetid://92527854167969",
		Gender = "Feminine",
		Locked = "H25-Makeup-Corpse"
	},
	[52] = {
		Content = "rbxassetid://94550762505619",
		Gender = "Feminine",
		Locked = "Exclusive-S2-DEV-MSD-Gothic-Romance"
	},
	[53] = { Content = "rbxassetid://81464245585064", Gender = "Feminine" },
	[54] = {
		Content = "rbxassetid://122033233505925",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-FDX-Lana"
	},
	[55] = { Content = "rbxassetid://134147706417804", Gender = "Masculine" },
	[56] = {
		Content = "rbxassetid://122765849476969",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK"
	},
	[57] = { Content = "rbxassetid://90955889128135", Gender = "Feminine" },
	[58] = { Content = "rbxassetid://108194927125460", Gender = "Masculine" },
	[59] = { Content = "rbxassetid://96378306353976", Gender = "Feminine" },
	[60] = { Content = "rbxassetid://121877403564290", Gender = "Feminine" },
	[61] = { Content = "rbxassetid://115286392602877", Gender = "Feminine" },
	[62] = { Content = "rbxassetid://104312063120313", Gender = "Feminine" },
	[64] = { Content = "rbxassetid://121205685442280", Gender = "Masculine" },
	[65] = { Content = "rbxassetid://92895955446260", Gender = "Feminine" },
	[66] = { Content = "rbxassetid://125879685258693", Gender = "Feminine" },
	[67] = { Content = "rbxassetid://89533904655247", Gender = "Masculine" },
	[68] = {
		Content = { "rbxassetid://97396934886086", "rbxassetid://127895725454419" },
		Gender = "Feminine"
	},
	[69] = {
		Content = { "rbxassetid://90587233980240", "rbxassetid://115292327630766" },
		Gender = "Feminine"
	},
	[71] = {
		Content = { "rbxassetid://95426643997339", "rbxassetid://99341611719241" },
		Gender = "Masculine"
	}
}
CustomMakeup.Features.Touches = {
	{ Content = "rbxassetid://15355529185", Gender = "Neutral", Category = "Blush" },
	{ Content = "rbxassetid://15355579613", Gender = "Neutral", Category = "Skin" },
	{ Content = "rbxassetid://16896447264", Gender = "Neutral", Category = "Skin" },
	{ Content = "rbxassetid://16929146299", Gender = "Neutral", Category = "Skin" },
	{ Content = "rbxassetid://15437922733", Gender = "Neutral", Category = "Blush" },
	{ Content = "rbxassetid://15652057941", Gender = "Neutral", Category = "Blush" },
	{ Content = "rbxassetid://16077118766", Gender = "Neutral", Category = "Blush" },
	{ Content = "rbxassetid://16241453575", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://16242493103", Gender = "Neutral", Category = "Blush" },
	{ Content = "rbxassetid://16616765156", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://16671849143", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://16857614419", Gender = "Neutral", Category = "Skin" },
	{ Content = "rbxassetid://16856312707", Gender = "Neutral", Category = "Nose" },
	{ Content = "rbxassetid://16866917892", Gender = "Neutral", Category = "Eyeshadows" },
	{ Content = "rbxassetid://16856288069", Gender = "Neutral", Category = "Eyeshadows" },
	{ Content = "rbxassetid://16857262550", Gender = "Neutral", Category = "Eyeshadows" },
	{ Content = "rbxassetid://16857270997", Gender = "Neutral", Category = "Eyeshadows" },
	{ Content = "rbxassetid://16872228335", Gender = "Neutral", Category = "Eyeshadows" },
	{ Content = "rbxassetid://17117653827", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://17117658006", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://17118229357", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://17118600649", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://17118267249", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://17117662363", Gender = "Neutral", Category = "Skin" },
	{ Content = "rbxassetid://17117675693", Gender = "Neutral", Category = "Skin" },
	{ Content = "rbxassetid://17162505184", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://17200641738", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://17161665707", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://17200706457", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://17434581983", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://17438603982", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://17509533397", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://17513159694", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://18177887296", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://18190109244", Gender = "Neutral", Category = "Skin" },
	{ Content = "rbxassetid://18190110882", Gender = "Neutral", Category = "Skin" },
	{ Content = "rbxassetid://18190113029", Gender = "Neutral", Category = "Skin" },
	{ Content = "rbxassetid://18663111843", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://18727237466", Gender = "Neutral", Category = "Blush" },
	{ Content = "rbxassetid://18750933697", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://18751236583", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://75949367791248", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://129110506047714", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://109990663960298", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://76857816545493", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://103859032907809", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://71843766795858", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://85108430177407", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://83626383611468", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://83541340046844", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://89325974285225", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://101222391976452", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://76917770137206", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://127971911175610", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://79120822745768", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://97779916499988", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://91211491024750", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://139798794751868", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://115920286655011", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://131454609725065", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://90684286321999", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://109957763442151", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://118717018081076", Gender = "Neutral", Category = "Skin" },
	{ Content = "rbxassetid://79483409221842", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://78144078681582", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://135279630350291", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://105022636186474", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://108606262606512", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://139338736980104", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://105558199939546", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://70784743654627", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://137822269708244", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://123620851771202", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://80953247120031", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://120009299574000", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://83666599008435", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://91005266009286", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://97738426755690", Gender = "Neutral", Category = "Other" },
	{ Content = "rbxassetid://137630756085278", Gender = "Neutral", Category = "Skin" },
	{ Content = "rbxassetid://125999241130863", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://127990112194525", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://83790016645740", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://103274900084230", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://135795516250252", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://101146356600038", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://94543564324289", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://115194313331090", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://73875778290142", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://139557142933676", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://72940672055367", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://126398738633908", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://138308956755075", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://138930808369211", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://105646410782321", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://83300077963589", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://138308956755075", Gender = "Masculine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://138930808369211", Gender = "Masculine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://105646410782321", Gender = "Masculine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://83300077963589", Gender = "Masculine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://96591059595401", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://123470572813052", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://88137380384804", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://137500012152964", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://139865680180119", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://115705923393392", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://135863642022864", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://115673091458898", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://96631757900611", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://96631757900611", Gender = "Masculine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://125676022614555", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://125676022614555", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://114709397602839", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://102587009738192", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://97404786257597", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://112152690678574", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://102587009738192", Gender = "Masculine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://97404786257597", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://106842147710233", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://106842147710233", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://98087775351503", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://111584369627909", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://84222655872088", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://134211386308945", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://133547250189071", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://116240844601322", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://129110040058965", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://123223299857934", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://108838796708922", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://127157823307612", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://74929739370127", Gender = "Feminine", Category = "Eyeshadows" },
	{
		Content = "rbxassetid://122567693460517",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Alune's Makeup Pack"
	},
	{
		Content = "rbxassetid://97736732864104",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Alune's Makeup Pack"
	},
	{
		Content = "rbxassetid://102525409903438",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Alune's Makeup Pack"
	},
	{
		Content = "rbxassetid://97700570415161",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Alune's Makeup Pack"
	},
	{
		Content = "rbxassetid://79399787182751",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Alune's Makeup Pack"
	},
	{
		Content = "rbxassetid://124939663460663",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Alune's Makeup Pack"
	},
	{
		Content = "rbxassetid://105832996893838",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Alune's Makeup Pack"
	},
	{
		Content = "rbxassetid://119292112189200",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Alune's Makeup Pack"
	},
	{
		Content = "rbxassetid://139932007785504",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Alune's Makeup Pack"
	},
	{
		Content = "rbxassetid://130141700603019",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Alune's Makeup Pack"
	},
	{
		Content = "rbxassetid://76702561009168",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Alune's Makeup Pack"
	},
	{ Content = "rbxassetid://123465668225339", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://115439722656779", Gender = "Feminine", Category = "Skin" },
	{ Content = "rbxassetid://90021626370470", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://83948884806670", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://103157375581697", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://92025923958185", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://114050081232394", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://98880559734853", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://86652898427600", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://92295095827082", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://81533176624705", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://93531574462259", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://76513556381500", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://133166543055374", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://140224618766499", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://122975983916021", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://106369832967260", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://111899417453673", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://84847855863334", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://84166840346034", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://112718723371989", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://99326743627064", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://109087642794138", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://85212346376242", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://89205987960730", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://133138260463059", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://111834049931491", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://132411882258598", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://88645267420646", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://119386913073218", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://96777762779042", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://121628845192524", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://101114523923097", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://85713470579267", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://130719425231021", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://103166216107649", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://117714281135611", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://118660045168471", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://119452704409679", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://131504867452727", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://89826958224142", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://126633990330020", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://101914041647411", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://72806671235738", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://103572383123892", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://95707717846000", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://81873071490267", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://94474326982497", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://119903936836155", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://90002534218428", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://90002534218428", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://128551097358451", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://128551097358451", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://101502602134802", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://101502602134802", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://92935910811880", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://92935910811880", Gender = "Masculine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://129207125647289", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://129207125647289", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://89504814016346", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://89504814016346", Gender = "Masculine", Category = "Blush" },
	{ Content = "rbxassetid://111800482560527", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://111800482560527", Gender = "Masculine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://138713208302853", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://138713208302853", Gender = "Masculine", Category = "Eyeshadows" },
	{
		Content = "rbxassetid://116222641112176",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S1-MuP-Y2K-Popstar"
	},
	{
		Content = "rbxassetid://134543702911740",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S1-MuP-Y2K-Popstar"
	},
	{
		Content = "rbxassetid://130074581767739",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S1-MuP-Y2K-Popstar"
	},
	{
		Content = "rbxassetid://107084106355729",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S1-MuP-Chic-Academia"
	},
	{
		Content = "rbxassetid://133357708700459",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S1-MuP-Chic-Academia"
	},
	{
		Content = "rbxassetid://130706691225418",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S1-MuP-Chic-Academia"
	},
	{
		Content = "rbxassetid://119314613047229",
		Gender = "Feminine",
		Category = "Skin",
		Locked = "Exclusive-S1-MuP-Chic-Academia"
	},
	{
		Content = "rbxassetid://116522084854288",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S1-MuP-Dreamy-Sparkle"
	},
	{
		Content = "rbxassetid://101610267376088",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S1-MuP-Dreamy-Sparkle"
	},
	{
		Content = "rbxassetid://112343071416079",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S1-MuP-Dreamy-Sparkle"
	},
	{
		Content = "rbxassetid://74897893268404",
		Gender = "Feminine",
		Category = "Skin",
		Locked = "Exclusive-S1-MuP-Dreamy-Sparkle"
	},
	{
		Content = "rbxassetid://83812525192040",
		Gender = "Feminine",
		Category = "Skin",
		Locked = "Exclusive-S1-MuP-Dreamy-Sparkle"
	},
	{
		Content = "rbxassetid://106393090100689",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S1-MuP-Dreamy-Sparkle"
	},
	{
		Content = "rbxassetid://83423459740707",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S1-MuP-Dreamy-Sparkle"
	},
	{
		Content = "rbxassetid://84400256385401",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S1-MuP-Tropical-Summer"
	},
	{
		Content = "rbxassetid://76075163485792",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S1-MuP-Tropical-Summer"
	},
	{
		Content = "rbxassetid://137408066295259",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S1-MuP-Sweet-Romance"
	},
	{
		Content = "rbxassetid://123685934676696",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S1-MuP-Sweet-Romance"
	},
	{
		Content = "rbxassetid://119684056201740",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S1-MuP-Sweet-Romance"
	},
	{
		Content = "rbxassetid://132601310844816",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S1-MuP-Sweet-Romance"
	},
	{
		Content = "rbxassetid://88375968955948",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S1-MuP-Stardust-Softie"
	},
	{
		Content = "rbxassetid://94616928276787",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S1-MuP-Stardust-Softie"
	},
	{
		Content = "rbxassetid://114165196005123",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S1-MuP-Stardust-Softie"
	},
	{
		Content = "rbxassetid://99569315386999",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S1-MuP-Lovely-Valentine"
	},
	{
		Content = "rbxassetid://138953764774132",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S1-MuP-Lovely-Valentine"
	},
	{
		Content = "rbxassetid://106846528141213",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S1-MuP-Lovely-Valentine"
	},
	{
		Content = "rbxassetid://75522365484592",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S1-MuP-Gala-Girl"
	},
	{
		Content = "rbxassetid://126015998677816",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S1-MuP-Gala-Girl"
	},
	{
		Content = "rbxassetid://94189735049028",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S1-MuP-Gala-Girl"
	},
	{
		Content = "rbxassetid://72918953661496",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S1-MuP-Lana"
	},
	{
		Content = "rbxassetid://138564664426514",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S1-MuP-Lana"
	},
	{
		Content = "rbxassetid://100833966158959",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S1-MuP-Lina"
	},
	{
		Content = "rbxassetid://135264543341492",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S1-MuP-Lina"
	},
	{ Content = "rbxassetid://127894950891151", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://72486617893277", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://124984212508208", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://103278959655389", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://96796432770172", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://72504901499849", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://114699805722793", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://77034951533890", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://101852899688614", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://119484085383716", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://88989863095720", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://75849119421960", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://126403794845757", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://96117103390785", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://71352320356109", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://85047717668542", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://137733795818407", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://113433320244536", Gender = "Masculine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://133342548206872", Gender = "Masculine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://78207605916459", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://91237133251084", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://130196674987690", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://114350871009797", Gender = "Masculine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://71367939437335", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://112173177199909", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://99840514634445", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://110433891007837", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://79770998915778", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://133951559582812", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://99196811072500", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://84540132025404", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://107989312780640", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://76248787182266", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://77564542124404", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://81258910289707", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://71384109740580", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://117373150647515", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://109065688639591", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://106044417644404", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://80214284007196", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://121396450635919", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://118316717617600", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://78664683854727", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://96360082854891", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://98298639153796", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://121464777787154", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://103927704750532", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://118606110108440", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://92477864895166", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://121862805696300", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://130211863460421", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://81432432762220", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://70558290205525", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://137699045964363", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://100670751561922", Gender = "Feminine", Category = "Eyeshadows" },
	{
		Content = "rbxassetid://122405058683297",
		Gender = "Feminine",
		Category = "Other",
		Locked = "H25-Makeup-Corpse"
	},
	{
		Content = "rbxassetid://132029786738493",
		Gender = "Feminine",
		Category = "Skin",
		Locked = "H25-Makeup-Corpse"
	},
	{
		Content = "rbxassetid://119090034396178",
		Gender = "Feminine",
		Category = "Eyeshhadows",
		Locked = "H25-Makeup-Corpse"
	},
	{
		Content = "rbxassetid://127608206292500",
		Gender = "Feminine",
		Category = "Eyeshhadows",
		Locked = "H25-Makeup-Corpse"
	},
	{
		Content = "rbxassetid://107239185842175",
		Gender = "Feminine",
		Category = "Other",
		Locked = "H25-Makeup-6-Eyes"
	},
	{
		Content = "rbxassetid://78558805836300",
		Gender = "Feminine",
		Category = "Other",
		Locked = "H25-Makeup-Cyclops"
	},
	{
		Content = "rbxassetid://99761298126001",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "H25-Makeup-Spider"
	},
	{
		Content = "rbxassetid://128878723312561",
		Gender = "Feminine",
		Category = "Skin",
		Locked = "H25-Makeup-Spider"
	},
	{
		Content = "rbxassetid://91567594632050",
		Gender = "Feminine",
		Category = "Other",
		Locked = "H25-Makeup-Spider"
	},
	{
		Content = "rbxassetid://105483966183634",
		Gender = "Feminine",
		Category = "Other",
		Locked = "H25-Makeup-Spider"
	},
	{
		Content = "rbxassetid://136440134140029",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "H25-Makeup-Snake"
	},
	{
		Content = "rbxassetid://72171662172224",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "H25-Makeup-Snake"
	},
	{
		Content = "rbxassetid://82292476878041",
		Gender = "Feminine",
		Category = "Other",
		Locked = "H25-Makeup-Snake"
	},
	{
		Content = "rbxassetid://73024717194030",
		Gender = "Feminine",
		Category = "Skin",
		Locked = "H25-Makeup-Snake"
	},
	{
		Content = "rbxassetid://95301679724821",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Mystic-Mermaid"
	},
	{
		Content = "rbxassetid://101792433141097",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S2-DEV-MSD-Mystic-Mermaid"
	},
	{
		Content = "rbxassetid://97220312364576",
		Gender = "Feminine",
		Category = "Blush",
		Locked = "Exclusive-S2-DEV-MSD-Mystic-Mermaid"
	},
	{
		Content = "rbxassetid://89757968281278",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Mystic-Mermaid"
	},
	{
		Content = "rbxassetid://76917120785509",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Mystic-Mermaid"
	},
	{
		Content = "rbxassetid://82870321900559",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Magical-Girl"
	},
	{
		Content = "rbxassetid://129907329608743",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Magical-Girl"
	},
	{
		Content = "rbxassetid://138529633861260",
		Gender = "Feminine",
		Category = "Blush",
		Locked = "Exclusive-S2-DEV-MSD-Magical-Girl"
	},
	{
		Content = "rbxassetid://113201237733124",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Gothic-Romance"
	},
	{
		Content = "rbxassetid://105138765105892",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S2-DEV-MSD-Gothic-Romance"
	},
	{
		Content = "rbxassetid://96373258233905",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Gothic-Romance"
	},
	{
		Content = "rbxassetid://91875192175986",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Gothic-Romance"
	},
	{
		Content = "rbxassetid://132344736170688",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Denim-Y2K"
	},
	{
		Content = "rbxassetid://140523322462982",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Denim-Y2K"
	},
	{
		Content = "rbxassetid://96046327995277",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S2-DEV-MSD-Denim-Y2K"
	},
	{
		Content = "rbxassetid://87822516616312",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Denim-Y2K"
	},
	{
		Content = "rbxassetid://74687945008175",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Chic-Cowgirl"
	},
	{
		Content = "rbxassetid://105895163507956",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S2-DEV-MSD-Chic-Cowgirl"
	},
	{
		Content = "rbxassetid://135999289049133",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Casual-Softie"
	},
	{
		Content = "rbxassetid://73065270911415",
		Gender = "Feminine",
		Category = "Skin",
		Locked = "Exclusive-S2-DEV-MSD-Casual-Softie"
	},
	{
		Content = "rbxassetid://85739096847659",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S2-DEV-MSD-Casual-Softie"
	},
	{
		Content = "rbxassetid://86337805690391",
		Gender = "Feminine",
		Category = "Blush",
		Locked = "Exclusive-S2-DEV-MSD-Casual-Softie"
	},
	{
		Content = "rbxassetid://82737220361504",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Bubblegum-Gal"
	},
	{
		Content = "rbxassetid://118972967700581",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Bubblegum-Gal"
	},
	{
		Content = "rbxassetid://139801677489437",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Bubblegum-Gal"
	},
	{
		Content = "rbxassetid://124148759758324",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S2-DEV-MSD-Bubblegum-Gal"
	},
	{
		Content = "rbxassetid://74686707754076",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Stylish-Streetware"
	},
	{
		Content = "rbxassetid://112390985654134",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Stylish-Streetware"
	},
	{
		Content = "rbxassetid://94442034110551",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S2-DEV-MSD-Stylish-Streetware"
	},
	{
		Content = "rbxassetid://98528330429084",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S2-DEV-MSD-Style-Showdown-Lana"
	},
	{
		Content = "rbxassetid://92795513869384",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Style-Showdown-Lana"
	},
	{
		Content = "rbxassetid://116755196781522",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Style-Showdown-Lana"
	},
	{
		Content = "rbxassetid://93331038171599",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Serena"
	},
	{
		Content = "rbxassetid://133456890487909",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Serena"
	},
	{
		Content = "rbxassetid://84135986223558",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S2-DEV-MSD-Serena"
	},
	{ Content = "rbxassetid://71844901453644", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://125751913693778", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://108994749239778", Gender = "Feminine", Category = "Skin" },
	{ Content = "rbxassetid://123352279716535", Gender = "Feminine", Category = "Skin" },
	{ Content = "rbxassetid://132347173111506", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://125317925414144", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://124403240975192", Gender = "Feminine", Category = "Eyeshadows" },
	{
		Content = "rbxassetid://105267377705856",
		Gender = "Feminine",
		Category = "Blush",
		Locked = "BubbleGamFashionDoll"
	},
	{
		Content = "rbxassetid://138555367870647",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "BubbleGamFashionDoll"
	},
	{
		Content = "rbxassetid://74165259677469",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "BubbleGamFashionDoll"
	},
	{
		Content = "rbxassetid://84943413165293",
		Gender = "Feminine",
		Category = "Other",
		Locked = "BubbleGamFashionDoll"
	},
	{
		Content = "rbxassetid://135052658011070",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-DEV-FDX-Lana"
	},
	{
		Content = "rbxassetid://106538873244172",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-DEV-FDX-Lana"
	},
	{
		Content = "rbxassetid://89786826457560",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-DEV-FDX-Lana"
	},
	{ Content = "rbxassetid://90729992296536", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://70566637937245", Gender = "Masculine", Category = "Skin" },
	{ Content = "rbxassetid://87087740907471", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://93145513062622", Gender = "Masculine", Category = "Skin" },
	{
		Content = "rbxassetid://125507132972134",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK",
		Category = "Eyeshadows"
	},
	{
		Content = "rbxassetid://78874133940079",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK",
		Category = "Nose"
	},
	{
		Content = "rbxassetid://121424630824959",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK",
		Category = "Eyeshadows"
	},
	{
		Content = "rbxassetid://104811177957770",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK",
		Category = "Skin"
	},
	{
		Content = "rbxassetid://83477431683388",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK",
		Category = "Nose"
	},
	{
		Content = "rbxassetid://89189988141639",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK",
		Category = "Eyeshadows"
	},
	{
		Content = "rbxassetid://114440218077883",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK",
		Category = "Nose"
	},
	{
		Content = "rbxassetid://133632771670088",
		Gender = "Feminine",
		Locked = "Exclusive-DEV-MSD-Halloween-3PK",
		Category = "Other"
	},
	{ Content = "rbxassetid://110560223136114", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://112596329055765", Gender = "Feminine", Category = "Skin" },
	{ Content = "rbxassetid://81520218513911", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://86091917186568", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://76963372787586", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://124295959213557", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://111034344856362", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://110179407534035", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://96233531322357", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://108595894040150", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://99665957104026", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://131416847049224", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://127937070171716", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://91108958587328", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://84692878553148", Gender = "Masculine", Category = "Other" },
	{ Content = "rbxassetid://114700162165847", Gender = "Masculine", Category = "Nose" },
	{ Content = "rbxassetid://95464401922500", Gender = "Feminine", Category = "Skin" },
	{ Content = "rbxassetid://115932474314066", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://102485355512109", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://91934936375444", Gender = "Feminine", Category = "Skin" },
	{ Content = "rbxassetid://119671151162730", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://87620106237223", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://125452720425480", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://130395441495509", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://73250723151999", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://98008457450661", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://111657518457016", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://118189071928446", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://139107081441777", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://77056104964188", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://78045985640675", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://133262065641245", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://86697692166625", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://87200117635609", Gender = "Feminine", Category = "Blush" },
	{ Content = "rbxassetid://110071476554639", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://76486702016632", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://134051312684254", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://89212745024888", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://127143813521937", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://104002120662630", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://123928102191965", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://84402521574315", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://103268390592117", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://113252607937946", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://135199114676737", Gender = "Feminine", Category = "Eyeshadows" },
	{
		Content = "rbxassetid://98528330429084",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S2-DEV-MSD-Style-Showndown-Lana"
	},
	{
		Content = "rbxassetid://92795513869384",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Style-Showndown-Lana"
	},
	{
		Content = "rbxassetid://116755196781522",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Style-Showndown-Lana"
	},
	{
		Content = "rbxassetid://99814770836619",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-5Star-FD-Stardust-Softie"
	},
	{
		Content = "rbxassetid://79300343830146",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-5Star-FD-Stardust-Softie"
	},
	{
		Content = "rbxassetid://119101584605985",
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-5Star-FD-Stardust-Softie"
	},
	{
		Content = { "rbxassetid://139742524750816", "rbxassetid://118596402625081" },
		Gender = "Feminine",
		Category = "Blush"
	},
	{
		Content = { "rbxassetid://85733484583917", "rbxassetid://91305896509027", "rbxassetid://121506299008504" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://120598117543809", "rbxassetid://96553195783121" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://102073045732715", Gender = "Feminine" },
	{ Content = "rbxassetid://127339098030461", Gender = "Feminine", Category = "Eyeshadows" },
	{
		Content = { "rbxassetid://105806003597692", "rbxassetid://73724790226970" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://107561114068591", "rbxassetid://138324667385998" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://120895607818270", "rbxassetid://76309692109280" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://89064627486302", "rbxassetid://104851704158736", "rbxassetid://130508125213830" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://89889581586258", "rbxassetid://138992737013557" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://75499219022073", "rbxassetid://116817900273535" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://117156418508330", Gender = "Feminine", Category = "Other" },
	{
		Content = { "rbxassetid://107259925196992", "rbxassetid://136705735885649", "rbxassetid://94940525274185" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://76121770801341", "rbxassetid://114696132978136" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://88421650124199", "rbxassetid://118732942146806" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://71106763972932", "rbxassetid://79745869807121" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://120872253091179", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://95861002344505", Gender = "Feminine", Category = "Skin" },
	{ Content = "rbxassetid://79019210481136", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://138299220900001", Gender = "Feminine", Category = "Nose" },
	{ Content = "rbxassetid://104501738043100", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://136950324156447", Gender = "Feminine", Category = "Other" },
	{
		Content = { "rbxassetid://92817933920478", "rbxassetid://97042110398794" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://109937373621723", "rbxassetid://108492748783616" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://123156238489814", "rbxassetid://138052469689462" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://106760345194702", "rbxassetid://108866269219941" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://100077116280711", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://105160091720247", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://87321278696731", Gender = "Feminine", Category = "Other" },
	{
		Content = { "rbxassetid://81642962230636", "rbxassetid://73781082980176" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://128243080481992", "rbxassetid://91096031204102" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://76584683885916", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://92442812182211", Gender = "Feminine", Category = "Eyeshadows" },
	{
		Content = { "rbxassetid://117235688421552", "rbxassetid://110380392565159" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://78564518233287", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://77438386260845", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://100584437041908", "rbxassetid://89430144988174" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://73180407279907", Gender = "Feminine", Category = "Other" },
	{
		Content = { "rbxassetid://112245504203853", "rbxassetid://84994632047174" },
		Gender = "Feminine",
		Category = "Blush"
	},
	{
		Content = {
			"rbxassetid://124074962353157",
			"rbxassetid://110439060140339",
			"rbxassetid://82972390194519",
			"rbxassetid://93957447718914"
		},
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://92454613859892", "rbxassetid://73904284222997" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://107428049084873", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://82128368790645", "rbxassetid://98274809136163" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://117588221750758", Gender = "Masculine", Category = "Other" },
	{
		Content = { "rbxassetid://95558168232928", "rbxassetid://132508994228148", "rbxassetid://137891812233545" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = {
			"rbxassetid://133864644615874",
			"rbxassetid://110926885678814",
			"rbxassetid://124003665877166",
			"rbxassetid://120071351563815"
		},
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://77361134739611", "rbxassetid://73397417594716", "rbxassetid://77322884939824" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://90311749370370", "rbxassetid://80042435722243", "rbxassetid://123530176682497" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://118274011594219", "rbxassetid://122721749915287" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = {
			"rbxassetid://125538982001975",
			"rbxassetid://82077435687015",
			"rbxassetid://86361922917479",
			"rbxassetid://134794617042407"
		},
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://105450659070495", "rbxassetid://73489918470796", "rbxassetid://109832802065980" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://95361572698607", "rbxassetid://119311898443204" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://131431737488819" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://107570458232227", "rbxassetid://83092915931614", "rbxassetid://118050662712427" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{ Content = "rbxassetid://112280512848738", Gender = "Feminine", Category = "Blush" },
	{
		Content = { "rbxassetid://106052981196735", "rbxassetid://133778386046227", "rbxassetid://88928064850031" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://135165140022669", "rbxassetid://72896729022869" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://135354154313920", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://78815013882227", Gender = "Feminine", Category = "Blush" },
	{
		Content = { "rbxassetid://122689732600427", "rbxassetid://135056861576282", "rbxassetid://87225400816102" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://110015997274103", "rbxassetid://92233796059359" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://134129686692793", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://118789653098818", Gender = "Feminine", Category = "Blush" },
	{
		Content = { "rbxassetid://81794675934599", "rbxassetid://97756663481031", "rbxassetid://127150094677256" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://135756273829381", "rbxassetid://86950316770255" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://139206165741218", "rbxassetid://135011585948799", "rbxassetid://93426971108200" },
		Gender = "Feminine",
		Category = "Other"
	},
	{ Content = "rbxassetid://74783162164614", Gender = "Feminine", Category = "Skin" },
	{ Content = "rbxassetid://136312084418400", Gender = "Feminine", Category = "Blush" },
	{
		Content = { "rbxassetid://121171232924074", "rbxassetid://124957166290824", "rbxassetid://124909128966083" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{ Content = "rbxassetid://98334193878941", Gender = "Feminine", Category = "Other" },
	{
		Content = { "rbxassetid://112736967695248", "rbxassetid://137184933556014" },
		Gender = "Feminine",
		Category = "Other"
	},
	{ Content = "rbxassetid://94414644448667", Gender = "Feminine", Category = "Other" },
	{
		Content = "rbxassetid://132555525157926",
		Gender = "Feminine",
		Category = "Other",
		Locked = "DEV-DPS-Chic-Boutique"
	},
	{
		Content = "rbxassetid://130400171081260",
		Gender = "Feminine",
		Category = "Other",
		Locked = "DEV-DPS-Chic-Boutique"
	},
	{
		Content = "rbxassetid://108731004320089",
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "DEV-DPS-Chic-Boutique"
	},
	{
		Content = { "rbxassetid://120820139871162", "rbxassetid://104684821940189" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "DEV-DPS-Chic-Boutique"
	},
	{
		Content = "rbxassetid://126029260991601",
		Gender = "Feminine",
		Category = "Other",
		Locked = "DEV-DPS-Chic-Boutique"
	},
	{
		Content = { "rbxassetid://133447493190310", "rbxassetid://90402098526169" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://74935471656775", "rbxassetid://98433617765117" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://136707423497401", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://111424241020526", Gender = "Feminine", Category = "Eyeshadows" },
	{
		Content = { "rbxassetid://93068212196723", "rbxassetid://135875524182120" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://116816542205400", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://88242088005975", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://82788579311724", Gender = "Feminine", Category = "Eyeshadows" },
	{
		Content = { "rbxassetid://75028704008021", "rbxassetid://112265857067835" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://126953374588828", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://115890154637260", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://127641283723534", "rbxassetid://122671593271860" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://124472286629614", Gender = "Feminine", Category = "Skin" },
	{ Content = "rbxassetid://101933025189814", Gender = "Feminine", Category = "Eyeshadows" },
	{
		Content = { "rbxassetid://83248803085305", "rbxassetid://85564378566102" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = {
			"rbxassetid://118156522231369",
			"rbxassetid://115987149059886",
			"rbxassetid://95299335352464",
			"rbxassetid://98197977595021"
		},
		Gender = "Feminine",
		Category = "Other"
	},
	{
		Content = { "rbxassetid://78065290220927", "rbxassetid://98057792454334" },
		Gender = "Feminine",
		Category = "Skin"
	},
	{
		Content = { "rbxassetid://128465791555058", "rbxassetid://79860715792143", "rbxassetid://84878559774722" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{ Content = "rbxassetid://71543533477417", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://100066303467580", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://75357242730005", "rbxassetid://83881902213114", "rbxassetid://96502366063642" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://96782977218571", "rbxassetid://111165395511836" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://139976640840682", Gender = "Feminine", Category = "Other" },
	{
		Content = { "rbxassetid://71915048483714", "rbxassetid://130665905591282" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://92104733718386", "rbxassetid://79272507654653", "rbxassetid://133571960252093" },
		Gender = "Feminine",
		Category = "Other"
	},
	{ Content = "rbxassetid://134902311248856", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://126806052257182", Gender = "Feminine", Category = "Other" },
	{
		Content = {
			"rbxassetid://85239518953031",
			"rbxassetid://98706207409204",
			"rbxassetid://93461538527732",
			"rbxassetid://135166514105608"
		},
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://118346012670928", "rbxassetid://84572765132766" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://115899509857433", "rbxassetid://107593723661987", "rbxassetid://139854488987122" },
		Gender = "Feminine",
		Category = "Other"
	},
	{ Content = "rbxassetid://124834746895424", Gender = "Masculine", Category = "Blush" },
	{
		Content = { "rbxassetid://116937210241690", "rbxassetid://137669493848528" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://82974069595056", Gender = "Masculine", Category = "Other" },
	{
		Content = { "rbxassetid://123489453802249", "rbxassetid://140014928288563" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://135795030433492", Gender = "Masculine", Category = "Other" },
	{
		Content = { "rbxassetid://121205006764274", "rbxassetid://94407795732280" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://126198069653590", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://104939473927368", "rbxassetid://73578532351934" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://130334273615090", Gender = "Feminine", Category = "Other" },
	{ Content = "rbxassetid://116783267384621", Gender = "Feminine", Category = "Other" },
	{
		Content = { "rbxassetid://128549993910894", "rbxassetid://90166416766027" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://87141291431784", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://132229911032351", "rbxassetid://126584325741459" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://121792042064207", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://102892179501053", "rbxassetid://85937560614295" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://119947274955461", Gender = "Feminine", Category = "Blush" },
	{
		Content = { "rbxassetid://140413706244685", "rbxassetid://112697528856599" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://110865588651065", "rbxassetid://105452856168552" },
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK"
	},
	{
		Content = { "rbxassetid://82947045926854", "rbxassetid://84375507919665" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK"
	},
	{
		Content = "rbxassetid://103043612603946",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK"
	},
	{
		Content = { "rbxassetid://122290379800612", "rbxassetid://133860157059155" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK"
	},
	{
		Content = "rbxassetid://98367131267606",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK"
	},
	{
		Content = { "rbxassetid://81406587723054", "rbxassetid://70863872926816" },
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK"
	},
	{
		Content = { "rbxassetid://71671108246810", "rbxassetid://98479044300864", "rbxassetid://81885495033952" },
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK"
	},
	{
		Content = { "rbxassetid://119161078952415", "rbxassetid://80681231504975" },
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S2-DEV-MSD-Easter-3PK"
	},
	{
		Content = { "rbxassetid://96486359657178", "rbxassetid://98535112237665" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = {
			"rbxassetid://76207988220568",
			"rbxassetid://136534987763987",
			"rbxassetid://84018270735786",
			"rbxassetid://130546325889174",
			"rbxassetid://126265916467393"
		},
		Gender = "Feminine",
		Category = "Other"
	},
	{
		Content = { "rbxassetid://81990836810665", "rbxassetid://114891520017776" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://102578233763809", "rbxassetid://98244829921732" },
		Gender = "Feminine",
		Category = "Skin"
	},
	{
		Content = { "rbxassetid://73723163821541", "rbxassetid://101235992744306" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://98012033653915", "rbxassetid://105554466930350", "rbxassetid://116692460381885" },
		Gender = "Feminine",
		Category = "Other"
	},
	{
		Content = { "rbxassetid://79355203125313", "rbxassetid://87364081910027" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://81408429696867", "rbxassetid://126084811520296" },
		Gender = "Feminine",
		Category = "Other"
	},
	{ Content = "rbxassetid://132955171297399", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://85650431797674", "rbxassetid://73927787023081" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://113091772537037", "rbxassetid://107916953216471" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://75172057904351", "rbxassetid://87903640716453" },
		Gender = "Masculine",
		Category = "Skin"
	},
	{
		Content = { "rbxassetid://106259470151672", "rbxassetid://72046431380308" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://129202527500098", "rbxassetid://125652471813043" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://134882471402025", Gender = "Masculine", Category = "Other" },
	{
		Content = { "rbxassetid://84307135982834", "rbxassetid://120756423475649", "rbxassetid://107725716911279" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://133929849012199", "rbxassetid://127786037340731" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://110891008169178", Gender = "Feminine", Category = "Eyeshadows" },
	{
		Content = {
			"rbxassetid://128016917407601",
			"rbxassetid://73228785396182",
			"rbxassetid://123522572141258",
			"rbxassetid://117146357963376",
			"rbxassetid://90479092784057"
		},
		Gender = "Feminine",
		Category = "Eyeshadows",
		MakeupLayers = {
			{
				ZIndex = 1,
				ColorKey = 1,
				DefaultColor = Color3.fromRGB(216, 73, 252),
				Opacity = true
			},
			{
				ZIndex = 2,
				ColorKey = 2,
				DefaultColor = Color3.fromRGB(100, 203, 231),
				Opacity = true
			},
			{
				ZIndex = 3,
				ColorKey = 3,
				DefaultColor = Color3.fromRGB(140, 224, 187),
				Opacity = true
			},
			{
				ZIndex = 4,
				ColorKey = 4,
				DefaultColor = Color3.fromRGB(255, 144, 68),
				Opacity = true
			},
			{ ZIndex = 5, ColorKey = 5, DefaultColor = Color3.fromRGB(255, 82, 85), Opacity = true }
		}
	},
	{
		Content = {
			"rbxassetid://137186353894157",
			"rbxassetid://80268457557663",
			"rbxassetid://98331821452807",
			"rbxassetid://89209922682359",
			"rbxassetid://123921310041246"
		},
		Gender = "Feminine",
		Category = "Eyeshadows",
		MakeupLayers = {
			{
				ZIndex = 1,
				ColorKey = 1,
				DefaultColor = Color3.fromRGB(216, 73, 252),
				Opacity = true
			},
			{
				ZIndex = 2,
				ColorKey = 2,
				DefaultColor = Color3.fromRGB(72, 168, 231),
				Opacity = true
			},
			{
				ZIndex = 3,
				ColorKey = 3,
				DefaultColor = Color3.fromRGB(140, 224, 187),
				Opacity = true
			},
			{
				ZIndex = 4,
				ColorKey = 4,
				DefaultColor = Color3.fromRGB(255, 226, 110),
				Opacity = true
			},
			{
				ZIndex = 5,
				ColorKey = 5,
				DefaultColor = Color3.fromRGB(255, 104, 74),
				Opacity = true
			}
		}
	},
	{
		Content = {
			"rbxassetid://96407677810610",
			"rbxassetid://113712077889980",
			"rbxassetid://134873374699306",
			"rbxassetid://72923352539354",
			"rbxassetid://130709799094455"
		},
		Gender = "Feminine",
		Category = "Eyeshadows",
		MakeupLayers = {
			{
				ZIndex = 1,
				ColorKey = 1,
				DefaultColor = Color3.fromRGB(216, 73, 252),
				Opacity = true
			},
			{
				ZIndex = 2,
				ColorKey = 2,
				DefaultColor = Color3.fromRGB(100, 203, 231),
				Opacity = true
			},
			{
				ZIndex = 3,
				ColorKey = 3,
				DefaultColor = Color3.fromRGB(140, 224, 187),
				Opacity = true
			},
			{
				ZIndex = 4,
				ColorKey = 4,
				DefaultColor = Color3.fromRGB(255, 144, 68),
				Opacity = true
			},
			{ ZIndex = 5, ColorKey = 5, DefaultColor = Color3.fromRGB(255, 82, 85), Opacity = true }
		}
	},
	{ Content = "rbxassetid://80198133328691", Gender = "Feminine", Category = "Other" },
	{
		Content = { "rbxassetid://136119686781336", "rbxassetid://81705888131718" },
		Gender = "Feminine",
		Category = "Blush"
	},
	{ Content = "rbxassetid://83944987040394", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://78434281701826", "rbxassetid://81294403170801" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://81928693411413", "rbxassetid://122159329126523" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://128812455054833", "rbxassetid://136779240727489" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://111580856790758", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://97625178533733", "rbxassetid://97991516432958" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://101376594790713", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://97736911524494", "rbxassetid://90994253895306" },
		Gender = "Feminine",
		Category = "Blush"
	},
	{
		Content = { "rbxassetid://119503645220858", "rbxassetid://104392428665484", "rbxassetid://80912656744817" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://91162695129922", "rbxassetid://91235899958766", "rbxassetid://100944375997534" },
		Gender = "Feminine",
		Category = "Other"
	},
	{
		Content = { "rbxassetid://105861431982857", "rbxassetid://107773117437343" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://83768549977038", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://137557689090398", "rbxassetid://136986311571680", "rbxassetid://120630782819566" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://118267739773712", "rbxassetid://114778231359359" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://90068771544723", "rbxassetid://115676913566244" },
		Gender = "Masculine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://77473008301528", "rbxassetid://75802046627251" },
		Gender = "Masculine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://94703169856465", "rbxassetid://73151063152841", "rbxassetid://109602474908006" },
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "S26-Makeup-Carnival"
	},
	{
		Content = "rbxassetid://112131595579746",
		Gender = "Feminine",
		Category = "Other",
		Locked = "S26-Makeup-Carnival"
	},
	{
		Content = { "rbxassetid://131521496747397", "rbxassetid://113881403209167" },
		Gender = "Feminine",
		Category = "Other",
		Locked = "S26-Makeup-Carnival"
	},
	{
		Content = "rbxassetid://96653284370588",
		Gender = "Feminine",
		Category = "Other",
		Locked = "S26-Makeup-Mermaid"
	},
	{
		Content = { "rbxassetid://134591782414486", "rbxassetid://99909686928883" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "S26-Makeup-Mermaid"
	},
	{
		Content = "rbxassetid://139463675208786",
		Gender = "Feminine",
		Category = "Other",
		Locked = "S26-Makeup-Mermaid"
	},
	{
		Content = "rbxassetid://87520603386194",
		Gender = "Feminine",
		Category = "Skin",
		Locked = "S26-Makeup-Mermaid"
	},
	{
		Content = { "rbxassetid://79742610422879", "rbxassetid://88685683834476" },
		Gender = "Feminine",
		Category = "Blush",
		Locked = "S26-Makeup-Ocean"
	},
	{
		Content = {
			"rbxassetid://98732675020779",
			"rbxassetid://113114948129871",
			"rbxassetid://109949489489439",
			"rbxassetid://134791742806400"
		},
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "S26-Makeup-Ocean"
	},
	{
		Content = { "rbxassetid://103363957351322", "rbxassetid://97157304932354" },
		Gender = "Feminine",
		Category = "Other",
		Locked = "S26-Makeup-Ocean"
	},
	{
		Content = { "rbxassetid://126749090312376", "rbxassetid://126316595702306", "rbxassetid://128772423110845" },
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-5Star-FD-Winter-Rose"
	},
	{
		Content = { "rbxassetid://125643503280193", "rbxassetid://70395559218316" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-5Star-FD-Winter-Rose"
	},
	{
		Content = "rbxassetid://74691103330826",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-5Star-FD-Winter-Rose"
	},
	{
		Content = { "rbxassetid://136043409644622", "rbxassetid://100643605321655", "rbxassetid://114733223244498" },
		Gender = "Feminine",
		Category = "Skin",
		Locked = "Exclusive-5Star-FD-Winter-Rose"
	},
	{
		Content = "rbxassetid://82200631299501",
		Gender = "Feminine",
		Category = "Blush",
		Locked = "Exclusive-5Star-FD-Lovely-Hearts"
	},
	{
		Content = { "rbxassetid://112090873161785", "rbxassetid://91015984143208" },
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-5Star-FD-Lovely-Hearts"
	},
	{
		Content = { "rbxassetid://111798127397203", "rbxassetid://71602915290502" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-5Star-FD-Lovely-Hearts"
	},
	{
		Content = { "rbxassetid://71286247113859", "rbxassetid://113929976780014", "rbxassetid://88066803069895" },
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-5Star-FD-Lovely-Hearts"
	},
	{
		Content = { "rbxassetid://95449787957384", "rbxassetid://73840618426285", "rbxassetid://123686707672695" },
		Gender = "Feminine",
		Category = "Blush"
	},
	{ Content = "rbxassetid://121697292204208", Gender = "Feminine", Category = "Skin" },
	{
		Content = { "rbxassetid://136347916622843", "rbxassetid://114834888159343" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{ Content = "rbxassetid://74652589414047", Gender = "Feminine", Category = "Eyeshadows" },
	{ Content = "rbxassetid://112923124689873", Gender = "Feminine", Category = "Eyeshadows" },
	{
		Content = { "rbxassetid://101894853522196", "rbxassetid://138875872528747", "rbxassetid://131933397881079" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://82081181288978", "rbxassetid://126291720248274", "rbxassetid://135064280710182" },
		Gender = "Feminine",
		Category = "Eyeshadows"
	},
	{
		Content = { "rbxassetid://116192954739846", "rbxassetid://113052922366644", "rbxassetid://134593119718616" },
		Gender = "Feminine",
		Category = "Skin"
	},
	{ Content = "rbxassetid://88955929041889", Gender = "Feminine", Category = "Skin" },
	{
		Content = {
			"rbxassetid://74519595193460",
			"rbxassetid://100800868710352",
			"rbxassetid://83384097408192",
			"rbxassetid://122369545950242"
		},
		Gender = "Feminine",
		Category = "Other",
		MakeupLayers = {
			{ ZIndex = 1, ColorKey = 1, PieceName = "Mouth Piercings", Opacity = true },
			{ ZIndex = 2, ColorKey = 2, PieceName = "Nose Piercings", Opacity = true },
			{ ZIndex = 3, ColorKey = 3, PieceName = "Nose Bridge Piercings", Opacity = true },
			{ ZIndex = 4, ColorKey = 4, PieceName = "Eyebrow Piercings", Opacity = true }
		}
	},
	{
		Content = { "rbxassetid://74426596434356", "rbxassetid://91683532330224" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://138765900451715", "rbxassetid://110672715135900" },
		Gender = "Feminine",
		Category = "Nose"
	},
	{
		Content = { "rbxassetid://84795965633030", "rbxassetid://81018100292807", "rbxassetid://76782454309636" },
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-5Star-FD-Sweet-Romance"
	},
	{
		Content = { "rbxassetid://74794787598670", "rbxassetid://131109616908190" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-5Star-FD-Sweet-Romance"
	},
	{
		Content = "rbxassetid://107585248627049",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-5Star-FD-Sweet-Romance"
	},
	{
		Content = { "rbxassetid://103752840424644", "rbxassetid://70854134673560" },
		Gender = "Feminine",
		Category = "Skin",
		Locked = "Exclusive-5Star-FD-Sweet-Romance"
	},
	{
		Content = { "rbxassetid://75384108146056", "rbxassetid://112928313416789" },
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S3-DEV-MSD-Acubi-Chic"
	},
	{
		Content = { "rbxassetid://73709708564165", "rbxassetid://114347503712844" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S3-DEV-MSD-Acubi-Chic"
	},
	{
		Content = { "rbxassetid://95611680378585", "rbxassetid://96311864296059" },
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S3-DEV-MSD-Acubi-Chic"
	},
	{
		Content = { "rbxassetid://98411867916934", "rbxassetid://105059565271414", "rbxassetid://136299530825739" },
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S3-DEV-MSD-Choco-Sweetie"
	},
	{
		Content = { "rbxassetid://93493257359748", "rbxassetid://95672023691786" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S3-DEV-MSD-Choco-Sweetie"
	},
	{
		Content = { "rbxassetid://135244678238915", "rbxassetid://117939675784411" },
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S3-DEV-MSD-Choco-Sweetie"
	},
	{
		Content = {
			"rbxassetid://118693947429879",
			"rbxassetid://126322993727118",
			"rbxassetid://84743512451256",
			"rbxassetid://114101127165261"
		},
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S3-DEV-MSD-Office-Siren"
	},
	{
		Content = { "rbxassetid://134076149369962", "rbxassetid://139047638043921" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S3-DEV-MSD-Office-Siren"
	},
	{
		Content = "rbxassetid://105860948458622",
		Gender = "Feminine",
		Category = "Skin",
		Locked = "Exclusive-S3-DEV-MSD-Office-Siren"
	},
	{
		Content = { "rbxassetid://121395791112151", "rbxassetid://114562939574558" },
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S3-DEV-MSD-Disco-Diva"
	},
	{
		Content = { "rbxassetid://137441421475227", "rbxassetid://100107186235350" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S3-DEV-MSD-Disco-Diva"
	},
	{
		Content = { "rbxassetid://138258097528111", "rbxassetid://79073688794880" },
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S3-DEV-MSD-Disco-Diva"
	},
	{
		Content = { "rbxassetid://87768507377047", "rbxassetid://77836318752986", "rbxassetid://87428036251411" },
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S3-DEV-MSD-Decora-Cutie"
	},
	{
		Content = { "rbxassetid://121682701705128", "rbxassetid://117230278377184" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S3-DEV-MSD-Decora-Cutie"
	},
	{
		Content = "rbxassetid://111104887681097",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S3-DEV-MSD-Decora-Cutie"
	},
	{
		Content = { "rbxassetid://123040403424779", "rbxassetid://138269580866983" },
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S3-DEV-MSD-Scene-Gal"
	},
	{
		Content = { "rbxassetid://105122311801717", "rbxassetid://135343542940243" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S3-DEV-MSD-Scene-Gal"
	},
	{
		Content = "rbxassetid://98170213442394",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S3-DEV-MSD-Scene-Gal"
	},
	{
		Content = { "rbxassetid://95131637250329", "rbxassetid://138583846147439", "rbxassetid://71900785585922" },
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S3-DEV-MSD-Scene-Gal"
	},
	{
		Content = { "rbxassetid://108665649544863", "rbxassetid://101009325985396", "rbxassetid://73840501972835" },
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S3-DEV-MSD-Pastel-Goth"
	},
	{
		Content = { "rbxassetid://88202885244175", "rbxassetid://112466214399409" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S3-DEV-MSD-Pastel-Goth"
	},
	{
		Content = { "rbxassetid://134461865186270", "rbxassetid://133345826823694" },
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S3-DEV-MSD-Pastel-Goth"
	},
	{
		Content = "rbxassetid://91453064333171",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S3-DEV-MSD-Pastel-Goth"
	},
	{
		Content = {
			"rbxassetid://98913341409852",
			"rbxassetid://125705937886104",
			"rbxassetid://97587723411150",
			"rbxassetid://73895723792443"
		},
		Gender = "Feminine",
		Category = "Eyeshadows",
		Locked = "Exclusive-S3-DEV-MSD-Enchanted-Maiden"
	},
	{
		Content = { "rbxassetid://93352110031804", "rbxassetid://80761600111126" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S3-DEV-MSD-Enchanted-Maiden"
	},
	{
		Content = "rbxassetid://127469121844979",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S3-DEV-MSD-Enchanted-Maiden"
	},
	{
		Content = { "rbxassetid://80917715933731", "rbxassetid://132574648193619" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S3-DEV-MSD-Nurse-Julie"
	},
	{
		Content = "rbxassetid://125668444791956",
		Gender = "Feminine",
		Category = "Skin",
		Locked = "Exclusive-S3-DEV-MSD-Nurse-Julie"
	},
	{
		Content = "rbxassetid://85831524128698",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S3-DEV-MSD-Nurse-Julie"
	},
	{
		Content = { "rbxassetid://94160462640338", "rbxassetid://120934298355303" },
		Gender = "Feminine",
		Category = "Nose",
		Locked = "Exclusive-S3-DEV-MSD-Nelly"
	},
	{
		Content = "rbxassetid://72809603635963",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S3-DEV-MSD-Nelly"
	},
	{
		Content = "rbxassetid://130006761562803",
		Gender = "Feminine",
		Category = "Other",
		Locked = "Exclusive-S3-DEV-MSD-Nelly"
	}
}
return CustomMakeup