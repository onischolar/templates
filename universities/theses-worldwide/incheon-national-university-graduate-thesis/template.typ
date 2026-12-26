#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = {
    let v = meta.at(k, default: d)
    if v in (none, "") { d } else { v }
  }
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [], [ ])
  let en = g("body_language", d: "ko") == "en"
  let phd = g("degree_type", d: "masters") == "doctorate"
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.first(default: "")
  let name = if named { g(if en { "author_en" } else { "author_ko" }, d: author) } else { "" }
  let adviser = if named { g(if en { "advisor_en" } else { "advisor" }, d: g("advisor")) } else { "" }
  let committee = if named { g("committee").split("\n").filter(x => x != "") } else { () }
  let dept = g(if en { "department_en" } else { "department" })
  let school = if en { [Graduate School, Incheon National University] } else { [인천대학교 대학원] }
  let degree = if phd { "박사" } else { "석사" }
  let degree-en = if phd { "Doctoral Dissertation" } else { "Master’s Thesis" }
  let date = g("graduation")
  let submission = g("submission_date", d: g("approval_date", d: date))
  let approval = g("approval_date", d: submission)
  let fs = 11pt
  let lead = fs * if g("line_spacing", d: "180") == "200" { 1 } else { .8 }
  let next() = pagebreak(weak: true)
  let c(t, size: 16pt, bold: false) = block(width: 100%, above: 0pt, below: 0pt, {
    set text(size: size, weight: if bold { "bold" } else { "regular" }, top-edge: 1em, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    align(center,t)
  })
  let title() = {
    c(meta.title, size: 22pt)
    if g("subtitle") != "" { v(4mm); c([- #g("subtitle") -]) }
  }
  let cover() = {
    c(if en { degree-en } else { [#degree 학위논문] }, size: 14pt)
    v(28mm)
    title()
    v(1fr)
    if date != "" { c(date, size: 14pt); v(14mm) }
    c(school)
    if dept != "" { v(10mm); c(dept) }
    if name != "" { v(12mm); c(name) }
    v(9mm)
  }
  set document(title: meta.title, author: names)
  set page(width: 190mm, height: 260mm, margin: (top: 25mm, bottom: 20mm, x: 30mm), numbering: none, header: none, footer: none)
  set text(font: if en { ("Times New Roman",) + latin-serif } else { ("신명조",) + latin-serif }, lang: if en { "en" } else { "ko" }, region: if en { "US" } else { "KR" }, size: fs, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1.5em, all: not en), leading: lead, spacing: lead, justify: true)
  cover()
  pagebreak()
  // Required flyleaf between the outer and identical inner covers.
  box(width: 1pt,height: 1pt)
  pagebreak()
  cover()
  next()
  c(if en { [This is a #lower(degree-en) in #g("degree_field")] } else { [본 논문은 #g("degree_field") #degree 학위논문임] }, size: 14pt)
  v(17mm)
  title()
  v(12mm)
  if adviser != "" { c(if en { [Supervisor: #adviser] } else { [지도교수 #adviser] }, size: 14pt); v(7mm) }
  c(if en { [Presented in partial fulfillment of the requirements for the #lower(degree-en)] } else { [이 논문을 #g("degree_field") #degree 학위논문으로 제출함] })
  v(1fr)
  if submission != "" { c(submission,size: 14pt);v(8mm) }
  c(school)
  if dept != "" { v(8mm);c(dept) }
  if name != "" { v(8mm);c(name) }
  v(6mm)
  next()
  v(30mm)
  c(if en { [The #lower(degree-en) of #name in #g("degree_field") is approved.] } else { [이 논문을 #name 의 #g("degree_field") #degree 학위논문으로 인준함] })
  v(13mm)
  c(approval,size: 14pt)
  v(12mm)
  block(width: 100%, {
    set text(size: 14pt)
    set par(first-line-indent: 0pt,leading: 3pt,spacing: 3pt,justify: false)
    for i in range(if phd { 5 } else { 3 }) {
      grid(columns: (if en { 36mm } else { 25mm },1fr,if en { 24mm } else { 14mm }), column-gutter: 3mm, align: left+horizon,
        if en { if i==0 {[Chair]} else {[Member]} } else { if i==0 {[심사위원장]} else {[심사위원]} },
        box(width: 100%, inset: (top: 6pt,bottom: 6pt), stroke: (bottom: .5pt), committee.at(i,default: [])),
        if en {[(Signature)]} else {[(서명)]})
      v(8mm)
    }
  })
  next()
  set page(numbering: "i", footer: context align(center,counter(page).display("i")))
  counter(page).update(1)
  set heading(numbering: none)
  show heading: set text(size: 16pt,weight: "bold")
  show heading: set par(first-line-indent: 0pt,justify: false)
  show heading: set block(above: fs+lead,below: lead,sticky: true)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 4): set text(size: 11pt)
  show heading.where(level: 5): set text(size: 11pt)
  show heading.where(level: 6): set text(size: 11pt)
  let h(t, listed: true) = {
    show heading: it => block(width: 100%, align(center,it))
    heading(numbering: none,level: 1,outlined: listed,t)
  }
  let summary(lang, key) = if has(key) {
    h(if lang { [Abstract] } else { [국문초록] })
    let tt=if lang==en { meta.title } else { g(if lang { "title_en" } else { "title_ko" }) }
    if lang and tt != "" { c(tt,size: 14pt);v(6pt) }
    if lang { set text(font: ("Times New Roman",)+latin-serif,lang:"en");s(key) } else { oni-passage("ko",s(key)) }
    let keywords=if lang==en { meta.keywords } else { g(if lang { "keywords_en" } else { "keywords_ko" }) }
    if keywords != "" { v(8pt);if lang {[Keyword: #keywords]} else {oni-passage("ko",[주제어: #keywords])} }
    next()
  }
  summary(en,if en { "abstract-en" } else { "abstract" })
  h(if en { [Table of Contents] } else { [목 차] })
  outline(title:none,indent: 1em)
  context {
    let t=figure.where(kind:table)
    let f=figure.where(kind:image)
    if query(t).len()>0 { next();h(if en {[List of Tables]} else {[표 목 차]});outline(title:none,target:t) }
    if query(f).len()>0 { next();h(if en {[List of Figures]} else {[그 림 목 차]});outline(title:none,target:f) }
  }
  next()
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  set table(align:left+top)
  show table.cell: set text(size:10pt)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:7pt)
  show figure.where(kind:table): set figure(supplement:[Table])
  show figure.where(kind:image): set figure(supplement:[Figure])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: set text(size:11pt)
  show figure.where(kind:table): it=>{next();it;next()}
  show figure.where(kind:image): it=>{next();it;next()}
  set math.equation(numbering:n=>[(#counter(heading).get().first()-#n)],supplement:if en{[Equation]}else{[식]})
  show footnote.entry: set text(size:9pt)
  let hn(..ns)={let a=ns.pos();if a.len()==1 {if en{[Chapter #a.first()]}else{[제 #a.first() 장]}}else{numbering("1.1.",..a)}}
  {
    set heading(numbering:hn,supplement:if en{[Chapter]}else{[장]})
    show heading.where(level:1): it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,align(center,it))
    }
    slots.body
  }
  if has("bibliography") {next();h(if en{[References]}else{[참 고 문 헌]});render-bib(slots.bibliography,hanging-indent:1em)}
  if has("appendix") {
    next();h(if en{[Appendix]}else{[부 록]})
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:if en{[Appendix]}else{[부록]})
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first())-#n)])
    show heading.where(level:1): it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  if has(if en{"abstract"}else{"abstract-en"}) {next();summary(not en,if en{"abstract"}else{"abstract-en"})}
  if named and has("acknowledgements") {next();h(if en{[Acknowledgements]}else{[감사의 글]});s("acknowledgements")}
  pagebreak(weak:true)
  set page(numbering:none,footer:none)
  box(width:1pt,height:1pt)
}
