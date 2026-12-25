#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(key, fallback: "") = meta.at(key, default: fallback)
  let content(key) = slots.at(key, default: none)
  let filled(x) = x not in (none, "", [], [ ])
  let identifiable = not meta.is_blind
  let student = if identifiable and meta.authors.len() > 0 {meta.authors.first().name} else {""}
  let doctorate = value("degree", fallback: "phd") == "phd"
  let department = value("department", fallback: if doctorate {""} else {"Department of Energy Science and Engineering"})
  let award = if doctorate {"Doctor of Philosophy"} else {"Master of Technology"}
  let interval = if value("spacing", fallback: "18") == "24" {24pt} else {18pt}
  let final = value("stage", fallback: "final") == "final"
  let doclang = if meta.lang in ("hi", "hi-IN") {"hi"} else {"en"}
  let local(english, hindi) = if doclang == "hi" {hindi} else {english}
  set document(title: if filled(meta.title) {meta.title} else {[Thesis]}, author: if filled(student) {(student,)} else {()})
  set text(font: latin-serif, size: 12pt, lang: doclang, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: interval - 12pt, spacing: interval - 12pt, first-line-indent: 12mm, justify: true)
  set page(paper: "a4", margin: if doctorate {(inside: 32mm, outside: 25mm, top: 25mm, bottom: 25mm)} else {(left: 32mm, right: 25mm, top: 25mm, bottom: 25mm)}, numbering: none, footer: none, footer-descent: 10mm)
  let centered(body, size: 14pt, bold: true) = align(center, text(size: size, weight: if bold {"bold"} else {"regular"}, body))
  let logo() = {
    if identifiable and value("emblem", fallback: "yes") == "yes" and filled(content("emblem")) {
      show figure: f => f.body
      align(center, block(width: 35mm, content("emblem")))
    }
  }
  if final {
    set par(first-line-indent: 0pt, spacing: 10pt, justify: false)
    v(18mm)
    centered(upper(meta.title), size: 18pt)
    if not doctorate {centered(upper(award))}
    v(1fr)
    if filled(student) {centered(upper(student),size: 16pt)}
    v(1fr)
    logo()
    if filled(department) {centered(upper(department))}
    centered([INDIAN INSTITUTE OF TECHNOLOGY DELHI])
    if filled(value("month_year")) {centered(upper(value("month_year")))}
    v(12mm)
    pagebreak()
  }
  if doctorate and identifiable {
    v(1fr)
    centered([©#upper(student)], size: 12pt)
    centered([ALL RIGHTS RESERVED], size: 12pt)
    v(1fr)
    pagebreak()
  }
  {
    set par(first-line-indent: 0pt, spacing: 10pt, justify: false)
    v(18mm)
    centered(upper(meta.title), size: 18pt)
    v(22mm)
    centered([by])
    if filled(student) {centered(upper(student))}
    if filled(department) {centered(department)}
    centered([Submitted])
    centered([in fulfillment of the requirements of the degree of #award to the], size: 12pt)
    v(6mm)
    logo()
    v(8mm)
    centered([Indian Institute of Technology (IIT) Delhi])
    if filled(value("month_year")) {centered(value("month_year"))}
  }
  if doctorate and identifiable and (filled(content("examiners")) or filled(content("src-members"))) {
    pagebreak()
    set par(first-line-indent: 0pt)
    if filled(content("examiners")) {centered([External Examiners], size: 16pt); v(12pt); content("examiners")}
    if filled(content("src-members")) {parbreak(); v(12pt); centered([Student Research Committee],size:16pt); v(12pt);content("src-members")}
  }
  if doctorate and identifiable and filled(content("dedication")) {
    pagebreak()
    v(1fr)
    align(center, content("dedication"))
    v(1fr)
  }
  pagebreak()
  counter(page).update(if doctorate {1} else {2})
  set page(numbering: "i", number-align: center + bottom, footer: auto)
  set heading(numbering: none)
  show heading: set text(size: 14pt, weight: "bold", top-edge: 12pt)
  show heading: set par(first-line-indent: 0pt, justify: false, leading: interval - 14pt, spacing: interval - 14pt)
  show heading: set block(above: interval - 12pt, below: interval - 12pt, sticky: true)
  show heading.where(level:1): set align(center)
  let front(title, body, outlined: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: outlined, title)
    set par(first-line-indent: 0pt)
    body
  }
  if identifiable {
    front(if doctorate {[DECLARATION]} else {[Undertaking by the Student]}, {
      if filled(content("declaration")) {content("declaration")}
      else if doctorate {
        [I hereby declare that:]
        enum(
          [The work in this thesis is my own original research as an IIT Delhi student.],
          [To the best of my knowledge, neither the entire thesis nor any part has been submitted toward another degree or diploma.],
          [I have followed the Institute’s thesis preparation guidelines.],
          [I have observed the Institute’s Honor Code, including its requirements concerning plagiarism, research data integrity and authorized collaboration.],
          [I accept responsibility for the data, permissions, ethics approvals and documentation required for this research.],
          [Sources of data, ideas and text are appropriately acknowledged and cited.],
          if value("ai", fallback: "pending") == "used" {[I have disclosed the use of AI tools, including large language models, as applicable; all analyses, interpretations and conclusions are my own.]} else if value("ai", fallback: "pending") == "none" {[I have not used AI tools, including large language models, in preparing this thesis.]} else {[AI tools disclosure: #line(length: 50mm, stroke: .5pt)]},
          [I acknowledge that a violation may result in institutional action, including withholding or revocation of the degree.],
        )
      } else {[I declare that I carried out the work presented here toward the award of Master of Technology at IIT Delhi; the report has not been submitted, wholly or in part, for a degree elsewhere.]}
      v(10mm)
      if doctorate {
        [Date: #value("signed_date")]; parbreak()
        [Place: #value("place")]; parbreak()
        v(8mm)
        [Signature of the Student: #line(length: 55mm, stroke: .5pt)]; parbreak()
        [Name of the Student: #student]; parbreak()
        [Entry Number: #value("entry_number")]
      } else {
        align(right,{[Student Name: #student]; parbreak(); [Entry number: #value("entry_number")]; parbreak(); [Contact No.: #value("contact")]; parbreak(); [Email Id.: #value("email")]})
        [Place: #value("place")]; parbreak(); [Date: #value("signed_date")]
      }
    })
    front([Certificate of the Supervisor(s)], {
      if filled(content("certificate")) {content("certificate")}
      else {[This is to certify that the thesis entitled #emph(meta.title), submitted by #student toward the degree of #award at the Indian Institute of Technology Delhi, records work carried out under my guidance and supervision.]}
      v(25mm)
      align(right,{line(length: 60mm, stroke: .5pt);parbreak();[Signature of the supervisor(s)];parbreak();value("supervisor");parbreak();department;parbreak();[Indian Institute of Technology Delhi]})
      v(8mm)
      [Place: #value("place")];parbreak();[Date: #value("signed_date")]
    })
    if filled(content("acknowledgements")) {front([Acknowledgements], {content("acknowledgements"); v(8mm);align(right,[#student #linebreak() #value("signed_date")])})}
  }
  if filled(content("abstract")) {
    front([Abstract], {
      set text(lang: "en")
      content("abstract")
      if filled(meta.keywords) {parbreak();[Keywords: #meta.keywords]}
    })
  }
  if doctorate and filled(content("saar")) {
    front(text(lang: "hi", [सार]), {set text(lang: "hi"); content("saar")})
  }
  context {
    if query(heading.where(outlined:true)).len() > 0 and filled(content("body")) {
      front([Table of Contents], {set par(leading: 4pt,spacing: 6pt,first-line-indent: 0pt,justify:false);outline(title:none,target:heading.where(outlined:true),depth:3,indent:1.5em)}, outlined:false)
    }
  }
  context {
    if query(figure.where(kind:image)).len() > 0 {front([List of Figures],{set par(leading:4pt,spacing:6pt,first-line-indent:0pt);outline(title:none,target:figure.where(kind:image))})}
    if query(figure.where(kind:table)).len() > 0 {front([List of Tables],{set par(leading:4pt,spacing:6pt,first-line-indent:0pt);outline(title:none,target:figure.where(kind:table))})}
  }
  if filled(content("symbols")) {front(if doctorate {[List of Symbols]} else {[Nomenclature]},content("symbols"))}
  if filled(content("abbreviations")) {front(if doctorate {[List of Acronyms and Abbreviations]} else {[Abbreviations]},content("abbreviations"))}
  if filled(content("body")) or filled(content("bibliography")) or filled(content("appendix")) {
    pagebreak(weak: true)
    counter(page).update(1)
  }
  set page(numbering:"1",number-align:center+bottom,footer:auto)
  set figure(numbering:n=>[#counter(heading).get().first().#n], gap:7pt)
  show figure.where(kind: table): set figure.caption(position:top)
  show figure.where(kind: image): set figure.caption(position:bottom)
  show figure.caption: set text(size:12pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table: set text(size:11pt)
  show table: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let chapter(h) = {
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    h
  }
  if filled(content("body")) {
    counter(heading).update(0)
    set heading(numbering:(..nums)=>if nums.pos().len()==1 {[#local("Chapter","अध्याय") #nums.pos().first():]} else {numbering("1.1.1",..nums.pos())})
    show heading.where(level:1): h=>chapter(h)
    content("body")
  }
  if filled(content("bibliography")) {front(local([References],[संदर्भ]), {set par(first-line-indent:0pt,leading:interval - 12pt,spacing:interval - 12pt);render-bib(content("bibliography"))})}
  if filled(content("appendix")) {
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..nums)=>if nums.pos().len()==1 {[#local("Appendix","परिशिष्ट") #numbering("A",nums.pos().first()):]} else {numbering("A.1.1",..nums.pos())},supplement:local([Appendix],[परिशिष्ट]))
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1): h=>chapter(h)
    content("appendix")
  }
  if doctorate and identifiable and filled(content("publications")) {front([List of Publications],content("publications"))}
  if doctorate and identifiable and filled(content("biography")) {front([Brief Bio-data],content("biography"))}
}
