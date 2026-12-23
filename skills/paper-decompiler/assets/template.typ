// typst compile --input edition=parallel src/main.typ parallel.pdf
#let source-lang = "en"
#let target-lang = "zh"

#let edition = sys.inputs.at("edition", default: "original")
#assert(edition in ("original", "translated", "parallel", "stacked"),
  message: "Unknown edition '" + edition + "'. Choose original, translated, parallel or stacked.")
#let translated = edition == "translated"
#let parallel = edition == "parallel"
#let bilingual = parallel or edition == "stacked"
#let wide = if parallel { 600pt } else { 100% }

#let ink = rgb("#17212b")
#let accent = rgb("#116359")
#let secondary = rgb("#405363")
#let rule = 0.45pt + rgb("#acbabd")
// Change this to a family listed by typst fonts, e.g. "Noto Serif CJK SC".
#let chinese-serif = "Songti SC"

#let tr(original, translation, sep: [#h(0.45em)#text(fill: accent)[·]#h(0.45em)]) = {
  if not bilingual { return if translated { translation } else { original } }
  [#original#sep#text(lang: target-lang, translation)]
}

#let pair(original, translation) = {
  if not bilingual { return tr(original, translation) }
  let second = {
    set text(lang: target-lang)
    set par(leading: 0.77em) if target-lang == "zh"
    translation
  }
  if parallel {
    grid(columns: (1.13fr, 1fr), column-gutter: 32pt, original, second)
  } else {
    original
    block(inset: (left: 1em), stroke: (left: 1.1pt + rgb("#93b6ae")),
      above: 0.65em, below: 1.1em, text(fill: secondary, second))
  }
}

#let cell = tr.with(sep: linebreak())

// One footnote, with a marker at the right word in each language.
#let note(key, original, translation) = {
  let mark = [#footnote(tr(original, translation, sep: linebreak()))#key]
  (original: mark, translated: if bilingual { footnote(key) } else { mark })
}

#let paper-title(original, translation) = {
  title(if translated { translation } else { original })
  if bilingual or translated {
    let subtitle = if translated { original } else { translation }
    let lang = if translated { source-lang } else { target-lang }
    set par(justify: false)
    block(above: 9pt, text(lang: lang, size: if parallel { 14pt } else { 12pt },
      fill: accent, subtitle))
  }
}

#let refs(..keys) = {
  let links = keys.pos().map(n => link(label("r" + str(n)), str(n)))
  [\[#links.join([, ])\]]
}

// Keep the number beside its entry and link to the start of the block.
#let entry(n, work) = [
  #block(breakable: false, spacing: 0.6em)[
    #grid(columns: (2.3em, 1fr), [\[#n\]], work)
  ]#label("r" + str(n))
]

// The language of a reference comes from its surrounding paragraph.
#let prefix(original, translation) = context {
  if translated or (bilingual and text.lang == target-lang) { translation } else { original }
}

#let paper(body) = {
  let lang = if translated { target-lang } else { source-lang }
  // The translated edition retains the original title.
  let fonts = if source-lang == "zh" or (edition != "original" and target-lang == "zh") {
    ("Libertinus Serif", chinese-serif)
  } else { "Libertinus Serif" }
  set page(
    "a4", margin: (x: if parallel { 48pt } else { 64pt }, top: 57pt, bottom: 53pt),
    footer: context align(right, text(size: 9pt, fill: secondary, counter(page).display())),
  )
  set page(width: 804pt, height: 796pt) if parallel
  set text(font: fonts, lang: lang, size: 11pt, fill: ink)
  set par(justify: true, leading: if lang == "zh" { 0.76em } else { 0.56em },
    spacing: if bilingual { 1em } else { 1.22em })
  set heading(numbering: "1.1")
  set figure(gap: 6pt)
  set table(stroke: none, align: center + horizon, inset: (x: 5pt, y: 4pt))
  set list(marker: text(fill: accent)[•], body-indent: 0.5em)
  show title: set text(size: if parallel { 22pt } else { 19pt })
  show title: set par(justify: false, leading: 0.38em)
  show heading: set par(justify: false, leading: 0.45em)
  show heading: set block(above: 1.45em, below: 0.72em)
  show heading.where(level: 1): set text(size: 16pt, fill: accent)
  show heading.where(level: 2): set text(size: 13.2pt)
  show heading.where(level: 3): set text(size: 11.7pt)
  show link: set text(fill: accent)
  show ref: it => box(text(fill: accent, it))
  show figure: set block(above: 1em, below: 1em)
  show figure.caption: set text(size: 9.8pt, fill: secondary)
  show figure.caption: set par(justify: false, leading: 0.46em)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "algorithm"): set figure.caption(position: top)
  show table: set text(size: if parallel { 10pt } else { 9pt })
  show table: set par(justify: false, leading: 0.45em)
  let dual = bilingual and (source-lang, target-lang) in (("en", "zh"), ("zh", "en"))
  let label-text(en, zh) = context { if text.lang == "zh" { zh } else { en } }
  set heading(supplement: label-text[Section][小节]) if dual
  set math.equation(supplement: label-text[Equation][式]) if dual
  set figure(supplement: body => if body.func() == table {
    label-text[Table][表]
  } else {
    label-text[Figure][图]
  }) if dual
  body
}
