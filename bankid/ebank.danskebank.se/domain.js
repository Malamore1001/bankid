(function modifyDomain() {
  var domain = document.URL.match(/(danskebank\.(dk|co\.uk|se|fi|no))/)[0];
  document.domain = domain;
})();
