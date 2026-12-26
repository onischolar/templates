#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let field(k, default: "") = meta.at(k, default: default)
  let part(k) = slots.at(k, default: none)
  let present(v) = v not in (none, "", [], [ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len() > 0 {meta.authors.first().name} else {""}
  let code = field("degree", default: "phd")
  let award = (phd:"Doctor of Philosophy", msr:"Master of Science by Research",mtech:"Master of Technology",mdes:"Master of Design",btmt:"Bachelor of Technology and Master of Technology").at(code)
  let book = field("paper",default:"a4") == "a5"
  let programme = (phd:"PhD",msr:"MSR",mtech:"M.Tech.",mdes:"M.Des.",btmt:"B.Tech.–M.Tech.").at(code)
  set document(title:if present(meta.title){meta.title}else{[Thesis]},author:if present(candidate){(candidate,)}else{()})
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:true)
  set page(paper:field("paper",default:"a4"),margin:(left:35mm,right:25mm,top:25mm,bottom:25mm),numbering:none,header:none,footer:none,header-ascent:13mm)
  {
    set par(first-line-indent:0pt,leading:5pt,spacing:8pt,justify:false)
    align(center,{
      v(if book {5mm} else {19mm})
      line(length:100%,stroke:.7pt)
      text(size:17pt,weight:"bold",meta.title)
      line(length:100%,stroke:.7pt)
      if present(field("volume")){parbreak();[Volume #field("volume")]}
      v(if book {10mm} else {24mm})
      emph([A Thesis Submitted #linebreak() In Partial Fulfillment of the Requirements #linebreak() for the Degree of #award])
      v(if book {10mm} else {25mm})
      if present(candidate){strong(candidate);parbreak()}
      if named and present(field("roll_no")){strong([Roll No.: #field("roll_no")])}
      v(if book {8mm} else {18mm})
      if named and field("emblem",default:"yes") == "yes" and present(part("emblem")) {
        show figure: f=>f.body
        block(width:if book {24mm} else {38mm},part("emblem"))
      }
      v(if book {5mm} else {12mm})
      [to the]
      if present(field("department")){parbreak();strong(field("department"))}
      parbreak()
      strong([Indian Institute of Technology Kanpur.])
      parbreak()
      field("month_year")
    })
  }
  pagebreak()
  counter(page).update(2)
  set page(header:context {align(right,counter(page).display("i"))},numbering:"i")
  set heading(numbering:none)
  show heading:set text(size:17pt,weight:"bold",top-edge:12pt)
  show heading:set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  show heading:set block(above:12pt,below:36pt,sticky:true)
  show heading.where(level:1):set text(size:24pt,weight:"regular",top-edge:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set par(leading:12pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:14pt,weight:"bold",top-edge:12pt)
  let section-start() = pagebreak(weak:true)
  let prelim(title, body, outlined:false, start:true) = {
    if start {section-start()}
    heading(numbering:none,outlined:outlined,title)
    body
  }
  if named {
    prelim([CERTIFICATE], {
      if present(part("certificate")){part("certificate")}
      else {[It is certified that the work contained in the thesis titled “#meta.title,” by “#candidate” has been carried out under my/our supervision and that this work has not been submitted elsewhere for a degree.]}
      v(20mm)
      align(right,{set par(first-line-indent:0pt,leading:4pt,spacing:4pt);line(length:60mm,stroke:.5pt);parbreak();[Signature of the Supervisor(s)];parbreak();field("supervisor");parbreak();field("department");parbreak();[I.I.T. Kanpur]})
      field("month_year")
    },start:false)
    prelim([DECLARATION],{
      if present(part("declaration")){part("declaration")}
      else {[This thesis, titled #emph(meta.title), was authored by me and presents research conducted#if field("supervisor")!=""{[ under the supervision of #field("supervisor")]}.];parbreak();[To the best of my knowledge the research and text are original, have not been submitted elsewhere for a degree, and all relevant scholarship and collaboration are properly acknowledged.]}
      v(22mm)
      align(right,{set par(first-line-indent:0pt,leading:4pt,spacing:4pt);line(length:60mm,stroke:.5pt);parbreak();[Signature];parbreak();[Name: #candidate];parbreak();[Roll No.: #field("roll_no")];parbreak();[Programme: #programme];parbreak();field("department");parbreak();[Indian Institute of Technology Kanpur];parbreak();[Kanpur 208016]})
    })
  }
  if present(part("abstract")) {
    prelim(if field("summary",default:"abstract") == "synopsis" {[SYNOPSIS]} else {[ABSTRACT]}, {
      {
        set par(first-line-indent:0pt,leading:2pt,spacing:4pt,justify:false)
        line(length:100%,stroke:.5pt)
        grid(columns:(1fr,1fr),column-gutter:10pt,row-gutter:5pt,align:left+top,[*Name of Student:* #candidate],[*Roll No.:* #if named {field("roll_no")}],[*Degree for which submitted:* #programme],[*Department:* #field("department")])
        [*Thesis Title:* #meta.title];parbreak()
        [*Thesis Supervisor(s):* #if named {field("supervisor")}];parbreak()
        [*Month and Year of Thesis Submission:* #field("month_year")]
        line(length:100%,stroke:.5pt)
      }
      v(12pt)
      part("abstract")
      if present(meta.keywords){parbreak();[Keywords: #meta.keywords]}
    })
  }
  if named and present(part("acknowledgements")){prelim([Acknowledgements],{part("acknowledgements");v(12pt);candidate})}
  if named and present(part("dedication")){section-start();v(1fr);align(center,emph(part("dedication")));v(1fr)}
  if present(part("body")) {
    prelim([Table of Contents],{set par(first-line-indent:0pt,leading:3pt,spacing:5pt,justify:false);outline(title:none,target:heading.where(outlined:true),depth:4,indent:1.5em)})
  }
  context {
    if query(figure.where(kind:image)).len()>0 {prelim([List of Figures],{set par(first-line-indent:0pt,leading:3pt,spacing:5pt);outline(title:none,target:figure.where(kind:image))},outlined:true)}
    if query(figure.where(kind:table)).len()>0 {prelim([List of Tables],{set par(first-line-indent:0pt,leading:3pt,spacing:5pt);outline(title:none,target:figure.where(kind:table))},outlined:true)}
  }
  if present(part("abbreviations")){prelim([Abbreviations],part("abbreviations"),outlined:true)}
  if present(part("symbols")){prelim([Symbols],part("symbols"),outlined:true)}
  if named and present(part("publications")){prelim([List of Publications],part("publications"),outlined:true)}
  if present(part("body")) or present(part("bibliography")) or present(part("appendix")) {
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:"1",header:context {align(right,counter(page).display("1"))})
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:8pt)
  show figure:set block(above:36pt,below:36pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt)
  set par(spacing:24pt)
  show heading.where(level:2):set block(above:36pt)
  show heading.where(level:3):set block(above:36pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:36pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1pt,spacing:1pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:1pt,spacing:1pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  show quote:set text(size:11pt)
  show quote:set par(leading:1pt,spacing:1pt)
  let chapter(h) = {
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    h
  }
  if present(part("body")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1 {[Chapter #ns.pos().first()]}else{numbering("1.1.1.1",..ns.pos())})
    show heading.where(level:1):h=>chapter(h)
    part("body")
  }
  if present(part("bibliography")) {pagebreak(weak:true);heading(outlined:true,numbering:none,[References]);{set text(size:11pt);set par(first-line-indent:0pt,leading:1pt,spacing:12pt);render-bib(part("bibliography"))}}
  if present(part("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1 {[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1.1.1",..ns.pos())},supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):h=>chapter(h)
    part("appendix")
  }
  if present(part("index")){pagebreak(weak:true);heading(outlined:true,numbering:none,[Index]);part("index")}
}
