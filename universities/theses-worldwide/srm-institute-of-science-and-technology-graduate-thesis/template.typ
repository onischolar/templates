#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  let val(k,default:"")=meta.at(k,default:default)
  let slot(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let guide=if named{val("supervisor")}else{""}
  let co=if named{val("co_supervisor")}else{""}
  let title=meta.title
  let area=if val("research_mode",default:"department")=="interdisciplinary"{val("subjects")}else{val("department")}
  let faculty=val("faculty")
  let uni=[SRM INSTITUTE OF SCIENCE AND TECHNOLOGY]
  let have=filled(slot("body")) or filled(slot("appendix")) or filled(slot("abstract")) or filled(slot("bibliography"))
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{
    context{
      let h=query(heading.where(level:1).before(here())).filter(h=>h.numbering!=none)
      let appendix=h.len()>0 and h.last().supplement==[Appendix]
      let chap=counter(heading).get().first()
      let n=counter(figure.where(kind:table)).get().first()
      block(width:100%,{
        align(center,underline([Table #if appendix{[A ]}#chap.#n (continued)]))
        v(4pt)
      })
    }
  })
  set document(title:if filled(title){title}else{[PhD Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(top:27mm,bottom:27mm,left:37mm,right:23mm),header-ascent:34pt,numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:true)
  let centered(body,size:12pt,bold:false)=align(center,text(size:size,weight:if bold{"bold"}else{"regular"},body))
  {
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    v(12mm)
    centered(upper(title),size:18pt,bold:true)
    v(1fr)
    centered([A THESIS],size:14pt,bold:true)
    if filled(candidate){centered(emph[Submitted by],size:14pt);v(4mm);centered(upper(candidate),size:16pt,bold:true);if filled(val("registration")){centered(val("registration"),size:14pt,bold:true)}}
    v(10mm)
    centered([In Partial Fulfillment of the Requirements],size:14pt,bold:true)
    centered([for the Degree of],size:14pt,bold:true)
    v(8mm)
    centered([DOCTOR OF PHILOSOPHY],size:16pt,bold:true)
    v(1fr)
    if val("emblem",default:"show")=="show" and filled(slot("emblem")){
      show figure:it=>it.body
      align(center,block(width:48mm,slot("emblem")))
      v(7mm)
    }
    v(1fr)
    if filled(area){centered(upper(area),size:16pt,bold:true)}
    if filled(faculty){centered(upper(faculty),size:16pt,bold:true)}
    centered(uni,size:16pt,bold:true)
    centered([KATTANKULATHUR–603 203],size:16pt,bold:true)
    if filled(val("month_year")){v(5mm);centered(upper(val("month_year")),size:14pt,bold:true)}
    v(5mm)
  }
  let folio(fmt)=context align(right,counter(page).display(fmt))
  let frontmatter=named and filled(candidate) or have
  if frontmatter{pagebreak(weak:true);counter(page).update(2)}
  set page(numbering:if frontmatter{"i"}else{none},header:if frontmatter{folio("i")}else{none})
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  let front(label,body,outlined:false,first:false,double:false)={
    if not first{pagebreak(weak:true)}
    v(53.2pt)
    {
      show heading.where(level:1):set align(center)
      heading(numbering:none,outlined:outlined,label)
      v(30pt)
      if double{set par(first-line-indent:0pt,leading:12pt,spacing:12pt);body}else{body}
    }
  }
  let signature(person,role,detail:none)={
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    line(length:48mm,stroke:.5pt)
    linebreak()
    if filled(person){strong(person);linebreak()}
    role
    if filled(detail){linebreak();detail}
  }
  let place-date()={
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    [Place: #val("place")]
    parbreak()
    [Date: #val("date")]
  }
  if named and filled(candidate){
    front([DECLARATION BY THE RESEARCH SCHOLAR],{
      if filled(slot("declaration")){slot("declaration")}else{
        [I, #candidate, declare that the work presented in #if filled(title){[the thesis entitled “#title”]}else{[this thesis]}, in partial fulfilment of the requirements for the award of the degree of Doctor of Philosophy, is my original research#if filled(guide){[ carried out under the supervision of #guide#if filled(co){[ and #co]}]}#if filled(val("study_period")){[ during #val("study_period")]}#if filled(area){[ in #area]} at SRM Institute of Science and Technology, Kattankulathur.]
        parbreak()
        [The material in this thesis has not previously been submitted for any other degree or diploma. I have duly acknowledged the works and sources used, and the thesis contains my own original contributions.]
      }
      v(8mm)
      grid(columns:(1fr,1fr),column-gutter:5mm,align:left+top,place-date(),signature(candidate,[Name and Signature of the Scholar]))
      v(6mm)
      centered([Certificate from the Supervisor(s)],bold:true)
      if filled(slot("certificate")){slot("certificate")}else{[This is to certify that the above declaration is correct to the best of my/our knowledge. The thesis has been checked in accordance with the plagiarism policy of the Institute and satisfies its requirements for submission.]}
      v(12mm)
      grid(columns:if filled(co){(1fr,1fr)}else{(1fr,)},column-gutter:8mm,align:left+top,
        signature(guide,[SUPERVISOR (with seal)],detail:val("supervisor_details")),
        ..if filled(co){(signature(co,[CO-SUPERVISOR (with seal)],detail:val("co_supervisor_details")),)}else{()})
    },first:true,double:true)
    front([CERTIFICATE FOR COMPLETION OF MINIMUM REQUIREMENTS AS PER Ph.D. REGULATIONS],{
      if filled(slot("minimum_requirements")){slot("minimum_requirements")}else{
        [This is to certify that #candidate#if filled(val("registration")){[ (Registration Number #val("registration"))]}#if filled(area){[, #area]}, a bona fide research scholar of SRM Institute of Science and Technology#if filled(guide){[ under the supervision of #guide]}, has satisfactorily completed the requirements for submission of the thesis for the Ph.D. degree under the applicable Ph.D. Regulations, including course work and the prescribed seminars and research publication requirements.]
      }
      v(14mm)
      place-date()
      v(8mm)
      align(right,block(width:67mm,signature(guide,[Name and Signature of the Supervisor (with seal)])))
      v(14mm)
      align(right,block(width:67mm,signature(val("chair"),[Name and Signature of the Head of Department / DRCC Chairperson (with seal)])))
    },double:true)
    front([COPYRIGHT TRANSFER CERTIFICATE],{
      grid(columns:(40mm,5mm,1fr),column-gutter:3mm,row-gutter:5mm,align:left+top,
        [Title of the Thesis],[:],title,
        [Name of the Research Scholar],[:],candidate,
        if filled(val("registration")){[Register Number]}else{[]},if filled(val("registration")){[:]}else{[]},val("registration"),
        if filled(area){[Department / Subject]}else{[]},if filled(area){[:]}else{[]},area)
      v(12mm)
      centered([Copyright Transfer],bold:true)
      if filled(slot("copyright")){slot("copyright")}else{[The undersigned hereby assigns to SRM Institute of Science and Technology the copyright that may exist in the thesis submitted for the award of the Ph.D. degree.]}
      v(15mm)
      grid(columns:(1fr,1fr),column-gutter:5mm,align:left+top,place-date(),signature(candidate,[Name and Signature of the Research Scholar]))
      v(1fr)
      [Note: The author may reproduce material for personal use, provided that the source and the Institute’s copyright notice are adequately acknowledged.]
    },double:true)
  }
  if named and filled(slot("acknowledgements")){
    front([ACKNOWLEDGEMENT],{
      slot("acknowledgements")
      if filled(candidate){v(12mm);align(right,signature(upper(candidate),[Signature of the Scholar]))}
    },double:true,first:not filled(candidate))
  }
  if filled(slot("abstract")){
    front([ABSTRACT],{
      slot("abstract")
      if filled(meta.keywords){parbreak();[#strong[Keywords:] #meta.keywords]}
    },outlined:true,double:true,first:not(filled(candidate) or (named and filled(slot("acknowledgements")))))
  }
  if have{
    front([TABLE OF CONTENTS],{
      set text(size:14pt,top-edge:14pt)
      set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
      show outline.entry:set outline.entry(fill:none)
      grid(columns:(25mm,1fr,20mm),column-gutter:3mm,align:center+top,strong[CHAPTER NO.],strong[TITLE],strong[PAGE NO.])
      show outline.entry:it=>link(it.element.location(),grid(columns:(25mm,1fr,20mm),column-gutter:3mm,align:(center+top,left+top,center+top),
        if it.level==1 and it.element.numbering!=none{if it.element.supplement==[Appendix]{[Appendix #it.prefix()]}else{it.prefix()}}else{[]},
        if it.level==1{upper(it.body())}else{pad(left:(it.level - 2)*4mm,[#it.prefix() #if it.level==2{upper(it.body())}else{it.body()}])},
        it.page()))
      outline(title:none,target:heading.where(outlined:true),depth:4)
    },first:not(filled(candidate) or filled(slot("acknowledgements")) or filled(slot("abstract"))))
    context{
      if query(figure.where(kind:table)).len()>0{front([LIST OF TABLES],outline(title:none,target:figure.where(kind:table)),outlined:true)}
      if query(figure.where(kind:image)).len()>0{front([LIST OF FIGURES],outline(title:none,target:figure.where(kind:image)),outlined:true)}
    }
    if filled(slot("abbreviations")) or filled(slot("symbols")){
      front([LIST OF SYMBOLS AND ABBREVIATIONS],{
        if filled(slot("symbols")){slot("symbols")}
        if filled(slot("abbreviations")){parbreak();slot("abbreviations")}
      },outlined:true)
    }
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if have{"1"}else{none},header:if have{folio("1")}else{none})
  set par(first-line-indent:20mm,justify:true,leading:8.7pt,spacing:24pt)
  show quote.where(block:true):set block(inset:(left:15mm,right:15mm))
  show quote.where(block:true):set par(leading:0pt,spacing:0pt)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:8pt)
  show figure:set block(above:24pt,below:24pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show heading:set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:2):it=>[ #upper(it) ]
  let chapter(it,appendix:false)={
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    v(39mm - 72pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    centered([#if appendix{[APPENDIX]}else{[CHAPTER]} #counter(heading).display("1")],bold:true)
    v(6pt)
    centered(upper(it.body),bold:true)
    v(12pt)
  }
  if filled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>chapter(it)
    slot("body")
  }
  if filled(slot("bibliography")){
    front([REFERENCES],{
      set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
      render-bib(slot("bibliography"),hanging-indent:18pt)
    },outlined:true)
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1",supplement:[Appendix])
    set figure(numbering:n=>[A #counter(heading).get().first().#n])
    set math.equation(numbering:n=>[(A #counter(heading).get().first().#n)])
    show heading.where(level:1):it=>chapter(it,appendix:true)
    slot("appendix")
  }
  if named and filled(slot("publications")){
    front([LIST OF PUBLICATIONS],{
      set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
      slot("publications")
    },outlined:true)
  }
  if named and (filled(slot("vitae")) or filled(slot("profile"))){front([VITAE],if filled(slot("vitae")){slot("vitae")}else{slot("profile")},outlined:true,double:true)}
}
