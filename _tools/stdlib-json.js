// Writes stdlib.json: the sources of the standard library (and an empty runtime file), with the version.
const fs = require("fs"), path = require("path");
const [root, out] = process.argv.slice(2);
const files = { "runtime/zevic_rt.c": "" };
(function walk(d) {
  for (const n of fs.readdirSync(d).sort()) {
    const p = path.join(d, n);
    if (fs.statSync(p).isDirectory()) walk(p);
    else files[path.relative(root, p).split(path.sep).join("/")] = fs.readFileSync(p, "utf8");
  }
})(path.join(root, "stdlib"));
fs.writeFileSync(out, JSON.stringify({ version: fs.readFileSync(path.join(root, "VERSION"), "utf8").trim(), files }));
