import { createRequire } from 'node:module';
import { pathToFileURL } from 'node:url';
import path from 'node:path';

const require = createRequire(import.meta.url);
const yamlEntry = require.resolve('js-yaml');
const yamlModule = await import(pathToFileURL(path.join(path.dirname(yamlEntry), 'js-yaml.mjs')).href);

export * from '../../node_modules/js-yaml/dist/js-yaml.mjs';

const yaml = {
  ...yamlModule,
  safeLoad: yamlModule.load,
  safeLoadAll: yamlModule.loadAll,
  safeDump: yamlModule.dump,
};

export default yaml;
