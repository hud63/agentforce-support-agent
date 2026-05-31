(function () {
  function initEmbeddedMessaging() {
    try {
      embeddedservice_bootstrap.settings.language = 'en_US';
      embeddedservice_bootstrap.init(
        '00DdM00000uQTMH',
        'Customer_service_agent',
        'https://orgfarm-e5cf130ae5-dev-ed.develop.my.site.com/ESWCustomerserviceagent1777976324455',
        {
          scrt2URL: 'https://orgfarm-e5cf130ae5-dev-ed.develop.my.salesforce-scrt.com'
        }
      );
    } catch (err) {
      console.error('Error loading Embedded Messaging: ', err);
    }
  }

  var bootstrap = document.createElement('script');
  bootstrap.type = 'text/javascript';
  bootstrap.src = 'https://orgfarm-e5cf130ae5-dev-ed.develop.my.site.com/ESWCustomerserviceagent1777976324455/assets/js/bootstrap.min.js';
  bootstrap.addEventListener('load', initEmbeddedMessaging);
  document.head.appendChild(bootstrap);
}());
