(function () {

  'use strict';


  var interval = 5000;
  var statisticsUrl = document.currentScript.dataset.statisticsUrl;

  var maximumPoints = 60;


  var cpuData = [];

  var memoryData = [];

  var diskData = [];

  var usersData = [];


  /* =========================================================
     ADD POINT
     ========================================================= */

  function addPoint(
    data,
    value
  ) {

    data.push(
      value
    );


    if (
      data.length >
      maximumPoints
    ) {

      data.shift();

    }

  }


  /* =========================================================
     DRAW GRID
     ========================================================= */

  function drawGrid(
    context,
    width,
    height
  ) {

    context.beginPath();

    context.strokeStyle =
      '#eeeeee';

    context.lineWidth =
      1;


    var step =
      height / 4;


    for (
      var y = 0;
      y <= height;
      y += step
    ) {

      context.moveTo(
        0,
        y
      );

      context.lineTo(
        width,
        y
      );

    }


    context.stroke();

  }


  /* =========================================================
     DRAW GRAPH
     ========================================================= */

  function drawChart(
    canvasId,
    data,
    maximum
  ) {

    var canvas =
      document.getElementById(
        canvasId
      );


    if (!canvas) {

      return;

    }


    var context =
      canvas.getContext(
        '2d'
      );


    var width =
      canvas.width;


    var height =
      canvas.height;


    context.clearRect(
      0,
      0,
      width,
      height
    );


    drawGrid(
      context,
      width,
      height
    );


    if (
      data.length < 2
    ) {

      return;

    }


    context.beginPath();


    for (
      var i = 0;
      i < data.length;
      i++
    ) {

      var x =
        (
          i /
          (maximumPoints - 1)
        ) *
        width;


      var value =
        parseFloat(
          data[i]
        );


      if (
        isNaN(value)
      ) {

        value = 0;

      }


      if (
        value < 0
      ) {

        value = 0;

      }


      if (
        value > maximum
      ) {

        value = maximum;

      }


      var y =
        height -
        (
          value /
          maximum
        ) *
        height;


      if (
        i === 0
      ) {

        context.moveTo(
          x,
          y
        );

      } else {

        context.lineTo(
          x,
          y
        );

      }

    }


    context.strokeStyle =
      '#2996cc';

    context.lineWidth =
      3;

    context.lineJoin =
      'round';

    context.lineCap =
      'round';


    context.stroke();


    /*
     * Fill below graph
     */

    var lastX =
      (
        (
          data.length - 1
        ) /
        (
          maximumPoints - 1
        )
      ) *
      width;


    context.lineTo(
      lastX,
      height
    );


    context.lineTo(
      0,
      height
    );


    context.closePath();


    context.globalAlpha =
      0.08;


    context.fillStyle =
      '#2996cc';


    context.fill();


    context.globalAlpha =
      1;

  }


  /* =========================================================
     UPDATE GRAPH COLORS / VALUES
     ========================================================= */

  function updateValueClass(
    element,
    value
  ) {

    if (!element) {

      return;

    }


    element.className =
      'online-users-monitor-card-value';


    if (
      value >= 90
    ) {

      element.className +=
        ' danger';

    } else if (
      value >= 75
    ) {

      element.className +=
        ' warning';

    } else {

      element.className +=
        ' normal';

    }

  }


  /* =========================================================
     UPDATE VALUES
     ========================================================= */

  function updateValues(
    data
  ) {

    var cpu =
      parseFloat(
        data.cpu
      );


    var memory =
      parseFloat(
        data.memory
      );


    var disk =
      parseFloat(
        data.disk
      );


    var users =
      parseInt(
        data.online_users,
        10
      );


    if (
      isNaN(cpu)
    ) {

      cpu = 0;

    }


    if (
      isNaN(memory)
    ) {

      memory = 0;

    }


    if (
      isNaN(disk)
    ) {

      disk = 0;

    }


    if (
      isNaN(users)
    ) {

      users = 0;

    }


    var total = data.total_users;
    document.getElementById('online-users-total-value').textContent = total;
    document.getElementById('online-users-summary-online').textContent = users;
    document.getElementById('online-users-summary-offline').textContent = Math.max(0, total - users);
    document.getElementById('online-users-summary-percentage').textContent =
      (total ? (100 * users / total).toFixed(1) : '0') + '%';

    addPoint(
      cpuData,
      cpu
    );


    addPoint(
      memoryData,
      memory
    );


    addPoint(
      diskData,
      disk
    );


    addPoint(
      usersData,
      users
    );


    var cpuElement =
      document.getElementById(
        'online-users-cpu-value'
      );


    var memoryElement =
      document.getElementById(
        'online-users-memory-value'
      );


    var diskElement =
      document.getElementById(
        'online-users-disk-value'
      );


    var usersElement =
      document.getElementById(
        'online-users-online-value'
      );


    if (cpuElement) {

      cpuElement.innerHTML =
        cpu.toFixed(1) + '%';

      updateValueClass(
        cpuElement,
        cpu
      );

    }


    if (memoryElement) {

      memoryElement.innerHTML =
        memory.toFixed(1) + '%';

      updateValueClass(
        memoryElement,
        memory
      );

    }


    if (diskElement) {

      diskElement.innerHTML =
        disk.toFixed(1) + '%';

      updateValueClass(
        diskElement,
        disk
      );

    }


    if (usersElement) {

      usersElement.innerHTML =
        users;

    }


    drawChart(
      'online-users-cpu-chart',
      cpuData,
      100
    );


    drawChart(
      'online-users-memory-chart',
      memoryData,
      100
    );


    drawChart(
      'online-users-disk-chart',
      diskData,
      100
    );


    var usersMaximum =
      10;


    if (
      usersData.length > 0
    ) {

      var highest =
        Math.max.apply(
          Math,
          usersData
        );


      usersMaximum =
        Math.max(
          10,
          highest + 5
        );

    }


    drawChart(
      'online-users-users-chart',
      usersData,
      usersMaximum
    );

  }


  /* =========================================================
     LOAD DATA
     ========================================================= */

  function loadStatistics() {

    var xhr =
      new XMLHttpRequest();


    xhr.open(
      'GET',
      statisticsUrl,
      true
    );


    xhr.setRequestHeader(
      'X-Requested-With',
      'XMLHttpRequest'
    );


    xhr.onreadystatechange =
      function () {

        if (
          xhr.readyState !== 4
        ) {

          return;

        }


        if (
          xhr.status !== 200
        ) {

          return;

        }


        try {

          var data =
            JSON.parse(
              xhr.responseText
            );


          if (
            data.success
          ) {

            updateValues(
              data
            );

          }

        } catch (
          error
        ) {

          /*
           * Ignore invalid
           * responses.
           */

        }

      };


    xhr.send();

  }


  /* =========================================================
     START
     ========================================================= */

  function start() {

    loadStatistics();


    window.setInterval(
      loadStatistics,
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
