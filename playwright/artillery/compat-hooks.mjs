export async function resolve(specifier, context, nextResolve) {
  if (specifier === 'js-yaml') {
    return {
      url: new URL('./compat/js-yaml.mjs', import.meta.url).href,
      shortCircuit: true,
    };
  }
  if (specifier === 'csv-parse') {
    return {
      url: new URL('./compat/csv-parse.mjs', import.meta.url).href,
      shortCircuit: true,
    };
  }
  return nextResolve(specifier, context);
}
