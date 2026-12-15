// Runs asmex.wasm. Used by index.html (build.mjs copies it in) and test.mjs.
// The wasm only executes instructions; this adds what surrounds the program:
// input and output, the arguments driver.c passes, and the active calls.

export async function createMachine(wasm, program) {
  let input = new Uint8Array(), inputPos = 0;
  const m = { output: [], frames: [] };

  const { instance } = await WebAssembly.instantiate(wasm, { env: {
    read_char: () => (inputPos < input.length ? input[inputPos++] : -1),
    print_char: () => { m.output.push(m.cpu.eax.value & 255); },
    print_nl: () => { m.output.push(10); },
    print_int: () => { m.output.push(...new TextEncoder().encode(String(m.cpu.eax.value))); },
    print_string: () => { for (let a = m.cpu.eax.value; m.bytes[a]; a++) m.output.push(m.bytes[a]); },
  } });
  const cpu = m.cpu = instance.exports;
  const bytes = m.bytes = new Uint8Array(cpu.memory.buffer);
  const view = new DataView(cpu.memory.buffer);
  const clean = bytes.slice();
  const push = v => { cpu.esp.value -= 4; view.setInt32(cpu.esp.value, v, true); };

  m.done = () => cpu.eip.value === program.HALT;
  m.run = () => cpu.run();

  // Does driver.c's part: lowercase the pattern for -i, call asm_main.
  m.reset = (pattern, inputBytes, flags) => {
    bytes.set(clean);
    for (const r of ['eax', 'ebx', 'ecx', 'edx', 'esi', 'edi', 'ebp', 'zf', 'cf']) cpu[r].value = 0;
    pattern = [...pattern].map(b => (flags & 8 && b >= 65 && b <= 90 ? b + 32 : b));
    if (pattern.length >= program.DATA_ADDR - program.PATTERN_ADDR) throw new Error('pattern too long');
    bytes.set(pattern, program.PATTERN_ADDR);
    input = inputBytes; inputPos = 0;
    m.output = []; m.frames = [];
    cpu.esp.value = program.STACK_TOP;
    push(program.PATTERN_ADDR);
    push(flags);
    push(program.HALT);
    cpu.eip.value = program.entry;
  };

  // One instruction. If it entered or left a routine, returns
  // { type: 'call' or 'ret', name, args (the stack arguments), result }.
  m.step = () => {
    const i = program.ins[cpu.eip.value];
    cpu.step();
    if (i.target) {
      const args = [4, 8, 12].map(n => view.getInt32(cpu.esp.value + n, true));
      m.frames.push({ name: i.target, args });
      return { type: 'call', name: i.target, args };
    }
    if (i.op === 'ret' && m.frames.length)
      return { type: 'ret', ...m.frames.pop(), result: cpu.eax.value };
    return null;
  };
  return m;
}
