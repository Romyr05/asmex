// Translates the asmex .asm files to WebAssembly, then builds index.html.
//
//   node viz/build.mjs        (run again after changing a .asm file)
//
// How: wasm has no registers, stack pointer or jumps, so they are simulated.
//   - each register and flag (ZF, CF) is a wasm global
//   - the x86 stack is an area of wasm memory, growing down from STACK_TOP
//   - each x86 instruction becomes one small wasm function, $i0, $i1, ...
//     eip holds the number of the next one, so a jump only changes eip
//   - step() runs the function that eip points at; run() repeats until the end
// The routines from asm_io (read_char, print_...) are supplied by JavaScript.
//
// An instruction this file does not know stops the build with an error: it is
// never skipped or guessed. Add a case to translate() for it.
//
// Output: asmex.wat (readable), asmex.wasm, program.json (for test.mjs),
// index.html (has everything inside).

import { readFileSync, writeFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const here = dirname(fileURLToPath(import.meta.url));
const FILES = ['asmex.asm', 'match.asm', 'matchstar.asm', 'matchplus.asm', 'matchquestion.asm'];
const HOST = ['read_char', 'print_int', 'print_char', 'print_string', 'print_nl'];

// Memory map (one 64 KiB page)
const PATTERN_ADDR = 0x400;     // the pattern, written by JavaScript
const DATA_ADDR = 0x1000;       // .data and .bss
const STACK_TOP = 0x10000;
const HALT = -1;                // eip after _asm_main returns

const R32 = ['eax', 'ecx', 'edx', 'ebx', 'esp', 'ebp', 'esi', 'edi'];   // pusha order
const R8 = { al: 'eax', bl: 'ebx', cl: 'ecx', dl: 'edx' };

// ---------- pass 1: read the files, give every label and variable a place ----------

const defines = {}, symbols = {}, labels = {}, ins = [], data = [];
let dataEnd = DATA_ADDR;

for (const file of FILES) {
  let segment = '', scope = '';
  readFileSync(join(here, '..', file), 'utf8').replace(/\r/g, '').split('\n').forEach((raw, n) => {
    // Cut the comment, but not a ; inside quotes.
    let text = raw.match(/^(?:'[^']*'|"[^"]*"|[^;'"])*/)[0].trim();
    const where = `${file}:${n + 1}`;
    let m;
    if (!text) return;
    if ((m = text.match(/^%define\s+(\w+)\s+(.+)$/))) { defines[m[1]] = m[2]; return; }
    if (/^(%include|global|extern)\b/.test(text)) return;
    if ((m = text.match(/^segment\s+(\S+)/))) { segment = m[1]; return; }

    if (segment === '.data' || segment === '.bss') {
      m = text.match(/^(\w+)\s+(db|resb|resd)\s+(.+)$/) ?? fail(where, text);
      const [, name, kind, rest] = m;
      symbols[name] = dataEnd;
      if (kind === 'db') {
        for (const part of rest.match(/"[^"]*"|[^,\s]+/g)) {
          const bytes = part[0] === '"' ? [...Buffer.from(part.slice(1, -1))] : [evaluate(part, where)];
          data.push(...bytes.map((b, i) => [dataEnd + i, b]));
          dataEnd += bytes.length;
        }
      } else dataEnd += evaluate(rest, where) * (kind === 'resd' ? 4 : 1);
      return;
    }

    if ((m = text.match(/^(\.?\w+):\s*(.*)$/))) {
      if (m[1][0] !== '.') scope = m[1];
      const full = m[1][0] === '.' ? scope + m[1] : m[1];
      if (full in labels) throw new Error(`${where}: label ${full} is defined twice`);
      labels[full] = ins.length;
      text = m[2];
      if (!text) return;
    }
    const [, op, args] = text.match(/^(\w+)\s*(.*)$/) ?? fail(where, text);
    ins.push({ op, text: text.replace(/\s+/g, ' '), scope, where,
               args: args ? args.split(/,(?=(?:[^']*'[^']*')*[^']*$)/).map(a => a.trim()) : [] });
  });
}

function fail(where, what) { throw new Error(`${where}: cannot translate: ${what}`); }

// Value of a constant expression such as BUFSIZE-1 or 'a' - 'A'.
function evaluate(expr, where) {
  let e = expr.replace(/'(.)'/g, (_, c) => c.charCodeAt(0));
  e = e.replace(/\b[A-Za-z_]\w*/g, name =>
    name in defines ? `(${evaluate(defines[name], where)})` : name in symbols ? symbols[name] : fail(where, expr));
  if (!/^[\d\s()+*-]+$/.test(e)) fail(where, expr);
  return Number(Function(`return (${e})`)());
}

// ---------- pass 2: one wasm function per instruction ----------

const num = n => `(i32.const ${n})`;
const reg = r => `(global.get $${r})`;
const set = (r, v) => `(global.set $${r} ${v})`;

function operand(text, where) {
  const m = text.match(/^(?:(byte|dword)\s+)?(.*)$/);
  const size = { byte: 8, dword: 32 }[m[1]], body = m[2];
  if (body[0] === '[') {
    // Address = registers added together + a constant.
    const parts = body.slice(1, -1).replace(/\s/g, '').split('+');
    const regs = parts.filter(p => R32.includes(p)).map(reg);
    const rest = parts.filter(p => !R32.includes(p));
    const addr = [...regs, ...(rest.length || !regs.length ? [num(evaluate(rest.join('+'), where))] : [])]
      .reduce((a, b) => `(i32.add ${a} ${b})`);
    return { kind: 'mem', size, addr };
  }
  if (R32.includes(body)) return { kind: 'reg', size: 32, name: body };
  if (body in R8) return { kind: 'reg', size: 8, name: R8[body] };
  return { kind: 'imm', size, value: evaluate(body, where) };
}

function get(o, size) {
  if (o.kind === 'imm') return num(size === 8 ? o.value & 255 : o.value);
  if (o.kind === 'mem') return `(${size === 8 ? 'i32.load8_u' : 'i32.load'} ${o.addr})`;
  return size === 8 ? `(i32.and ${reg(o.name)} (i32.const 255))` : reg(o.name);
}
function put(o, size, v) {
  if (o.kind === 'mem') return `(${size === 8 ? 'i32.store8' : 'i32.store'} ${o.addr} ${v})`;
  return set(o.name, size === 8 ? `(i32.or (i32.and ${reg(o.name)} (i32.const -256)) ${v})` : v);
}
const push = v => `(call $push ${v})`;
const pop = '(call $pop)';
const zero = v => `(i32.eqz ${v})`;

const JUMPS = {
  jmp: num(1),
  je: reg('zf'), jz: reg('zf'), jne: zero(reg('zf')), jnz: zero(reg('zf')),
  jb: reg('cf'), jae: zero(reg('cf')),
  ja: zero(`(i32.or ${reg('cf')} ${reg('zf')})`), jbe: `(i32.or ${reg('cf')} ${reg('zf')})`,
};

function translate(i, index) {
  const { op, args, where, text } = i;
  if (op in JUMPS) {
    const name = args[0][0] === '.' ? i.scope + args[0] : args[0];
    const target = labels[name] ?? fail(where, text);
    return op === 'jmp' ? [set('eip', num(target))] : [`(if ${JUMPS[op]} (then ${set('eip', num(target))}))`];
  }
  switch (op) {
    case 'call':
      if (HOST.includes(args[0]))
        return [args[0] === 'read_char' ? set('eax', '(call $read_char)') : `(call $${args[0]})`];
      i.target = args[0];
      return [push(num(index + 1)), set('eip', num(labels[args[0]] ?? fail(where, text)))];
    case 'ret':   return [set('eip', pop)];
    case 'enter': if (args.join() !== '0,0') fail(where, text);
                  return [push(reg('ebp')), set('ebp', reg('esp'))];
    case 'leave': return [set('esp', reg('ebp')), set('ebp', pop)];
    case 'pusha': return [`(local.set $a ${reg('esp')})`,
                          ...R32.map(r => push(r === 'esp' ? '(local.get $a)' : reg(r)))];
    case 'popa':  return [...R32].reverse().map(r => (r === 'esp' ? `(drop ${pop})` : set(r, pop)));
  }

  const o = args.map(a => operand(a, where));
  const size = o[0]?.size ?? (o[1]?.kind === 'reg' ? o[1].size : undefined) ?? (op === 'push' ? 32 : fail(where, text));
  const mask = v => (size === 8 ? `(i32.and ${v} (i32.const 255))` : v);
  const A = '(local.get $a)', B = '(local.get $b)', R = '(local.get $r)';
  const load = () => [`(local.set $a ${get(o[0], size)})`, `(local.set $b ${get(o[1], size)})`];
  const flags = cf => [set('zf', zero(R)), set('cf', cf)];
  const result = f => `(local.set $r ${mask(`(i32.${f} ${A} ${B})`)})`;

  switch (op) {
    case 'mov':   return [put(o[0], size, get(o[1], size))];
    case 'movzx': return [put(o[0], 32, get(o[1], o[1].size ?? fail(where, text)))];
    case 'lea':   return [put(o[0], 32, o[1].addr)];
    case 'push':  return [push(get(o[0], 32))];
    case 'pop':   return [put(o[0], 32, pop)];
    case 'add':   return [...load(), result('add'), ...flags(`(i32.lt_u ${R} ${A})`), put(o[0], size, R)];
    case 'sub':   return [...load(), result('sub'), ...flags(`(i32.lt_u ${A} ${B})`), put(o[0], size, R)];
    case 'cmp':   return [...load(), result('sub'), ...flags(`(i32.lt_u ${A} ${B})`)];
    case 'test':  return [...load(), result('and'), ...flags(num(0))];
    case 'and': case 'or': case 'xor':
                  return [...load(), result(op), ...flags(num(0)), put(o[0], size, R)];
    case 'inc': case 'dec':     // these two leave CF alone
      return [`(local.set $r ${mask(`(i32.${op === 'inc' ? 'add' : 'sub'} ${get(o[0], size)} (i32.const 1))`)})`,
              set('zf', zero(R)), put(o[0], size, R)];
  }
  return fail(where, text);
}

const bodies = ins.map(translate);
const functions = bodies.map((code, n) => {
  const locals = ['a', 'b', 'r'].filter(v => code.some(c => c.includes(`local.set $${v} `))).map(v => ` (local $${v} i32)`);
  return `  ;; ${ins[n].where}   ${ins[n].text}\n  (func $i${n}${locals.join('')}\n    ${code.join('\n    ')})`;
});

const wat = `;; Made by viz/build.mjs from the .asm files. Do not edit by hand.
(module
${HOST.map(h => `  (import "env" "${h}" (func $${h}${h === 'read_char' ? ' (result i32)' : ''}))`).join('\n')}
  (memory (export "memory") 1 1)
${[...R32, 'eip', 'zf', 'cf'].map(r => `  (global $${r} (export "${r}") (mut i32) (i32.const 0))`).join('\n')}
${data.map(([a, b]) => `  (data (i32.const ${a}) "\\${b.toString(16).padStart(2, '0')}")`).join('\n')}

  (func $push (param $v i32)
    (global.set $esp (i32.sub (global.get $esp) (i32.const 4)))
    (i32.store (global.get $esp) (local.get $v)))
  (func $pop (result i32)
    (i32.load (global.get $esp))
    (global.set $esp (i32.add (global.get $esp) (i32.const 4))))

${functions.join('\n\n')}

  ;; The instructions by number, so that eip can select one.
  (type $instruction (func))
  (table ${ins.length} funcref)
  (elem (i32.const 0) ${ins.map((_, n) => `$i${n}`).join(' ')})

  ;; Run one instruction. eip moves on first, so a jump or call can replace it.
  (func $step (export "step") (local $now i32)
    (local.set $now (global.get $eip))
    (global.set $eip (i32.add (local.get $now) (i32.const 1)))
    (call_indirect (type $instruction) (local.get $now)))
  (func (export "run")
    (loop $again
      (call $step)
      (br_if $again (i32.ne (global.get $eip) (i32.const ${HALT}))))))
`;

writeFileSync(join(here, 'asmex.wat'), wat);
execFileSync('npx', ['--yes', '--package', 'wabt@1.0.39', 'wat2wasm', join(here, 'asmex.wat'), '-o', join(here, 'asmex.wasm')],
             { stdio: 'inherit' });

// ---------- the page ----------

const program = {
  symbols, entry: labels._asm_main, PATTERN_ADDR, DATA_ADDR, STACK_TOP, HALT,
  ins: ins.map(({ op, target }) => ({ op, target })),
};
writeFileSync(join(here, 'program.json'), JSON.stringify(program));
const wasm = readFileSync(join(here, 'asmex.wasm'));
const page = readFileSync(join(here, 'template.html'), 'utf8')
  .replace('/*MACHINE*/', () => readFileSync(join(here, 'machine.mjs'), 'utf8').replace(/^export /gm, ''))
  .replace('/*PROGRAM*/', () => JSON.stringify(program).replace(/</g, '\\u003c'))
  .replace('/*WASM*/', () => wasm.toString('base64'));
writeFileSync(join(here, 'index.html'), page);
console.log(`${ins.length} instructions -> asmex.wasm (${wasm.length} bytes), index.html`);
