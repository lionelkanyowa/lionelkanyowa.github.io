---
layout: default
title: Journal
permalink: /studylog/
description: Short entries about what I'm learning and building.
---

<div class="wrap">
  <div class="page-head">
    <h1>Journal</h1>
    <p class="intro">Short entries about what I'm learning and building. Older posts stay here as a record; newer ones will sit alongside them.</p>
  </div>
  {% assign posts_by_month = site.posts | group_by_exp: "post", "post.date | date: '%Y-%m'" %}
  {% for month in posts_by_month %}
  {% assign first_post = month.items | first %}
  {% assign count = month.items.size %}
  <section class="log-group" aria-labelledby="m-{{ month.name }}">
    <h2 class="log-month" id="m-{{ month.name }}">{{ first_post.date | date: "%B %Y" }} · {{ count }} {% if count == 1 %}entry{% else %}entries{% endif %}</h2>
    <ol class="log" reversed>
      {% for post in month.items %}
      <li class="entry">
        <time datetime="{{ post.date | date: '%Y-%m-%d' }}">{{ post.date | date: "%-d %b %Y" }}</time>
        <div>
          <h3><a href="{{ post.url | relative_url }}">{{ post.title | escape }}</a></h3>
          <p class="entry__excerpt">{{ post.excerpt | strip_html | strip_newlines }}</p>
        </div>
      </li>
      {% endfor %}
    </ol>
  </section>
  {% endfor %}
</div>
