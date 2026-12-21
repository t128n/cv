// Layout and formatting helpers. Content lives in cv.yaml; wiring in cv.typ.

#let strings = (
  en: (
    sections: (
      summary: "Summary",
      education: "Education",
      experience: "Experience",
      projects: "Projects",
      open_source: "Open-Source Contributions",
      skills: "Skills",
      certificates: "Certificates",
      languages: "Languages",
    ),
    present: "present",
  ),
  de: (
    sections: (
      summary: "Profil",
      education: "Ausbildung",
      experience: "Berufserfahrung",
      projects: "Projekte",
      open_source: "Open-Source-Beiträge",
      skills: "Kenntnisse",
      certificates: "Zertifikate",
      languages: "Sprachen",
    ),
    present: "heute",
  ),
)

/// Returns a localizer `t` for `lang`. `t(v)` picks `v.at(lang)` from
/// per-language maps and passes plain values through.
#let localizer(lang) = {
  assert(lang in strings, message: "unsupported lang '" + lang + "', expected one of " + strings.keys().join(", "))
  v => if type(v) == dictionary {
    assert(lang in v, message: "missing '" + lang + "' translation in " + repr(v))
    v.at(lang)
  } else { v }
}

/// ISO "YYYY-MM" rendered as-is; "present" localized.
#let fmt-date(lang, d) = if d == "present" { strings.at(lang).present } else { str(d) }

#let fmt-range(lang, start, end) = fmt-date(lang, start) + sym.space.nobreak + sym.dash.en + sym.space.nobreak + fmt-date(lang, end)

/// Link showing the URL without scheme.
#let url-link(url) = link(url, url.replace(regex("^https?://"), ""))

#let entry-gap = 1em

#let date-col = 7.6em

/// Dated entries put the date in a left column (German tabular CV, ATS reads it first).
/// Undated entries span the full width.
#let entry(title, date: none, highlights: ()) = block(below: entry-gap, breakable: true, {
  let body = {
    par(justify: false, title)
    if highlights.len() > 0 {
      block(above: 0.45em, list(indent: 0.4em, body-indent: 0.5em, spacing: 0.45em, ..highlights))
    }
  }
  if date == none { body } else {
    grid(columns: (date-col, 1fr), column-gutter: 0.5em, box(text(size: 0.9em, date)), body)
  }
})

/// "Label: details" row.
#let row(label, details) = block(below: 0.6em, [*#label:* #details])

#let section(title, body) = {
  block(above: 1.1em, below: 0.7em, sticky: true, grid(
    columns: (1fr, auto, 1fr),
    column-gutter: 0.3em,
    align: horizon,
    line(length: 100%, stroke: 0.5pt),
    text(size: 1.4em, weight: "bold", title),
    line(length: 100%, stroke: 0.5pt),
  ))
  pad(x: 0.4em, body)
}

#let cv(name: "", lang: "en", contacts: (), body) = {
  set document(title: name + " – CV", author: name, date: none) // date: none → reproducible PDFs
  set text(font: "XCharter", size: 10pt, lang: lang, hyphenate: false) // hyphens break words for ATS parsers
  set par(justify: false, leading: 0.6em, spacing: 0.6em)
  set page(
    paper: "a4",
    margin: (x: 1.7cm, y: 1.4cm),
    footer: context if counter(page).final().first() > 1 { align(center, text(
      size: 0.8em,
      style: "italic",
      fill: luma(50%),
      [#name – #counter(page).display() / #counter(page).final().first()],
    )) },
  )
  show link: set text(fill: black)

  align(center, {
    block(below: 0.9em, text(size: 2.6em, weight: "bold", name))
    block(below: 1.2em, text(size: 0.9em, contacts.join[#h(0.6em)•#h(0.6em)]))
  })

  body
}
