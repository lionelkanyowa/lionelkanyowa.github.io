// Click-to-load video facade. Without JavaScript each card stays a plain YouTube link.
// No iframe, no YouTube request beyond the thumbnail until the visitor clicks.
document.querySelectorAll('[data-video-id]').forEach(function (card) {
  var link = card.querySelector('.video__media');
  if (!link) return;
  link.addEventListener('click', function (event) {
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    var frame = document.createElement('div');
    frame.className = 'video__media';
    var iframe = document.createElement('iframe');
    iframe.src = 'https://www.youtube-nocookie.com/embed/' + encodeURIComponent(card.dataset.videoId) + '?autoplay=1&rel=0';
    iframe.title = card.dataset.videoTitle || 'YouTube video';
    iframe.allow = 'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture';
    iframe.allowFullscreen = true;
    frame.appendChild(iframe);
    link.replaceWith(frame);
    iframe.focus();
  });
});
