// LEXI replacement (lexi/vite/overrides.json, L-019): fazer.ai's runtime loader of its
// translation overlay, plus LEXI's on top of it, one language at a time. LEXI's strings live
// in lexi/app/javascript/dashboard/i18n/fazer-ai/locale/<lang>/, laid out like fazer.ai's own
// tree, and land in the same chunk as the language's catalog (`localeChunkName` in
// vite.config.ts). ./index.js keeps every language at once for specs and Histoire.
import {
  buildForkMessages,
  mergeForkMessages,
} from 'shared/helpers/forkTranslations';

const localeOf = path => path.split('/').slice(-2)[0];

const FAZER = '/app/javascript/dashboard/i18n/fazer-ai/locale';

const englishFiles = {
  ...import.meta.glob(
    '/app/javascript/dashboard/i18n/fazer-ai/locale/en/*.json',
    {
      eager: true,
    }
  ),
  ...import.meta.glob('./locale/en/*.json', { eager: true }),
};
const fazerLocaleFiles = import.meta.glob([
  '/app/javascript/dashboard/i18n/fazer-ai/locale/*/*.json',
  '!/app/javascript/dashboard/i18n/fazer-ai/locale/en/*.json',
]);
const lexiLocaleFiles = import.meta.glob([
  './locale/*/*.json',
  '!./locale/en/*.json',
]);

const isFazer = path => path.startsWith(FAZER);

// fazer.ai's files first, LEXI's after them: LEXI's strings win.
const buildLayers = modules => {
  const paths = Object.keys(modules);
  const layer = predicate =>
    buildForkMessages(
      Object.fromEntries(
        paths.filter(predicate).map(path => [path, modules[path]])
      ),
      localeOf
    );
  return mergeForkMessages(
    layer(path => isFazer(path)),
    layer(path => !isFazer(path))
  );
};

export const englishForkMessages = buildLayers(englishFiles).en ?? {};

const loadersByLocale = Object.entries({
  ...fazerLocaleFiles,
  ...lexiLocaleFiles,
}).reduce((byLocale, [path, load]) => {
  const locale = localeOf(path);
  byLocale[locale] = [...(byLocale[locale] ?? []), [path, load]];
  return byLocale;
}, {});

export const forkLocales = ['en', ...Object.keys(loadersByLocale)].sort();

/** The fork tree of one language, or an empty tree when neither fork translates it. */
export const loadForkLocaleMessages = async locale => {
  const loaders = loadersByLocale[locale];
  if (!loaders) return {};

  const modules = Object.fromEntries(
    await Promise.all(loaders.map(async ([path, load]) => [path, await load()]))
  );
  return buildLayers(modules)[locale] ?? {};
};
