import * as csvParse from 'csv-parse';

export * from 'csv-parse';

function parse(...args) {
  return csvParse.parse(...args);
}

parse.parse = csvParse.parse;
parse.Parser = csvParse.Parser;
parse.CsvError = csvParse.CsvError;

export default parse;
