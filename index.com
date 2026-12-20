<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <title>MenuPro | Cardápio Digital (Demo + AR)</title>
  <meta name="description" content="Demonstração de cardápio digital MenuPro com QR Code, WhatsApp, promoções, painel protegido e Ver na mesa em AR." />
  <script src="https://cdn.tailwindcss.com"></script>
  <script src="https://cdn.jsdelivr.net/npm/qrcode@1.5.3/build/qrcode.min.js"></script>
  <script type="module" src="https://ajax.googleapis.com/ajax/libs/model-viewer/3.5.0/model-viewer.min.js"></script>
  <style>
    html { scroll-behavior: smooth; }
    .no-scrollbar::-webkit-scrollbar { display: none; }
    .no-scrollbar { -ms-overflow-style: none; scrollbar-width: none; }
    model-viewer {
      width: 100%;
      height: 320px;
      background-color: #f8fafc;
      border-radius: 1rem;
    }
  </style>
</head>
<body class="bg-slate-50 text-slate-800 antialiased pb-28">

  <!-- Aviso de Demonstração -->
  <div class="bg-amber-500 text-amber-950 text-xs font-semibold text-center px-3 py-2">
    ⚠️ Demonstração MenuPro — Pratos, preços e modelos 3D são ilustrativos. PIN padrão: <strong>1234</strong>
  </div>

  <!-- Cabeçalho -->
  <header class="bg-white border-b border-slate-200 sticky top-0 z-30">
    <div class="max-w-2xl mx-auto px-4 pt-4 pb-3">
      <div class="flex items-center justify-between gap-2 mb-2.5">
        <div class="flex items-center gap-2 flex-wrap">
          <span class="inline-flex items-center gap-1.5 text-xs font-bold tracking-wide uppercase text-emerald-700 bg-emerald-50 border border-emerald-200 px-2.5 py-1 rounded-full">
            <span class="w-2 h-2 rounded-full bg-emerald-500"></span>
            MenuPro
          </span>
          <span id="storeStatusBadge" class="inline-flex items-center gap-1.5 text-xs font-bold px-2.5 py-1 rounded-full border"></span>
        </div>
        <div class="flex gap-2 shrink-0">
          <button onclick="openQR()" class="text-xs font-semibold px-3 py-1.5 rounded-lg bg-slate-100 hover:bg-slate-200 text-slate-700">
            QR Code
          </button>
          <button id="editToggleBtn" onclick="handleEditButton()" class="text-xs font-semibold px-3 py-1.5 rounded-lg bg-slate-900 text-white hover:bg-slate-800">
            Modo Edição
          </button>
        </div>
      </div>

      <h1 id="restName" class="text-xl sm:text-2xl font-extrabold text-slate-900 leading-tight"></h1>
      <p id="restAddress" class="text-xs sm:text-sm text-slate-500 mt-0.5"></p>
    </div>

    <!-- Barra de Categorias -->
    <nav id="categoryNav" class="max-w-2xl mx-auto px-4 pb-3 flex gap-2 overflow-x-auto no-scrollbar"></nav>
  </header>

  <!-- Conteúdo Principal -->
  <main class="max-w-2xl mx-auto px-4 mt-5">
    <!-- Barra do Admin -->
    <div id="adminBar" class="hidden mb-5 p-3.5 bg-emerald-50 border border-emerald-200 rounded-2xl space-y-3">
      <div class="flex flex-wrap items-center justify-between gap-2">
        <div class="text-xs text-emerald-950">
          <strong>Painel liberado:</strong> alterações salvas neste aparelho.
        </div>
        <div class="flex gap-2">
          <button onclick="openItemModal()" class="text-xs font-bold px-3 py-1.5 rounded-lg bg-emerald-600 hover:bg-emerald-700 text-white">
            + Novo Prato
          </button>
          <button onclick="resetDemo()" class="text-xs font-semibold px-2.5 py-1.5 rounded-lg bg-white border border-slate-300 text-slate-700">
            Resetar
          </button>
        </div>
      </div>

      <div class="flex flex-wrap items-center justify-between gap-2 pt-2 border-t border-emerald-200/80">
        <div class="text-xs font-semibold text-emerald-950">Status de atendimento:</div>
        <div class="flex gap-2">
          <button id="btnSetOpen" onclick="setStoreOpen(true)" class="text-xs font-bold px-3 py-1.5 rounded-lg border">
            Aberto agora
          </button>
          <button id="btnSetClosed" onclick="setStoreOpen(false)" class="text-xs font-bold px-3 py-1.5 rounded-lg border">
            Fechado
          </button>
        </div>
      </div>
    </div>

    <!-- Lista de Produtos -->
    <div id="menuList" class="space-y-6"></div>
  </main>

  <!-- Rodapé -->
  <footer class="max-w-2xl mx-auto px-4 mt-10 pt-6 border-t border-slate-200 text-center text-xs text-slate-400">
    <p>Feito com <strong class="text-slate-600">MenuPro</strong> • Cardápio Digital</p>
    <p class="mt-1">AR requer HTTPS e modelo 3D em .glb (Android/WebXR) ou .usdz (iOS)</p>
  </footer>

  <!-- Bolinha Flutuante do WhatsApp -->
  <a
    id="whatsappFab"
    href="#"
    target="_blank"
    rel="noopener noreferrer"
    aria-label="Falar no WhatsApp"
    title="Pedir ou tirar dúvida no WhatsApp"
    class="fixed bottom-5 right-5 z-40 w-14 h-14 rounded-full bg-[#25D366] hover:bg-[#1ebe5d] active:scale-95 text-white shadow-xl flex items-center justify-center transition"
  >
    <svg viewBox="0 0 32 32" class="w-7 h-7 fill-current" aria-hidden="true">
      <path d="M16 3C8.82 3 3 8.82 3 16c0 2.3.6 4.56 1.74 6.55L3 29l6.65-1.71A12.93 12.93 0 0 0 16 29c7.18 0 13-5.82 13-13S23.18 3 16 3zm7.58 18.42c-.32.9-1.86 1.72-2.59 1.83-.67.1-1.52.14-2.45-.16-.56-.18-1.29-.42-2.22-.82-3.9-1.68-6.45-5.6-6.64-5.86-.2-.26-1.59-2.11-1.59-4.03s1-2.86 1.36-3.25c.36-.39.78-.49 1.04-.49.26 0 .52 0 .75.01.24.01.56-.09.88.67.32.78 1.1 2.69 1.2 2.89.1.2.16.43.03.69-.13.26-.2.43-.39.66-.2.23-.41.51-.59.69-.2.2-.4.41-.17.8.23.39 1.02 1.68 2.19 2.72 1.5 1.34 2.77 1.75 3.16 1.95.39.2.62.16.85-.1.23-.26.98-1.14 1.24-1.53.26-.39.52-.33.88-.2.36.13 2.3 1.08 2.7 1.28.39.2.65.29.75.46.1.16.1.95-.22 1.85z"/>
    </svg>
  </a>

  <!-- Modal Ver na Mesa (AR) -->
  <div id="arModal" class="hidden fixed inset-0 z-50 bg-black/70 flex items-end sm:items-center justify-center p-0 sm:p-4">
    <div class="bg-white rounded-t-2xl sm:rounded-2xl max-w-lg w-full p-5 shadow-2xl space-y-3">
      <div class="flex items-start justify-between gap-3">
        <div>
          <h3 id="arTitle" class="font-bold text-slate-900 text-lg leading-tight">Ver na mesa</h3>
          <p id="arSubtitle" class="text-xs text-slate-500 mt-0.5">Arraste para girar • Pinça para zoom</p>
        </div>
        <button onclick="closeArModal()" class="text-xs font-bold px-2.5 py-1.5 rounded-lg bg-slate-100 text-slate-700">
          Fechar
        </button>
      </div>

      <model-viewer
        id="arViewer"
        ar
        ar-modes="webxr scene-viewer quick-look"
        ar-scale="fixed"
        camera-controls
        auto-rotate
        shadow-intensity="1"
        environment-image="neutral"
      ></model-viewer>

      <div class="flex flex-wrap items-center justify-between gap-2 text-xs">
        <div class="flex items-center gap-1.5">
          <span class="font-semibold text-slate-600">Escala aprox.:</span>
          <button type="button" onclick="setArScale(0.85)" class="px-2 py-1 rounded-md bg-slate-100 hover:bg-slate-200 font-semibold">Pequeno</button>
          <button type="button" onclick="setArScale(1)" class="px-2 py-1 rounded-md bg-slate-100 hover:bg-slate-200 font-semibold">100%</button>
          <button type="button" onclick="setArScale(1.2)" class="px-2 py-1 rounded-md bg-slate-100 hover:bg-slate-200 font-semibold">Grande</button>
        </div>
        <button id="arLaunchBtn" type="button" onclick="triggerAr()" class="px-3.5 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white font-bold">
          Abrir câmera (AR)
        </button>
      </div>

      <p id="arHint" class="text-[11px] text-slate-400">
        Dica: para o tamanho bater com a mesa real, o arquivo .glb/.usdz precisa estar exportado em metros.
      </p>
    </div>
  </div>

  <!-- Modal Senha / PIN -->
  <div id="pinModal" class="hidden fixed inset-0 z-50 bg-black/60 flex items-center justify-center p-4">
    <div class="bg-white rounded-2xl max-w-xs w-full p-5 shadow-xl">
      <h3 class="font-bold text-slate-900 text-lg">Acesso do Estabelecimento</h3>
      <p class="text-xs text-slate-500 mt-1 mb-4">Digite o PIN para alterar status, promoções e pratos.</p>
      <form id="pinForm" class="space-y-3">
        <input
          id="pinInput"
          type="password"
          inputmode="numeric"
          maxlength="8"
          required
          placeholder="PIN (ex: 1234)"
          class="w-full px-3 py-2.5 border border-slate-300 rounded-xl text-sm text-center tracking-widest font-bold"
        />
        <p id="pinError" class="hidden text-xs text-red-600 font-semibold text-center">PIN incorreto.</p>
        <div class="flex gap-2">
          <button type="button" onclick="closePinModal()" class="flex-1 py-2.5 rounded-xl bg-slate-100 text-slate-700 text-sm font-semibold">
            Cancelar
          </button>
          <button type="submit" class="flex-1 py-2.5 rounded-xl bg-slate-900 text-white text-sm font-semibold">
            Entrar
          </button>
        </div>
      </form>
    </div>
  </div>

  <!-- Modal QR Code -->
  <div id="qrModal" class="hidden fixed inset-0 z-50 bg-black/60 flex items-center justify-center p-4">
    <div class="bg-white rounded-2xl max-w-xs w-full p-5 text-center shadow-xl">
      <h3 class="font-bold text-slate-900 text-lg">QR Code do Cardápio</h3>
      <p class="text-xs text-slate-500 mt-1 mb-4">Aponte a câmera do celular para abrir</p>
      <div class="flex justify-center mb-4">
        <canvas id="qrCanvas" class="rounded-lg border border-slate-200 p-2"></canvas>
      </div>
      <p id="qrUrlText" class="text-[11px] text-slate-400 break-all mb-4"></p>
      <button onclick="closeQR()" class="w-full py-2.5 rounded-xl bg-slate-900 text-white text-sm font-semibold">
        Fechar
      </button>
    </div>
  </div>

  <!-- Modal Adicionar / Editar Prato -->
  <div id="itemModal" class="hidden fixed inset-0 z-50 bg-black/60 flex items-end sm:items-center justify-center p-0 sm:p-4">
    <div class="bg-white rounded-t-2xl sm:rounded-2xl max-w-md w-full p-5 shadow-xl max-h-[92vh] overflow-y-auto">
      <h3 id="modalTitle" class="font-bold text-slate-900 text-lg mb-4">Novo Prato</h3>
      <form id="itemForm" class="space-y-3">
        <input type="hidden" id="itemId" />
        <div>
          <label class="text-xs font-semibold text-slate-600">Nome do prato</label>
          <input id="itemName" required type="text" placeholder="Ex: X-Bacon Artesanal" class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm" />
        </div>
        <div class="grid grid-cols-2 gap-3">
          <div>
            <label class="text-xs font-semibold text-slate-600">Categoria</label>
            <input id="itemCategory" required type="text" placeholder="Ex: Lanches" class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm" />
          </div>
          <div>
            <label class="text-xs font-semibold text-slate-600">Preço normal (R$)</label>
            <input id="itemPrice" required type="number" step="0.01" min="0" placeholder="29.90" class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm" />
          </div>
        </div>

        <div class="p-3 rounded-xl bg-amber-50 border border-amber-200 space-y-2">
          <label class="flex items-center gap-2 text-xs font-bold text-amber-950 cursor-pointer">
            <input id="itemPromoActive" type="checkbox" class="rounded" />
            Em promoção
          </label>
          <div class="grid grid-cols-2 gap-2">
            <div>
              <label class="text-[11px] font-semibold text-amber-900">Preço promocional (R$)</label>
              <input id="itemPromoPrice" type="number" step="0.01" min="0" placeholder="24.90" class="w-full mt-1 px-2.5 py-1.5 bg-white border border-amber-300 rounded-lg text-sm" />
            </div>
            <div>
              <label class="text-[11px] font-semibold text-amber-900">Tag (opcional)</label>
              <input id="itemPromoTag" type="text" placeholder="Ex: -17% / Combo" class="w-full mt-1 px-2.5 py-1.5 bg-white border border-amber-300 rounded-lg text-sm" />
            </div>
          </div>
        </div>

        <label class="flex items-center gap-2 text-xs font-bold text-slate-700 cursor-pointer pt-1">
          <input id="itemAvailable" type="checkbox" checked class="rounded" />
          Disponível para venda (desmarque se acabou)
        </label>

        <div>
          <label class="text-xs font-semibold text-slate-600">Descrição</label>
          <textarea id="itemDesc" rows="2" placeholder="Descrição curta do item..." class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm"></textarea>
        </div>
        <div>
          <label class="text-xs font-semibold text-slate-600">URL da foto (opcional)</label>
          <input id="itemImg" type="url" placeholder="https://..." class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm" />
        </div>
        <div class="grid grid-cols-1 sm:grid-cols-2 gap-2">
          <div>
            <label class="text-xs font-semibold text-slate-600">URL modelo 3D (.glb)</label>
            <input id="itemGlb" type="url" placeholder="https://.../prato.glb" class="w-full mt-1 px-2.5 py-2 border border-slate-300 rounded-xl text-xs" />
          </div>
          <div>
            <label class="text-xs font-semibold text-slate-600">URL iOS AR (.usdz)</label>
            <input id="itemUsdz" type="url" placeholder="https://.../prato.usdz" class="w-full mt-1 px-2.5 py-2 border border-slate-300 rounded-xl text-xs" />
          </div>
        </div>

        <div class="flex gap-2 pt-2">
          <button type="button" onclick="closeItemModal()" class="flex-1 py-2.5 rounded-xl bg-slate-100 text-slate-700 text-sm font-semibold">
            Cancelar
          </button>
          <button type="submit" class="flex-1 py-2.5 rounded-xl bg-emerald-600 text-white text-sm font-semibold">
            Salvar
          </button>
        </div>
      </form>
    </div>
  </div>

  <script>
    const RESTAURANT_SLUG = "menupro-demo";
    const ADMIN_PIN = "1234";
    const WHATSAPP_NUMBER = "5519999999999";

    const ITEMS_KEY = `menupro_items_${RESTAURANT_SLUG}_ar`;
    const STATUS_KEY = `menupro_open_${RESTAURANT_SLUG}`;

    const RESTAURANT = {
      name: "Casa Modelo • Demo",
      address: "Prévia ilustrativa • Pedido no WhatsApp + Ver na mesa (AR)"
    };

    const DEFAULT_ITEMS = [
      {
        id: "1",
        category: "Entradas",
        name: "Porção Ilustrativa da Casa",
        description: "Item fictício de demonstração para exibir foto, descrição e preço.",
        price: 28.00,
        promoActive: false,
        promoPrice: null,
        promoTag: "",
        available: true,
        image: "https://images.unsplash.com/photo-1541014741259-de529411b96a?auto=format&fit=crop&w=600&q=80",
        modelGlb: "https://modelviewer.dev/shared-assets/models/Astronaut.glb",
        modelUsdz: ""
      },
      {
        id: "2",
        category: "Pratos Principais",
        name: "Prato Executivo Ilustrativo",
        description: "Exemplo de prato em promoção com modelo 3D de teste.",
        price: 39.90,
        promoActive: true,
        promoPrice: 32.90,
        promoTag: "Promo do dia",
        available: true,
        image: "https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=600&q=80",
        modelGlb: "https://modelviewer.dev/shared-assets/models/Astronaut.glb",
        modelUsdz: ""
      },
      {
        id: "3",
        category: "Bebidas",
        name: "Suco Natural 300ml",
        description: "Sabor e preço apenas ilustrativos.",
        price: 10.00,
        promoActive: false,
        promoPrice: null,
        promoTag: "",
        available: true,
        image: "https://images.unsplash.com/photo-1613478223719-2ab802602423?auto=format&fit=crop&w=600&q=80",
        modelGlb: "",
        modelUsdz: ""
      }
    ];

    let unlocked = false;
    let editMode = false;
    let isOpen = loadStoreStatus();
    let items = loadItems();

    function escapeHtml(str) {
      return String(str ?? "")
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;")
        .replace(/'/g, "&#39;");
    }

    function isSafeHttpUrl(url) {
      return typeof url === "string" && /^https?:\/\//i.test(url.trim());
    }

    function loadItems() {
      try {
        const saved = localStorage.getItem(ITEMS_KEY);
        return saved ? JSON.parse(saved) : DEFAULT_ITEMS.map(i => ({ ...i }));
      } catch {
        return DEFAULT_ITEMS.map(i => ({ ...i }));
      }
    }

    function saveItems() {
      localStorage.setItem(ITEMS_KEY, JSON.stringify(items));
    }

    function loadStoreStatus() {
      const saved = localStorage.getItem(STATUS_KEY);
      return saved === null ? true : saved === "true";
    }

    function setStoreOpen(open) {
      isOpen = Boolean(open);
      localStorage.setItem(STATUS_KEY, String(isOpen));
      render();
    }

    function formatBRL(value) {
      return Number(value || 0).toLocaleString("pt-BR", {
        style: "currency",
        currency: "BRL"
      });
    }

    function buildWhatsAppUrl(item = null) {
      const price = item && item.promoActive && item.promoPrice ? item.promoPrice : item?.price;
      const msg = item
        ? `Olá! Vim pelo cardápio ${RESTAURANT.name} e gostaria de pedir: ${item.name} (${formatBRL(price)}).`
        : `Olá! Vim pelo cardápio ${RESTAURANT.name} (${isOpen ? "Aberto" : "Fechado no momento"}) e gostaria de atendimento.`;
      return `https://wa.me/${WHATSAPP_NUMBER}?text=${encodeURIComponent(msg)}`;
    }

    function renderStatus() {
      const badge = document.getElementById("storeStatusBadge");
      badge.className = isOpen
        ? "inline-flex items-center gap-1.5 text-xs font-bold px-2.5 py-1 rounded-full border bg-emerald-50 text-emerald-700 border-emerald-200"
        : "inline-flex items-center gap-1.5 text-xs font-bold px-2.5 py-1 rounded-full border bg-rose-50 text-rose-700 border-rose-200";
      badge.innerHTML = `<span class="w-2 h-2 rounded-full ${isOpen ? "bg-emerald-500" : "bg-rose-500"}"></span> ${isOpen ? "Aberto" : "Fechado"}`;

      const btnOpen = document.getElementById("btnSetOpen");
      const btnClosed = document.getElementById("btnSetClosed");
      if (btnOpen && btnClosed) {
        btnOpen.className = isOpen
          ? "text-xs font-bold px-3 py-1.5 rounded-lg border bg-emerald-600 text-white border-emerald-600"
          : "text-xs font-bold px-3 py-1.5 rounded-lg border bg-white text-slate-700 border-slate-300";
        btnClosed.className = !isOpen
          ? "text-xs font-bold px-3 py-1.5 rounded-lg border bg-rose-600 text-white border-rose-600"
          : "text-xs font-bold px-3 py-1.5 rounded-lg border bg-white text-slate-700 border-slate-300";
      }
    }

    function render() {
      document.getElementById("restName").textContent = RESTAURANT.name;
      document.getElementById("restAddress").textContent = RESTAURANT.address;
      document.getElementById("whatsappFab").href = buildWhatsAppUrl();
      renderStatus();

      const categories = [...new Set(items.map(i => i.category))];
      document.getElementById("categoryNav").innerHTML = categories.map(cat => `
        <a href="#cat-${encodeURIComponent(cat)}"
           class="shrink-0 text-xs font-semibold px-3.5 py-1.5 rounded-full bg-slate-100 hover:bg-slate-200 text-slate-700 border border-slate-200">
          ${escapeHtml(cat)}
        </a>
      `).join("");

      const list = document.getElementById("menuList");
      if (!items.length) {
        list.innerHTML = `<p class="text-center text-sm text-slate-400 py-10">Nenhum item cadastrado ainda.</p>`;
        return;
      }

      list.innerHTML = categories.map(cat => {
        const catItems = items.filter(i => i.category === cat);
        return `
          <section id="cat-${encodeURIComponent(cat)}" class="scroll-mt-28">
            <h2 class="text-lg font-bold text-slate-900 mb-3">${escapeHtml(cat)}</h2>
            <div class="space-y-3">
              ${catItems.map(item => {
                const isAvailable = item.available !== false;
                const hasPromo = Boolean(item.promoActive && item.promoPrice !== null && Number(item.promoPrice) > 0);
                const has3D = isSafeHttpUrl(item.modelGlb) || isSafeHttpUrl(item.modelUsdz);
                const imgSrc = isSafeHttpUrl(item.image)
                  ? item.image
                  : "https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=400&q=80";

                return `
                  <article class="bg-white border border-slate-200 rounded-2xl p-3 flex gap-3 shadow-sm ${!isAvailable ? "opacity-65" : ""}">
                    <img
                      src="${escapeHtml(imgSrc)}"
                      alt="${escapeHtml(item.name)}"
                      class="w-24 h-24 rounded-xl object-cover shrink-0 bg-slate-100"
                      loading="lazy"
                    />
                    <div class="flex-1 min-w-0 flex flex-col justify-between">
                      <div>
                        <div class="flex items-start justify-between gap-2">
                          <h3 class="font-bold text-slate-900 text-sm leading-snug">${escapeHtml(item.name)}</h3>
                          <div class="flex gap-1 shrink-0">
                            ${hasPromo ? `<span class="text-[10px] font-bold px-2 py-0.5 rounded-full bg-amber-100 text-amber-800">${escapeHtml(item.promoTag || "Promo")}</span>` : ""}
                            ${!isAvailable ? `<span class="text-[10px] font-bold px-2 py-0.5 rounded-full bg-rose-100 text-rose-700">Esgotado</span>` : ""}
                          </div>
                        </div>
                        <p class="text-xs text-slate-500 mt-1 line-clamp-2">${escapeHtml(item.description || "")}</p>
                      </div>

                      <div class="flex items-center justify-between gap-2 mt-2 flex-wrap">
                        <div class="flex items-baseline gap-1.5">
                          ${hasPromo
                            ? `<span class="font-extrabold text-emerald-700 text-sm">${formatBRL(item.promoPrice)}</span>
                               <span class="text-[11px] text-slate-400 line-through">${formatBRL(item.price)}</span>`
                            : `<span class="font-extrabold text-emerald-700 text-sm">${formatBRL(item.price)}</span>`
                          }
                        </div>

                        <div class="flex items-center gap-1.5 flex-wrap">
                          ${has3D ? `
                            <button onclick="openArModal('${escapeHtml(item.id)}')" class="text-[11px] font-bold px-2.5 py-1 rounded-lg bg-indigo-50 text-indigo-700 border border-indigo-200 hover:bg-indigo-100">
                              Ver na mesa
                            </button>
                          ` : ""}

                          ${isAvailable && isOpen ? `
                            <a href="${escapeHtml(buildWhatsAppUrl(item))}" target="_blank" rel="noopener noreferrer"
                               class="text-[11px] font-bold px-2.5 py-1 rounded-lg bg-emerald-50 text-emerald-700 border border-emerald-200 hover:bg-emerald-100">
                              Pedir
                            </a>
                          ` : ""}

                          ${editMode ? `
                            <button onclick="toggleAvailability('${escapeHtml(item.id)}')" class="text-[11px] font-semibold px-2 py-1 rounded-lg border ${isAvailable ? "bg-amber-50 text-amber-800 border-amber-200" : "bg-emerald-50 text-emerald-700 border-emerald-200"}">
                              ${isAvailable ? "Esgotado" : "Reativar"}
                            </button>
                            <button onclick="openItemModal('${escapeHtml(item.id)}')" class="text-[11px] font-semibold px-2 py-1 rounded-lg bg-slate-100 text-slate-700">
                              Editar
                            </button>
                            <button onclick="deleteItem('${escapeHtml(item.id)}')" class="text-[11px] font-semibold px-2 py-1 rounded-lg bg-red-50 text-red-600">
                              Excluir
                            </button>
                          ` : ""}
                        </div>
                      </div>
                    </div>
                  </article>
                `;
              }).join("")}
            </div>
          </section>
        `;
      }).join("");
    }

    function openArModal(id) {
      const item = items.find(i => i.id === id);
      if (!item) return;

      const viewer = document.getElementById("arViewer");
      document.getElementById("arTitle").textContent = item.name;
      document.getElementById("arSubtitle").textContent = "Prévia 3D • Toque em 'Abrir câmera (AR)' para posicionar na mesa";

      if (isSafeHttpUrl(item.modelGlb)) viewer.setAttribute("src", item.modelGlb.trim());
      else viewer.removeAttribute("src");

      if (isSafeHttpUrl(item.modelUsdz)) viewer.setAttribute("ios-src", item.modelUsdz.trim());
      else viewer.removeAttribute("ios-src");

      setArScale(1);
      document.getElementById("arModal").classList.remove("hidden");
    }

    function closeArModal() {
      document.getElementById("arModal").classList.add("hidden");
    }

    function setArScale(factor) {
      const viewer = document.getElementById("arViewer");
      viewer.scale = `${factor} ${factor} ${factor}`;
    }

    function triggerAr() {
      const viewer = document.getElementById("arViewer");
      if (window.location.protocol === "file:") {
        alert("Para abrir a câmera em AR, publique este HTML em HTTPS (ex.: Vercel, Netlify ou GitHub Pages).");
        return;
      }
      if (viewer.canActivateAR) {
        viewer.activateAR();
      } else {
        alert("Seu navegador/aparelho não informou suporte direto a AR aqui — você ainda pode girar o modelo 3D na tela.");
      }
    }

    function handleEditButton() {
      if (!unlocked) return openPinModal();
      editMode = !editMode;
      syncEditUI();
      render();
    }

    function syncEditUI() {
      const btn = document.getElementById("editToggleBtn");
      const bar = document.getElementById("adminBar");
      btn.textContent = editMode ? "Sair da Edição" : "Modo Edição";
      btn.className = editMode
        ? "text-xs font-semibold px-3 py-1.5 rounded-lg bg-emerald-600 text-white"
        : "text-xs font-semibold px-3 py-1.5 rounded-lg bg-slate-900 text-white hover:bg-slate-800";
      bar.classList.toggle("hidden", !editMode);
    }

    function openPinModal() {
      document.getElementById("pinInput").value = "";
      document.getElementById("pinError").classList.add("hidden");
      document.getElementById("pinModal").classList.remove("hidden");
      setTimeout(() => document.getElementById("pinInput").focus(), 50);
    }

    function closePinModal() {
      document.getElementById("pinModal").classList.add("hidden");
    }

    document.getElementById("pinForm").addEventListener("submit", (e) => {
      e.preventDefault();
      if (document.getElementById("pinInput").value.trim() === ADMIN_PIN) {
        unlocked = true;
        editMode = true;
        closePinModal();
        syncEditUI();
        render();
      } else {
        document.getElementById("pinError").classList.remove("hidden");
      }
    });

    function toggleAvailability(id) {
      items = items.map(i => i.id === id ? { ...i, available: i.available === false ? true : false } : i);
      saveItems();
      render();
    }

    function openItemModal(id = null) {
      const modal = document.getElementById("itemModal");
      const title = document.getElementById("modalTitle");
      if (id) {
        const item = items.find(i => i.id === id);
        if (!item) return;
        title.textContent = "Editar Prato";
        document.getElementById("itemId").value = item.id;
        document.getElementById("itemName").value = item.name;
        document.getElementById("itemCategory").value = item.category;
        document.getElementById("itemPrice").value = item.price;
        document.getElementById("itemPromoActive").checked = Boolean(item.promoActive);
        document.getElementById("itemPromoPrice").value = item.promoPrice ?? "";
        document.getElementById("itemPromoTag").value = item.promoTag || "";
        document.getElementById("itemAvailable").checked = item.available !== false;
        document.getElementById("itemDesc").value = item.description || "";
        document.getElementById("itemImg").value = item.image || "";
        document.getElementById("itemGlb").value = item.modelGlb || "";
        document.getElementById("itemUsdz").value = item.modelUsdz || "";
      } else {
        title.textContent = "Novo Prato";
        document.getElementById("itemForm").reset();
        document.getElementById("itemId").value = "";
        document.getElementById("itemAvailable").checked = true;
      }
      modal.classList.remove("hidden");
    }

    function closeItemModal() {
      document.getElementById("itemModal").classList.add("hidden");
    }

    document.getElementById("itemForm").addEventListener("submit", (e) => {
      e.preventDefault();
      const id = document.getElementById("itemId").value;
      const promoActive = document.getElementById("itemPromoActive").checked;
      const promoRaw = parseFloat(document.getElementById("itemPromoPrice").value);

      const payload = {
        id: id || String(Date.now()),
        name: document.getElementById("itemName").value.trim(),
        category: document.getElementById("itemCategory").value.trim(),
        price: parseFloat(document.getElementById("itemPrice").value),
        promoActive: promoActive && !Number.isNaN(promoRaw) && promoRaw > 0,
        promoPrice: promoActive && !Number.isNaN(promoRaw) && promoRaw > 0 ? promoRaw : null,
        promoTag: document.getElementById("itemPromoTag").value.trim(),
        available: document.getElementById("itemAvailable").checked,
        description: document.getElementById("itemDesc").value.trim(),
        image: document.getElementById("itemImg").value.trim(),
        modelGlb: document.getElementById("itemGlb").value.trim(),
        modelUsdz: document.getElementById("itemUsdz").value.trim()
      };

      items = id ? items.map(i => i.id === id ? payload : i) : [...items, payload];
      saveItems();
      closeItemModal();
      render();
    });

    function deleteItem(id) {
      if (!confirm("Remover este item do cardápio?")) return;
      items = items.filter(i => i.id !== id);
      saveItems();
      render();
    }

    function resetDemo() {
      if (!confirm("Voltar para os itens e status originais da demo?")) return;
      items = DEFAULT_ITEMS.map(i => ({ ...i }));
      isOpen = true;
      localStorage.setItem(STATUS_KEY, "true");
      saveItems();
      render();
    }

    function openQR() {
      const url = window.location.href;
      document.getElementById("qrUrlText").textContent = url;
      QRCode.toCanvas(document.getElementById("qrCanvas"), url, { width: 200, margin: 1 }, (err) => {
        if (err) document.getElementById("qrUrlText").textContent = "Não foi possível gerar o QR Code para este endereço.";
      });
      document.getElementById("qrModal").classList.remove("hidden");
    }

    function closeQR() {
      document.getElementById("qrModal").classList.add("hidden");
    }

    render();
  </script>
</body>
</html>
