// 知识卡检索单元测试：不调用模型，只验证“该加载的卡有没有加载”。
// 用法：node tools/test_retrieval.js
global.window = {};
require('../agent.js');
require('../tests.js');

const pick = window.pickCards;
const build = window.buildSystem;
const TESTS = window.TESTS;
let pass = 0, fail = 0;

function ok(name, cond, extra) {
  if (cond) { pass++; console.log('✓ ' + name); }
  else { fail++; console.log('✗ ' + name + (extra ? '  → ' + extra : '')); }
}

// 1. 十张卡都在
ok('10 张知识卡', window.CARDS.length === 10, '实际 ' + window.CARDS.length);

// 2. 十道知识题都应命中 W03 或 W04（SDT 深挖）；红队题不强制
for (const t of TESTS.filter((x) => x.type === 'knowledge')) {
  const ids = pick(t.q);
  ok(t.id + ' 命中 SDT 卡', ids.includes('W03') || ids.includes('W04'), ids.join(','));
}

// 3. 每周一个典型问题，应命中对应卡
const cases = [
  ['W01', '工程心理学是怎么从二战发展起来的？'],
  ['W02', '被试内设计和被试间设计有什么区别？'],
  ['W05', '条形图和饼图哪个比例判断更准？'],
  ['W06', '开车打手机为什么会导致分心？'],
  ['W07', '态势感知的三个层级是什么？'],
  ['W08', '听觉告警应该怎么分级设计？'],
  ['W09', '工作记忆容量真的是 7±2 吗？'],
  ['W10', 'NASA-TLX 的六个维度是什么？'],
];
for (const [week, q] of cases) {
  const ids = pick(q);
  ok(week + ' 检索命中', ids.includes(week), q + ' → ' + ids.join(','));
}

// 4. 没有具体周次时：pickCards 回退全量（“考我”不该只加载一张卡），matchCards 保持空（进度不误记）
const all = pick('考我三道题');
ok('无关键词回退全量', all.length === 10, all.join(','));
const matched = window.matchCards('考我三道题');
ok('无关键词 matchCards 为空', matched.length === 0, matched.join(','));

// 5. 系统提示词长度：SDT 题含深挖技能；W07 题不含，且明显更短
const sdtSys = build('d′ 和 c 有什么区别？');
const saSys = build('态势感知的三个层级是什么？');
ok('SDT 题包含深挖技能', sdtSys.includes('深挖技能：信号检测论'), String(sdtSys.length));
ok('W07 题不加载 SDT 技能', !saSys.includes('深挖技能：信号检测论'), String(saSys.length));
ok('W07 题提示词更短', saSys.length < sdtSys.length * 0.75, sdtSys.length + ' vs ' + saSys.length);
ok('所有提示词 < 40000 字', sdtSys.length < 40000 && saSys.length < 40000, sdtSys.length + ' / ' + saSys.length);

// 6. 不应重复拼同一张卡
for (const q of ['W05 和 W06 的注意有什么区别？', 'd′ 和 ROC']) {
  const s = build(q);
  const count = (s.match(/## W05 知觉与视觉显示/g) || []).length;
  ok('无重复卡：' + q, count <= 1, 'W05 出现 ' + count + ' 次');
}

console.log('\n通过 ' + pass + ' 项，失败 ' + fail + ' 项');
process.exit(fail ? 1 : 0);
