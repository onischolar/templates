#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let authors = if meta.is_blind { () } else { meta.authors }
  let membership(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
  let units = authors.map(membership).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false) and a.at("email", default: "") != "")
  let value(k) = meta.at(k, default: "")
  let journal = value("journal_name")
  let date = value("version_date")
  let version = if journal != "" and date != "" { [Version #date submitted to #journal] }
    else if journal != "" { [Submitted to #journal] } else { [] }
  let m = (left: 35.5pt, right: 35.5pt, top: 73pt, bottom: 53pt)
  let inset = 130.5pt
  let lead = 8.8pt
  let shown = if value("article_type") == "" { "Article" } else { value("article_type") }
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: names)
  set text(lang: meta.lang_code, font: latin-serif, size: 10pt, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead)
  set page(paper: "a4", margin: m,
    header: context {
      if counter(page).get().first() > 1 {
        let idx = counter(page).display("1")
        let total = counter(page).final().first()
        set text(size: 8pt)
        set par(first-line-indent: 0pt)
        grid(columns: (1fr, auto), version, [#idx of #total])
        v(2pt)
        line(length: 100%, stroke: 0.4pt)
      }
    },
    footer: context {
      if counter(page).get().first() == 1 and version != [] {
        set text(size: 8pt)
        set par(first-line-indent: 0pt)
        line(length: 100%, stroke: 0.4pt)
        version
      }
    })
  {
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 5pt)
    v(22pt)
    text(size: 10pt, style: "italic", shown)
    v(3pt)
    text(font: latin-serif, size: 18pt, weight: "bold", meta.title)
    if authors.len() > 0 {
      v(7pt)
      text(size: 10pt, weight: "bold", authors.map(a => {
        let markers = if membership(a).len()==0{[]}else{membership(a).map(u=>str(units.position(x=>x==u)+1)).join(",")}
        let suffix = if a.at("corresponding", default: false) { if markers == [] { text("*") } else { text(",*") } } else { [] }
        let equal = if a.at("equal_contribution",default:false) { if markers == [] and suffix == [] {text("†")} else {text(",†")} } else { [] }
        [#a.name#super([#markers#suffix#equal])]
      }).join([, ]))
    }
  }

  set par.line(numbering: n => text(size: 5pt, str(n)), number-align: right,
    number-margin: right, number-clearance: 13pt, numbering-scope: "document") if meta.at("line_numbers", default: true)
  pad(left: inset, {
    show heading: set text(font: latin-serif, weight: "bold")
    show heading: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    show heading.where(level: 1): set text(size: 12pt)
    show heading.where(level: 2): set text(size: 10pt, style: "italic", weight: "regular")
    show heading.where(level: 3): set text(size: 10pt, style: "italic", weight: "regular")
    show heading.where(level: 4): set text(size: 10pt, weight: "regular")
    show heading: set block(above: 10pt, below: 5pt)
    show table: set par.line(numbering: none)
    show figure: set par.line(numbering: none)
    show footnote.entry: set par.line(numbering: none)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.where(kind: table): set figure.caption(position: top)
    set figure.caption(separator: [. ])
    show figure.caption: set text(size: 9pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 4pt)
    show table: set text(size: 9pt)
    show footnote.entry: set text(size: 8pt)
    show footnote.entry: set par(first-line-indent: 0pt)
    if units.len() > 0 or contacts.len() > 0 or authors.any(a => a.at("equal_contribution", default: false)) {
      set text(size: 8pt)
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
      set par.line(numbering: none)
      v(12pt)
      for (i, unit) in units.enumerate() {
        let email-list = authors.filter(a => unit in membership(a) and a.at("email", default: "") != "").map(a => a.email).dedup()
        grid(columns: (14pt, 1fr), super(str(i + 1)), [#unit#if email-list.len() > 0 [; #email-list.join("; ")]])
      }
      for a in contacts {
        grid(columns: (14pt, 1fr), text("*"), [Correspondence: #a.email])
      }
      if authors.any(a => a.at("equal_contribution", default: false)) {
        grid(columns: (14pt, 1fr), text("†"), [These authors contributed equally to this work.])
      }
    }
    if "abstract" in slots {
      v(11pt)
      block(above: 3pt, below: 6pt, text(weight: "bold")[Abstract])
      set par(first-line-indent: 0pt)
      slots.abstract
    }
    if meta.keywords_list.len() > 0 {
      block[
        #set par(first-line-indent: 0pt)
        *Keywords:* #meta.keywords_list.join("; ")
      ]
    }
    line(length: 100%, stroke: 0.35pt)
    set heading(numbering: "1.1.")
    slots.body
    let writing = slots.at("body", default: none) not in (none, [], [ ]) or slots.at("abstract", default: none) not in (none, [], [ ])
    let research = lower(shown) not in ("book review", "editorial", "obituary", "correction", "retraction", "expression of concern")
    let statement(label, val, required: false) = if val not in (none, "") or (required and writing) {
      block[
        #set par(first-line-indent: 0pt)
        #strong(label) #val
      ]
    }
    if not meta.is_blind {
      statement([Author Contributions:], value("contributions"), required: research)
      statement([Funding:], value("funding"), required: research)
      statement([Institutional Review Board Statement:], value("ethics"))
      statement([Informed Consent Statement:], value("consent"))
    }
    statement([Data Availability Statement:], value(if meta.is_blind { "anonymous_data" } else { "data" }), required: research)
    if not meta.is_blind and "acknowledgements" in slots {
      heading(numbering: none)[Acknowledgments]
      slots.acknowledgements
    }
    statement([Conflicts of Interest:], value(if meta.is_blind { "anonymous_conflicts" } else { "conflicts" }), required: true)
    if "appendix" in slots {
      counter(heading).update(0)
      set heading(numbering: (..n) => "Appendix " + numbering("A.1", ..n))
      counter(math.equation).update(0)
      set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first())#n)])
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      show figure.where(kind: image): set figure(numbering: n => [#numbering("A", counter(heading).get().first())#n])
      show figure.where(kind: table): set figure(numbering: n => [#numbering("A", counter(heading).get().first())#n])
      slots.appendix
    }
  })
  let manual = slots.at("bib_manual", default: none)
  if manual != none or slots.bib_entries.len() > 0 {
    show heading: set text(font: latin-serif, size: 12pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    show heading: set block(above: 10pt, below: 5pt)
    heading(numbering: none)[References]
    render-bib(manual, size: 9pt, leading: 4pt, entry-spacing: 4pt, hanging-indent: 13pt)
    if slots.bib_entries.len() > 0 {
      set text(size: 9pt)
      oni-bib-default(entries: slots.bib_entries, mode: "hanging", hanging-indent: 13pt, leading: 4pt, entry-spacing: 4pt)
    }
  }
}
