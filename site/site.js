// Demonstração com números inventados: nada é lido da máquina de quem visita.
document.documentElement.classList.add("js");
const $ = (s, el = document) => el.querySelector(s);
const $$ = (s, el = document) => [...el.querySelectorAll(s)];
const still = matchMedia("(prefers-reduced-motion: reduce)").matches;

/* ---------- herói: o painel do app; encerrar um app derruba as barras ---------- */
const TOTAL = 16, BASE = { cpu: 0.1, ram: 4.6 };
const line = (d) => `<svg viewBox="0 0 24 24" fill="none" stroke="#e6e6ea" stroke-width="1.7" stroke-linejoin="round" aria-hidden="true">${d}</svg>`;
const APPS = [
  { name: "Android (emulador e Gradle)", n: 4, ram: 2.6, cpu: 0.22, icon: line('<rect x="7" y="3" width="10" height="18" rx="2.5"/><path d="M11 18h2"/>') },
  { name: "Docker (OrbStack)", n: 3, ram: 2.4, cpu: 0.34, icon: line('<path d="m12 3 8 4.5v9L12 21l-8-4.5v-9L12 3Zm0 9 8-4.5M12 12 4 7.5M12 12v9"/>') },
  { name: "Xcode", n: 6, ram: 2.1, cpu: 0.16, color: "#1a5fb4" },
  { name: "Claude", n: 134, ram: 1.7, cpu: 0.05, color: "#a04a2c" },
  // O app não encerra o simulador em bloco.
  { name: "Simulador de iOS", n: 87, ram: 0.9, cpu: 0.03, locked: true, icon: line('<rect x="6.5" y="2.5" width="11" height="19" rx="3"/><path d="M10 5.5h4"/>') },
  { name: "Safari", n: 9, ram: 0.7, cpu: 0.02, color: "#14689f" }
];
const num = (v, d = 1) => v.toFixed(d).replace(".", ",");
const pop = $("#pop");
const metric = (id, name) => `<div class="m">${name}<span id="${id}-t"></span><div class="track"><i id="${id}-b"></i></div></div>`;
pop.innerHTML =
  `<div class="metrics">${metric("cpu", "CPU")}${metric("mem", "Memória")}${metric("gpu", "GPU")}${metric("disk", "Disco")}
   <div class="details"><span>Memória comprimida</span><b>3,9 GB</b><span>Swap</span><b>1,5 GB</b><span>Disco lendo</span><b id="rd">12 MB/s</b><span>Disco gravando</span><b id="wr">6 MB/s</b></div></div>
   <div class="hr"></div><div class="seg"><span class="on">Memória</span><span>CPU</span></div>
   <div class="apps" id="apps">${APPS.map((a, i) =>
     `<div class="ap" data-i="${i}"><span class="chev">›</span><span class="ai"${a.color ? ` style="background:${a.color}"` : ""}>${a.icon || a.name[0]}</span><span class="nm">${a.name}</span><small>${a.n}</small><span class="mb">${num(a.ram)} GB</span><button type="button" aria-label="Encerrar ${a.name}"${a.locked ? " disabled" : ""}></button></div>`).join("")}</div>
   <div class="foot"><span class="check"><i></i>Abrir no login</span><span class="gb">Sair</span></div>`;

const color = (v, high, bad) => (v >= bad ? "#ff6961" : v >= high ? "#f7e04b" : "#75e06b");
const open = new Set(APPS.map((_, i) => i));
let wobble = 0;
function set(id, v, high, bad, text) {
  const bar = $(`#${id}-b`);
  bar.style.transform = `scaleX(${v})`;
  bar.style.background = color(v, high, bad);
  $(`#${id}-t`).textContent = text;
}
function paint() {
  let cpu = BASE.cpu + wobble, ram = BASE.ram;
  open.forEach((i) => { cpu += APPS[i].cpu; ram += APPS[i].ram; });
  cpu = Math.min(0.99, Math.max(0.02, cpu));
  const mem = ram / TOTAL;
  set("cpu", cpu, 0.6, 0.85, `${Math.round(cpu * 100)}%`);
  set("mem", mem, 0.75, 0.9, `${num(ram, 2)} GB de 16 GB`);
  set("gpu", 0.31 + wobble, 0.6, 0.85, `${Math.round((0.31 + wobble) * 100)}%`);
  set("disk", 0.81, 0.8, 0.92, "140,77 GB livres");
  for (const [id, v, high, bad] of [["m-cpu", cpu, 0.6, 0.85], ["m-ram", mem, 0.75, 0.9]]) {
    $(`#${id}`).style.setProperty("--v", v);
    $(`#${id}`).style.setProperty("--c", color(v, high, bad));
  }
}
function quit(i) {
  open.delete(i);
  $(`.ap[data-i="${i}"]`).classList.add("gone");
  paint();
}
function reopen() {
  APPS.forEach((_, i) => open.add(i));
  $$(".ap").forEach((el) => el.classList.remove("gone", "point"));
  paint();
}

// O painel é desenhado em 340 pontos e cresce ou encolhe para caber na primeira dobra.
const fit = $("#fit"), desk = $("#desk");
let zoom = 1;
function resize() {
  const tall = innerHeight - 180, height = pop.offsetHeight;
  zoom = Math.min((desk.clientWidth - 28) / 340, innerWidth > 900 ? Math.max(0.8, Math.min(1.12, tall / (height + 70))) : 1.1);
  pop.style.transform = `scale(${zoom})`;
  fit.style.width = `${340 * zoom}px`;
  fit.style.height = `${height * zoom + 34}px`;
}
resize();
addEventListener("resize", resize);

let touched = false;
const finger = $("#finger");
const stopDemo = () => { touched = true; finger.classList.remove("show"); $$(".ap").forEach((el) => el.classList.remove("point")); };
$("#apps").addEventListener("click", (e) => {
  const button = e.target.closest("button");
  if (!button || button.disabled) return;
  stopDemo();
  quit(Number(button.closest(".ap").dataset.i));
});
$("#again").addEventListener("click", () => { stopDemo(); reopen(); });
desk.addEventListener("pointerdown", stopDemo);

const sleep = (ms) => new Promise((ok) => setTimeout(ok, ms));
async function demo() {
  while (!touched) {
    await sleep(1800);
    for (const i of [0, 1]) {
      if (touched) return;
      const row = $(`.ap[data-i="${i}"]`);
      const a = $("button", row).getBoundingClientRect(), b = desk.getBoundingClientRect();
      finger.classList.add("show");
      finger.style.transform = `translate(${a.left + a.width / 2 - b.left}px, ${a.top + a.height / 2 - b.top}px)`;
      await sleep(500);
      if (touched) return;
      row.classList.add("point");
      await sleep(400);
      if (touched) return;
      finger.classList.remove("tap");
      void finger.offsetWidth;
      finger.classList.add("tap");
      await sleep(180);
      if (touched) return;
      quit(i);
      await sleep(1400);
    }
    finger.classList.remove("show");
    await sleep(2600);
    if (!touched) reopen();
  }
}
setTimeout(paint, still ? 0 : 500);
if (!still) {
  demo();
  setInterval(() => { wobble = Math.random() * 0.04 - 0.02; paint(); }, 2000);
}

/* ---------- 134 processos que viram uma linha ---------- */
const swarm = $("#swarm"), dots = $("#dots"), n = $("#n");
// Espalhados por uma sequência fixa, para o desenho ser o mesmo a cada visita.
dots.innerHTML = Array.from({ length: 134 }, (_, i) => {
  const x = (i * 0.618034) % 1, y = (i * 0.754878) % 1;
  return `<i style="left:calc(${(x * 100).toFixed(2)}% - ${(x * 14).toFixed(1)}px);top:calc(${(y * 100).toFixed(2)}% - ${(y * 14).toFixed(1)}px);transition-delay:${(i % 20) * 12}ms"></i>`;
}).join("");

/* ---------- onde cada medidor muda de cor ---------- */
const METERS = [["CPU e GPU", 0.6, 0.85], ["Memória", 0.75, 0.9], ["Disco", 0.8, 0.92]];
$("#cols").innerHTML = METERS.map(([n, high, bad]) =>
  `<div class="th"><div class="col"><u class="mark" style="bottom:${high * 100}%"></u><u class="mark" style="bottom:${bad * 100}%"></u><i></i></div><span>${n}</span></div>`).join("");
const range = $("#range");
let dragged = false, step = 1;
function meters() {
  const v = range.value / 100;
  $("#pct").textContent = `${range.value}%`;
  $$("#cols .col i").forEach((bar, i) => {
    bar.style.transform = `scaleY(${v})`;
    bar.style.background = color(v, METERS[i][1], METERS[i][2]);
  });
}
range.addEventListener("input", () => { dragged = true; meters(); });
meters();

/* ---------- entrada por rolagem ---------- */
const visible = new Set();
const watch = new IntersectionObserver((entries) => entries.forEach((e) => {
  if (e.isIntersecting) e.target.classList.add("in");
  e.isIntersecting ? visible.add(e.target) : visible.delete(e.target);
}), { threshold: 0.2 });
$$(".reveal").forEach((el) => watch.observe(el));
if (still) {
  swarm.classList.add("joined");
} else {
  setInterval(() => visible.has(swarm) && swarm.classList.toggle("joined"), 3000);
  setInterval(() => {
    if (dragged || !visible.has($(".thresholds"))) return;
    const next = Number(range.value) + step * 2;
    if (next >= 98 || next <= 40) step = -step;
    range.value = next;
    meters();
  }, 60);
}
addEventListener("scroll", () => $(".top").classList.toggle("scrolled", scrollY > 8), { passive: true });
