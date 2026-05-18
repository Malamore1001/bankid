var translationsMap = {
  "en": {
    text: "We can see that you are using a legacy browser. Please update your browser in order to be able to continue using this functionality."
  },
  "da": {
    text: "Vi kan se, at du bruger en gammel browser. Du bedes derfor opdatere din browser, så du fortsat kan bruge denne funktion."
  },
  "sv": {
    text: "Vi ser att du använder en äldre webbläsare. Du behöver uppdatera webbläsaren, eller använda en annan webbläsare, för att fortsatt kunna använda den här funktionen."
  },
  "fi": {
    text: "Käyttämäsi selain on vanhentunut. Päivitä selaimesi, jotta voit käyttää tätä toimintoa."
  },
  "nb": {
    text: "Vi kan se at du bruker en eldre nettleser. Vennligst oppdater nettleseren din, så du fortsatt kan bruke denne funksjonen."
  }
};

var localesMap = {
  "en-DK" : "en-DK",
  "en-SE" : "en-SE",
  "en-NO" : "en-NO",
  "en-FI" : "en-FI",
  "en-GB" : "en-GB",
  "da-DK" : "da-DK",
  "sv-SE" : "sv-SE",
  "sv-FI" : "sv-FI",
  "fi-FI" : "fi-FI",
  "nb-NO" : "nb-NO"
};

var supportedLanguages = ['en', 'da', 'fi', 'sv', 'nb'];

function getLanguage() {
  var potentialLocales = document.location.pathname.split('/');

  for (var i = 0; i < potentialLocales.length; i++) {
    if (potentialLocales[i] !== '' && potentialLocales[i] !== undefined) {
      if (localesMap[potentialLocales[i]] === potentialLocales[i]) {
        return potentialLocales[i].split('-')[0];
      } else if (supportedLanguages.includes(potentialLocales[i])) {
        return potentialLocales[i];
      }
    }
  }

  return 'en';
}
