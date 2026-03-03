/* ============================================
   Mixt — Instagram Carousel Navigation
   Touch / swipe / keyboard / button controls
   ============================================ */

(function () {
  var track = document.getElementById('track');
  var carousel = document.getElementById('carousel');
  var prevBtn = document.getElementById('prev');
  var nextBtn = document.getElementById('next');
  var dots = document.querySelectorAll('.ig-dot');
  var counter = document.getElementById('counter-current');
  var totalSlides = dots.length;
  var current = 0;

  // Scale posts to fit carousel width
  function scaleSlides() {
    var w = carousel.offsetWidth;
    var scale = w / 1080;
    document.querySelectorAll('.ig-slide .post').forEach(function (post) {
      post.style.transform = 'scale(' + scale + ')';
    });
  }

  function goTo(index) {
    if (index < 0 || index >= totalSlides) return;
    current = index;
    track.style.transform = 'translateX(-' + (current * 100) + '%)';
    prevBtn.disabled = current === 0;
    nextBtn.disabled = current === totalSlides - 1;
    counter.textContent = current + 1;
    dots.forEach(function (d, i) {
      d.classList.toggle('active', i === current);
    });
  }

  prevBtn.addEventListener('click', function () { goTo(current - 1); });
  nextBtn.addEventListener('click', function () { goTo(current + 1); });

  // Keyboard nav
  document.addEventListener('keydown', function (e) {
    if (e.key === 'ArrowRight') goTo(current + 1);
    if (e.key === 'ArrowLeft') goTo(current - 1);
  });

  // Touch/swipe
  var startX = 0;
  var isDragging = false;
  carousel.addEventListener('touchstart', function (e) {
    startX = e.touches[0].clientX;
    isDragging = true;
  });
  carousel.addEventListener('touchend', function (e) {
    if (!isDragging) return;
    isDragging = false;
    var diff = startX - e.changedTouches[0].clientX;
    if (Math.abs(diff) > 40) {
      if (diff > 0) goTo(current + 1);
      else goTo(current - 1);
    }
  });

  // Mouse drag
  carousel.addEventListener('mousedown', function (e) {
    startX = e.clientX;
    isDragging = true;
    e.preventDefault();
  });
  document.addEventListener('mouseup', function (e) {
    if (!isDragging) return;
    isDragging = false;
    var diff = startX - e.clientX;
    if (Math.abs(diff) > 40) {
      if (diff > 0) goTo(current + 1);
      else goTo(current - 1);
    }
  });

  // Init
  scaleSlides();
  window.addEventListener('resize', scaleSlides);
})();
