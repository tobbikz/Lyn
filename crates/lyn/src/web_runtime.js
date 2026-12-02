const __lyn_root = document.getElementById("lyn-root");
const __lyn_root_style = document.documentElement.style;

function __lyn_print(s) {
  const line = document.createElement("div");
  line.className = "log";
  line.textContent = String(s);
  __lyn_root.appendChild(line);
  console.log(s);
}

function __lyn_assert(c) {
  if (!c) throw new Error("assert failed");
}

function __lyn_page_title(s) {
  document.title = String(s);
}

function __lyn_heading(s) {
  const h = document.createElement("h1");
  h.textContent = String(s);
  __lyn_root.appendChild(h);
}

function __lyn_text(s) {
  const p = document.createElement("p");
  p.textContent = String(s);
  __lyn_root.appendChild(p);
}

function __lyn_set_bg(s) {
  __lyn_root_style.setProperty("--bg", String(s));
}

function __lyn_set_fg(s) {
  __lyn_root_style.setProperty("--fg", String(s));
}

function __lyn_set_accent(s) {
  __lyn_root_style.setProperty("--accent", String(s));
}

let __lyn_last_button = null;

function __lyn_button(label) {
  const b = document.createElement("button");
  b.type = "button";
  b.textContent = String(label);
  __lyn_root.appendChild(b);
  __lyn_last_button = b;
}

function __lyn_on_click(handlerName) {
  const name = String(handlerName);
  const b = __lyn_last_button;
  if (!b) throw new Error("on_click: no button yet (call button first)");
  b.addEventListener("click", () => {
    const fn = globalThis[name];
    if (typeof fn !== "function") throw new Error("on_click: missing handler " + name);
    fn();
  });
}

function __lyn_len(xs) {
  return xs.length;
}

function __lyn_get(xs, i) {
  return xs[i | 0];
}

function __lyn_push(xs, v) {
  return xs.concat([v]);
}
