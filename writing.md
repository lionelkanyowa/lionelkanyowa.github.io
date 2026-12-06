---
layout: default
title: Writing
permalink: /writing/
description: Longer essays published on Medium as they land.
---

<div class="wrap">
  <div class="page-head">
    <h1>Writing</h1>
  </div>
  {% if site.data.articles and site.data.articles.size > 0 %}
  <ul class="essays">
    {% for article in site.data.articles %}
    <li class="essay">
      <time datetime="{{ article.date | date: '%Y-%m-%d' }}">{{ article.date | date: "%-d %b %Y" }}</time>
      <div>
        <h3><a href="{{ article.url }}">{{ article.title | escape }}</a></h3>
        <p class="essay__where">On Medium <span aria-hidden="true">↗</span></p>
      </div>
    </li>
    {% endfor %}
  </ul>
  {% else %}
  <div class="empty" role="status">
    <p class="statusline"><span class="label">Essays · 0 published</span></p>
    <p>Longer essays will be published on Medium and listed here when the first one is up.</p>
  </div>
  {% endif %}
</div>
