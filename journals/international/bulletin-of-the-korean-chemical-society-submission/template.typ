#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "complete")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let aff(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en",default:"")) { u.name_en } else { u.name }).filter(has).dedup()
  let all-units = authors.map(aff).flatten().dedup()
  set document(title: if has(meta.title) { meta.title } else { none }, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 4pt, spacing: 6pt, justify: false)
  set heading(numbering: none)
  show heading: h => block(width: 100%, sticky: true, above: 14pt, below: 5pt,
    text(size: if h.depth == 1 {12pt} else {11pt}, weight: if h.depth <= 2 {"bold"} else {"regular"}, style: if h.depth >= 3 {"italic"} else {"normal"}, h.body))
  set figure(gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind:image): set figure(supplement: [Figure])
  show figure.where(kind:table): set figure(supplement: [Table])
  show figure.where(kind:table): set figure.caption(position: top)
  show figure.where(kind:image): set figure.caption(position: bottom)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption.where(position:top): set block(sticky:true)
  show figure: set block(above: 8pt, below: 8pt)
  set table(inset: (x:4pt,y:4pt), align: left+top)
  show table.cell: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 3pt,spacing:3pt)
  let part(k, title) = {
    if has(s(k)) {
      let c=s(k)
      let children=c.fields().at("children",default:(c,))
      if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {heading(numbering:none,title)}
      c
      parbreak()
    }
  }
  let bib() = {
    let manual=s("bib_manual")
    let automatic=s("bibliography")
    if has(manual) or has(automatic) {
      heading(numbering:none)[References]
      if has(automatic) {render-bib(automatic,size:11pt,leading:4pt,entry-spacing:4pt,hanging-indent:16pt)}
      else {manual}
    }
  }
  let title-page() = {
    if has(g("article_type")) {text(size:11pt,g("article_type"));parbreak()}
    if has(meta.title) {block(width:100%,below:12pt,sticky:authors.len()>0,align(left,text(size:16pt,weight:"bold",meta.title)))}
    if authors.len()>0 {
      let lines=authors.map(a=>{
        let marks=aff(a).map(u=>str(all-units.position(x=>x==u)+1)).join(",")
        [#strong(a.name)#if has(marks){super(marks)}#if a.at("corresponding",default:false){super("*")}]
      })
      align(left,lines.join([ | ]));parbreak()
      for (i,u) in all-units.enumerate() {align(left,[#super(str(i+1)) #u]);parbreak()}
      for a in authors {
        if has(a.at("orcid",default:"")) {align(left,[#a.name (ORCID: #a.orcid)]);parbreak()}
      }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{let candidates=authors.filter(a=>has(a.at("email",default:"")));if candidates.len()>0{contacts=(candidates.first(),)}}
      for a in contacts {
        [*Corresponding author:* #a.name#if has(a.at("email",default:"")){[, #a.email]}];parbreak()
      }
      if has(g("correspondence")) {g("correspondence");parbreak()}
    }
  }
  let abstract() = {
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
    if terms.len()>0 {block(above:6pt,[*Keywords:* #terms.join(", ")])}
  }
  let supplement() = {
    if has(s("appendix")){part("appendix","Appendix")}
    part("supporting-information","Supporting information")
  }
  let graphical() = {
    if has(s("graphical-abstract")) or has(g("toc_text")) {
      {
        set image(width:80mm,height:50mm,fit:"contain")
        set figure(numbering:none)
        part("graphical-abstract","Graphical abstract")
      }
      if has(g("toc_text")){g("toc_text");parbreak()}
    }
  }
  let art-kind = if mode == "tables" { table } else { image }
  set footnote.entry(separator: none) if mode in ("figures", "tables")
  show footnote.entry: e => context if mode not in ("figures", "tables") or not query(<proof-source-note>).any(m => m.value == e.note.location()) { e }
  let art-proof() = {
    {
      show figure.where(kind: image).or(figure.where(kind: table)): f => context {
        let p = oni-parts(f)
        if f.kind == art-kind {
          pdf.artifact([#metadata((n: if f.numbering == none { none } else { numbering(f.numbering, ..f.counter.at(f.location())) }, supplement: f.supplement, body: if p == none { f.body } else { p.body }, title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title }, translated: if p == none { none } else { p.translated }, note: if p == none { none } else { p.note }, footnotes: if p == none { none } else { p.footnotes }))<proof-art>])
        }
      }
      show image: it => if art-kind == image { pdf.artifact([#metadata((n: none, supplement: none, body: it, title: none, translated: none, note: none, footnotes: none))<proof-art>]) }
      show table: it => if art-kind == table { pdf.artifact([#metadata((n: none, supplement: none, body: it, title: none, translated: none, note: none, footnotes: none))<proof-art>]) }
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
      show footnote: f => context { pdf.artifact([#metadata(f.location())<proof-source-note>]) }
      pdf.artifact(for k in ("abstract", "introduction", "experimental-section", "body", "results", "discussion", "conclusion", "acknowledgements", "funding", "competing-interests", "data-availability", "tables", "figures", "figure-legends") { if has(s(k)) and (not meta.is_blind or k not in ("acknowledgements", "author-contact", "author-contributions", "competing-interests", "cover-letter", "funding", "prior-presentations")) { s(k) } })
    }
    context {
      let items = query(<proof-art>).map(m => m.value)
      if items.len() > 0 { heading(numbering: none, if art-kind == image { [Figures] } else { [Tables] }) }
      for item in items {
        let cap = if item.n != none or item.title != none { block(width: 100%, sticky: art-kind == table, above: 5pt, below: 5pt, [#if item.n != none { [#item.supplement #item.n. ] }#item.title]) }
        if art-kind == table { cap }
        if art-kind == image { align(center,item.body) } else { item.body }
        if art-kind == image { cap }
        for c in (item.translated,item.note) { if c != none { block(width: 100%, c) } }
        item.footnotes
        parbreak()
      }
      if items.len() == 0 and (art-kind == table or not has(s("figure-legends"))) { [No #if art-kind == table { [tables] } else { [figures] } are present in the main manuscript.] }
    }
    if art-kind == image { {show figure.where(kind: image).or(figure.where(kind: table), table, image): none; part("figure-legends", "Figure legends")} }
    if has(s("appendix")) { [Appendix material remains in the complete checking copy or supplementary material export, as applicable.] }
  }
  if mode == "cover" {
    if named and has(s("cover-letter")){title-page();part("cover-letter","Cover letter")}
  } else if mode == "supplement" {
    if has(meta.title){heading(numbering:none,meta.title)}
    supplement()
    bib()
  } else if mode == "figures" {
    art-proof()
  } else if mode == "tables" {
    art-proof()
  } else if mode == "graphical" {
    graphical()
  } else {
    if mode=="complete" and named and has(s("cover-letter")) {title-page();part("cover-letter","Cover letter");pagebreak(weak:true)}
    title-page()
    abstract()
    part("introduction","Introduction")
    part("experimental-section","Experimental section")
    if has(s("body")) {s("body");parbreak()}
    part("results","Results")
    part("discussion","Discussion")
    part("conclusion","Conclusion")
    if named {part("acknowledgements","Acknowledgments");part("funding","Funding")}
    part(if named{"competing-interests"}else{"anonymous-competing-interests"},"Conflict of interest")
    part("data-availability","Data availability")

    if mode=="complete" {part("tables","Tables");part("figures","Figures");part("figure-legends","Figure legends")}
    bib()
    if mode=="complete" {
      graphical()
      if has(s("appendix")) or has(s("supporting-information")) {pagebreak(weak:true);supplement()}
    }
  }
}
