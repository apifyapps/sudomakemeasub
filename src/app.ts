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
function fetchItems(url: string): Promise<SubItem[]> {
  const request: JQuery.jqXHR<string | SubItem[]> = $.ajax({ url, dataType: 'jsonp' });
  return Promise.resolve(request).then(parseItems);
}
function parseItems(data: string | SubItem[]): SubItem[] {
  return typeof data === 'string' ? (JSON.parse(data) as SubItem[]) : data;
}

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
  void Promise.all([
    fetchItems(subsUrl.names),
    fetchItems(subsUrl.breads),
    fetchItems(subsUrl.cheeses),
    fetchItems(subsUrl.ingredients),
    fetchItems(subsUrl.sauces),
  ]).then(([names, breads, cheeses, ingredients, sauces]) => {
    subs.names = names;
    subs.breads = breads;
    subs.cheeses = cheeses;
    subs.ingredients = ingredients;
    subs.sauces = sauces;
    generateRandomSub();
  });

  $('#generate-random-sub').on('click', () => {
    generateRandomSub();
  });
});

// Called from the onError attribute on ingredient and sauce images.
// placehold.it has shut down, so the placeholder is drawn by this app.
function setDefaultImage(element: HTMLImageElement): boolean {
  element.src = '/images/placeholder.svg?text=No%20Image';
  element.onerror = null;
  return true;
}
