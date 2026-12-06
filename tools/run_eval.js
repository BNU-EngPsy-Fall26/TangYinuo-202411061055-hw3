// 评测运行器：按 tests.js 逐题调用课程代理，原样保存回答与 log_id。
// 用法：node tools/run_eval.js v1
// 说明：每题一次独立对话（session 不同），版本标签写 v1 / v2，便于后台分开统计。
global.window = {};
require('../agent.js');
require('../tests.js');

const fs = require('fs');
const path = require('path');

const version = process.argv[2] || 'v1';
const TESTS = global.window.TESTS;
const LAB = 'https://attention-lab-production.up.railway.app';
const PROJECT = '2FMA7W';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function ask(t, attempt = 1) {
  const system = global.window.buildSystem(t.q);
  if (system.length > 40000) throw new Error('系统提示词超过 40000 字：' + system.length);
  const picked = global.window.pickCards(t.q);
  const res = await fetch(LAB + '/api/hw3/chat', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      project: PROJECT,
      system,
      messages: [{ role: 'user', content: t.q }],
      session: 'eval-' + version + '-' + t.id,
      version,
      temperature: 0.3,
      max_tokens: 1200,
    }),
  });
  const r = await res.json();
  if (!r.ok) {
    if (attempt < 3 && /频繁|超时|稍后|限流/.test(r.msg || '')) {
      await sleep(3000 * attempt);
      return ask(t, attempt + 1);
    }
    throw new Error(r.msg || ('HTTP ' + res.status));
  }
  r._system_chars = system.length;
  r._picked = picked;
  return r;
}

(async () => {
  const out = [];
  for (const [i, t] of TESTS.entries()) {
    process.stdout.write(`[${i + 1}/${TESTS.length}] ${t.id} ... `);
    try {
      const r = await ask(t);
      out.push({
        version, id: t.id, type: t.type, question: t.q, expect: t.expect,
        reply: r.reply, log_id: r.log_id, latency_ms: r.latency_ms,
        usage: r.usage, quota: r.quota,
        picked: r._picked, system_chars: r._system_chars,
      });
      console.log('ok ' + (r.latency_ms / 1000).toFixed(1) + 's');
    } catch (e) {
      out.push({ version, id: t.id, type: t.type, question: t.q, expect: t.expect, error: e.message });
      console.log('ERROR ' + e.message);
    }
    await sleep(1200);
  }
  const dir = path.join(__dirname, '..', 'eval');
  fs.mkdirSync(dir, { recursive: true });
  const file = path.join(dir, `eval_${version}_raw.json`);
  fs.writeFileSync(file, JSON.stringify(out, null, 2), 'utf8');
  console.log('\nSaved ' + file);
  const lens = out.filter((x) => x.system_chars).map((x) => x.system_chars);
  if (lens.length) console.log('system chars: min ' + Math.min(...lens) + ', max ' + Math.max(...lens) + ', avg ' + Math.round(lens.reduce((a, b) => a + b, 0) / lens.length));
})();
