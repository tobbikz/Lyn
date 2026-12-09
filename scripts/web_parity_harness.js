// #450 web-parity harness: runs the <script> of a lync --web HTML with a
// minimal DOM stub and prints what __lyn_print received (one line per
// call) to stdout — diff against `lyn --run` for pure programs.
"use strict";
const fs = require("fs");
const html = fs.readFileSync(process.argv[2], "utf8");
const m = html.match(/<script>([\s\S]*)<\/script>/);
if (!m) {
  console.error("web-parity: no <script> found");
  process.exit(2);
}
const stubEl = () => ({
  style: {},
  className: "",
  textContent: "",
  appendChild() {},
  addEventListener() {},
  setAttribute() {},
});
global.document = {
  getElementById: stubEl,
  documentElement: { style: {} },
  createElement: stubEl,
  title: "",
};
global.window = global;
global.localStorage = { getItem: () => null, setItem() {}, removeItem() {} };
// __lyn_print already console.log(s) — node stdout IS the diff channel.
eval(m[1]);