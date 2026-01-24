const ready = (callback) => {
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", callback);
  } else {
    callback();
  }
};

const ensureFallbackCanvas = (container) => {
  if (container.tagName === "CANVAS") {
    return container;
  }

  let canvas = container.querySelector("canvas");
  if (!canvas) {
    canvas = document.createElement("canvas");
    canvas.setAttribute("aria-hidden", "true");
    container.innerHTML = "";
    container.appendChild(canvas);
  }
  return canvas;
};

const drawFallbackGlobe = (container) => {
  const canvas = ensureFallbackCanvas(container);
  const ctx = canvas.getContext("2d");
  const rect = container.getBoundingClientRect();
  const size = Math.max(220, Math.min(rect.width || 0, rect.height || 0) || 220);
  canvas.width = size * (window.devicePixelRatio || 1);
  canvas.height = size * (window.devicePixelRatio || 1);
  ctx.scale(window.devicePixelRatio || 1, window.devicePixelRatio || 1);

  const radius = size / 2 - 8;
  const center = size / 2;
  const glow = ctx.createRadialGradient(
    center - radius / 3,
    center - radius / 3,
    radius / 6,
    center,
    center,
    radius
  );
  glow.addColorStop(0, "rgba(125, 225, 255, 0.9)");
  glow.addColorStop(0.6, "rgba(20, 90, 160, 0.9)");
  glow.addColorStop(1, "rgba(5, 15, 40, 1)");

  ctx.clearRect(0, 0, size, size);
  ctx.beginPath();
  ctx.arc(center, center, radius, 0, Math.PI * 2);
  ctx.fillStyle = glow;
  ctx.fill();

  ctx.strokeStyle = "rgba(255, 255, 255, 0.12)";
  ctx.lineWidth = 1;
  for (let lat = -60; lat <= 60; lat += 30) {
    const phi = (90 - lat) * (Math.PI / 180);
    const y = center + radius * Math.cos(phi);
    const r = radius * Math.sin(phi);
    ctx.beginPath();
    ctx.ellipse(center, y, r, r / 3, 0, 0, Math.PI * 2);
    ctx.stroke();
  }
};

const startGlobe = (container) => {
  if (!window.Globe) {
    drawFallbackGlobe(container);
    return;
  }

  if (container.dataset.globeLoaded === "true") return;
  container.dataset.globeLoaded = "true";

  const pins = JSON.parse(container.dataset.pins || "[]");
  const dayTextureUrl =
    container.dataset.textureUrl ||
    "https://unpkg.com/three-globe/example/img/earth-day.jpg";
  const nightTextureUrl =
    container.dataset.nightTextureUrl ||
    "https://unpkg.com/three-globe/example/img/earth-night.jpg";
  const bumpUrl =
    container.dataset.bumpUrl ||
    "https://unpkg.com/three-globe/example/img/earth-topology.png";
  const pinData = pins.map((pin) => {
    const count = Number(pin.count || 0);
    return {
      ...pin,
      radius: Math.max(0.12, Math.min(0.28, 0.12 + count * 0.04)),
      altitude: Math.max(0.03, Math.min(0.14, 0.03 + count * 0.02)),
      color: "#ff6a5b"
    };
  });

  const globe = new window.Globe(container);
  const applyDayNight = () => {
    const hour = new Date().getHours();
    const isNight = hour < 6 || hour >= 18;
    globe.globeImageUrl(isNight ? nightTextureUrl : dayTextureUrl);
    globe.atmosphereColor(isNight ? "#4b78c2" : "#7ddfff");
    globe.atmosphereAltitude(isNight ? 0.12 : 0.16);
  };

  globe
    .backgroundColor("rgba(0,0,0,0)")
    .bumpImageUrl(bumpUrl)
    .showAtmosphere(true)
    .pointsData(pinData)
    .pointLat("lat")
    .pointLng("lon")
    .pointRadius((d) => d.radius)
    .pointAltitude((d) => d.altitude)
    .pointColor((d) => d.color)
    .pointsMerge(true);

  applyDayNight();

  const controls = globe.controls();
  if (controls) {
    controls.enableZoom = false;
    controls.autoRotate = true;
    controls.autoRotateSpeed = 0.4;
  }

  const resize = () => {
    const rect = container.getBoundingClientRect();
    const size = Math.max(220, Math.min(rect.width || 0, rect.height || 0) || 220);
    globe.width(size).height(size);
  };

  resize();
  window.addEventListener("resize", resize);

  const dayNightTimer = window.setInterval(applyDayNight, 10 * 60 * 1000);
  document.addEventListener("visibilitychange", () => {
    if (!document.hidden) applyDayNight();
  });

  const teardown = () => {
    window.clearInterval(dayNightTimer);
    window.removeEventListener("resize", resize);
  };

  container.addEventListener("turbo:before-cache", teardown, { once: true });
};

const boot = () => {
  document.querySelectorAll("[data-globe='true']").forEach(startGlobe);
};

ready(boot);
document.addEventListener("turbo:load", boot);
