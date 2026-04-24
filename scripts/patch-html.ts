import { readFileSync, writeFileSync } from "node:fs";

const file = process.argv[2];
if (!file) {
  console.error("Usage: patch-html.ts <file>");
  process.exit(1);
}

const input = readFileSync(file, "utf8");

const iterativeAppend = "function $_String_append(x_a, x_b) { return x_a + x_b; }";

const patched = input.replace(
  /function \$_String_append\([^)]*\) \{[\s\S]*?\n\}/,
  iterativeAppend,
);

if (patched === input) {
  console.error("patch-html: could not find $_String_append");
  process.exit(1);
}

writeFileSync(file, patched);
console.log("patch-html: replaced $_String_append with iterative version");
