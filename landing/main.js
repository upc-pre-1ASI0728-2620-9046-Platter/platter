// Platter · Landing (US01–US04). ES module without build step.
const API = '/api/v1';
const QR_LIB = 'https://cdn.jsdelivr.net/npm/qrcode-generator@2.0.4/dist/qrcode.mjs';
const LANG_KEY = 'platter.lang';
const DEFAULT_LANG = 'en_US';

const $ = (s, r = document) => r.querySelector(s);
const esc = (v) => String(v ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
const soles = (n, d = 0) => `S/ ${Number(n).toFixed(d)}`;
const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;

const langStore = {
  get() {
    try {
      const v = localStorage.getItem(LANG_KEY);
      return v === 'es_419' || v === 'en_US' ? v : DEFAULT_LANG;
    } catch { return DEFAULT_LANG; }
  },
  set(v) {
    try { localStorage.setItem(LANG_KEY, v); } catch { /* private mode */ }
  },
};

const I18N = {
  en_US: {
    htmlLang: 'en-US',
    pageTitle: 'Platter · Your Augmented Reality menu, created from a photo',
    metaDesc: 'Platter digitizes your restaurant menu: guests scan the table QR code and view dishes in 3D at true scale right on their table. No apps or sign-up. Plans from S/ 49/month.',
    skipLink: 'Skip to content',
    logoAria: 'Platter, home',
    logoTopAria: 'Platter, back to top',
    navAria: 'Primary navigation',
    navOpen: 'Open menu',
    navClose: 'Close menu',
    langGroupAria: 'Language',
    navDemo: 'Demo',
    navHow: 'How it works',
    navProduct: 'Product',
    navVideos: 'Videos',
    navBenefits: 'Benefits',
    navPlans: 'Plans',
    navFaq: 'FAQ',
    navSignIn: 'Sign in',
    navPilot: 'Request pilot',
    heroEyebrow: 'For SMB restaurants in Peru',
    heroTitle: 'Your <em>Augmented Reality</em> menu, created from a photo',
    heroLead: 'Your guests scan the table QR code and see dishes in 3D, <strong>at true scale, right on their table</strong>. No apps to install, no sign-up required. You just snap a photo: AI drafts the dish card with ingredients and allergens, and you review it before publishing.',
    heroCtaPilot: 'Request free pilot',
    heroCtaDemo: 'View demo menu',
    heroPoint1: 'Ready in minutes, right from your phone',
    heroPoint2: 'Allergen filter for your diners',
    heroPoint3: 'Starting at S/ 49 per month',
    demoTitle: 'Try it now',
    demoArBtn: 'View on my table',
    demoSwitcherAria: 'Choose a sample dish',
    demoQrAria: 'QR code to the demo menu',
    demoQrTitle: 'Scan this QR code with your phone',
    demoQrText: 'Open the demo menu and project dishes onto your table in Augmented Reality.',
    demoNoteMobile: 'Rotate the dish with your finger or mouse. On compatible phones, tap <strong>View on my table</strong>.',
    demoNoteDesktop: 'Rotate the dish with your mouse. Augmented Reality works on your phone: <strong>scan the QR code</strong> or open <a href="/m/demo">the demo menu</a>.',
    demoNoteError: 'We could not load the 3D model right now. Try opening the demo menu on your phone.',
    demoDimsRound: (cm) => `True scale · Ø ${cm} cm`,
    demoDimsRect: (w, d) => `True scale · ${w} × ${d} cm`,
    demoViewerAlt: (name) => `True-scale 3D model of ${name}`,
    trustAria: 'Platter highlights',
    trust1: 'No apps or sign-up',
    trust2: 'True 1:1 scale',
    trust3: 'iPhone & Android',
    trust4: '14 declared allergens',
    trust5: 'Built in Lima',
    howEyebrow: 'How it works',
    howTitle: 'From photo to table in 3 steps',
    step1Title: 'Snap a photo',
    step1Text: 'Take a photo of your dish with your phone, just as you serve it. No photographer or special gear needed.',
    step2Title: 'AI drafts the dish card',
    step2Text: 'It suggests a name, description, ingredients, allergens, and calories, and assigns a true-scale 3D model. You review and publish.',
    step3Title: 'QR on every table',
    step3Text: 'Print the QR codes for your tables. Guests scan, filter allergens, and view each dish right on their table.',
    showcaseEyebrow: 'The product',
    showcaseTitle: 'A menu you can see. A dashboard that makes sense.',
    showcaseLead: 'Your guests explore the menu on their phones and project dishes onto their table. You manage everything from a dashboard built for daily restaurant operations.',
    showcasePanelAlt: 'Platter dashboard: restaurant overview with QR scans, AR views, and top dishes',
    showcasePanelTitle: 'Restaurant dashboard',
    showcasePanel1: 'Publish dishes with a photo and AI-suggested details',
    showcasePanel2: 'Mark dishes “sold out for today” in one tap',
    showcasePanel3: 'Print per-table QR codes as PDF',
    showcasePanel4: 'See which dishes get viewed and explored the most',
    showcasePhoneAlt: "Digital menu on a diner's phone with photos, prices, and View on my table button",
    showcasePhoneTitle: 'Diner menu',
    showcasePhone1: 'Opens instantly when scanning the QR code',
    showcasePhone2: 'Allergen filter',
    showcasePhone3: '3D dishes right on the table',
    videosEyebrow: 'Videos',
    videosTitle: 'See Platter and the team behind it',
    videosLead: 'Watch a quick walkthrough of how Platter works in a real restaurant and meet the UPC Software Architecture team building it.',
    videoComingSoon: 'Video coming soon',
    videoProductTitle: 'About the Product',
    videoProductFallback: 'Product walkthrough video will be embedded here. Meanwhile, explore our interactive 3D demo above.',
    videoProductDesc: 'How restaurant owners digitize dishes with AI and how diners preview true-scale 3D portions in WebAR without installing an app.',
    videoTryDemo: 'Try interactive demo',
    videoTeamTitle: 'About the Team',
    videoTeamFallback: 'Team introduction video will be embedded here. Want to connect with us directly?',
    videoTeamDesc: 'Meet the Software Architecture students at Universidad Peruana de Ciencias Aplicadas (UPC) designing and engineering Platter in Lima, Peru.',
    videoContactTeam: 'Contact the team',
    benefitsEyebrow: 'Benefits',
    benefitsTitle: 'Let your guests see what they order',
    benefit1Title: 'Dishes seen before ordering',
    benefit1Text: 'Diners see true size and portion right on their table: fewer doubts, faster decisions, and more confidence trying new dishes.',
    benefit2Title: 'Clear allergens',
    benefit2Text: 'Every dish declares its allergens and kitchen notes. Guests filter “gluten-free” or “shellfish-free” in one tap.',
    benefit3Title: 'No apps or sign-up',
    benefit3Text: 'Runs right in the phone browser. Going from scanning the QR code to viewing a dish on the table takes at most two taps.',
    benefit4Title: 'Data to guide decisions',
    benefit4Text: 'See which dishes attract the most views, how often Augmented Reality is launched, and which tables scan most.',
    roiTitle: 'What we aim to validate in the pilot',
    roiTag: 'Project hypotheses · not results',
    roiStat1Val: 'up to 2–3×',
    roiStat1Text: 'higher conversion on dishes viewed in AR vs. photo only <span class="muted">(pilot hypothesis)</span>',
    roiStat2Val: '≤ 2 taps',
    roiStat2Text: 'from scanning the QR code to viewing the dish on the table <span class="muted">(design target)</span>',
    roiStat3Val: '< 10 min',
    roiStat3Text: 'to publish a dish using photo + AI <span class="muted">(pilot target)</span>',
    roiNote: 'These are goals, not proven results: we will measure them with pilot restaurants and publish our findings.',
    plansEyebrow: 'Plans',
    plansTitle: 'Simple pricing, in Peruvian soles',
    plansLead: 'No lock-in. Every plan includes an Augmented Reality menu, per-table QR codes, and allergen filtering.',
    plansRefNote: 'Reference pricing in Peruvian soles (PEN).',
    planFeatured: 'Recommended',
    planPerMonth: '/ month',
    planUnlimitedTables: 'Unlimited tables',
    planMaxTables: (n) => `Up to ${n} tables with QR`,
    planUnlimitedDishes: 'Unlimited dishes',
    planMaxDishes: (n) => `Up to ${n} dishes`,
    planAr: 'True-scale Augmented Reality menu',
    planAi: 'AI-assisted dish cards from a photo',
    planManual: 'Manual dish cards',
    planAllergens: 'Allergen filter for diners',
    planAnalytics: 'Scan and view analytics',
    planCta: (name) => `Start with ${name}`,
    calcTitle: 'Which plan fits your restaurant?',
    calcLabel: 'How many tables do you have?',
    calcMinusAria: 'Remove one table',
    calcPlusAria: 'Add one table',
    calcInvalid: 'Enter a number of tables between 1 and 500.',
    calcRecPrefix: 'Recommended plan:',
    calcUnlimited: 'No table limit.',
    calcCovers: (max, n) => `Covers up to ${max} tables; you have ${n}.`,
    calcMonthly: 'Monthly cost',
    calcPerTableDay: 'Per table / day',
    calcCta: (n) => `Request pilot for ${n} ${n === 1 ? 'table' : 'tables'}`,
    pilotEyebrow: 'Free pilot',
    pilotTitle: 'Try Platter in your restaurant',
    pilotLead: 'Leave your details and we’ll send you access to build your Augmented Reality menu. We’ll help you set up your tables and your first dishes.',
    pilotList1: 'No credit card required',
    pilotList2: 'Hands-on help setting up your tables and QR codes',
    pilotList3: 'Your details are only used to contact you',
    pilotWaPrefix: 'Prefer to chat?',
    pilotWaLink: 'Message us on WhatsApp',
    waDefaultText: 'Hi! I would like to learn more about Platter for my restaurant.',
    waFloatAria: 'Message us on WhatsApp',
    fieldRestaurant: 'Restaurant name',
    phRestaurant: 'e.g. La Marisquería',
    fieldContact: 'Your name',
    phContact: 'e.g. María Quispe',
    fieldEmail: 'Email address',
    phEmail: 'you@restaurant.pe',
    fieldPhone: 'Phone / WhatsApp',
    phPhone: '987 654 321',
    fieldTables: 'Number of tables',
    phTables: '12',
    fieldConsent: 'I agree that Platter may use these details only to contact me about the pilot, in accordance with the <a href="/terminos.html">Terms of Service</a> and <a href="/privacidad.html">Privacy Policy</a>.',
    leadSubmit: 'Request my pilot',
    leadSubmitting: 'Sending…',
    leadPrivacyNote: 'We never sell or share your data with third parties for advertising.',
    errRestaurant: 'Enter your restaurant name.',
    errContact: 'Enter your name.',
    errEmailEmpty: 'Enter your email address.',
    errEmailFormat: 'Check your email: it should look like name@domain.com.',
    errPhoneEmpty: 'Enter a contact phone or WhatsApp number.',
    errPhoneFormat: 'Enter a valid phone number (for example, 987 654 321).',
    errTablesEmpty: 'Enter how many tables your restaurant has.',
    errTablesRange: 'Enter a whole number between 1 and 500.',
    errConsent: 'We need your consent so we can contact you.',
    errReviewFields: 'Please review the highlighted fields.',
    errNetwork: 'No internet connection. Check your network and try again.',
    errGeneric: 'We could not send your request. Please try again in a few minutes.',
    successTitle: 'Request received!',
    successDefaultMsg: 'You will receive your pilot access within 24 hours.',
    successEmailPrefix: 'We will write to',
    successWaCta: 'Want to start now? Message us on WhatsApp',
    successWaMsg: (contact, rest, tables) => `Hi, I am ${contact} from ${rest} (${tables} tables). I just requested the Platter pilot.`,
    faqEyebrow: 'Frequently asked questions',
    faqTitle: 'Before getting started',
    faq1Q: 'Do my guests have to install an app?',
    faq1A: 'No. They scan the QR code with their phone camera and the menu opens right in the browser. If their phone does not support Augmented Reality, they can still rotate and zoom the dish in 3D.',
    faq2Q: 'Does it work on both iPhone and Android?',
    faq2A: 'Yes. The menu opens on any smartphone browser. Augmented Reality uses the phone’s built-in engine: Quick Look on iPhone and Scene Viewer or WebXR on Android. On unsupported devices, the dish is shown in interactive 3D on screen.',
    faq3Q: 'Do I need to 3D-model my own dishes?',
    faq3A: 'No. You take a photo, AI drafts the dish card, and Platter assigns a true-scale 3D model (for example, a 27 cm plate appears 27 cm wide on the table).',
    faq4Q: 'Is the 3D model identical to my dish?',
    faq4A: 'Today we use reference 3D models from our library, calibrated to the true size of each dish type, and the menu clearly tells guests this. Your uploaded photo appears alongside the model. We are adding custom 3D models for restaurants that need them.',
    faq5Q: 'Who is responsible for allergen information?',
    faq5A: 'The restaurant. AI only proposes likely ingredients and allergens from the photo: you review and confirm them before publishing, because you know your recipes and kitchen. The menu reminds diners with severe allergies to confirm with staff.',
    faq6Q: 'Can I mark a dish as sold out?',
    faq6A: 'Yes, in one tap from your dashboard. The dish displays as “Sold out for today” until you re-enable it.',
    faq7Q: 'What do I need to get started?',
    faq7A: 'A phone or computer with internet access and photos of your dishes. We help you create your tables and print QR codes: the PDF template comes print-ready.',
    faq8Q: 'How much does it cost and is there a minimum contract?',
    faq8A: 'The pilot is free and requires no credit card. Afterward, choose the plan that fits your tables and dishes starting at S/ 49/month. Upgrade, downgrade, or cancel anytime with no minimum term.',
    faq9Q: 'What data do you store about my diners?',
    faq9A: 'No personal data. Diners never sign up: we only count anonymous dish views and Augmented Reality launches to show you your restaurant analytics.',
    footerTagline: 'Augmented Reality digital menus for restaurants in Peru. Built in Lima.',
    footerProductAria: 'Product',
    footerMoreAria: 'Resources & legal',
    footerDemo: 'Demo menu',
    footerAdmin: 'Sign in to dashboard',
    footerFaq: 'Frequently asked questions',
    footerTerms: 'Terms of Service',
    footerPrivacy: 'Privacy Policy',
    footerCopy: 'Benefit figures are pilot targets, not guaranteed results.',
  },
  es_419: {
    htmlLang: 'es-419',
    pageTitle: 'Platter · Tu carta en Realidad Aumentada, creada con una foto',
    metaDesc: 'Platter digitaliza la carta de tu restaurante: tus clientes escanean el QR de la mesa y ven los platos en 3D, a tamaño real, sobre su mesa. Sin apps ni registro. Planes desde S/ 49 al mes.',
    skipLink: 'Saltar al contenido',
    logoAria: 'Platter, inicio',
    logoTopAria: 'Platter, volver arriba',
    navAria: 'Navegación principal',
    navOpen: 'Abrir menú',
    navClose: 'Cerrar menú',
    langGroupAria: 'Idioma',
    navDemo: 'Demo',
    navHow: 'Cómo funciona',
    navProduct: 'Producto',
    navVideos: 'Videos',
    navBenefits: 'Beneficios',
    navPlans: 'Planes',
    navFaq: 'Preguntas',
    navSignIn: 'Ingresar',
    navPilot: 'Solicitar piloto',
    heroEyebrow: 'Para restaurantes MYPE del Perú',
    heroTitle: 'Tu carta en <em>Realidad Aumentada</em>, creada con una foto',
    heroLead: 'Tus clientes escanean el QR de su mesa y ven los platos en 3D, <strong>a tamaño real, sobre su propia mesa</strong>. Sin instalar apps, sin registrarse. Tú solo tomas una foto: la IA te propone la ficha con ingredientes y alérgenos, y tú la revisas antes de publicar.',
    heroCtaPilot: 'Solicitar piloto gratis',
    heroCtaDemo: 'Ver carta de demostración',
    heroPoint1: 'Lista en minutos, desde tu celular',
    heroPoint2: 'Filtro de alérgenos para tus comensales',
    heroPoint3: 'Desde S/ 49 al mes',
    demoTitle: 'Pruébalo ahora',
    demoArBtn: 'Ver en mi mesa',
    demoSwitcherAria: 'Elegir plato de ejemplo',
    demoQrAria: 'Código QR hacia la carta de demostración',
    demoQrTitle: 'Escanea este QR con tu celular',
    demoQrText: 'Abre la carta de demostración y proyecta los platos sobre tu mesa con Realidad Aumentada.',
    demoNoteMobile: 'Gira el plato con el dedo o el mouse. En celulares compatibles, toca <strong>Ver en mi mesa</strong>.',
    demoNoteDesktop: 'Gira el plato con el mouse. La Realidad Aumentada funciona en el celular: <strong>escanea el QR</strong> o abre <a href="/m/demo">la carta demo</a>.',
    demoNoteError: 'No pudimos cargar el modelo 3D en este momento. Prueba la carta de demostración desde tu celular.',
    demoDimsRound: (cm) => `Escala real · Ø ${cm} cm`,
    demoDimsRect: (w, d) => `Escala real · ${w} × ${d} cm`,
    demoViewerAlt: (name) => `Modelo 3D de ${name} a escala real`,
    trustAria: 'Ventajas de Platter',
    trust1: 'Sin apps ni registro',
    trust2: 'Escala real 1:1',
    trust3: 'iPhone y Android',
    trust4: '14 alérgenos declarados',
    trust5: 'Hecho en Lima',
    howEyebrow: 'Cómo funciona',
    howTitle: 'De la foto a la mesa en 3 pasos',
    step1Title: 'Toma una foto',
    step1Text: 'Fotografía tu plato con el celular, tal como lo sirves. No necesitas fotógrafo ni equipo especial.',
    step2Title: 'La IA arma la ficha',
    step2Text: 'Sugiere nombre, descripción, ingredientes, alérgenos y calorías, y asigna un modelo 3D a escala real. Tú revisas y publicas.',
    step3Title: 'QR en cada mesa',
    step3Text: 'Imprime los códigos QR de tus mesas. Tus clientes escanean, filtran alérgenos y ven el plato sobre su mesa.',
    showcaseEyebrow: 'El producto',
    showcaseTitle: 'Una carta que se ve. Un panel que se entiende.',
    showcaseLead: 'Tus clientes exploran la carta desde su celular y proyectan los platos en la mesa. Tú lo gestionas todo desde un panel pensado para el día a día del restaurante.',
    showcasePanelAlt: 'Panel de Platter: resumen del restaurante con escaneos, vistas en AR y platos estrella',
    showcasePanelTitle: 'Panel del restaurante',
    showcasePanel1: 'Publica platos con una foto y la ficha sugerida por IA',
    showcasePanel2: 'Marca “agotado por hoy” con un toque',
    showcasePanel3: 'Imprime el QR de cada mesa en PDF',
    showcasePanel4: 'Mira qué platos se ven y se piden más',
    showcasePhoneAlt: 'Carta digital en el celular del comensal con fotos, precios y botón Ver en mi mesa',
    showcasePhoneTitle: 'Carta del comensal',
    showcasePhone1: 'Se abre al escanear el QR',
    showcasePhone2: 'Filtro de alérgenos',
    showcasePhone3: 'Platos en 3D sobre la mesa',
    videosEyebrow: 'Videos',
    videosTitle: 'Conoce Platter y al equipo detrás',
    videosLead: 'Mira un recorrido rápido de cómo funciona Platter en un restaurante real y conoce al equipo de Arquitectura de Software de la UPC.',
    videoComingSoon: 'Video próximamente',
    videoProductTitle: 'Sobre el producto',
    videoProductFallback: 'El video de presentación del producto se integrará aquí. Mientras tanto, prueba la demo 3D interactiva arriba.',
    videoProductDesc: 'Cómo los restaurantes digitalizan platos con IA y cómo los comensales ven porciones en 3D a escala real en WebAR sin instalar apps.',
    videoTryDemo: 'Probar demo interactiva',
    videoTeamTitle: 'Sobre el equipo',
    videoTeamFallback: 'El video de presentación del equipo se integrará aquí. ¿Quieres conversar con nosotros directamente?',
    videoTeamDesc: 'Conoce a los estudiantes de Arquitectura de Software de la Universidad Peruana de Ciencias Aplicadas (UPC) que diseñan y desarrollan Platter en Lima, Perú.',
    videoContactTeam: 'Contactar al equipo',
    benefitsEyebrow: 'Beneficios',
    benefitsTitle: 'Que tus clientes vean lo que piden',
    benefit1Title: 'Platos que se ven antes de pedirse',
    benefit1Text: 'El comensal ve tamaño y porción reales sobre su mesa: menos dudas, decisiones más rápidas y platos nuevos que se animan a probar.',
    benefit2Title: 'Alérgenos claros',
    benefit2Text: 'Cada plato declara sus alérgenos y notas de cocina. Tus clientes filtran “sin gluten” o “sin mariscos” en un toque.',
    benefit3Title: 'Sin apps ni registro',
    benefit3Text: 'Funciona en el navegador del celular. Escanear y ver el plato en tu mesa toma como máximo dos toques.',
    benefit4Title: 'Datos para decidir',
    benefit4Text: 'Conoce qué platos se miran más, cuántas veces se usa la Realidad Aumentada y qué mesas escanean más.',
    roiTitle: 'Lo que buscamos comprobar en el piloto',
    roiTag: 'Hipótesis del proyecto · no son resultados',
    roiStat1Val: 'hasta 2–3×',
    roiStat1Text: 'más conversión en platos vistos en AR frente a solo foto <span class="muted">(hipótesis del piloto)</span>',
    roiStat2Val: '≤ 2 toques',
    roiStat2Text: 'desde escanear el QR hasta ver el plato en la mesa <span class="muted">(meta de diseño)</span>',
    roiStat3Val: '< 10 min',
    roiStat3Text: 'para publicar un plato con foto + IA <span class="muted">(meta del piloto)</span>',
    roiNote: 'Son metas, no resultados: las mediremos con los restaurantes del piloto y publicaremos lo que encontremos.',
    plansEyebrow: 'Planes',
    plansTitle: 'Precios simples, en soles',
    plansLead: 'Sin permanencia. Todos los planes incluyen carta en Realidad Aumentada, códigos QR por mesa y filtro de alérgenos.',
    plansRefNote: 'Precios referenciales en soles.',
    planFeatured: 'Recomendado',
    planPerMonth: '/ mes',
    planUnlimitedTables: 'Mesas ilimitadas',
    planMaxTables: (n) => `Hasta ${n} mesas con QR`,
    planUnlimitedDishes: 'Platos ilimitados',
    planMaxDishes: (n) => `Hasta ${n} platos`,
    planAr: 'Carta en Realidad Aumentada a escala real',
    planAi: 'Fichas con IA desde una foto',
    planManual: 'Fichas de platos manuales',
    planAllergens: 'Filtro de alérgenos para comensales',
    planAnalytics: 'Analítica de escaneos y vistas',
    planCta: (name) => `Empezar con ${name}`,
    calcTitle: '¿Qué plan te conviene?',
    calcLabel: '¿Cuántas mesas tiene tu local?',
    calcMinusAria: 'Quitar una mesa',
    calcPlusAria: 'Agregar una mesa',
    calcInvalid: 'Ingresa un número de mesas entre 1 y 500.',
    calcRecPrefix: 'Plan recomendado:',
    calcUnlimited: 'Sin límite de mesas.',
    calcCovers: (max, n) => `Cubre hasta ${max} mesas; tú tienes ${n}.`,
    calcMonthly: 'Costo mensual',
    calcPerTableDay: 'Por mesa al día',
    calcCta: (n) => `Solicitar piloto con ${n} ${n === 1 ? 'mesa' : 'mesas'}`,
    pilotEyebrow: 'Piloto gratuito',
    pilotTitle: 'Prueba Platter en tu restaurante',
    pilotLead: 'Déjanos tus datos y te enviaremos el acceso para crear tu carta en Realidad Aumentada. Te acompañamos en la configuración de tus mesas y tus primeros platos.',
    pilotList1: 'Sin tarjeta de crédito',
    pilotList2: 'Te ayudamos a configurar tus mesas y QR',
    pilotList3: 'Tus datos solo se usan para contactarte',
    pilotWaPrefix: '¿Prefieres conversar?',
    pilotWaLink: 'Escríbenos por WhatsApp',
    waDefaultText: 'Hola, quiero saber más sobre Platter para mi restaurante.',
    waFloatAria: 'Escríbenos por WhatsApp',
    fieldRestaurant: 'Nombre del restaurante',
    phRestaurant: 'Ej. La Marisquería',
    fieldContact: 'Tu nombre',
    phContact: 'Ej. María Quispe',
    fieldEmail: 'Correo electrónico',
    phEmail: 'tu@restaurante.pe',
    fieldPhone: 'Celular / WhatsApp',
    phPhone: '987 654 321',
    fieldTables: 'Número de mesas',
    phTables: '12',
    fieldConsent: 'Acepto que Platter use estos datos solo para contactarme sobre el piloto, conforme a los <a href="/terminos.html">Términos y condiciones</a> y la <a href="/privacidad.html">Política de privacidad</a>.',
    leadSubmit: 'Solicitar mi piloto',
    leadSubmitting: 'Enviando…',
    leadPrivacyNote: 'No vendemos ni compartimos tus datos con terceros para publicidad.',
    errRestaurant: 'Escribe el nombre de tu restaurante.',
    errContact: 'Escribe tu nombre.',
    errEmailEmpty: 'Escribe tu correo electrónico.',
    errEmailFormat: 'Revisa el correo: debe tener el formato nombre@dominio.com.',
    errPhoneEmpty: 'Escribe un celular o teléfono de contacto.',
    errPhoneFormat: 'Ingresa un número válido (por ejemplo, 987 654 321).',
    errTablesEmpty: 'Indica cuántas mesas tiene tu local.',
    errTablesRange: 'Ingresa un número entero entre 1 y 500.',
    errConsent: 'Necesitamos tu autorización para poder contactarte.',
    errReviewFields: 'Revisa los campos marcados.',
    errNetwork: 'No hay conexión. Revisa tu internet e inténtalo de nuevo.',
    errGeneric: 'No pudimos enviar tu solicitud. Inténtalo nuevamente en unos minutos.',
    successTitle: '¡Solicitud recibida!',
    successDefaultMsg: 'Recibirás tu acceso en menos de 24 horas.',
    successEmailPrefix: 'Te escribiremos a',
    successWaCta: '¿Quieres empezar ya? Escríbenos por WhatsApp',
    successWaMsg: (contact, rest, tables) => `Hola, soy ${contact} de ${rest} (${tables} mesas). Acabo de solicitar el piloto de Platter.`,
    faqEyebrow: 'Preguntas frecuentes',
    faqTitle: 'Antes de empezar',
    faq1Q: '¿Mis clientes tienen que instalar una aplicación?',
    faq1A: 'No. Escanean el QR con la cámara del celular y la carta se abre en el navegador. Si su celular no es compatible con Realidad Aumentada, igual pueden girar y acercar el plato en 3D.',
    faq2Q: '¿Funciona en iPhone y en Android?',
    faq2A: 'Sí. La carta se abre en cualquier celular con navegador. La Realidad Aumentada usa la tecnología del propio teléfono: Quick Look en iPhone y Scene Viewer o WebXR en Android. En equipos sin soporte, el plato se ve en 3D en la pantalla.',
    faq3Q: '¿Necesito modelar mis platos en 3D?',
    faq3A: 'No. Tomas una foto, la IA sugiere la ficha y Platter asigna un modelo 3D a escala real (por ejemplo, un plato de 27 cm se ve de 27 cm en la mesa).',
    faq4Q: '¿El modelo 3D es idéntico a mi plato?',
    faq4A: 'Hoy usamos modelos 3D referenciales de nuestra biblioteca, calibrados al tamaño real de cada tipo de plato, y la carta lo indica así a tus clientes. La foto que subes se muestra junto al modelo. Estamos sumando modelos personalizados de cada plato para los restaurantes que lo necesiten.',
    faq5Q: '¿Quién es responsable de la información de alérgenos?',
    faq5A: 'El restaurante. La IA solo propone ingredientes y alérgenos probables a partir de la foto: tú los revisas y confirmas antes de publicar, porque conoces tus recetas y tu cocina. La carta recuerda a los comensales con alergias severas que lo confirmen con el personal.',
    faq6Q: '¿Puedo marcar un plato como agotado?',
    faq6A: 'Sí, con un toque desde tu panel. El plato se muestra como “Agotado por hoy” hasta que lo vuelvas a activar.',
    faq7Q: '¿Qué necesito para empezar?',
    faq7A: 'Un celular o computadora con internet y las fotos de tus platos. Nosotros te ayudamos a crear tus mesas e imprimir los códigos QR: la plantilla en PDF sale lista para la imprenta.',
    faq8Q: '¿Cuánto cuesta y hay permanencia?',
    faq8A: 'El piloto es gratis y no pide tarjeta. Después eliges el plan según tus mesas y platos, desde S/ 49 al mes. Puedes subir o bajar de plan cuando quieras: no hay permanencia mínima.',
    faq9Q: '¿Qué datos guardan de mis clientes?',
    faq9A: 'Ninguno personal. Tus comensales no se registran: solo contamos de forma anónima qué platos se miran y cuántas veces se usa la Realidad Aumentada, para mostrarte tus estadísticas.',
    footerTagline: 'Cartas digitales con Realidad Aumentada para restaurantes del Perú. Hecho en Lima.',
    footerProductAria: 'Producto',
    footerMoreAria: 'Más y legal',
    footerDemo: 'Carta demo',
    footerAdmin: 'Ingresar a mi panel',
    footerFaq: 'Preguntas frecuentes',
    footerTerms: 'Términos y condiciones',
    footerPrivacy: 'Política de privacidad',
    footerCopy: 'Las cifras de beneficios son metas del piloto, no resultados.',
  },
};

let currentLang = langStore.get();
const t = (key) => I18N[currentLang]?.[key] ?? I18N[DEFAULT_LANG][key] ?? key;

async function getJson(path, opts = {}) {
  let res;
  try {
    res = await fetch(API + path, { headers: { Accept: 'application/json', ...(opts.body ? { 'Content-Type': 'application/json' } : {}) }, ...opts });
  } catch {
    const e = new Error('Network error'); e.code = 'NETWORK'; throw e;
  }
  let body = null;
  try { body = await res.json(); } catch { /* empty body */ }
  if (!res.ok) {
    const e = new Error(body?.message || `Error ${res.status}`);
    e.status = res.status; e.code = body?.code; e.details = body?.details;
    throw e;
  }
  return body;
}

// ---------------------------------------------------------------------------
// Mobile navigation & FAQ a11y
const navToggle = $('.nav-toggle');
const nav = $('#siteNav');
navToggle.addEventListener('click', () => {
  const open = nav.classList.toggle('is-open');
  navToggle.setAttribute('aria-expanded', String(open));
  navToggle.setAttribute('aria-label', open ? t('navClose') : t('navOpen'));
});
nav.addEventListener('click', (e) => {
  if (e.target.closest('a')) {
    nav.classList.remove('is-open');
    navToggle.setAttribute('aria-expanded', 'false');
    navToggle.setAttribute('aria-label', t('navOpen'));
  }
});
document.querySelectorAll('.faq').forEach((details) => {
  const summary = details.querySelector('summary');
  details.addEventListener('toggle', () => {
    summary?.setAttribute('aria-expanded', String(details.open));
  });
});
$('#year').textContent = String(new Date().getFullYear());

// ---------------------------------------------------------------------------
// Contact links (configured via data-whatsapp / data-email / data-admin-url on <body>)
const CONTACT = {
  whatsapp: (document.body.dataset.whatsapp || '').replace(/\D/g, ''),
  email: (document.body.dataset.email || '').trim(),
  adminUrl: (document.body.dataset.adminUrl || '').trim(),
};
const waUrl = (text) => `https://wa.me/${CONTACT.whatsapp}${text ? `?text=${encodeURIComponent(text)}` : ''}`;
const waLabel = (n) => (n.startsWith('51') && n.length === 11 ? `+51 ${n.slice(2, 5)} ${n.slice(5, 8)} ${n.slice(8)}` : `+${n}`);

function initContact() {
  if (CONTACT.whatsapp) {
    document.querySelectorAll('[data-whatsapp-link]').forEach((a) => {
      a.href = waUrl(t('waDefaultText'));
      a.target = '_blank';
      a.rel = 'noopener noreferrer';
    });
    document.querySelectorAll('[data-whatsapp-label]').forEach((s) => { s.textContent = waLabel(CONTACT.whatsapp); });
  }
  if (CONTACT.email) {
    document.querySelectorAll('[data-email-link]').forEach((a) => { a.href = `mailto:${CONTACT.email}`; });
    document.querySelectorAll('[data-email-label]').forEach((s) => { s.textContent = CONTACT.email; });
  }
  document.querySelectorAll('[data-contact]').forEach((node) => { node.hidden = !CONTACT[node.dataset.contact]; });
  if (CONTACT.adminUrl) document.querySelectorAll('[data-admin-link]').forEach((a) => { a.href = CONTACT.adminUrl; });
  else document.querySelectorAll('[data-admin-link]').forEach((a) => a.remove());
}

// ---------------------------------------------------------------------------
// Responsive YouTube embeds (About the Product & About the Team)
const YT_ID_RE = /^[a-zA-Z0-9_-]{11}$/;
function initVideos() {
  document.querySelectorAll('[data-youtube-embed]').forEach((frame) => {
    const id = (frame.dataset.youtubeId || '').trim();
    if (!YT_ID_RE.test(id)) return;
    const title = frame.dataset.videoKey === 'team' ? t('videoTeamTitle') : t('videoProductTitle');
    const existing = frame.querySelector('iframe');
    if (existing) {
      existing.title = title;
      return;
    }
    frame.innerHTML = `<iframe src="https://www.youtube-nocookie.com/embed/${encodeURIComponent(id)}" title="${esc(title)}" loading="lazy" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>`;
  });
}

// ---------------------------------------------------------------------------
// Interactive 3D / AR Demo (US01)
const viewer = $('#demoViewer');
const switcher = $('#modelSwitcher');
const dimsEl = $('#demoDims');
const FALLBACK_MODELS = [{ id: 'lomo-saltado', name: 'Lomo saltado', glbUrl: `${API}/assets/models/lomo-saltado.glb`, dimensions: { widthM: 0.28, depthM: 0.28, heightM: 0.065 } }];
let activeModel = FALLBACK_MODELS[0];
let qrReady = false;
let viewerHasError = false;

if (reducedMotion) viewer.removeAttribute('auto-rotate');

function dimsText(d) {
  if (!d) return '';
  const cm = (m) => Math.round(m * 100);
  const round = d.widthM && d.depthM && Math.abs(d.widthM - d.depthM) / Math.max(d.widthM, d.depthM) < 0.1;
  return round ? t('demoDimsRound')(cm(Math.max(d.widthM, d.depthM))) : t('demoDimsRect')(cm(d.widthM), cm(d.depthM));
}

function updateDemoCopy() {
  if (activeModel) {
    viewer.alt = t('demoViewerAlt')(activeModel.name);
    dimsEl.textContent = dimsText(activeModel.dimensions);
  }
  const note = $('#demoNote');
  if (viewerHasError) note.textContent = t('demoNoteError');
  else if (qrReady) note.innerHTML = t('demoNoteDesktop');
  else note.innerHTML = t('demoNoteMobile');
}

function selectModel(m, btn) {
  activeModel = m;
  viewerHasError = false;
  viewer.src = m.glbUrl || `${API}/assets/models/${m.id}.glb`;
  updateDemoCopy();
  switcher.querySelectorAll('.chip').forEach((c) => c.setAttribute('aria-pressed', String(c === btn)));
}

async function initDemo() {
  let models = FALLBACK_MODELS;
  try {
    const list = await getJson('/models');
    if (Array.isArray(list) && list.length) models = list.filter((m) => m.id !== 'generico');
  } catch { /* fallback */ }
  switcher.innerHTML = models.map((m, i) => `<button type="button" class="chip" data-i="${i}" aria-pressed="false">${esc(m.name)}</button>`).join('');
  const start = Math.max(0, models.findIndex((m) => m.id === 'lomo-saltado'));
  selectModel(models[start], switcher.children[start]);
  switcher.addEventListener('click', (e) => {
    const b = e.target.closest('.chip');
    if (b) selectModel(models[+b.dataset.i], b);
  });
}

viewer.addEventListener('error', () => {
  viewerHasError = true;
  updateDemoCopy();
});

async function initQr() {
  const isDesktop = matchMedia('(hover: hover) and (pointer: fine)').matches;
  if (!isDesktop) return;
  try {
    const { default: qrcode } = await import(QR_LIB);
    const qr = qrcode(0, 'M');
    qr.addData(`${location.origin}/m/demo`);
    qr.make();
    $('#qrCode').innerHTML = qr.createSvgTag({ cellSize: 4, margin: 0, scalable: true });
    $('#demoQr').classList.add('is-ready');
    qrReady = true;
    updateDemoCopy();
  } catch { /* keep demo link */ }
}

// ---------------------------------------------------------------------------
// Plans (US03) + Calculator
const FALLBACK_PLANS = [
  { code: 'EMPRENDEDOR', name: 'Emprendedor', priceSoles: 49, maxTables: 15, maxDishes: 30, aiAnalysis: true },
  { code: 'CRECIMIENTO', name: 'Crecimiento', priceSoles: 89, maxTables: 40, maxDishes: 120, aiAnalysis: true },
  { code: 'PRO', name: 'Pro', priceSoles: 129, maxTables: null, maxDishes: null, aiAnalysis: true },
];
let plans = FALLBACK_PLANS;
let plansFromApi = true;
let plansLoaded = false;

function planCard(p) {
  const featured = p.code === 'CRECIMIENTO';
  const items = [
    p.maxTables == null ? t('planUnlimitedTables') : t('planMaxTables')(p.maxTables),
    p.maxDishes == null ? t('planUnlimitedDishes') : t('planMaxDishes')(p.maxDishes),
    t('planAr'),
    p.aiAnalysis ? t('planAi') : t('planManual'),
    t('planAllergens'),
    t('planAnalytics'),
  ];
  return `<article class="plan card${featured ? ' plan--featured' : ''}" aria-labelledby="plan-${esc(p.code)}">
    ${featured ? `<span class="plan__badge">${esc(t('planFeatured'))}</span>` : ''}
    <h3 class="plan__name" id="plan-${esc(p.code)}">${esc(p.name)}</h3>
    <p class="plan__price">${soles(p.priceSoles)} <small>${esc(t('planPerMonth'))}</small></p>
    <ul>${items.map((i) => `<li>${esc(i)}</li>`).join('')}</ul>
    <a class="btn ${featured ? 'btn--primary' : 'btn--ghost'}" href="#piloto" data-plan="${esc(p.code)}">${esc(t('planCta')(p.name))}</a>
  </article>`;
}

function renderPlans() {
  const grid = $('#plansGrid');
  grid.innerHTML = plans.map(planCard).join('');
  let note = $('.plans__note');
  if (!plansFromApi) {
    if (!note) {
      grid.insertAdjacentHTML('afterend', `<p class="muted small plans__note">${esc(t('plansRefNote'))}</p>`);
    } else {
      note.textContent = t('plansRefNote');
    }
  } else if (note) {
    note.remove();
  }
  updateCalc();
}

async function initPlans() {
  const grid = $('#plansGrid');
  grid.innerHTML = '<div class="plan card plan--skeleton"></div>'.repeat(3);
  plansFromApi = true;
  try {
    const list = await getJson('/plans');
    if (Array.isArray(list) && list.length) plans = [...list].sort((a, b) => a.priceSoles - b.priceSoles);
    else plansFromApi = false;
  } catch { plansFromApi = false; }
  plansLoaded = true;
  renderPlans();
}

const calcInput = $('#calcTables');
function recommend(n) {
  return plans.find((p) => p.maxTables == null || p.maxTables >= n) || plans[plans.length - 1];
}
function updateCalc() {
  const n = Math.round(Number(calcInput.value));
  const out = $('#calcResult');
  if (!Number.isFinite(n) || n < 1 || n > 500) {
    out.innerHTML = `<p class="muted" style="margin:0">${esc(t('calcInvalid'))}</p>`;
    return;
  }
  const p = recommend(n);
  const perTableDay = p.priceSoles / n / 30;
  out.innerHTML = `
    <p class="calc__plan">${esc(t('calcRecPrefix'))} <strong>${esc(p.name)}</strong></p>
    <p class="muted small" style="margin:0">${p.maxTables == null ? esc(t('calcUnlimited')) : esc(t('calcCovers')(p.maxTables, n))}</p>
    <dl class="calc__figures">
      <div><dt>${esc(t('calcMonthly'))}</dt><dd>${soles(p.priceSoles)}</dd></div>
      <div><dt>${esc(t('calcPerTableDay'))}</dt><dd>${soles(perTableDay, 2)}</dd></div>
    </dl>
    <a class="btn btn--primary btn--sm" href="#piloto" data-tables="${n}">${esc(t('calcCta')(n))}</a>`;
}
calcInput.addEventListener('input', updateCalc);
document.querySelectorAll('[data-step]').forEach((b) =>
  b.addEventListener('click', () => {
    const v = Math.min(500, Math.max(1, Math.round(Number(calcInput.value) || 0) + Number(b.dataset.step)));
    calcInput.value = String(v);
    updateCalc();
  }),
);
document.addEventListener('click', (e) => {
  const tBtn = e.target.closest('[data-tables]');
  if (tBtn) $('#tables').value = tBtn.dataset.tables;
});

// ---------------------------------------------------------------------------
// Pilot Lead Form (US04)
const form = $('#leadForm');
const FIELDS = ['restaurantName', 'contactName', 'email', 'phone', 'tables'];

function validate(data) {
  const err = {};
  if (data.restaurantName.length < 2) err.restaurantName = t('errRestaurant');
  if (data.contactName.length < 2) err.contactName = t('errContact');
  if (!data.email) err.email = t('errEmailEmpty');
  else if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(data.email)) err.email = t('errEmailFormat');
  const digits = data.phone.replace(/\D/g, '');
  if (!digits) err.phone = t('errPhoneEmpty');
  else if (!/^(51)?9\d{8}$/.test(digits) && !(digits.length >= 7 && digits.length <= 12)) err.phone = t('errPhoneFormat');
  if (data.tables === '' || data.tables == null) err.tables = t('errTablesEmpty');
  else if (!Number.isInteger(Number(data.tables)) || Number(data.tables) < 1 || Number(data.tables) > 500) err.tables = t('errTablesRange');
  if (!form.elements.consent.checked) err.consent = t('errConsent');
  return err;
}

const CHECKED = [...FIELDS, 'consent'];
function showErrors(err) {
  for (const f of CHECKED) {
    const input = form.elements[f];
    const msg = err[f] || '';
    $(`#${f}-err`).textContent = msg;
    if (msg) input.setAttribute('aria-invalid', 'true');
    else input.removeAttribute('aria-invalid');
  }
  const first = CHECKED.find((f) => err[f]);
  if (first) form.elements[first].focus();
}

function clearFieldError(e) {
  const f = e.target.name;
  if (f && e.target.getAttribute('aria-invalid') === 'true') {
    e.target.removeAttribute('aria-invalid');
    $(`#${f}-err`).textContent = '';
  }
}
form.addEventListener('input', clearFieldError);
form.addEventListener('change', clearFieldError);

form.addEventListener('submit', async (e) => {
  e.preventDefault();
  $('#formError').textContent = '';
  const raw = Object.fromEntries(FIELDS.map((f) => [f, String(form.elements[f].value || '').trim()]));
  const err = validate(raw);
  showErrors(err);
  if (Object.keys(err).length) return;

  const payload = { ...raw, tables: Number(raw.tables) };
  const submit = $('#leadSubmit');
  submit.disabled = true;
  submit.textContent = t('leadSubmitting');
  try {
    const res = await getJson('/public/leads', { method: 'POST', body: JSON.stringify(payload) });
    const success = $('#leadSuccess');
    const waText = t('successWaMsg')(payload.contactName, payload.restaurantName, payload.tables);
    success.innerHTML = `<div class="big" aria-hidden="true">🎉</div><h3>${esc(t('successTitle'))}</h3>
      <p>${esc(res?.message || t('successDefaultMsg'))}</p>
      <p class="muted small">${esc(t('successEmailPrefix'))} <strong>${esc(payload.email)}</strong>.</p>
      ${CONTACT.whatsapp ? `<a class="btn btn--whatsapp" href="${esc(waUrl(waText))}" target="_blank" rel="noopener noreferrer">${esc(t('successWaCta'))}</a>` : ''}`;
    [...form.children].forEach((c) => { if (c !== success) c.hidden = true; });
    success.hidden = false;
    success.focus();
  } catch (ex) {
    if (ex.code === 'VALIDATION_ERROR' && ex.details && typeof ex.details === 'object') {
      const fieldErr = {};
      const other = [];
      for (const [k, v] of Object.entries(ex.details)) (FIELDS.includes(k) ? (fieldErr[k] = String(v)) : other.push(String(v)));
      showErrors(fieldErr);
      $('#formError').textContent = other.length ? other.join(' ') : (Object.keys(fieldErr).length ? t('errReviewFields') : ex.message);
    } else if (ex.code === 'NETWORK') {
      $('#formError').textContent = t('errNetwork');
    } else {
      $('#formError').textContent = ex.message ? `${ex.message}. ${t('errGeneric')}` : t('errGeneric');
    }
  } finally {
    submit.disabled = false;
    submit.textContent = t('leadSubmit');
  }
});

// ---------------------------------------------------------------------------
// Language Switcher (en_US default + es_419)
function applyLanguage(lang) {
  currentLang = lang === 'es_419' ? 'es_419' : 'en_US';
  langStore.set(currentLang);
  document.documentElement.lang = t('htmlLang');
  document.title = t('pageTitle');
  $('meta[name="description"]')?.setAttribute('content', t('metaDesc'));

  document.querySelectorAll('[data-i18n]').forEach((node) => {
    const val = t(node.dataset.i18n);
    if (typeof val === 'string') node.textContent = val;
  });
  document.querySelectorAll('[data-i18n-html]').forEach((node) => {
    const val = t(node.dataset.i18nHtml);
    if (typeof val === 'string') node.innerHTML = val;
  });
  document.querySelectorAll('[data-i18n-placeholder]').forEach((node) => {
    const val = t(node.dataset.i18nPlaceholder);
    if (typeof val === 'string') node.setAttribute('placeholder', val);
  });
  document.querySelectorAll('[data-i18n-aria]').forEach((node) => {
    const val = t(node.dataset.i18nAria);
    if (typeof val === 'string') node.setAttribute('aria-label', val);
  });
  document.querySelectorAll('[data-i18n-alt]').forEach((node) => {
    const val = t(node.dataset.i18nAlt);
    if (typeof val === 'string') node.setAttribute('alt', val);
  });
  document.querySelectorAll('[data-lang]').forEach((btn) => {
    btn.setAttribute('aria-pressed', String(btn.dataset.lang === currentLang));
  });
  navToggle.setAttribute('aria-label', nav.classList.contains('is-open') ? t('navClose') : t('navOpen'));

  initContact();
  initVideos();
  updateDemoCopy();
  if (plansLoaded) renderPlans();
  else updateCalc();
}

document.querySelectorAll('[data-lang]').forEach((btn) => {
  btn.addEventListener('click', () => applyLanguage(btn.dataset.lang));
});

applyLanguage(currentLang);
initDemo();
initQr();
initPlans();
