/* =====================================================================
   Hathout Store — shared data & connection settings
   Used by the site (index.html) and the dashboard (admin/index.html).

   1) supabase: paste the Project URL and the publishable (anon) key here.
      While they are empty, everything runs in "demo mode" and edits are
      saved only in the current browser.
   2) products / settings below are the starting data. Once Supabase is
      connected, the live data comes from the database instead.
   ===================================================================== */
window.HS = {
  supabase: { url: "https://jsqhedxnqensygrwqzzu.supabase.co", key: "sb_publishable_lBL5JVbf92BvrNmhhCdiFw_ykuec5GR" },

  cats: [
    { id: "phones",  name: "الهواتف",        art: { kind: "phone", style: "pro17", color: "#C9CACC" } },
    { id: "audio",   name: "السماعات",       art: { kind: "buds" } },
    { id: "power",   name: "الشحن",          art: { kind: "charger" } },
    { id: "protect", name: "الحماية",        art: { kind: "case", color: "#2F3A4F" } },
    { id: "watch",   name: "الساعات الذكية", art: { kind: "watch", color: "#2B2B30" } }
  ],

  settings: {
    contact: {
      whatsapp: "201023602024",
      phone: "01023602024",
      facebook: "https://www.facebook.com/share/1CXvdjomvR/?mibextid=wwXIfr",
      instagram: "",
      tiktok: ""
    },
    branches: [
      { name: "فرع مول 4",          addr: "مول 4 شوبينج، مدينة السادات",  open: 11, close: 24, q: "Moll 4 shopping, Sadat City, Egypt", phone: "01023602024" },
      { name: "فرع داون تاون مول", addr: "داون تاون مول، مدينة السادات", open: 11, close: 24, q: "Downtown Mall, Sadat City, Egypt",   phone: "01023602024" }
    ],
    topbar: [
      "توصيل لكل أنحاء مدينة السادات — والدفع عند الاستلام",
      "جميع المنتجات أصلية ومعها فاتورة وضمان",
      "استبدل هاتفك القديم واحصل على خصم فوري على الجديد"
    ],
    slides: [
      { eyebrow: "وصل حديثًا", title: "iPhone 17 Pro Max", sub: "التصميم الأقوى. الكاميرا الأذكى. الأداء الأسرع.", pid: "p1" },
      { eyebrow: "الأكثر مبيعًا من سامسونج", title: "Galaxy S25 Ultra", sub: "قوة الذكاء الاصطناعي، وكاميرا بدقة احترافية.", pid: "p2" },
      { eyebrow: "إكسسوارات أصلية", title: "كل ما يكمّل هاتفك.", sub: "سماعات، شواحن، حماية وساعات ذكية — بضمان وبأسعار تنافسية.", pid: "" }
    ],
    faq: [
      ["كيف أطلب من الموقع؟", "أضف المنتجات إلى السلة، أدخل اسمك ورقم هاتفك واختر طريقة الاستلام، ثم اضغط «إتمام الطلب عبر واتساب». يصلنا طلبك كاملًا ونتواصل معك للتأكيد."],
      ["هل المنتجات أصلية؟", "نعم، جميع منتجاتنا أصلية ومعها فاتورة وضمان."],
      ["ما طرق الدفع المتاحة؟", "الدفع نقدًا عند الاستلام، أو عبر المحافظ الإلكترونية وإنستاباي."],
      ["هل يوجد توصيل؟", "نوصّل لكل أنحاء مدينة السادات، وتكلفة التوصيل حسب المنطقة. وللمحافظات الأخرى نتفق معك على الشحن عبر واتساب."],
      ["كيف يعمل برنامج الاستبدال؟", "أرسل بيانات هاتفك من نموذج الاستبدال، ونرد عليك بعرض سعر يُخصم مباشرةً من سعر هاتفك الجديد."]
    ],
    delivery: { fee: 0, note: "حسب المنطقة" }
  },

  products: [
    { id: "p1", sort: 1, cat: "phones", brand: "Apple", kind: "phone", style: "pro17", name: "iPhone 17 Pro Max", price: 82000, old: 86500, tag: "الأكثر طلبًا", stock: true,
      colors: [["Cosmic Orange","#D9773A"],["Deep Blue","#2F3D5C"],["Silver","#DCDDDF"]], storage: [["256GB",0],["512GB",12000],["1TB",24000]],
      specs: { screen: "6.9 بوصة ProMotion 120Hz", chip: "Apple A19 Pro", cam: "3 كاميرات 48MP", ram: "12GB", bat: "حتى 37 ساعة فيديو", sto: "من 256GB" } },
    { id: "p2", sort: 2, cat: "phones", brand: "Samsung", kind: "phone", style: "ultra", name: "Galaxy S25 Ultra", price: 64000, old: 69000, tag: "", stock: true,
      colors: [["Titanium Silverblue","#9AA7B8"],["Titanium Black","#2B2D31"],["Titanium Gray","#8D8A86"],["Titanium Whitesilver","#E3E3E0"]], storage: [["256GB",0],["512GB",6000]],
      specs: { screen: "6.9 بوصة AMOLED 120Hz", chip: "Snapdragon 8 Elite", cam: "200MP رئيسية", ram: "12GB", bat: "5000 mAh", sto: "من 256GB" } },
    { id: "p3", sort: 3, cat: "phones", brand: "Apple", kind: "phone", style: "duo", name: "iPhone 17", price: 52000, old: 0, tag: "جديد", stock: true,
      colors: [["Lavender","#CFC6E8"],["Sage","#BCC9B2"],["Mist Blue","#B9CCE0"],["Black","#2A2A2E"],["White","#F0F0F0"]], storage: [["256GB",0],["512GB",11000]],
      specs: { screen: "6.3 بوصة ProMotion 120Hz", chip: "Apple A19", cam: "كاميرتان 48MP", ram: "8GB", bat: "حتى 30 ساعة فيديو", sto: "من 256GB" } },
    { id: "p4", sort: 4, cat: "phones", brand: "Samsung", kind: "phone", style: "pill", name: "Galaxy A56 5G", price: 20500, old: 22000, tag: "", stock: true,
      colors: [["Graphite","#3A3B3F"],["Light Gray","#D7D8DA"],["Olive","#8E9572"],["Pink","#E7C8CE"]], storage: [["256GB",0]],
      specs: { screen: "6.7 بوصة AMOLED 120Hz", chip: "Exynos 1580", cam: "50MP رئيسية", ram: "8GB", bat: "5000 mAh", sto: "256GB" } },
    { id: "p5", sort: 5, cat: "phones", brand: "Xiaomi", kind: "phone", style: "square", name: "Redmi Note 14 Pro", price: 15999, old: 17200, tag: "", stock: true,
      colors: [["Midnight Black","#232326"],["Ocean Blue","#3A6E9E"],["Lavender Purple","#B7A6D6"]], storage: [["256GB",0],["512GB",2500]],
      specs: { screen: "6.67 بوصة AMOLED 120Hz", chip: "Dimensity 7300 Ultra", cam: "200MP رئيسية", ram: "8GB", bat: "5110 mAh", sto: "من 256GB" } },
    { id: "p6", sort: 6, cat: "phones", brand: "OPPO", kind: "phone", style: "square", name: "Reno 13 5G", price: 24500, old: 0, tag: "", stock: true,
      colors: [["Plume White","#ECEBE8"],["Luminous Blue","#8FB2D6"]], storage: [["256GB",0]],
      specs: { screen: "6.59 بوصة AMOLED 120Hz", chip: "Dimensity 8350", cam: "50MP رئيسية", ram: "12GB", bat: "5600 mAh", sto: "256GB" } },
    { id: "p7", sort: 7, cat: "phones", brand: "realme", kind: "phone", style: "round", name: "realme 14 Pro", price: 18900, old: 0, tag: "", stock: false,
      colors: [["Pearl White","#EEEDEA"],["Suede Grey","#7C7F84"]], storage: [["256GB",0]],
      specs: { screen: "6.77 بوصة OLED 120Hz", chip: "Dimensity 7300 Energy", cam: "50MP رئيسية", ram: "8GB", bat: "6000 mAh", sto: "256GB" } },
    { id: "a1", sort: 8,  cat: "audio",   brand: "Hathout Select", kind: "buds",    name: "سماعة لاسلكية بعزل ضوضاء", price: 1250, old: 1600, tag: "", stock: true },
    { id: "a2", sort: 9,  cat: "audio",   brand: "Hathout Select", kind: "head",    name: "سماعة رأس لاسلكية", price: 1850, old: 0, tag: "", stock: true, colors: [["Black","#232326"],["Sand","#D8CBB7"],["Navy","#2E3C58"]] },
    { id: "c1", sort: 10, cat: "power",   brand: "Anker",          kind: "charger", name: "شاحن سريع USB-C ‏25W", price: 650, old: 0, tag: "", stock: true },
    { id: "c2", sort: 11, cat: "power",   brand: "Anker",          kind: "bank",    name: "باور بانك 20000mAh", price: 1150, old: 1400, tag: "", stock: true, colors: [["Black","#232326"],["White","#ECECEE"]] },
    { id: "c3", sort: 12, cat: "power",   brand: "Hathout Select", kind: "cable",   name: "كابل USB-C مضفّر ‏1 متر", price: 280, old: 0, tag: "", stock: true, colors: [["Graphite","#3A3A40"],["White","#E9E9EC"]] },
    { id: "s1", sort: 13, cat: "protect", brand: "Hathout Select", kind: "case",    name: "جراب سيليكون لـ iPhone 17 Pro Max", price: 350, old: 450, tag: "", stock: true, colors: [["Navy","#2F3A4F"],["Stone","#B9B3A9"],["Black","#232326"],["Clay","#B76E57"]], fits: ["iPhone 17 Pro Max"] },
    { id: "s2", sort: 14, cat: "protect", brand: "Hathout Select", kind: "glass",   name: "واقي شاشة زجاجي 9H", price: 150, old: 0, tag: "تركيب مجاني", stock: true },
    { id: "s3", sort: 16, cat: "protect", brand: "Hathout Select", kind: "case",    name: "جراب شفاف MagSafe لـ iPhone 17", price: 450, old: 0, tag: "", stock: true, color: "#CFE0F2", fits: ["iPhone 17"] },
    { id: "s4", sort: 17, cat: "protect", brand: "Hathout Select", kind: "case",    name: "جراب ضد الصدمات لـ Galaxy S25 Ultra", price: 550, old: 650, tag: "", stock: true, colors: [["Black","#2B2D31"],["Blue","#2F3D5C"]], fits: ["Galaxy S25 Ultra"] },
    { id: "s5", sort: 18, cat: "protect", brand: "Hathout Select", kind: "glass",   name: "اسكرينة خصوصية لـ iPhone 17 Pro Max", price: 250, old: 0, tag: "", stock: true, color: "#5B6B86", fits: ["iPhone 17 Pro Max"] },
    { id: "s6", sort: 19, cat: "protect", brand: "Hathout Select", kind: "case",    name: "جراب جلد لـ Redmi Note 14 Pro", price: 300, old: 0, tag: "", stock: true, colors: [["Brown","#7A4E32"],["Black","#232326"]], fits: ["Redmi Note 14 Pro"] },
    { id: "s7", sort: 20, cat: "protect", brand: "Hathout Select", kind: "glass",   name: "اسكرينة 9H لـ Galaxy S25 Ultra", price: 200, old: 0, tag: "", stock: true, color: "#22E6FF", fits: ["Galaxy S25 Ultra"] },
    { id: "w1", sort: 15, cat: "watch",   brand: "Hathout Select", kind: "watch",   name: "ساعة ذكية بمكالمات بلوتوث", price: 2300, old: 2800, tag: "", stock: true, colors: [["Midnight","#2B2B30"],["Starlight","#E5DED2"],["Blue","#3B4F72"]] }
  ]
};
