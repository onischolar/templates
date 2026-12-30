#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let two-column = true

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults

  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let names = authors.map(a => a.name)
  let split-aff(a) = a.affiliation_list.map(u=>u.name).filter(x=>x!="")
  let affs = authors.map(split-aff).flatten().dedup()
  let author-notes = authors.filter(a => a.at("note", default: "") != "")
  let cors = authors.filter(a => a.at("corresponding", default: false))
  let rw = if two-column { 173.8mm } else { 164.6mm }
  let left-margin = if two-column { 18.1mm } else { 13.7mm }
  let codes = meta.at("classification_codes", default: (:))
  for k in ("MSC","JEL","PACS") {
    let v=meta.at("classification_"+lower(k),default:"")
    if v!="" {codes.insert(k,v)}
  }
  let panel-present = "abstract" in slots or meta.keywords_list.len() > 0 or codes.len() > 0
  let mode = meta.at("document_part",default:"main")
  let secs = ("graphical-abstract","highlights","cover-letter","supplementary").filter(s=>s in slots)
  let ids = authors.filter(a => a.at("orcid", default: "") != "")
  let mail = authors.filter(a => a.at("email", default: "") != "")
  let web = authors.filter(a => a.at("url", default: "") != "")
  let short(s, max) = {
    let cc = s.clusters()
    if cc.len() > max { cc.slice(0, max - 1).join("") + "…" } else { s }
  }
  let run-author = if named and authors.len() > 0 { short((if meta.at("short_authors",default:"") not in (none,""){meta.short_authors}else{authors.first().name + if authors.len() > 1 { " et al." } else { "" }}), 65) } else { "" }
  let run-title = short((if meta.at("running_head",default:"") not in (none,""){meta.running_head}else{meta.title}), 90)
  set columns(gutter: 18pt)
  set document(title: meta.title, author: names)
  set page(width: if two-column {210mm} else {192mm}, height: if two-column {280mm} else {262mm},
    margin: (left: left-margin, right: left-margin, top: if two-column {19.5mm} else {19mm}, bottom: if two-column {18.2mm} else {19mm}),
    header-ascent: 22%, footer-descent: 20%, columns: 1,

    header: context {
      let main = query(<cas-manuscript-start>)
      if main.len() > 0 and here().page() > main.first().location().page() {
        align(center, text(font: latin-sans, size: 9pt, run-title))
      }
    },
    footer: context {
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
      line(length: 100%, stroke: 0.2pt)
      grid(columns: (1fr, auto), gutter: 8pt, [
        #if run-author != "" { text(font: latin-sans, size: 9pt, run-author + ": ") }#emph[Preprint submitted to Elsevier]
      ], [Page #counter(page).display() of #counter(page).final().first()])
    })
  set text(font: latin-serif.slice(4), lang: meta.lang_code, size: 10pt, top-edge: 0.8em, bottom-edge: 0pt)
  let lead = if meta.at("review_spacing", default: false) { 12pt } else { 4pt }
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: (amount:15pt, all:true))
  set heading(numbering: "1.1.")
  show heading: set block(above: 12pt, below: 5pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(size: 12pt, weight: "bold")
  show heading.where(level: 1): set block(above: 15pt, below: 4pt)
  show heading.where(level: 2): set text(size: 11pt, weight: "bold")
  show heading.where(level: 2): set block(above: 10pt, below: 0.1pt)
  show heading.where(level: 3): set text(size: 10.5pt, style: "italic", weight: "bold")
  show heading.where(level: 3): set block(above: 10pt, below: 0.1pt)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set align(left)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  show figure.caption: set text(font: latin-sans, size: 9pt)
  show figure.caption: it => context {
    let mark = if it.numbering == none { [] } else { [#it.supplement #it.counter.display(it.numbering)] }
    if it.kind == table {
      block(width:100%,sticky:true,align(left,[#if mark != [] { [#strong(mark)#linebreak()] }#it.body]))
    } else {
      let content = if mark == [] { it.body } else { [#strong[#mark:] #it.body] }
      layout(size => align(if measure(content).width <= size.width { center } else { left }, content))
    }
  }
  show figure.caption: set par(first-line-indent: 0pt, leading: 2.5pt)
  show table: set par(first-line-indent: 0pt)
  set table(inset: (x:0.45em, y:0.3em))
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2.5pt)
  set footnote.entry(separator: line(length: 40%, stroke: 0.3pt), clearance: 12pt, gap: 3pt)
  let section(t,c) = { heading(t, numbering: none, outlined: false); c }
  let output-section(key) = {
    let labels = ("graphical-abstract":"Graphical abstract",highlights:"Highlights","cover-letter":"Cover letter",supplementary:"Supplementary material")
    heading(numbering:none,labels.at(key))
    if meta.title!=""{strong(meta.title);parbreak()}
    if named and names.len()>0 { names.join(", ");parbreak() }
    if key in slots{slots.at(key)}
  }
  if mode in ("graphical-abstract","highlights","cover-letter","supplementary") {
    set page(columns:1,header:none,footer:none)
    set par(first-line-indent:0pt,justify:false)
    if named or mode!="cover-letter"{output-section(mode)}
    if mode=="supplementary" and slots.at("bibliography",default:none) not in (none,[],[ ]){section([References],render-bib(slots.bibliography,size:9pt,leading:3.5pt))}
    return
  }
  let title-notes = ("title-note", "title-note-2").filter(k => named and k in slots)
  let front-notes() = {
    if named {
      for (i,k) in title-notes.enumerate() { footnote(numbering: _ => "", [#super("⋆" * (i + 1)) #slots.at(k)]) }
      for (i,a) in cors.enumerate() { footnote(numbering: _ => "", [#super("*" * (i + 1)) Corresponding author]) }
      for (i,a) in author-notes.enumerate() { footnote(numbering: _ => "", [#super(str(i + 1)) #a.note]) }
      if mail.len() > 0 { footnote(numbering: _ => "", mail.map(a=>[#link("mailto:" + a.email, a.email) (#a.name)]).join([; ])) }
      if web.len() > 0 { footnote(numbering: _ => "", web.map(a=>[#link(a.url) (#a.name)]).join([; ])) }
      if ids.len() > 0 { footnote(numbering: _ => "", [*ORCID(s):* #ids.map(a=>[#link("https://orcid.org/" + a.orcid, a.orcid) (#a.name)]).join([; ])]) }
      if "author-note" in slots { footnote(numbering:_=>"", slots.at("author-note")) }
      for a in authors{if a.at("present_address",default:"") not in (none,""){footnote(numbering:_=>"",[#a.name — Present address: #a.present_address])}}
      if "present-address" in slots{footnote(numbering:_=>"",slots.at("present-address"))}
    }
  }
  let front = {
    set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 3pt)
    let marks = title-notes.enumerate().map(((i,k)) => "⋆" * (i + 1)).join(",")
    block(sticky: true, text(size: 17.28pt)[#meta.title#if marks != "" { super(marks) }])
    if named and authors.len() > 0 {
      v(9pt)
      let line-items = authors.map(a => {
        let tags = split-aff(a).map(s => numbering("a", affs.position(t => t == s) + 1)).join(",")
        let n = cors.position(b => b == a)
        let fn = author-notes.position(b => b == a)
        let marks = (tags, if n == none { "" } else { "*" * (n+1) }, if fn == none { "" } else { str(fn+1) }).filter(t => t != "").join(",")
        [#a.name#if marks != "" { super(marks) }#if a.at("role", default: "") != "" { [ (#a.role)] }]
      })
      align(left, text(size: 12pt, line-items.join([, ], last: [ and ])))
      v(6pt)
      for (i,a) in affs.enumerate() { block(text(size: 8pt, style: "italic")[#super(numbering("a",i+1))#a]) }
      v(16pt)
    }
    if panel-present {
      let bar = line(length: 100%, stroke: 0.2pt)
      let panel(title, body) = {
        set text(size: 8pt)
        block(sticky: true, text(tracking: 0.12em, title))
        v(5pt)
        bar
        v(2pt)
        body
      }
      bar
      v(8pt)
      grid(columns: (25%, 65%), gutter: 10%, align: top, [
        #panel("ARTICLE INFO", {
          if meta.keywords_list.len() > 0 { emph[Keywords:]; parbreak(); for k in meta.keywords_list { block(k) } }
          for k in ("MSC", "JEL", "PACS") {
            if k in codes { block([#emph[#k:] #codes.at(k)]) }
          }
        })
      ], [
        #if "abstract" in slots {
          panel("ABSTRACT", { set par(justify: true, first-line-indent: 0pt, leading: 3.4pt); slots.abstract })
        }
      ])
      v(9pt)
      bar
      if not two-column { v(9pt) }
    }
  }
  [#metadata(none)<cas-manuscript-start>]
  block(height:0pt,above:0pt,below:0pt,front-notes())
  front
  counter(footnote).update(0)
  let article = {
    slots.body
    for (k,t) in (("funding", [Funding]),
      ("competing-interests", [Declaration of competing interest]), ("data-availability", [Data availability])) {
      let v=if not named and k=="data-availability"{slots.at("data-availability-blind",default:none)}else if named{slots.at(k,default:none)}else{none}
      if v not in (none,[],[ ]){section(t,v)}
    }
    if "appendix" in slots {
      let doc = slots.appendix
      let parts = if doc.func() == [].func() { doc.children } else { (doc,) }
      let k = 0
      counter(heading).update(0)
      set heading(numbering: "A.1.")
      for part in parts {
        if part.func() == heading and part.depth == 1 {
          k += 1
          counter(math.equation).update(0)
          counter(figure.where(kind: image)).update(0)
          counter(figure.where(kind: table)).update(0)
          part
        } else {
          let i = calc.max(1,k)
          set figure(numbering: n=>numbering("A.1",i,n))
          set math.equation(numbering: n=>[(#numbering("A.1",i,n))])
          part
        }
      }
    }
    if named and "credit" in slots { section([CRediT authorship contribution statement], slots.at("credit")) }
    let ai=if named{slots.at("ai-declaration",default:none)}else{slots.at("ai-declaration-blind",default:none)}
    if ai not in (none,[],[ ]){section([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],ai)}
    if named and "acknowledgements" in slots{section([Acknowledgments],slots.acknowledgements)}
    if slots.at("bibliography",default:none) not in (none,[],[ ]){section([References],render-bib(slots.bibliography,size:8pt,leading:3.5pt))}else if slots.at("bib_manual",default:none) not in (none,[],[ ]){section([References],slots.bib_manual)}
    if named and "biography" in slots { text(size: 8pt, slots.at("biography")) }
  }
  columns(2,gutter:18pt,article)
  for key in secs.filter(k=>named or k!="cover-letter"){
    if mode=="complete"{pagebreak(weak:true);output-section(key)}else{
      let labels=("graphical-abstract":"Graphical abstract",highlights:"Highlights","cover-letter":"Cover letter",supplementary:"Supplementary material")
      block(emph[#labels.at(key) is supplied separately.])
    }
  }
}
