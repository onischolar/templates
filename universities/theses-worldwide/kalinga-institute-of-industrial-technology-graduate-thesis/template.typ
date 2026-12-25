#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  let val(k,default:"")=meta.at(k,default:default)
  let slot(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let title=meta.title
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let school=val("school")
  let area=val("faculty")
  let faculty-name=if filled(area){if area.starts-with("Faculty"){area}else{"Faculty of "+area}}else{""}
  let year=val("year")
  let guide=if named{val("supervisor")}else{""}
  let co=if named{val("co_supervisor")}else{""}
  let start=val("start_date")
  let finish=val("end_date")
  let have=filled(slot("body")) or filled(slot("abstract")) or filled(slot("appendix")) or filled(slot("bibliography"))
  let frontmatter=have or filled(candidate)
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,[(Continued)]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{[Doctoral Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(left:31.7mm,right:31.7mm,top:25.4mm,bottom:25.4mm),numbering:none,header:none,footer:none,footer-descent:10pt)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",hyphenate:false)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  let centered(b,size:12pt,bold:false)=align(center,text(size:size,top-edge:size,weight:if bold{"bold"}else{"regular"},b))
  let emblem(w)=if filled(slot("emblem")){
    show figure:it=>it.body
    align(center,block(width:w,slot("emblem")))
  }
  let institute(size:14pt)={
    centered([Kalinga Institute of Industrial Technology (KIIT)],size:size,bold:true)
    centered([Deemed to be University U / S 3 of UGC Act, 1956],size:size,bold:true)
    centered([Bhubaneswar - 751024],size:size,bold:true)
  }
  let border()=place(top+left,dx:-3mm,dy:-3mm,rect(width:152.6mm,height:252.2mm,stroke:1.5pt+gray))
  let cover()={
    border()
    centered(upper(title),size:14pt,bold:true)
    v(1fr)
    centered([A thesis submitted to],bold:true)
    v(14mm)
    if filled(slot("emblem")){emblem(30mm);v(5mm)}
    institute()
    v(1fr)
    centered([For the partial fulfillment of the requirements of the],bold:true)
    centered([Degree of],bold:true)
    v(10mm)
    centered([DOCTOR OF PHILOSOPHY],size:14pt,bold:true)
    v(1fr)
    if filled(candidate){centered([By],size:14pt,bold:true);centered(candidate,size:14pt,bold:true)}
    if filled(school){centered(school,size:14pt,bold:true)}
    if filled(year){centered(str(year),size:14pt,bold:true)}
    v(12mm)
  }
  cover()
  if frontmatter{
    pagebreak(weak:true)
    counter(page).update(1)
    cover()
    pagebreak(weak:true)
    if filled(slot("dedication")) and named{
      align(center+horizon,slot("dedication"))
      pagebreak()
    }else if filled(candidate){
      // The official page-ii is reserved for a dedication or an intentional blank.
      box(width:1pt,height:1pt)
      pagebreak(weak:false)
    }
  }
  let folio(fmt)=context align(center,text(size:11pt,top-edge:11pt,counter(page).display(fmt)))
  set page(numbering:if frontmatter{"i"}else{none},footer:if frontmatter{folio("i")}else{none})
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:true)
  let signed(name,role,affiliation) = align(center,{
    set par(leading:4pt,spacing:4pt,justify:false)
    line(length:42mm,stroke:.5pt)
    linebreak()
    if filled(name){name;linebreak()}
    role
    if filled(affiliation){linebreak();affiliation}
  })
  let supervisors()={
    grid(columns:(1fr,1fr),column-gutter:8mm,align:left+top,
      if filled(co){signed(co,[(Co-Supervisor)],val("co_affiliation"))}else{[]},
      signed(guide,[(Supervisor)],val("supervisor_affiliation")))
  }
  let cert-research() = {
    if filled(start) and filled(finish){[ during the period from #start to #finish]}
  }
  if named and filled(candidate){
    border()
    grid(columns:(if filled(slot("emblem")){30mm}else{0pt},1fr),column-gutter:2mm,align:center+horizon,emblem(26mm),institute(size:12pt))
    line(length:100%,stroke:.65pt)
    v(24mm)
    centered([CERTIFICATE],size:16pt,bold:true)
    v(14mm)
    if filled(slot("certificate")){slot("certificate")}else{
      [It is hereby certified that the work presented in #if filled(title){[the thesis entitled “#title”]}else{[this thesis]} for the partial fulfillment of the requirements for award of the degree of Doctor of Philosophy#if filled(area){[ in the #faculty-name]} and submitted to KIIT, Bhubaneswar is a bona-fide and authentic record of the research work carried out by #candidate#cert-research() under my/our supervision.]
      parbreak()
      [Further, the subject matter embodied in this thesis has not been submitted by the candidate or by any other person for the award of any other degree of this or any other University/Institute.]
    }
    v(1fr)
    supervisors()
    v(16mm)
    pagebreak(weak:true)
    border()
    v(22mm)
    centered([DECLARATION BY THE SCHOLAR],size:16pt,bold:true)
    v(12mm)
    if filled(slot("declaration")){slot("declaration")}else{
      [I hereby certify that the work presented in #if filled(title){[the thesis entitled “#title”]}else{[this thesis]} for the partial fulfillment of the requirements for award of the degree of Doctor of Philosophy#if filled(area){[ in the #faculty-name]} and submitted to KIIT, Bhubaneswar is an authentic record of the research work carried out by me#cert-research()#if filled(guide){[ under the supervision of #guide#if filled(co){[ and #co]}]}.]
      parbreak()
      [Further, the subject matter embodied in this thesis has not been submitted by me or by any other person for the award of any other degree of this or any other University/Institute.]
    }
    v(14mm)
    align(right,block(width:55mm,signed(candidate,[(Signature of the Scholar)],none)))
    v(1fr)
    [This is to certify that, to the best of my/our knowledge, the above statement made by the Scholar is correct.]
    v(10mm)
    supervisors()
    v(12mm)
  }
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
  let section(b,body,listed:false)={
    pagebreak(weak:true)
    {
      show heading.where(level:1):set align(center)
      heading(numbering:none,outlined:listed,b)
      parbreak()
      body
    }
  }
  if named and filled(slot("acknowledgements")){section([ACKNOWLEDGMENTS],slot("acknowledgements"))}
  if filled(slot("abstract")){
    section([ABSTRACT],{
      slot("abstract")
      if filled(meta.keywords){parbreak();[#strong[Keywords:] #meta.keywords]}
    })
  }
  if have{
    section([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
      show outline.entry.where(level:1):set text(weight:"bold")
      outline(title:none,target:heading.where(outlined:true),depth:4)
    })
    context{
      if query(figure.where(kind:table)).len()>0{
        section([LIST OF TABLES],outline(title:none,target:figure.where(kind:table)),listed:true)
      }
      if query(figure.where(kind:image)).len()>0{
        section([LIST OF FIGURES],outline(title:none,target:figure.where(kind:image)),listed:true)
      }
    }
    if filled(slot("illustrations")){section([LIST OF ILLUSTRATIONS],slot("illustrations"),listed:true)}
    if filled(slot("abbreviations")){section([LIST OF ABBREVIATIONS],slot("abbreviations"),listed:true)}
    if filled(slot("symbols")){section([LIST OF SYMBOLS],slot("symbols"),listed:true)}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if have{"1"}else{none},footer:if have{folio("1")}else{none})
  set par(first-line-indent:1em,leading:8.7pt,spacing:8.7pt,justify:true)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  if filled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:(..nums)=>{
      let n=nums.pos()
      if n.len()==1{[Chapter-#n.first():]}else{numbering("1.1.1.1",..n)}
    })
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      reset()
      centered([Chapter-#counter(heading).get().first(): #it.body],bold:true)
    }
    slot("body")
  }
  if filled(slot("bibliography")){
    section([REFERENCES],{
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
      render-bib(slot("bibliography"),hanging-indent:18pt)
    },listed:true)
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      reset()
      centered([Appendix #counter(heading).display("A"): #it.body],bold:true)
    }
    slot("appendix")
  }
  if filled(slot("publications")){
    section([COPIES OF PUBLICATIONS],slot("publications"),listed:true)
  }
}
