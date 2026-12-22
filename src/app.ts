interface SubItem {
  name: string;
  image: string;
}

type SubCategory = 'names' | 'breads' | 'cheeses' | 'ingredients' | 'sauces';

interface RandomSubChoice {
  name: SubItem;
  bread: SubItem;
  cheese: SubItem;
  ingredients: SubItem[];
  sauces: SubItem[];
}

// The live feeds come from APIfy. Open the app with ?source=mock to use the
// copies served by this app from mock/*.json instead (the live feeds are down).
const useMockData = new URLSearchParams(window.location.search).get('source') === 'mock';
const apiBaseUrl = useMockData ? '/mock/api' : 'http://apify.heroku.com/api';

const subsUrl: Record<SubCategory, string> = {
  names: `${apiBaseUrl}/subway_subs.json`,
  breads: `${apiBaseUrl}/subway_breads.json`,
  cheeses: `${apiBaseUrl}/subway_cheeses.json`,
  ingredients: `${apiBaseUrl}/subway_ingredients.json`,
  sauces: `${apiBaseUrl}/subway_sauces.json`,
};
const subs: Record<SubCategory, SubItem[]> = {
  names: [],
  breads: [],
  cheeses: [],
  ingredients: [],
  sauces: [],
};
let randomSub: RandomSubChoice | undefined;
// Mock items carry full image paths on this app; live items are paths on Subway's old site.
const imageBaseUrl = useMockData ? '' : 'http://www.subway.com.au';

// Random utils
function getRandomNumber(maxValue: number): number {
  return Math.floor(Math.random() * maxValue);
}
function chooseRandom<T>(array: T[]): T {
  return array[getRandomNumber(array.length)];
}
function chooseMultipleRandom<T>(array: T[], divisor: number): T[] {
  return array.filter(() => getRandomNumber(100) % divisor === 0);
}

// APIfy answers with JSONP whose payload is a JSON-encoded string.
// jQuery 4 no longer turns "callback=?" URLs into JSONP, so ask for it explicitly.
function fetchItems(url: string): JQuery.jqXHR<string> {
  return $.ajax({ url, dataType: 'jsonp' });
}

// Each $.when argument is [data, statusText, jqXHR] for one request.
type JsonpResponse = [string, JQuery.Ajax.SuccessTextStatus, JQuery.jqXHR<string>];

// Choose Random Sub
function chooseRandomSub(): RandomSubChoice {
  return {
    name: chooseRandom(subs.names),
    bread: chooseRandom(subs.breads),
    cheese: chooseRandom(subs.cheeses),
    ingredients: chooseMultipleRandom(subs.ingredients, 2),
    sauces: chooseMultipleRandom(subs.sauces, 3),
  };
}

function fillItem(selector: string, item: SubItem): void {
  $(`${selector} img`).attr('src', imageBaseUrl + item.image);
  $(`${selector} .label`).html(item.name);
}

// Fill multiple ingredients or sauces from a hidden template
function fillMany(rowSelector: string, templateClass: string, itemClass: string, items: SubItem[]): void {
  const row = $(rowSelector);
  row.html('');
  for (const item of items) {
    const div = $(`.${templateClass}`)
      .clone()
      .removeClass(templateClass)
      .addClass(itemClass)
      .addClass('span2')
      .show();
    div.find('img').attr('src', imageBaseUrl + item.image);
    div.find('.label').html(item.name);
    row.append(div);
  }
}

// Fill sub, bread and cheese, then ingredients and sauces
function fillRandomSub(sub: RandomSubChoice): void {
  fillItem('.random_sub', sub.name);
  fillItem('.random_bread', sub.bread);
  fillItem('.random_cheese', sub.cheese);
  fillMany('.ingredients_row', 'random_ingredient_template', 'random_ingredient', sub.ingredients);
  fillMany('.sauces_row', 'random_sauce_template', 'random_sauce', sub.sauces);
}

function generateRandomSub(): void {
  randomSub = chooseRandomSub();
  fillRandomSub(randomSub);
}

$(() => {
  // Set title
  const title1 = '$ sudo make me a sub';
  const title2 = 'Generate Random Sub of the Day';
  $('#generate-random-sub').text(getRandomNumber(100) % 3 === 0 ? title1 : title2);

  // Load subs data
  $.when(
    fetchItems(subsUrl.names),
    fetchItems(subsUrl.breads),
    fetchItems(subsUrl.cheeses),
    fetchItems(subsUrl.ingredients),
    fetchItems(subsUrl.sauces),
  ).done((...responses: unknown[]) => {
    const [names, breads, cheeses, ingredients, sauces] = responses as JsonpResponse[];
    subs.names = JSON.parse(names[0]) as SubItem[];
    subs.breads = JSON.parse(breads[0]) as SubItem[];
    subs.cheeses = JSON.parse(cheeses[0]) as SubItem[];
    subs.ingredients = JSON.parse(ingredients[0]) as SubItem[];
    subs.sauces = JSON.parse(sauces[0]) as SubItem[];
    generateRandomSub();
  });

  $('#generate-random-sub').click(() => {
    generateRandomSub();
  });
});

// Called from the onError attribute on ingredient and sauce images.
function setDefaultImage(element: HTMLImageElement): boolean {
  element.src = 'http://placehold.it/120x120&text=No Image';
  element.onerror = null;
  return true;
}
