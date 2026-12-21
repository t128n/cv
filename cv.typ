// Entry point. Build: typst compile --font-path fonts --input lang=de cv.typ
#import "template.typ": *

#let lang = sys.inputs.at("lang", default: "en")
#let t = localizer(lang)
#let s = strings.at(lang)
#let data = yaml("cv.yaml")

#show: cv.with(
  name: data.name,
  lang: lang,
  contacts: (
    data.location,
    link("mailto:" + data.email, data.email),
    ..data.links.map(l => link(l.url, l.label)),
  ),
)

#section(s.sections.summary, t(data.summary))

#section(s.sections.experience, for e in data.experience {
  entry(
    [*#e.company*, #t(e.position)],
    date: fmt-range(lang, e.start, e.end),
    highlights: e.highlights.map(t),
  )
})

#section(s.sections.education, for e in data.education {
  entry(
    [*#e.institution*, #t(e.degree) in #t(e.area)],
    date: fmt-range(lang, e.start, e.end),
    highlights: e.at("highlights", default: ()).map(t),
  )
})

#section(s.sections.projects, for p in data.projects {
  entry(
    [*#link(p.url, p.name)* · #p.stack · #url-link(p.url)],
    highlights: p.highlights.map(t),
  )
})

#section(s.sections.open_source, for o in data.open_source { row(link(o.url, o.label), t(o.details)) })

#section(s.sections.skills, {
  for x in data.skills { row(t(x.label), t(x.details)) }
  row(s.sections.certificates, data.certificates.map(c => [#t(c.label) (#c.issuer, #fmt-date(lang, c.date))]).join(", "))
  row(s.sections.languages, data.languages.map(l => [#t(l.label) (#t(l.details))]).join(", "))
})
