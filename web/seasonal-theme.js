(function () {
  "use strict";

  // Seasonal switch point: update this value when changing to a later holiday theme.
  var ACTIVE_THEME = "christmas";

  function mountSeasonalTheme() {
    if (!document.body || document.getElementById("pdv-seasonal-overlay")) return;

    document.documentElement.setAttribute("data-pdv-season", ACTIVE_THEME);
    if (ACTIVE_THEME !== "christmas") return;

    var overlay = document.createElement("div");
    overlay.id = "pdv-seasonal-overlay";
    overlay.setAttribute("aria-hidden", "true");

    var lights = document.createElement("div");
    lights.id = "pdv-seasonal-lights";
    var lightColors = ["#d43b3b", "#27864d", "#e2ba45"];
    for (var i = 0; i < 18; i += 1) {
      var bulb = document.createElement("span");
      bulb.className = "pdv-festive-light";
      bulb.style.setProperty("--light-x", (2 + i * 5.65) + "%");
      bulb.style.setProperty("--light-y", (4 + (i % 2) * 4) + "px");
      bulb.style.setProperty("--light-color", lightColors[i % lightColors.length]);
      bulb.style.setProperty("--light-delay", (-Math.random() * 2.8).toFixed(2) + "s");
      lights.appendChild(bulb);
    }
    overlay.appendChild(lights);

    var reduceMotion = window.matchMedia &&
      window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (!reduceMotion) {
      var mobile = window.matchMedia && window.matchMedia("(max-width: 600px)").matches;
      var flakeCount = mobile ? 14 : 26;
      for (var j = 0; j < flakeCount; j += 1) {
        var flake = document.createElement("span");
        flake.className = "pdv-snowflake";
        flake.textContent = j % 7 === 0 ? "✦" : "❄";
        flake.style.setProperty("--flake-x", Math.random() * 100 + "%");
        flake.style.setProperty("--flake-size", (8 + Math.random() * 10).toFixed(1) + "px");
        flake.style.setProperty("--flake-opacity", (0.42 + Math.random() * 0.38).toFixed(2));
        flake.style.setProperty("--flake-wind", ((Math.random() - 0.5) * 12).toFixed(1) + "vw");
        flake.style.setProperty("--flake-duration", (15 + Math.random() * 13).toFixed(1) + "s");
        flake.style.setProperty("--flake-delay", (-Math.random() * 24).toFixed(1) + "s");
        overlay.appendChild(flake);
      }
    }

    document.body.appendChild(overlay);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", mountSeasonalTheme, { once: true });
  } else {
    mountSeasonalTheme();
  }
})();
