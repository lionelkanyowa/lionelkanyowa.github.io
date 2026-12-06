---
layout: default
title: Videos
permalink: /videos/
description: Occasional videos about what I'm learning and building.
---

<div class="wrap">
  <div class="page-head">
    <h1>Videos</h1>
    <p class="intro">Occasional videos about what I'm learning and building.</p>
  </div>
  {% if site.data.videos and site.data.videos.size > 0 %}
  <ul class="videos">
    {% for v in site.data.videos %}
    {% include video.html video=v %}
    {% endfor %}
  </ul>
  {% else %}
  <p>No videos yet.</p>
  {% endif %}
</div>
