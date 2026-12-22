import assert from 'node:assert/strict';
import { readFile, realpath, stat } from 'node:fs/promises';

const root = new URL('../', import.meta.url);
const json = async (path) => JSON.parse(await readFile(new URL(path, root), 'utf8'));
const manifest = await json('entry/oh-package.json5');
assert.equal(manifest.dependencies.jobs_demo, 'file:../JobsByHarmonyPackages/jobs_demo');
const library = await json('JobsByHarmonyPackages/jobs_demo/oh-package.json5');
assert.equal(library.name, 'jobs_demo');
const local = await realpath(new URL('JobsByHarmonyPackages/jobs_demo/', root));
const installed = await realpath(new URL('entry/oh_modules/jobs_demo', root));
assert.equal(installed, local, 'jobs_demo must resolve to the in-repository HAR source');
assert.equal(manifest.dependencies.jobs_media_source_sheet, 'file:../JobsByHarmonyPackages/jobs_media_source_sheet');
assert.equal(await realpath(new URL('entry/oh_modules/jobs_media_source_sheet', root)),
  await realpath(new URL('JobsByHarmonyPackages/jobs_media_source_sheet/', root)));

assert.equal(manifest.dependencies.jobs_advanced_messages, 'file:../JobsByHarmonyPackages/jobs_advanced_messages');
assert.equal(await realpath(new URL('entry/oh_modules/jobs_advanced_messages', root)),
  await realpath(new URL('JobsByHarmonyPackages/jobs_advanced_messages/', root)));
assert.equal(manifest.dependencies.jobs_media_grid, 'file:../JobsByHarmonyPackages/jobs_media_grid');
assert.equal(await realpath(new URL('entry/oh_modules/jobs_media_grid', root)),
  await realpath(new URL('JobsByHarmonyPackages/jobs_media_grid/', root)));

const raw = 'entry/src/main/resources/rawfile/';
const catalog = await json(raw + 'catalog.json');
const localizations = await json(raw + 'catalog-localizations.json');
const ids = new Set();
function visit(items) {
  for (const item of items) {
    assert.equal(typeof item.id, 'string');
    assert.equal(typeof item.title, 'string');
    assert(!ids.has(item.id), item.id);
    ids.add(item.id);
    if (item.children) visit(item.children);
  }
}
assert.equal(catalog.length, 19);
assert.equal(catalog.flatMap(group => group.children).length, 147);
visit(catalog);
assert.equal(ids.size - catalog.length, 172);
assert(catalog.find(group => group.id === 'live-media').children.some(item => item.id === 'JobsRemoteKitsDemo'));
assert(catalog.find(group => group.id === 'database').children.some(item => item.id === 'JobsMobileDBDemo'));
const mobile = await json('JobsByHarmonyPackages/JobsMobileDB/oh-package.json5');
assert.equal(mobile.name, 'jobs_mobile_db');
assert.equal((await json('entry/oh-package.json5')).dependencies.jobs_mobile_db,
  'file:../JobsByHarmonyPackages/JobsMobileDB');
assert.equal(await realpath(new URL('entry/oh_modules/jobs_mobile_db', root)),
  await realpath(new URL('JobsByHarmonyPackages/JobsMobileDB/', root)));
for (const abi of ['arm64-v8a', 'x86_64']) {
  const path = 'JobsByHarmonyPackages/JobsMobileDB/libs/' + abi + '/libjmdb_demo.so';
  const so = await readFile(new URL(path, root));
  assert.equal(so.subarray(0, 4).toString('hex'), '7f454c46', path);
  assert.equal(so.readUInt16LE(18), abi === 'arm64-v8a' ? 183 : 62, path);
}
assert(localizations.some(({ language, values }) => language === 'en' && values.length > 0));
for (const resource of ['jobs_logo.png', 'jobs_splash.jpg', 'jobsremote.html', 'microapp-lesson.html', 'welcome_video.mp4']) {
  assert((await stat(new URL(raw + resource, root))).size > 0, resource);
}
console.log('HarmonyOS postInstall verified the local HARs, 172 Demo routes, translations and Jobs assets.');
