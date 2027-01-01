// Glowcut site: scroll playhead, language switch, and the download button for this computer.
(function () {
  var head = document.querySelector('.head'), root = document.documentElement;
  function scrub() { var max = root.scrollHeight - innerHeight; head && head.style.setProperty('--p', max > 0 ? Math.min(1, scrollY / max) : 0); }
  addEventListener('scroll', scrub, { passive: true }); addEventListener('resize', scrub); scrub();

  var sel = document.querySelector('.lang');
  if (sel) sel.addEventListener('change', function () {
    try { localStorage.setItem('gc_lang', sel.value); } catch (e) {}
    location.href = sel.dataset.base + (sel.value === 'en' ? '' : sel.value + '/');
  });

  // Show the installer that fits this computer; phones get the browser app.
  var ua = navigator.userAgent, os = /Windows/.test(ua) ? 'win' : /Android|iPhone|iPad/.test(ua) ? '' : /Mac OS X/.test(ua) ? 'mac' : /Linux|X11/.test(ua) ? 'linux' : '';
  var dl = document.querySelector('[data-dl]');
  if (dl && os) { var row = document.querySelector('[data-os="' + os + '"] a'); if (row) { dl.href = row.href; dl.querySelector('i').textContent = row.dataset.name; dl.hidden = false; } }
})();
