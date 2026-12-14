(function () {
  "use strict";
  var cards = Array.prototype.slice.call(document.querySelectorAll(".project-card"));
  var filters = Array.prototype.slice.call(document.querySelectorAll("[data-filter]"));
  var search = document.getElementById("project-search");
  var count = document.getElementById("result-count");
  var empty = document.getElementById("empty-state");
  var activeFilter = "all";
  var toast = document.getElementById("toast");
  var toastTimer;

  function announce(message) {
    toast.textContent = message;
    toast.classList.add("show");
    window.clearTimeout(toastTimer);
    toastTimer = window.setTimeout(function () { toast.classList.remove("show"); }, 2600);
  }

  function updateCards() {
    var query = search.value.trim().toLowerCase();
    var visible = 0;
    cards.forEach(function (card) {
      var categoryMatch = activeFilter === "all" || card.dataset.category === activeFilter;
      var searchMatch = !query || card.textContent.toLowerCase().indexOf(query) !== -1;
      card.hidden = !(categoryMatch && searchMatch);
      if (!card.hidden) visible += 1;
    });
    count.textContent = "Showing " + visible + " of " + cards.length + " projects";
    empty.hidden = visible !== 0;
  }

  filters.forEach(function (button) {
    button.addEventListener("click", function () {
      activeFilter = button.dataset.filter;
      filters.forEach(function (item) {
        var active = item === button;
        item.classList.toggle("active", active);
        item.setAttribute("aria-pressed", active ? "true" : "false");
      });
      updateCards();
    });
  });
  search.addEventListener("input", updateCards);

  async function copyPortfolioLink() {
    try {
      await navigator.clipboard.writeText(window.location.href);
      announce("Portfolio link copied.");
    } catch (error) {
      var temp = document.createElement("textarea");
      temp.value = window.location.href;
      temp.setAttribute("readonly", "");
      temp.style.position = "fixed";
      temp.style.opacity = "0";
      document.body.appendChild(temp);
      temp.select();
      var copied = document.execCommand("copy");
      temp.remove();
      announce(copied ? "Portfolio link copied." : "Copy the page address from your browser.");
    }
  }

  var copyButton = document.getElementById("copy-link");
  copyButton.addEventListener("click", copyPortfolioLink);
  document.getElementById("share-page").addEventListener("click", async function () {
    if (navigator.share) {
      try {
        await navigator.share({
          title: "Pharmacy Innovation Portfolio | Pharm.D Vault",
          text: "Explore the pharmacy education projects and digital learning tools from Pharm.D Vault Organization.",
          url: window.location.href
        });
      } catch (error) {
        if (error && error.name !== "AbortError") await copyPortfolioLink();
      }
    } else {
      await copyPortfolioLink();
    }
  });
  document.getElementById("print-page").addEventListener("click", function () {
    window.print();
  });
  updateCards();
})();