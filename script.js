const products = [
  {
    id: "arc-lamp",
    name: "Arc Floor Lamp",
    category: "Decor",
    price: 149,
    rating: 4.8,
    badge: "Best seller",
    stock: true,
    image: "assets/arc-lamp.png",
    colors: ["#1f3b45", "#f3b73f", "#f6f0e6"],
    description: "A warm metal floor lamp with a compact footprint and dimmable evening glow."
  },
  {
    id: "wave-speaker",
    name: "Wave Bluetooth Speaker",
    category: "Audio",
    price: 89,
    rating: 4.7,
    badge: "New",
    stock: true,
    image: "assets/wave-speaker.png",
    colors: ["#18202b", "#16847f", "#e85d4f"],
    description: "Portable sound with a woven shell, punchy bass, and all-day battery life."
  },
  {
    id: "stoneware-set",
    name: "Stoneware Bowl Set",
    category: "Kitchen",
    price: 72,
    rating: 4.6,
    badge: "Hand glazed",
    stock: true,
    image: "assets/stoneware-set.png",
    colors: ["#d9e8e6", "#c85c46", "#6c9b3b"],
    description: "Four stackable bowls with a satin finish for everyday meals and hosting."
  },
  {
    id: "atlas-backpack",
    name: "Atlas Day Backpack",
    category: "Travel",
    price: 118,
    rating: 4.9,
    badge: "Top rated",
    stock: true,
    image: "assets/atlas-backpack.png",
    colors: ["#263238", "#e85d4f", "#f3b73f"],
    description: "A water resistant daily pack with padded laptop storage and quick-access pockets."
  },
  {
    id: "tempo-watch",
    name: "Tempo Fitness Watch",
    category: "Wellness",
    price: 199,
    rating: 4.8,
    badge: "Limited",
    stock: true,
    image: "assets/tempo-watch.png",
    colors: ["#111827", "#16847f", "#c7d7dc"],
    description: "Lightweight health tracking, sleep insights, and a crisp always-on display."
  },
  {
    id: "aero-bottle",
    name: "Aero Steel Bottle",
    category: "Travel",
    price: 44,
    rating: 4.5,
    badge: "Eco pick",
    stock: true,
    image: "assets/aero-bottle.png",
    colors: ["#16847f", "#e85d4f", "#f6f0e6"],
    description: "Double-wall stainless steel bottle that keeps drinks cold through the day."
  },
  {
    id: "calm-diffuser",
    name: "Calm Reed Diffuser",
    category: "Decor",
    price: 56,
    rating: 4.4,
    badge: "Low stock",
    stock: false,
    image: "assets/calm-diffuser.png",
    colors: ["#d4e7e1", "#b85a50", "#8d774f"],
    description: "A clean botanical scent in a sculptural glass vessel for quiet rooms."
  },
  {
    id: "pulse-trainers",
    name: "Pulse Knit Trainers",
    category: "Wellness",
    price: 132,
    rating: 4.7,
    badge: "Comfort",
    stock: true,
    image: "assets/pulse-trainers.png",
    colors: ["#f3b73f", "#18202b", "#16847f"],
    description: "Breathable trainers with cushioned support for walks, errands, and light workouts."
  }
];

const currency = new Intl.NumberFormat("en-US", {
  style: "currency",
  currency: "USD",
  maximumFractionDigits: 0
});

const state = {
  category: "All",
  query: "",
  maxPrice: 220,
  minRating: 0,
  inStockOnly: false,
  sort: "featured",
  cart: JSON.parse(localStorage.getItem("luma-cart") || "{}")
};

const nodes = {
  productGrid: document.querySelector("#productGrid"),
  resultCount: document.querySelector("#resultCount"),
  emptyState: document.querySelector("#emptyState"),
  searchInput: document.querySelector("#searchInput"),
  priceRange: document.querySelector("#priceRange"),
  priceValue: document.querySelector("#priceValue"),
  ratingFilter: document.querySelector("#ratingFilter"),
  stockFilter: document.querySelector("#stockFilter"),
  sortSelect: document.querySelector("#sortSelect"),
  resetFilters: document.querySelector("#resetFilters"),
  categoryButtons: document.querySelectorAll("[data-category]"),
  cartToggle: document.querySelector("#cartToggle"),
  closeCart: document.querySelector("#closeCart"),
  cartDrawer: document.querySelector("#cartDrawer"),
  scrim: document.querySelector("#scrim"),
  cartCount: document.querySelector("#cartCount"),
  cartItems: document.querySelector("#cartItems"),
  cartSubtotal: document.querySelector("#cartSubtotal"),
  checkoutButton: document.querySelector("#checkoutButton"),
  quickView: document.querySelector("#quickView"),
  closeQuickView: document.querySelector("#closeQuickView"),
  quickImage: document.querySelector("#quickImage"),
  quickCategory: document.querySelector("#quickCategory"),
  quickName: document.querySelector("#quickName"),
  quickDescription: document.querySelector("#quickDescription"),
  quickPrice: document.querySelector("#quickPrice"),
  quickRating: document.querySelector("#quickRating"),
  quickAdd: document.querySelector("#quickAdd")
};

function getVisibleProducts() {
  const filtered = products.filter((product) => {
    const matchesCategory = state.category === "All" || product.category === state.category;
    const searchableText = `${product.name} ${product.category} ${product.description}`.toLowerCase();
    const matchesSearch = searchableText.includes(state.query.toLowerCase());
    const matchesPrice = product.price <= state.maxPrice;
    const matchesRating = product.rating >= state.minRating;
    const matchesStock = !state.inStockOnly || product.stock;

    return matchesCategory && matchesSearch && matchesPrice && matchesRating && matchesStock;
  });

  return filtered.sort((a, b) => {
    if (state.sort === "price-low") return a.price - b.price;
    if (state.sort === "price-high") return b.price - a.price;
    if (state.sort === "rating") return b.rating - a.rating;
    return products.indexOf(a) - products.indexOf(b);
  });
}

function renderProducts() {
  const visibleProducts = getVisibleProducts();

  nodes.resultCount.textContent = `${visibleProducts.length} product${visibleProducts.length === 1 ? "" : "s"} shown`;
  nodes.emptyState.hidden = visibleProducts.length > 0;

  nodes.productGrid.innerHTML = visibleProducts
    .map((product) => {
      const swatches = product.colors
        .map((color) => `<span class="swatch" style="background:${color}" aria-hidden="true"></span>`)
        .join("");
      const actionLabel = product.stock ? "Add to cart" : "Sold out";

      return `
        <article class="product-card">
          <div class="product-media">
            <img src="${product.image}" alt="${product.name}" loading="lazy" />
            <span class="badge">${product.badge}</span>
            <button class="icon-button quick-button" type="button" data-view="${product.id}" aria-label="Quick view ${product.name}">
              <span class="eye-icon" aria-hidden="true"></span>
            </button>
          </div>
          <div class="product-body">
            <div class="product-meta">
              <span class="product-category">${product.category}</span>
              <span class="product-rating">${product.rating.toFixed(1)} rating</span>
            </div>
            <h3>${product.name}</h3>
            <div class="color-row" aria-label="Available colors">${swatches}</div>
            <div class="product-purchase">
              <span class="price">${currency.format(product.price)}</span>
              <button class="primary-action" type="button" data-add="${product.id}" ${product.stock ? "" : "disabled"}>
                ${actionLabel}
              </button>
            </div>
          </div>
        </article>
      `;
    })
    .join("");
}

function saveCart() {
  localStorage.setItem("luma-cart", JSON.stringify(state.cart));
}

function getCartEntries() {
  return Object.entries(state.cart)
    .map(([id, quantity]) => ({
      product: products.find((item) => item.id === id),
      quantity
    }))
    .filter((entry) => entry.product && entry.quantity > 0);
}

function renderCart() {
  const entries = getCartEntries();
  const itemCount = entries.reduce((sum, entry) => sum + entry.quantity, 0);
  const subtotal = entries.reduce((sum, entry) => sum + entry.product.price * entry.quantity, 0);

  nodes.cartCount.textContent = itemCount;
  nodes.cartSubtotal.textContent = currency.format(subtotal);
  nodes.checkoutButton.disabled = entries.length === 0;

  if (!entries.length) {
    nodes.cartItems.innerHTML = `
      <div class="cart-empty">
        <p>Your cart is empty. Add a product to see it here.</p>
      </div>
    `;
    return;
  }

  nodes.cartItems.innerHTML = entries
    .map(({ product, quantity }) => `
      <div class="cart-line">
        <img src="${product.image}" alt="${product.name}" />
        <div class="cart-info">
          <h3>${product.name}</h3>
          <p class="cart-meta">${currency.format(product.price)} each</p>
          <div class="quantity-control" aria-label="Quantity for ${product.name}">
            <button type="button" data-decrease="${product.id}" aria-label="Decrease ${product.name} quantity">-</button>
            <span>${quantity}</span>
            <button type="button" data-increase="${product.id}" aria-label="Increase ${product.name} quantity">+</button>
          </div>
        </div>
        <button class="remove-button" type="button" data-remove="${product.id}">Remove</button>
      </div>
    `)
    .join("");
}

function addToCart(productId) {
  state.cart[productId] = (state.cart[productId] || 0) + 1;
  saveCart();
  renderCart();
}

function updateQuantity(productId, change) {
  const nextQuantity = (state.cart[productId] || 0) + change;

  if (nextQuantity <= 0) {
    delete state.cart[productId];
  } else {
    state.cart[productId] = nextQuantity;
  }

  saveCart();
  renderCart();
}

function openCart() {
  nodes.scrim.hidden = false;
  nodes.cartDrawer.classList.add("is-open");
  nodes.cartDrawer.setAttribute("aria-hidden", "false");
}

function closeCart() {
  nodes.cartDrawer.classList.remove("is-open");
  nodes.cartDrawer.setAttribute("aria-hidden", "true");
  nodes.scrim.hidden = true;
}

function showQuickView(productId) {
  const product = products.find((item) => item.id === productId);
  if (!product) return;

  nodes.quickImage.src = product.image;
  nodes.quickImage.alt = product.name;
  nodes.quickCategory.textContent = product.category;
  nodes.quickName.textContent = product.name;
  nodes.quickDescription.textContent = product.description;
  nodes.quickPrice.textContent = currency.format(product.price);
  nodes.quickRating.textContent = `${product.rating.toFixed(1)} rating`;
  nodes.quickAdd.dataset.add = product.id;
  nodes.quickAdd.disabled = !product.stock;
  nodes.quickAdd.textContent = product.stock ? "Add to cart" : "Sold out";
  nodes.quickView.showModal();
}

function setCategory(category) {
  state.category = category;
  nodes.categoryButtons.forEach((button) => {
    button.classList.toggle("is-active", button.dataset.category === category);
  });
  renderProducts();
}

nodes.categoryButtons.forEach((button) => {
  button.addEventListener("click", () => setCategory(button.dataset.category));
});

nodes.searchInput.addEventListener("input", (event) => {
  state.query = event.target.value.trim();
  renderProducts();
});

nodes.priceRange.addEventListener("input", (event) => {
  state.maxPrice = Number(event.target.value);
  nodes.priceValue.textContent = currency.format(state.maxPrice);
  renderProducts();
});

nodes.ratingFilter.addEventListener("change", (event) => {
  state.minRating = Number(event.target.value);
  renderProducts();
});

nodes.stockFilter.addEventListener("change", (event) => {
  state.inStockOnly = event.target.checked;
  renderProducts();
});

nodes.sortSelect.addEventListener("change", (event) => {
  state.sort = event.target.value;
  renderProducts();
});

nodes.resetFilters.addEventListener("click", () => {
  state.query = "";
  state.maxPrice = 220;
  state.minRating = 0;
  state.inStockOnly = false;
  state.sort = "featured";
  nodes.searchInput.value = "";
  nodes.priceRange.value = "220";
  nodes.priceValue.textContent = currency.format(220);
  nodes.ratingFilter.value = "0";
  nodes.stockFilter.checked = false;
  nodes.sortSelect.value = "featured";
  setCategory("All");
});

nodes.productGrid.addEventListener("click", (event) => {
  const addButton = event.target.closest("[data-add]");
  const viewButton = event.target.closest("[data-view]");

  if (addButton) {
    addToCart(addButton.dataset.add);
    openCart();
  }

  if (viewButton) {
    showQuickView(viewButton.dataset.view);
  }
});

nodes.cartItems.addEventListener("click", (event) => {
  const increase = event.target.closest("[data-increase]");
  const decrease = event.target.closest("[data-decrease]");
  const remove = event.target.closest("[data-remove]");

  if (increase) updateQuantity(increase.dataset.increase, 1);
  if (decrease) updateQuantity(decrease.dataset.decrease, -1);
  if (remove) {
    delete state.cart[remove.dataset.remove];
    saveCart();
    renderCart();
  }
});

nodes.quickAdd.addEventListener("click", () => {
  addToCart(nodes.quickAdd.dataset.add);
  nodes.quickView.close();
  openCart();
});

nodes.cartToggle.addEventListener("click", openCart);
nodes.closeCart.addEventListener("click", closeCart);
nodes.scrim.addEventListener("click", closeCart);

nodes.closeQuickView.addEventListener("click", () => nodes.quickView.close());

nodes.checkoutButton.addEventListener("click", () => {
  if (getCartEntries().length === 0) return;
  alert("Checkout flow ready for integration. This UI prototype keeps purchases in demo mode.");
});

document.addEventListener("keydown", (event) => {
  if (event.key === "Escape") closeCart();
});

renderProducts();
renderCart();
