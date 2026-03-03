/* ============================================
   Mixt — Animation JS
   Count-up + Magnifying glass sync
   ============================================ */

/* Count-up: animates [data-count-target] from 0 to target */
function animateCountUp(el) {
  var target = parseFloat(el.dataset.countTarget);
  var duration = parseFloat(el.dataset.duration || '2') * 1000;
  var prefix = el.dataset.prefix || '';
  var suffix = el.dataset.suffix || '';
  var start = performance.now();

  function update(now) {
    var elapsed = now - start;
    var progress = Math.min(elapsed / duration, 1);
    var eased = 1 - Math.pow(1 - progress, 3);
    var current = Math.round(target * eased);
    el.textContent = prefix + current + suffix;
    if (progress < 1) requestAnimationFrame(update);
  }

  requestAnimationFrame(update);
}

/* Magnify glass: creates inner element and syncs position each frame
   so the zoomed image (2.5×) tracks the loupe movement */
function initMagnifyGlass(glass) {
  var zoom = 2.5;
  var img = getComputedStyle(glass).getPropertyValue('--img').trim();

  var inner = document.createElement('div');
  inner.className = 'magnify-inner';
  inner.style.backgroundImage = img;
  glass.insertBefore(inner, glass.firstChild);

  function sync() {
    var lx = glass.offsetLeft;
    var ly = glass.offsetTop;
    var cx = lx + 150; // loupe center (300px / 2)
    var cy = ly + 150;
    inner.style.transform =
      'translate(' + (100 - cx * zoom) + 'px, ' + (100 - cy * zoom) + 'px)';
    requestAnimationFrame(sync);
  }

  requestAnimationFrame(sync);
}

document.addEventListener('DOMContentLoaded', function () {
  document.querySelectorAll('[data-count-target]').forEach(animateCountUp);
  document.querySelectorAll('.magnify-glass').forEach(initMagnifyGlass);
});
