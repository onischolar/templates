#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let val(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ])
  let title=meta.title
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree-key=val("degree",d:"phd")
  let phd=degree-key=="phd"
  let degree=(phd:"Doctor of Philosophy",mtech:"Master of Technology",mpharm:"Master of Pharmacy",idd:"Integrated Dual Degree",imd:"Integrated Master Degree").at(degree-key,default:"Doctor of Philosophy")
  let dept=val("department")
  let discipline=val("discipline")
  let roll=if named{val("roll")}else{""}
  let year=val("year")
  let guide=if named{val("supervisor")}else{""}
  let co=if named{val("co_supervisor")}else{""}
  let ext=if named{val("external_supervisor")}else{""}
  let have=filled(slot("body")) or filled(slot("abstract")) or filled(slot("appendix")) or filled(slot("bibliography"))
  let front=have or filled(candidate)
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,[(Continued)]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{[Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",hyphenate:false)
  set page(paper:"a4",margin:(left:35mm,right:25mm,top:25mm,bottom:25mm),numbering:none,header:none,footer:none)
  set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
  let centered(b)=align(center,b)
  let cover()={
    v(if phd{14mm}else{9mm})
    centered(strong(upper(title)))
    v(1fr)
    if filled(slot("emblem")){
      show figure:it=>it.body
      centered(block(width:35mm,slot("emblem")))
    }else{v(35mm)}
    v(1fr)
    centered(strong[Thesis submitted in partial fulfillment])
    centered(strong([for the Award of #if phd{[Degree]}]))
    centered(emph(degree))
    if not phd and filled(if filled(discipline){discipline}else{dept}){
      centered(strong[in])
      centered(strong(if filled(discipline){discipline}else{dept}))
    }
    if filled(candidate){
      if phd{v(18mm)}
      centered(strong[by])
      centered(emph(candidate))
    }
    v(1fr)
    {
      set par(leading:1.8pt,spacing:1.8pt)
      if filled(dept){centered(strong(upper(dept)))}
      centered(strong[INDIAN INSTITUTE OF TECHNOLOGY])
      centered(strong[(BANARAS HINDU UNIVERSITY)])
      centered(strong[VARANASI – 221 005])
    }
    v(7mm)
    grid(columns:(1fr,1fr),align:(left,right),[ #roll ],[ #year ])
    v(25mm)
  }
  cover()
  if front{
    pagebreak(weak:true)
    counter(page).update(1)
    cover()
    pagebreak(weak:true)
  }
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set page(margin:(inside:35mm,outside:25mm,top:25mm,bottom:25mm),numbering:if front{"i"}else{none},footer:if front{folio("i")}else{none},footer-descent:10pt)
  set par(first-line-indent:12pt,leading:12pt,spacing:12pt,justify:true)
  let head(b)={
    set par(first-line-indent:0pt,justify:false)
    align(center,strong(b))
    v(15.6pt)
  }
  let supervisors()={
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    let line-item(role,name,aff)={
      if filled(name){name;linebreak()}
      role
      if filled(aff){linebreak();aff}
    }
    grid(columns:(1fr,1fr,1fr),column-gutter:5mm,align:left+top,
      line-item([Supervisor],guide,val("supervisor_details")),
      if filled(co){line-item([Co-Supervisor],co,val("co_details"))}else{[]},
      if filled(ext){line-item([External Supervisor],ext,val("external_details"))}else{[]})
  }
  let signature()={
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
    grid(columns:(1fr,1fr),column-gutter:6mm,align:left+top,
      [Date: #val("date")], [Signature of the Student],
      [Place: #val("place")], [#candidate])
  }
  if filled(candidate){
    head([CERTIFICATE])
    if filled(slot("certificate")){slot("certificate")}else{
      [It is certified that the work contained in the thesis#if filled(title){[ titled #emph(title)]} by #emph(candidate) has been carried out under my/our supervision and that this work has not been submitted elsewhere for a degree.]
      if phd{
        parbreak()
        [It is further certified that the student has fulfilled all the requirements of Comprehensive Examination, Candidacy and SOTA for the award of Ph.D. Degree.]
      }
    }
    v(25mm)
    supervisors()
    pagebreak(weak:true)
    head([DECLARATION BY THE CANDIDATE])
    {
      set par(leading:8.7pt,spacing:8.7pt)
      if filled(slot("declaration")){slot("declaration")}else{
        [I, #emph(candidate), certify that the work embodied in this thesis is my own bona fide work and carried out by me#if filled(guide){[ under the supervision of #guide]}#if filled(val("study_period")){[ during #val("study_period")]}#if filled(dept){[ at the #dept]}, Indian Institute of Technology (BHU), Varanasi. The matter embodied in this thesis has not been submitted for the award of any other degree/diploma. I declare that I have faithfully acknowledged and given credits to the research workers wherever their works have been cited in my work in this thesis. I further declare that I have not willfully copied any other's work, paragraphs, text, data, results, etc., reported in journals, books, magazines, reports, dissertations, theses, etc., or available at websites and have not included them in this thesis and have not cited as my own work.]
      }
    }
    v(8mm)
    signature()
    v(8mm)
    head([CERTIFICATE BY THE SUPERVISOR(S)])
    [It is certified that the above statement made by the student is correct to the best of my/our knowledge.]
    v(12mm)
    supervisors()
    v(14mm)
    centered([Signature of Head of Department/Coordinator of School])
    if filled(val("head")){centered(val("head"))}
    if filled(slot("seal")){
      show figure:it=>it.body
      centered(block(width:24mm,slot("seal")))
    }
    pagebreak(weak:true)
    head([COPYRIGHT TRANSFER CERTIFICATE])
    {
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(auto,1fr),column-gutter:5mm,align:left+top,[*Title of the Thesis:*],title,[*Name of the Student:*],candidate)
    }
    v(12mm)
    centered(strong[Copyright Transfer])
    if filled(slot("copyright")){slot("copyright")}else{
      [The undersigned hereby assigns to the Institute of Technology (Banaras Hindu University) Varanasi all rights under copyright that may exist in and for the above thesis submitted for the award of the #emph(degree).]
    }
    v(12mm)
    signature()
    v(15mm)
    {
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
      strong[Note: However, the author may reproduce or authorize others to reproduce material extracted verbatim from the thesis or derivative of the thesis for author's personal use provided that the source and the Institute's copyright notice are indicated.]
    }
  }
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:12pt,sticky:true)
  let section(b,content,listed:true,major:true)={
    pagebreak(weak:true)
    {
      show heading.where(level:1):set align(center)
      show heading.where(level:1):set block(above:12pt,below:if major{36pt}else{12pt},sticky:true)
      heading(numbering:none,outlined:listed,b)
      parbreak()
      content
    }
  }
  if named and filled(slot("acknowledgements")){section([ACKNOWLEDGEMENT],slot("acknowledgements"),listed:false)}
  if named and filled(slot("dedication")){section([DEDICATION],slot("dedication"),listed:false)}
  if filled(slot("abstract")){section([ABSTRACT],{slot("abstract");if filled(meta.keywords){parbreak();[Keywords: #meta.keywords]}},listed:false)}
  if have{
    section([TABLE OF CONTENTS],{
      set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
      outline(title:none,depth:4,target:heading.where(outlined:true))
    },listed:false)
    context{
      if query(figure.where(kind:table)).len()>0{section([LIST OF TABLES],outline(title:none,target:figure.where(kind:table)))}
      if query(figure.where(kind:image)).len()>0{section([LIST OF FIGURES],outline(title:none,target:figure.where(kind:image)))}
    }
    if filled(slot("symbols")){section([SYMBOLS USED],slot("symbols"))}
    if filled(slot("preface")){section([PREFACE],slot("preface"))}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if have{"1"}else{none},footer:if have{folio("1")}else{none})
  set par(first-line-indent:1em,leading:12pt,spacing:12pt,justify:true)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure:set block(above:24pt,below:24pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set table(align:left+top,inset:(left:4pt,right:4pt,top:3pt,bottom:5pt))
  show table:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
  show quote:set par(leading:0pt,spacing:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  if filled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      reset()
      align(center,[CHAPTER #counter(heading).display("1") #upper(it.body)])
      v(24pt)
    }
    show heading.where(level:2):set align(left)
    slot("body")
  }
  if filled(slot("bibliography")){
    section([REFERENCES],{
      set par(first-line-indent:0pt,leading:0pt,spacing:8.7pt,justify:false)
      render-bib(slot("bibliography"),hanging-indent:18pt,entry-spacing:8.7pt)
    })
  }
  if filled(slot("consulted")){section([BIBLIOGRAPHY],slot("consulted"))}
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      reset()
      align(center,[APPENDIX – #counter(heading).display("A") #upper(it.body)])
      v(24pt)
    }
    slot("appendix")
  }
  if named and filled(slot("publications")){section([LIST OF PUBLICATIONS],slot("publications"))}
}
