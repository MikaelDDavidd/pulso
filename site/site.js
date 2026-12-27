// Demonstração com números inventados: nada é lido da máquina de quem visita.
document.documentElement.classList.add("js");
const $ = (s, el = document) => el.querySelector(s);
const $$ = (s, el = document) => [...el.querySelectorAll(s)];
const still = matchMedia("(prefers-reduced-motion: reduce)").matches;

/* ---------- herói: encerrar apps e ver as colunas descerem ---------- */
const TOTAL = 24, BASE = { cpu: 0.09, ram: 6.5 };
const APPS = [
  { name: "Docker (OrbStack)", color: "#2563a8", ram: 3.9, cpu: 0.22 },
  { name: "Android (emulador e Gradle)", color: "#246a3e", ram: 3.1, cpu: 0.31 },
  { name: "Xcode", color: "#1a5fb4", ram: 2.9, cpu: 0.18 },
  { name: "Claude", color: "#a04a2c", ram: 2.4, cpu: 0.06 },
  // O app não encerra o simulador em bloco.
  { name: "Simulador de iOS", color: "#5c6370", ram: 1.7, cpu: 0.04, locked: true },
  { name: "Safari", color: "#14689f", ram: 1.2, cpu: 0.03 }
];
const gb = (v) => `${v.toFixed(1).replace(".", ",")} GB`;
const open = new Set(APPS.map((_, i) => i));
const list = $("#apps");
list.innerHTML = APPS.map((a, i) =>
  `<div class="ap" data-i="${i}"><span class="ai" style="background:${a.color}">${a.name[0]}</span><span class="nm">${a.name}</span><span class="mb">${gb(a.ram)}</span><button type="button" aria-label="Encerrar ${a.name}"${a.locked ? ' disabled title="O Pulso não encerra o simulador em bloco"' : ""}></button></div>`).join("");

const color = (v, high, bad) => `var(--${v >= bad ? "bad" : v >= high ? "warn" : "ok"})`;
let wobble = 0;
function paint() {
  let cpu = BASE.cpu + wobble, ram = BASE.ram;
  open.forEach((i) => { cpu += APPS[i].cpu; ram += APPS[i].ram; });
  cpu = Math.min(0.99, Math.max(0.02, cpu));
  for (const [id, v, high, bad] of [["cpu", cpu, 0.6, 0.85], ["ram", ram / TOTAL, 0.75, 0.9]]) {
    const bar = $(`#g-${id}`);
    bar.style.transform = `scaleY(${v})`;
    bar.style.background = color(v, high, bad);
    $(`#v-${id}`).textContent = `${Math.round(v * 100)}%`;
  }
}
function quit(i) {
  open.delete(i);
  $(`.ap[data-i="${i}"]`).classList.add("gone");
  paint();
}
function reopen() {
  APPS.forEach((_, i) => open.add(i));
  $$(".ap").forEach((el) => el.classList.remove("gone"));
  paint();
}

let touched = false;
const finger = $("#finger"), monitor = $(".monitor");
const stopDemo = () => { touched = true; finger.classList.remove("show"); };
list.addEventListener("click", (e) => {
  const button = e.target.closest("button");
  if (!button || button.disabled) return;
  stopDemo();
  quit(Number(button.closest(".ap").dataset.i));
});
$("#again").addEventListener("click", () => { stopDemo(); reopen(); });
monitor.addEventListener("pointerdown", stopDemo);

const sleep = (ms) => new Promise((ok) => setTimeout(ok, ms));
async function demo() {
  while (!touched) {
    await sleep(1800);
    for (const i of [0, 1]) {
      if (touched) return;
      const a = $(`.ap[data-i="${i}"] button`).getBoundingClientRect(), b = monitor.getBoundingClientRect();
      finger.classList.add("show");
      finger.style.transform = `translate(${a.left + a.width / 2 - b.left}px, ${a.top + a.height / 2 - b.top}px)`;
      await sleep(850);
      if (touched) return;
      finger.classList.remove("tap");
      void finger.offsetWidth;
      finger.classList.add("tap");
      await sleep(180);
      if (touched) return;
      quit(i);
      await sleep(1300);
    }
    finger.classList.remove("show");
    await sleep(2600);
    if (!touched) reopen();
  }
}
setTimeout(paint, still ? 0 : 500);
if (!still) {
  demo();
  setInterval(() => { wobble = Math.random() * 0.05 - 0.025; paint(); }, 2000);
}

/* ---------- processos que se somam ---------- */
const fold = [
  ["Claude", "#a04a2c", "2,41 GB", ["Claude", "Claude Helper (Renderer)", "Claude Helper (GPU)", "Claude Helper", "claude", "node"]],
  ["Safari", "#14689f", "1,18 GB", ["Safari", "Safari Web Content", "Safari Graphics and Media", "Safari Networking"]]
];
$("#fold").innerHTML = fold.map(([n, c, total, procs]) =>
  `<div class="group"><div class="sum"><span class="ai" style="background:${c}">${n[0]}</span>${n}<small>${procs.length} processos</small><b>${total}</b></div>${procs.map((p, i) => `<div class="proc"><span>${p}</span><span>${Math.round(520 / (i + 1.3))} MB</span></div>`).join("")}</div>`).join("");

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
  $$(".group").forEach((g) => g.classList.add("folded"));
} else {
  setInterval(() => visible.has($("#fold")) && $$(".group").forEach((g, i) => setTimeout(() => g.classList.toggle("folded"), i * 180)), 2600);
  setInterval(() => {
    if (dragged || !visible.has($(".thresholds"))) return;
    const next = Number(range.value) + step * 2;
    if (next >= 98 || next <= 40) step = -step;
    range.value = next;
    meters();
  }, 60);
}
addEventListener("scroll", () => $(".top").classList.toggle("scrolled", scrollY > 8), { passive: true });
