#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let affiliations(a)=a.at("affiliation_list",default:()).map(u=>{let key=u.at("name",default:"");let v=raw.find(x=>x.at("name",default:"")==key and x.at("name_en",default:"") not in ("",none));if v!=none{v.name_en}else{key}}).filter(v=>v not in ("",none)).dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let n(u) = str(units.position(x => x == u) + 1)
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let m(key, default: "") = meta.at(key, default: default)
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let author-notes = m("equal_contributors").split(";")
  let statement(k, heading) = {
    if k in slots { block(above: 7pt)[#strong(heading) #slots.at(k)] }
  }
  let contact-line = {
    for a in contacts {
      let mail = a.at("email", default: "")
      if mail != "" { block(below: 4pt)[#super("*")Corresponding author. Email: #link("mailto:" + mail, mail)] }
    }
  }
  let supplement-only = m("supplement_only", default: false)
  let main-only = m("main_only", default: false)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (left: 40.3pt, right: 99.35pt, top: 49.7pt, bottom: 40.3pt),
    footer-descent: 70%, footer: context {
      set text(font: latin-serif, size: 9pt)
      [#emph[Science Advances] #h(1em) Manuscript Template #h(1fr) Page #counter(page).get().first() of #counter(page).final().first()]
    })
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 1.8pt, spacing: 9pt)
  set par.line(numbering: i => text(size: 9pt, str(i)), number-margin: left, number-clearance: 7pt)
  set heading(numbering: none)
  show heading: set block(sticky: true, above: 10pt, below: 4pt)
  show heading.where(level: 1): h => block(sticky: true, strong(upper(h.body)))
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): item => emph(item.body + [.]) + h(0.35em)
  set math.equation(numbering: "(1)", number-align: right)
  show footnote: f => [ (#f.body)]
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  show figure: set par.line(numbering: none)
    show link: item => if supplement-only and repr(item.dest).starts-with("<oni-ref-") { item.body } else { item }
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  set figure.caption(separator: [. ])
  show figure.caption: set align(left)
  show figure.caption: cap => {
    let lab = if cap.numbering == none { [] } else { [#cap.supplement #cap.counter.display(cap.numbering)#cap.separator] }
    if cap.body.has("text") and "." in cap.body.text {
      let parts = cap.body.text.split(".")
      [#strong(lab + parts.first() + ".")#parts.slice(1).join(".")]
    } else { strong(lab) + cap.body }
  }
  show table: set text(size: 10.5pt)
  set table(inset: (x: 2pt, y: 3pt))
  show figure.where(kind: image): f => {
    show regex("\\([a-z]\\)"): token => strong(upper(token.text))
    block(f)
  }
  show regex("[!-~]{52,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  if not supplement-only {
    block(below: 9pt, smallcaps(strong[Front Matter]))
    block(below: 2pt, strong[Title])
    block(sticky: true, below: 6pt, strong(meta.title))
    if m("short_title") != "" { block(below: 8pt, m("short_title")) }
    if authors.len() > 0 {
      block(below: 3pt, strong[Authors])
      block(below: 8pt, authors.map(a => {
        let mark = affiliations(a).map(n).join(",")
        if a in contacts { mark += "*" }
        if a.name in author-notes { mark += "†" }
        [#a.name#if mark != "" { super(mark) }]
      }).join(", "))
      if units.len() > 0 {
        block(below: 2pt, strong[Affiliations])
        for u in units { block(below: 3pt)[#super(n(u))#u#if not u.ends-with(".") [.]] }
      }
      contact-line
      if m("equal_contributors") != "" { block[#super[†]These authors contributed equally to this work.] }
      slots.at("author-notes", default: [])
    }
    if "abstract" in slots {
      block(sticky: true, above: 10pt, below: 4pt, strong[Abstract])
      slots.abstract
    }
    for (k, tag) in (("introduction", "Introduction"), ("results", "Results"), ("discussion", "Discussion"), ("methods", "Materials and Methods")) {
      if k in slots {
        let intro-content=slots.at(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if intro-titled{for it in intro-nodes{
      if it.func()==heading and it.depth==1{{set heading(outlined:false);it}}else{it}
    }}else{heading(level: 1, outlined: false, tag);intro-content}
      }
      if k == "results" { slots.body }
    }
    if slots.bibliography not in (none,[]){
      heading(level: 1, outlined: false)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 1.8pt, entry-spacing: 6pt)
    }
    if not meta.is_blind {
      slots.at("acknowledgements", default: [])
      statement("funding", "Funding:")
      statement("author-contributions", "Author contributions:")
      statement("competing-interests", "Competing interests:")
    }
    statement(if meta.is_blind{"data-availability-blind"}else{"data-availability"}, "Data, code, and materials availability:")
    if "supplement-list" in slots {
      heading(level: 1, outlined: false)[Supplementary Materials]
      slots.at("supplement-list")
    }
  }
  if supplement-only or (not main-only and ("appendix" in slots or "supplementary-text" in slots)) {
    if not supplement-only { pagebreak(weak: true) }
    set page(margin: (x: 72pt, top: 72pt, bottom: 72pt), footer-descent: 70%,
      footer: context align(right, counter(page).display("1")))
    set par.line(numbering: none)
    show link: item => if supplement-only and repr(item.dest).starts-with("<oni-ref-") { item.body } else { item }
    if supplement-only { counter(page).update(1) }
    v(94pt)
    align(center, {
      block(below: 13pt, text(size: 18pt)[Supplementary Materials for])
      block(below: 13pt, text(size: 14pt, weight: "bold", meta.title))
      if authors.len() == 1 { block(authors.first().name) }
      if authors.len() == 2 { block(authors.map(a => a.name).join(" and ")) }
      if authors.len() > 2 { block[#authors.first().name #emph[et al.]] }
      contact-line
    })
    if "supplement-list" in slots {
      block(above: 17pt, strong[This PDF file includes:])
      slots.at("supplement-list")
    }
    if "supplement-files" in slots {
      block(above: 13pt, strong[Other Supplementary Materials for this manuscript include the following:])
      slots.at("supplement-files")
    }
    pagebreak(weak: true)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    if "supplementary-text" in slots {
      heading(level: 2, outlined: false)[Supplementary Text]
      slots.at("supplementary-text")
    }
    slots.at("appendix", default: [])
  }
}
