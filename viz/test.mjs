// Checks asmex.wasm against the same expected files as make check:
//   node viz/test.mjs
import { readFileSync, readdirSync } from 'node:fs';
import { createMachine } from './machine.mjs';

const at = p => new URL(p, import.meta.url);
const program = JSON.parse(readFileSync(at('program.json')));
const m = await createMachine(readFileSync(at('asmex.wasm')), program);
const patterns = readFileSync(at('../tests/patterns.txt'), 'utf8').split('\n');
const FLAGS = { v: 1, c: 2, n: 4, i: 8 };
let total = 0, failed = 0;

for (const name of readdirSync(at('../tests/expected/'))) {
  const [stem, nn, set] = name.split('.');
  const flags = set === 'expected' ? 0 : [...set].reduce((f, c) => f | FLAGS[c], 0);
  const pattern = Buffer.from(patterns[nn - 1]);
  const input = readFileSync(at(`../tests/inputs/${stem}.txt`));
  const want = readFileSync(at(`../tests/expected/${name}`));
  // Both ways of running must agree: all at once, and the page's single steps.
  for (const how of ['run', 'step']) {
    m.reset(pattern, input, flags);
    if (how === 'run') m.run(); else while (!m.done()) m.step();
    total++;
    // After the last ret only asm_main's 2 arguments may be left on the stack.
    if (!want.equals(Buffer.from(m.output)) || m.cpu.esp.value !== program.STACK_TOP - 8) {
      failed++;
      console.log(`FAIL  ${name} (${how})`);
    }
  }
}
console.log(failed || !total ? `${failed} of ${total} failed` : `All ${total} runs passed.`);
process.exit(failed || !total ? 1 : 0);
