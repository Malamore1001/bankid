(function browserCheck() {
  var language = getLanguage();

  if (navigator.userAgent.indexOf('MSIE') !== -1 || navigator.appVersion.indexOf('Trident/') > -1) {
    var notSupportedText = translationsMap[language].text;

    document.getElementById('root').style.display = 'none';

    var legacyNode = document.createElement('div');
    legacyNode.setAttribute('id', 'legacy');
    legacyNode.innerHTML = "<div class='failed-to-load-container'><div class='failed-to-load-item'><img src='/failed-to-load.png'/><p>" + notSupportedText + "</p>" + "</div></div>";

    document.body.appendChild(legacyNode);
  }
})();
