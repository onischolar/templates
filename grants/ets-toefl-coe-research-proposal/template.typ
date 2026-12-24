#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k, fallback: "") = {let v=meta.at(k,default:fallback);if v==none {fallback}else{v}}
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in ([], none)
  let blind = m("is_blind", fallback: false)
  let people = if blind { () } else { m("authors", fallback: ()) }
  let title = m("title")
  let pi = people.first(default: none)
  let units(a) = a.at("affiliation_list", default: ()).map(u => { let en = u.at("name_en", default: ""); if en not in ("",none) {en} else {u.at("name", default: "")} }).filter(x => x not in ("",none)).dedup()
  set document(title: title, author: people.map(a => a.name))
  set text(font: latin-serif, lang: "en", size: 12pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "us-letter", margin: 1in, numbering: none, header-ascent: 0.5in, footer: none, header: context align(right, counter(page).display("1")))
  set par(justify: false, leading: 15.6pt, spacing: 15.6pt, first-line-indent: (amount: 0.5in, all: true))
  set heading(numbering: none)
  show ref: it => {
   if it.element != none and it.element.func() == heading and it.element.numbering == none { link(it.target, it.element.body) }
   else { it }
 }
 show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)): set par(first-line-indent: 0pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)): set block(sticky: true, above: 15.6pt, below: 15.6pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set block(inset: (left: 0.5in))
  show heading.where(level:4):hd=>[#strong[#hd.body.]#h(.3em)]
  show heading.where(level:5):hd=>[#strong(emph[#hd.body.])#h(.3em)]
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): f => context {
    let gap = text.size + par.leading
    if f.placement == none {set block(above: gap, below: gap);f} else {set place(clearance: calc.max(gap.to-absolute(),place.clearance.to-absolute())); f}
  }
  show figure.caption: c => context {
    if c.kind in (table,image) { block(width: 100%, above:15.6pt, below:15.6pt, sticky: c.kind == table, align(left, { set par(first-line-indent: 0pt); strong[#c.supplement #c.counter.display(c.numbering)]; linebreak(); emph(c.body) })) } else {c}
  }
  let topic = {
    let value = m("research_topic")
    if value != "" {block(width:100%, sticky:true, above:15.6pt, below:15.6pt, strong[Research Topic:]); {set par(first-line-indent:0pt); value}}
  }
  let cover-line(x) = block(width:100%, above:15.6pt, below:15.6pt, align(center,x))
  if not blind {
    {
      set par(first-line-indent:0pt)
      v(27.6pt); cover-line(strong(title)); v(27.6pt)
      if pi != none {
        cover-line([Principal Investigator (PI): #pi.name]); for u in units(pi) {cover-line(u)}
        for x in (m("pi_address"),pi.at("email",default:""),m("pi_phone")) {if x not in ("",none) {cover-line(x)}}
      }
      if people.len() > 1 { v(27.6pt); for a in people.slice(1) { let vals = ((a.name,) + units(a) + (a.at("email",default:""),)).filter(x=>x not in ("",none)); cover-line([Co-PI: #vals.join(", ")]) } }
      let rep = m("representative")
      if rep != "" {v(27.6pt); cover-line([Institutional Contract Representative: #rep]); for x in (m("representative_address"),m("representative_email"),m("representative_phone")) {if x != "" {cover-line(x)}}}
      if m("submitted_date") != "" {v(27.6pt); cover-line([Date of submission: #m("submitted_date")])}
      topic
    }
    pagebreak(weak:true)
  }
  if has("abstract") {
    {set par(first-line-indent:0pt); heading(text(weight:"regular",[Abstract])); cover-line(strong(title)); s("abstract"); topic}
    pagebreak(weak:true)
  }
  let sec(h,k) = if has(k) {heading(h); oni-run-in-headings(s(k))}
  sec([Rationale],"rationale"); sec([Literature Review],"literature"); sec([Research Questions],"questions"); sec([Methodology],"body"); sec([Implications],"implications"); sec([Limitations],"limitations")
  if has("bibliography") and (slots.at("bibliography", default: none) not in (none, [], [ ])) {pagebreak(weak:true); heading[References]; render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)}
  let budget-data = m("budget_rows").split("\n").map(str.trim).filter(x=>x!="").map(x=>x.split("|").map(str.trim))
  if has("budget") or budget-data.len()>0 or has("budget-explanation") {
    pagebreak(weak:true)
    {
      set table(fill:(x,y)=>if y==0 {black} else if calc.rem(y,2)==1 {rgb("#eeeeee")} else {white},stroke:.5pt+black,inset:4.5pt,align:(x,y)=>if y==0 {center+top} else {left+top})
      show table.cell.where(y:0): set text(fill:white,weight:"bold")
      show table.cell: set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      if has("budget") or budget-data.len()>0 {
        heading[Budget]
        if budget-data.len()>0 {
          let labels=([Items],[Year 1\ Hours],[Year 1\ Cost],[Year 2\ Hours],[Year 2\ Cost],[Total\ Hours],[Total\ Cost])
          table(columns:(174pt,1fr,1fr,1fr,1fr,1fr,1fr),
            table.header(..labels),
            ..budget-data.map(row=>range(7).map(i=>row.at(i,default:""))).flatten())
        }
        if has("budget") {s("budget")}
      }
    }
    if has("budget-explanation") {
      if has("budget") or budget-data.len()>0 {pagebreak(weak:true)}
      heading(level:2)[Explanation of Budget Line Items]
      oni-run-in-headings(s("budget-explanation"))
    }
  }
  if has("schedule") {
    pagebreak(weak:true)
    {
      set table(fill:(x,y)=>if y==0 {black} else {white},stroke:.5pt+black,inset:4.5pt,align:(x,y)=>if y==0 {center+top} else {left+top})
      show table.cell.where(y: 0): set text(fill:white,weight:"bold")
      show table.cell: set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      sec([Schedule],"schedule")
    }
  }
  if has("data-management") or has("dissemination") {pagebreak(weak:true)}
  sec([Proposed Data Management Plan],"data-management"); sec([Proposed Dissemination Plan],"dissemination")
}
