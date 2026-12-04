---
title: Lecture Notes
nav_order: 3
---

# Lecture Notes

Slides and notes are posted here as the semester goes on. The PDF is the
version annotated in class; anything else that goes with the lecture (source
slides, code, figures) is under **Materials**.

{% assign all_notes = site.static_files | where: "path", "/lectures/all-notes.pdf" | first %}
{%- if all_notes %}
**[All notes so far, in one PDF]({{ "/lectures/all-notes.pdf" | relative_url }})**
{%- endif %}

{%- comment -%}
  The table is built from the files that are actually in lectures/, so
  publishing a lecture is just a matter of committing files:

    lectures/<id>.xopp        the annotated slides (source, from Xournal++)
    lectures/<id>.pdf         exported by ./build-lectures.sh
    lectures/<id>/            optional directory of supporting material

  A deck made in LaTeX instead of Xournal++ keeps its sources in
  lectures/<id>/ and names its handout <name>-print.pdf;
  ./build-lectures.sh copies that to lectures/<id>.pdf.

  The Demos column is built from the demo pages themselves: a page under
  demos/ with `lecture: <id>` in its front matter shows up in that lecture's
  row.

  site.static_files only contains files Jekyll copied into the site, so
  anything that is gitignored is absent on the deployed site. The extension
  blacklist below hides the LaTeX build junk during a local `jekyll serve`,
  where those files are still on disk.
{%- endcomment -%}

{%- assign hidden_ext = ".aux .fdb_latexmk .fls .log .nav .out .snm .gz .toc .vrb .xopp" | split: " " -%}
{%- assign lecture_files = site.static_files | where_exp: "f", "f.path contains '/lectures/'" -%}

{%- assign ids = "" | split: "" -%}
{%- for f in lecture_files -%}
  {%- assign parts = f.path | remove_first: "/lectures/" | split: "/" -%}
  {%- if parts.size > 1 -%}
    {%- assign id = parts[0] -%}
  {%- elsif f.extname == ".pdf" or f.extname == ".xopp" -%}
    {%- assign id = f.basename -%}
  {%- else -%}
    {%- continue -%}
  {%- endif -%}
  {%- comment -%} all-notes.pdf is the combined file linked above, not a lecture {%- endcomment -%}
  {%- if id == "all-notes" -%}{%- continue -%}{%- endif -%}
  {%- unless ids contains id -%}{%- assign ids = ids | push: id -%}{%- endunless -%}
{%- endfor -%}
{%- assign ids = ids | sort %}

{::nomarkdown}
<table>
  <thead>
    <tr><th>Lecture</th><th>Annotated PDF</th><th>Materials</th><th>Demos</th></tr>
  </thead>
  <tbody>
  {%- for id in ids -%}
    {%- assign pdf_path = "/lectures/" | append: id | append: ".pdf" -%}
    {%- assign pdf = lecture_files | where: "path", pdf_path | first -%}
    {%- assign dir_prefix = "/lectures/" | append: id | append: "/" -%}
    {%- assign in_dir = lecture_files | where_exp: "f", "f.path contains dir_prefix" -%}
    {%- comment -%} PDFs are listed first; everything else (sources, data, figures) is tucked under a nested toggle {%- endcomment -%}
    {%- assign pdfs = "" | split: "" -%}
    {%- assign sources = "" | split: "" -%}
    {%- for f in in_dir -%}
      {%- unless hidden_ext contains f.extname -%}
        {%- if f.extname == ".pdf" -%}
          {%- assign pdfs = pdfs | push: f -%}
        {%- else -%}
          {%- assign sources = sources | push: f -%}
        {%- endif -%}
      {%- endunless -%}
    {%- endfor -%}
    {%- assign n_materials = pdfs.size | plus: sources.size -%}
    <tr>
      <td>{{ id }}</td>
      <td>{% if pdf %}<a href="{{ pdf_path | relative_url }}">{{ id }}.pdf</a>{% else %}&mdash;{% endif %}</td>
      <td>
        {%- if n_materials > 0 -%}
        <details>
          <summary>{{ n_materials }} file{% if n_materials != 1 %}s{% endif %}</summary>
          {%- if pdfs.size > 0 -%}
          <ul>
          {%- assign pdfs = pdfs | sort: "name" -%}
          {%- for f in pdfs -%}
            <li><a href="{{ f.path | relative_url }}">{{ f.name }}</a></li>
          {%- endfor -%}
          </ul>
          {%- endif -%}
          {%- if sources.size > 0 -%}
          {%- assign sources = sources | sort: "name" -%}
          {%- if pdfs.size > 0 -%}
          <details>
            <summary>{{ sources.size }} source file{% if sources.size != 1 %}s{% endif %}</summary>
          {%- endif -%}
            <ul>
            {%- for f in sources -%}
              <li><a href="{{ f.path | relative_url }}">{{ f.name }}</a></li>
            {%- endfor -%}
            </ul>
          {%- if pdfs.size > 0 -%}
          </details>
          {%- endif -%}
          {%- endif -%}
        </details>
        {%- else -%}&mdash;{%- endif -%}
      </td>
      <td>
        {%- assign demos = site.pages | where: "lecture", id | sort: "title" -%}
        {%- if demos.size > 0 -%}
          {%- for d in demos -%}
            {%- unless forloop.first %}<br>{% endunless -%}
            <a href="{{ d.url | relative_url }}">{{ d.title }}</a>
          {%- endfor -%}
        {%- else -%}&mdash;{%- endif -%}
      </td>
    </tr>
  {%- endfor -%}
  </tbody>
</table>
{:/}
