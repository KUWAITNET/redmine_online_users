(function () {

  'use strict';


  var interval =
    30000;


  function heartbeatUrl() {

    return '/online_users/heartbeat';

  }


  function getToken() {

    var element =
      document.querySelector(
        'meta[name="csrf-token"]'
      );


    if (element) {

      return element.getAttribute(
        'content'
      );

    }


    return null;

  }


  function getCurrentURL() {

    return (
      window.location.pathname +
      window.location.search
    );

  }


  function encodeForm(data) {

    var result = [];


    for (
      var key in data
    ) {

      if (
        data.hasOwnProperty(key)
      ) {

        result.push(
          encodeURIComponent(key) +
          '=' +
          encodeURIComponent(
            data[key]
          )
        );

      }

    }


    return result.join('&');

  }


  function heartbeat() {

    var xhr =
      new XMLHttpRequest();


    xhr.open(
      'POST',
      heartbeatUrl(),
      true
    );


    xhr.setRequestHeader(
      'Content-Type',
      'application/x-www-form-urlencoded'
    );


    xhr.setRequestHeader(
      'X-Requested-With',
      'XMLHttpRequest'
    );


    var token =
      getToken();


    if (token) {

      xhr.setRequestHeader(
        'X-CSRF-Token',
        token
      );

    }


    xhr.send(
      encodeForm({
        current_url:
          getCurrentURL()
      })
    );

  }


  function start() {

    heartbeat();


    window.setInterval(
      heartbeat,
      interval
    );

  }


  if (
    document.readyState ===
    'loading'
  ) {

    document.addEventListener(
      'DOMContentLoaded',
      start
    );

  } else {

    start();

  }

})();
