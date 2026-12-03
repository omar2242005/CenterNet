// بيضمن إن قايمة الصفوف واحدة في 3 أماكن: الـ Dart والـ Rules وسكربت الهجرة.
const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { GRADES } = require('./grade-mapper');

const root = path.join(__dirname, '../..');
const read = (p) => fs.readFileSync(path.join(root, p), 'utf8');
const quoted = (text) => [...text.matchAll(/'([^'\n]+)'/g)].map((m) => m[1]);

describe('قايمة الصفوف متطابقة', () => {
  it('Dart == mapper (بالترتيب)', () => {
    const dart = read('lib/core/utils/school_grades.dart');
    const body = dart.slice(dart.indexOf('static const List<String> all'), dart.indexOf('];'));
    assert.deepEqual(quoted(body), GRADES);
  });

  it('Rules == mapper', () => {
    const rules = read('firestore.rules');
    const start = rules.indexOf('function validGrade');
    const body = rules.slice(rules.indexOf('g in [', start), rules.indexOf(']);', start));
    assert.deepEqual(quoted(body), GRADES);
  });
});
