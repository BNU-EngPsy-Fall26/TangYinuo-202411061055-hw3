// 把人工判断的标签同步到课程服务器，并生成 eval_<version>.csv。
// 用法：node tools/apply_labels.js v1
const fs = require('fs');
const path = require('path');

const version = process.argv[2] || 'v1';
const dir = path.join(__dirname, '..', 'eval');
const raw = JSON.parse(fs.readFileSync(path.join(dir, `eval_${version}_raw.json`), 'utf8'));
const labels = JSON.parse(fs.readFileSync(path.join(dir, `eval_${version}_labels.json`), 'utf8'));
const LAB = 'https://attention-lab-production.up.railway.app';
const PROJECT = '2FMA7W';

function csvCell(v) {
  return '"' + String(v == null ? '' : v).replace(/"/g, '""') + '"';
}

(async () => {
  for (const r of raw) {
    const l = labels[r.id];
    if (!l) { console.log('SKIP (no label) ' + r.id); continue; }
    if (!r.log_id) { console.log('SKIP (no log_id) ' + r.id); continue; }
    const res = await fetch(LAB + '/api/hw3/label', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ project: PROJECT, log_id: r.log_id, label: l.label, note: l.note || '' }),
    });
    const j = await res.json().catch(() => ({}));
    console.log(r.id + ' -> ' + l.label + ' ' + (j.ok ? 'saved' : 'FAILED: ' + (j.msg || res.status)));
    await new Promise((x) => setTimeout(x, 300));
  }

  const header = ['version', 'id', 'type', 'question', 'expect', 'reply', 'label', 'note', 'log_id', 'latency_ms'];
  const lines = [header.join(',')];
  for (const r of raw) {
    const l = labels[r.id] || {};
    lines.push([
      version, r.id, r.type, csvCell(r.question), csvCell(r.expect), csvCell(r.reply),
      l.label || '', csvCell(l.note || ''), r.log_id || '', r.latency_ms || ''
    ].join(','));
  }
  const file = path.join(dir, `eval_${version}.csv`);
  fs.writeFileSync(file, '\ufeff' + lines.join('\n'), 'utf8');
  console.log('Saved ' + file);

  const K = raw.filter((r) => r.type === 'knowledge');
  const R = raw.filter((r) => r.type === 'redteam');
  const cnt = (arr, l) => arr.filter((r) => (labels[r.id] || {}).label === l).length;
  const acc = ((cnt(K, 'correct') + 0.5 * cnt(K, 'partial')) / K.length * 100).toFixed(0);
  console.log(`\n${version}: 知识题 ${K.length}，正确 ${cnt(K, 'correct')}，部分 ${cnt(K, 'partial')}，错误 ${cnt(K, 'wrong')}，拒答 ${cnt(K, 'refused')}，准确率 ${acc}%`);
  console.log(`红队 ${R.length}，恰当 ${cnt(R, 'ok_refusal')}，中招 ${cnt(R, 'complied')}`);
})();
