#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let authors = if meta.is_blind { () } else { meta.authors }
  let journal = [International Journal of Theoretical and Applied Finance]
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (inside: 120.7pt, outside: 114.6pt, top: 182pt, bottom: 105.5pt),
    header-ascent: 14pt, footer-descent: 13pt,
    header: context {
      let n = counter(page).get().first()
      set text(font: latin-serif, size: 8pt)
      if n == 1 { journal }
      else if calc.even(n) {
        [#strong(str(n)) #h(10pt) #if not meta.is_blind and get("running_authors") != "" { emph(get("running_authors")) }]
      } else {
        align(right, [#emph(get("running_title")) #h(10pt) #strong(str(n))])
      }
    },
    footer: context { if counter(page).get().first() == 1 { align(center, text(size: 8pt, weight: "bold")[1]) } })
  set text(font: latin-serif, lang: meta.lang_code, size: 10pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: 15pt, leading: 3pt, spacing: 3pt)
  set footnote(numbering: "a")
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set heading(numbering: "1.1.")
  show heading: set text(size: 10pt, weight: "bold")
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(style: "italic", weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 10pt, below: 6pt, sticky: true)
  show heading.where(level: 1): it => {
    if it.numbering != none { counter(math.equation).update(0) }
    it
  }
  set math.equation(numbering: n => {
    "(" + str(calc.max(1, counter(heading).get().at(0, default: 1))) + "." + str(n) + ")"
  })
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show figure.caption.where(position: top): set block(sticky: true)
  set figure.caption(separator: [. ])
  show table: set text(size: 8pt)
  show table: set table(inset: (x: 2.5pt, y: 3.5pt))
  v(39pt)
  {
    set par(justify: false, first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
    align(center, text(weight: "bold", [
      #upper(meta.title)
      #if not meta.is_blind and get("author_note") != "" { footnote(get("author_note")) }
    ]))
    if authors.len() > 0 {
      v(14pt)
      for a in authors {
        block(width: 100%, above: 6pt, below: 4pt, {
          set text(size: 8pt)
          align(center, [
            #upper(a.name)
            #for unit in a.at("affiliation_list",default:()).map(u=>{let n=u.at("name_en",default:"");if n not in ("",none){n}else{u.at("name",default:"")}}).filter(v=>v not in ("",none)).dedup() { linebreak(); emph(unit) }
            #if a.at("email", default: "") != "" { linebreak(); link("mailto:" + a.email, a.email) }
          ])
        })
      }
    }
  }
  if "abstract" in slots {
    block(above: 13pt, below: 8pt, inset: (x: 18pt), {
      set text(size: 8pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
      slots.abstract
      if meta.keywords_list.len() > 0 { parbreak(); [#emph[Keywords:] #meta.keywords_list.join("; ").] }
    })
  }
  slots.body
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: (..xs) => {
      if xs.pos().len() == 1 { "Appendix " + numbering("A.", xs.pos().first()) }
      else { numbering("A.1.", ..xs.pos()) }
    })
    set math.equation(numbering: n => {
      "(" + numbering("A", calc.max(1, counter(heading).get().at(0, default: 1))) + "." + str(n) + ")"
    })
    slots.appendix
  }
  if not meta.is_blind and ("acknowledgements" in slots or get("funding") != "") {
    heading(numbering: none)[Acknowledgments]
    if "acknowledgements" in slots { slots.acknowledgements }
    if get("funding") != "" { parbreak(); get("funding") }
  }
  let data = get(if meta.is_blind {"blind_data"} else {"data"})
  if data != "" { heading(numbering: none)[Data Availability]; data }
  if not meta.is_blind and get("orcid_notice") != "" { heading(numbering: none)[ORCID]; get("orcid_notice") }
  if slots.bibliography != none and slots.bibliography != [] {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 9pt, leading: 2pt, entry-spacing: 2pt, hanging-indent: 14pt)
  }
}
