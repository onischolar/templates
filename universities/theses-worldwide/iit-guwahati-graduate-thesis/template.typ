#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k,default:"") = meta.at(k,default:default)
  let slot(k) = slots.at(k,default:none)
  let filled(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len()>0 { meta.authors.first().name } else { "" }
  let guide = if named { value("supervisor") } else { "" }
  let joint = if named { value("joint_supervisor") } else { "" }
  let double = value("printing",default:"duplex") == "duplex"
  let university = [Indian Institute of Technology Guwahati]
  let department = value("department",default:"Department of Computer Science and Engineering")
  let title = meta.title
  let subject = value("subject")
  set document(title:if filled(title){title}else{[Thesis]}, author:if filled(candidate){(candidate,)}else{()})
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:if double{(inside:1.5in,outside:1.25in,top:1in,bottom:1in)}else{(left:1.5in,right:1.25in,top:1in,bottom:1in)},numbering:none,header:none,footer:none,header-ascent:26pt,footer-descent:20pt)
  set par(leading:11pt,spacing:11pt,first-line-indent:.25in,justify:true)
  let centered(body,size:12pt,bold:true) = align(center,text(size:size,weight:if bold{"bold"}else{"regular"},body))
  let emblem(width) = {
    if value("emblem",default:"yes")=="yes" and filled(slot("emblem")) {
      show figure:it=>it.body
      block(width:width,slot("emblem"))
    }
  }
  let next-front() = {
    pagebreak(weak:true)
    if double {
      metadata("iitg-optional-blank")
      pagebreak(weak:true,to:"odd")
    }
  }
  {
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:6pt)
    centered(title,size:15pt)
    v(1fr)
    centered(emph([Thesis submitted in partial fulfilment of the requirements]),bold:false)
    centered(emph([for the award of the degree of]),bold:false)
    v(9mm)
    centered([Doctor of Philosophy],size:23pt)
    if filled(subject) {
      v(7mm)
      centered([in],bold:false)
      v(4mm)
      centered(subject)
    }
    if filled(candidate) {
      v(8mm)
      centered([by],bold:false)
      v(4mm)
      centered(candidate,size:14pt)
    }
    if filled(guide) or filled(joint) {
      v(8mm)
      centered(emph([Under the supervision of]),bold:false)
      v(4mm)
      if filled(guide) { centered(guide) }
      if filled(joint) { centered(joint) }
    }
    v(1fr)
    if filled(slot("emblem")) { align(center,emblem(26mm)) }
    v(1fr)
    line(length:100%,stroke:.45pt)
    if filled(department) { centered(department) }
    centered(university)
    centered([Guwahati - 781039 Assam India])
    v(5mm)
    if filled(value("month_year")) { centered(value("month_year")) }
    v(6mm)
  }
  if named and filled(candidate) {
    pagebreak(weak:true)
    if filled(slot("copyright")) { slot("copyright") } else { [Copyright © #candidate#if filled(value("year")) { [ #value("year")] }. All Rights Reserved.] }
  }
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold",top-edge:11pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:11pt,spacing:11pt)
  show heading:set block(above:11pt,below:11pt,sticky:true)
  let mark() = metadata("iitg-front-content")
  let folio(kind) = context {
    let blank = query(metadata.where(value:"iitg-optional-blank")).any(m=>m.location().page()==here().page()) and not query(metadata.where(value:"iitg-front-content")).any(m=>m.location().page()==here().page()) and not query(heading).any(h=>h.location().page()==here().page())
    if not blank {
      let a=if double { if calc.odd(here().page()) { -.125in }else{ .125in }}else{-.125in}
      align(center,move(dx:a,counter(page).display(kind)))
    }
  }
  let front(label,body,outlined:false,wide:false) = {
    next-front()
    mark()
    {
      show heading.where(level:1):set text(size:if wide{21pt}else{24pt},weight:"bold")
      show heading.where(level:1):set align(if wide{right}else{center})
      heading(numbering:none,outlined:outlined,label)
      line(length:100%,stroke:.45pt)
    }
    body
  }
  if named and filled(slot("dedication")) {
    next-front()
    mark()
    align(center+horizon,emph(slot("dedication")))
  }
  if named and filled(slot("acknowledgements")) {
    front([Acknowledgements],{
      slot("acknowledgements")
      v(10mm)
      grid(columns:(1fr,1fr),align:(left,right),value("date"),candidate)
    })
  }
  if named and filled(candidate) {
    front([Declaration],{
      if filled(slot("declaration")) { slot("declaration") }else{
        [I certify that:]
        list(
          [The work in this thesis is my own original research, conducted under the general supervision of my supervisor(s).],
          [The work has not been submitted to another institution for any degree or diploma.],
          [All material from other sources is duly acknowledged and referenced. Quotations are clearly identified.],
          [The research complies with the Institute's academic integrity and similarity requirements, and any necessary permissions have been obtained.],
          [I take responsibility for the integrity of this work.],
        )
      }
      v(1fr)
      grid(columns:(1fr,1fr),align:(left,right),value("date"),candidate)
      v(10mm)
    })
    next-front()
    mark()
    {
      set par(first-line-indent:0pt,justify:false,leading:11pt,spacing:3pt)
      if filled(slot("emblem")) {
        grid(columns:(25mm,1fr),column-gutter:8mm,align:left+top,emblem(20mm),[#department #linebreak() #university #linebreak() Guwahati - 781039 Assam India])
      } else {
        [#department #linebreak() #university #linebreak() Guwahati - 781039 Assam India]
      }
      line(length:100%,stroke:.45pt)
      if filled(guide) { strong(guide); parbreak() }
      for k in ("designation","supervisor_email","supervisor_phone") { if filled(value(k)) { value(k); parbreak() } }
    }
    v(8mm)
    {
      show heading.where(level:1):set text(size:24pt,weight:"bold")
      show heading.where(level:1):set align(center)
      heading(numbering:none,outlined:false,[Certificate])
    }
    if filled(slot("certificate")) { slot("certificate") }else{
      [This is to certify that #if filled(title) { [the thesis entitled #strong(title)] } else { [the thesis] } submitted by #candidate, in partial fulfilment of the requirements for the award of the degree of Doctor of Philosophy at #university, is a record of original research carried out under my/our guidance and supervision. To the best of my/our knowledge it has not been presented for another degree or diploma.]
    }
    v(12mm)
    if filled(value("date")) { [Date: #value("date")]; parbreak() }
    [Place: Guwahati]
    v(20mm)
    grid(columns:if filled(joint){(1fr,1fr)}else{(1fr,)},column-gutter:8mm,align:left+top,
      [#line(length:42mm,stroke:.5pt) #linebreak() #guide #linebreak() (Thesis Supervisor)],
      ..if filled(joint){([#line(length:42mm,stroke:.5pt) #linebreak() #joint #linebreak() (Co-supervisor)],)}else{()})
  }
  if filled(slot("abstract")) or filled(slot("body")) or filled(slot("bibliography")) {
    next-front()
    set page(numbering:"i",footer:folio("i"))
    if filled(slot("abstract")) {
      mark()
      show heading.where(level:1):set text(size:24pt,weight:"bold")
      show heading.where(level:1):set align(center)
      heading(numbering:none,outlined:true,[Abstract])
      slot("abstract")
      if filled(meta.keywords) { parbreak(); [*Keywords:* #meta.keywords] }
    }
    context {
      if query(heading.where(outlined:true)).len()>0 {
        front([Contents], {
          set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
          outline(title:none,target:heading.where(outlined:true),depth:4,indent:1.5em)
        },wide:true)
      }
      if query(figure.where(kind:image)).len()>0 {
        front([List of Figures],{ set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt); outline(title:none,target:figure.where(kind:image)) },outlined:true,wide:true)
      }
      if query(figure.where(kind:table)).len()>0 {
        front([List of Tables],{ set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt); outline(title:none,target:figure.where(kind:table)) },outlined:true,wide:true)
      }
    }
    if filled(slot("algorithms")) { front([List of Algorithms],slot("algorithms"),outlined:true,wide:true) }
    if filled(slot("symbols")) { front([List of Symbols],slot("symbols"),outlined:true,wide:true) }
    if filled(slot("abbreviations")) { front([List of Abbreviations],slot("abbreviations"),outlined:true,wide:true) }
  }
  if filled(slot("body")) or filled(slot("bibliography")) or filled(slot("appendix")) {
    next-front()
    counter(page).update(1)
  }
  let running-head = context {
    let physical = here().page()
    let blank = query(metadata.where(value:"iitg-optional-blank")).any(m=>m.location().page()==physical) and not query(metadata.where(value:"iitg-front-content")).any(m=>m.location().page()==physical) and not query(heading).any(h=>h.location().page()==physical)
    let chapters = query(heading.where(level:1)).filter(h=>h.location().page()<=physical)
    if not blank and chapters.len()>0 and chapters.last().location().page()!=physical {
      let chapter = chapters.last()
      let sections = query(heading.where(level:2)).filter(h=>h.location().page()>=chapter.location().page() and h.location().page()<=physical)
      let chosen = if double and calc.even(physical) and sections.len()>0 { sections.last() }else{chapter}
      let nums = if chosen.numbering!=none { numbering(chosen.numbering,..counter(heading).at(chosen.location())) }else{[]}
      set text(size:11pt)
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
      align(if double and calc.even(physical){right}else{left},upper([#nums #chosen.body]))
      line(length:100%,stroke:.45pt)
    }
  }
  set page(numbering:"1",header:running-head,footer:folio("1"))
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:8pt)
  show figure:set block(above:11pt,below:11pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  let chapter(it) = {
    next-front()
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    mark()
    v(35mm)
    align(right,text(size:21pt,weight:"bold",it))
    line(length:100%,stroke:.45pt)
  }
  if filled(slot("body")) {
    mark()
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>chapter(it)
    slot("body")
  }
  if filled(slot("bibliography")) {
    front([Bibliography],{
      set par(first-line-indent:0pt,leading:11pt,spacing:11pt)
      render-bib(slot("bibliography"))
    },outlined:true,wide:true)
  }
  if named and filled(slot("publications")) { front([Publications],slot("publications"),outlined:true) }
  if filled(slot("appendix")) {
    next-front()
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>chapter(it)
    slot("appendix")
  }
}
