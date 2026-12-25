#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let title=meta.title
  let named=not meta.is_blind
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let dept=get("department")
  let subject=get("subject")
  let uid=if named{get("uid")}else{""}
  let guide=if named{get("supervisor")}else{""}
  let joint=if named{get("co_supervisor")}else{""}
  let have=filled(s("body")) or filled(s("abstract")) or filled(s("bibliography")) or filled(s("appendix"))
  let full=have or filled(author)
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,[(Continued)]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{[Doctoral Thesis]},author:if filled(author){(author,)}else{()})
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",hyphenate:false)
  set page(paper:"a4",margin:(left:37.5mm,right:25mm,top:25.4mm,bottom:25.4mm),numbering:none,header:none,footer:none,footer-descent:10pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  let centered(b,size:12pt,bold:false,italic:false)=align(center,text(size:size,top-edge:size,weight:if bold{"bold"}else{"regular"},style:if italic{"italic"}else{"normal"},b))
  let emblem()=if filled(s("emblem")){
    show figure:it=>it.body
    align(center,block(width:25mm,s("emblem")))
  }else{v(38mm)}
  let supervisor(n,a,role)={
    set par(first-line-indent:0pt,justify:false)
    if filled(role){strong(role);linebreak()}
    if filled(n){strong(n);linebreak()}
    if filled(a){a}
  }
  let cover()={
    centered([A],size:14pt,italic:true)
    centered([Thesis],size:14pt,italic:true)
    centered([on],size:14pt,italic:true)
    v(4mm)
    centered(upper(title),size:18pt,bold:true)
    v(1fr)
    centered([Submitted in partial fulfillment of the],size:14pt,italic:true)
    centered([requirements for the award of the degree],size:14pt,italic:true)
    centered([of],size:14pt,bold:true)
    centered([DOCTOR OF PHILOSOPHY],size:16pt,bold:true)
    if filled(subject){centered([in],size:14pt,bold:true);centered(subject,size:14pt,bold:true)}
    v(3mm)
    if filled(author){centered([Submitted By],size:14pt,bold:true);centered(author,size:14pt,bold:true)}
    if filled(uid){centered([UID: #uid],bold:true)}
    if not filled(joint) and filled(guide){
      v(3mm)
      centered(guide,size:14pt,bold:true)
      if filled(get("supervisor_details")){centered(get("supervisor_details"),bold:true)}
    }
    v(1fr)
    emblem()
    if filled(joint){
      v(3mm)
      grid(columns:(1fr,1fr),column-gutter:9mm,align:left+top,supervisor(guide,get("supervisor_details"),[Supervisor-1]),supervisor(joint,get("co_details"),[Supervisor-2]))
    }
    v(1fr)
    if filled(dept){centered(upper(dept),size:14pt,bold:true)}
    centered([CHANDIGARH UNIVERSITY],size:14pt,bold:true)
    centered([GHARUAN, MOHALI, PUNJAB, INDIA-140413],size:14pt,bold:true)
    if filled(get("month_year")){centered(get("month_year"),size:14pt,bold:true)}
  }
  cover()
  if full{pagebreak(weak:true);cover();pagebreak(weak:true)}
  let folio(fmt)=context{
    let pg=here().page()
    let blank=query(metadata.where(value:"cu-print-gap")).any(x=>x.location().page()==pg) and not query(heading.where(level:1)).any(x=>x.location().page()==pg)
    if not blank{align(center,counter(page).display(fmt))}
  }
  set page(margin:(inside:37.5mm,outside:25mm,top:25.4mm,bottom:25.4mm),numbering:if full{"i"}else{none},footer:if full{folio("i")}else{none})
  if full{counter(page).update(1)}
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
  let section(b,content,listed:true)={
    pagebreak(weak:true)
    {
      show heading.where(level:1):set align(center)
      show heading.where(level:1):set text(size:14pt,weight:"bold",top-edge:14pt)
      heading(numbering:none,outlined:listed,b)
      parbreak()
      content
    }
  }
  if named and filled(author){
    section([CANDIDATE’S DECLARATION],{
      line(length:100%,stroke:.7pt)
      if filled(s("declaration")){s("declaration")}else{
        [I hereby declare that the work which is being presented in the dissertation#if filled(title){[ entitled #strong(title)]}, in partial fulfillment of the requirements for the award of the degree of Doctor of Philosophy#if filled(subject){[ in #subject]} and submitted to Chandigarh University, Gharuan, Mohali, is an original piece of research work carried out by me#if filled(get("study_period")){[ during #get("study_period")]}#if filled(guide){[ under the supervision of #guide]}#if filled(dept){[, #dept]}#if filled(joint){[ and #joint]}.]
        parbreak()
        [The matter embodied in this thesis has not been submitted by me for the award of any other degree of any other University/Institute.]
      }
      v(14mm)
      align(right,strong(author))
      align(right,[Candidate Name & Signature])
      v(14mm)
      if filled(s("supervisor_declaration")){s("supervisor_declaration")}else{
        [The thesis#if filled(title){[ entitled #strong(title)]} submitted by #author#if filled(dept){[ to #dept]} for the award of the degree of Doctor of Philosophy is a bonafide record of the research work carried out by him/her under my supervision and guidance. This is to certify that the above statement made by the candidate is correct to the best of my knowledge.]
      }
      v(18mm)
      grid(columns:(1fr,1fr),column-gutter:12mm,align:left+top,supervisor(guide,get("supervisor_details"),[Name of Supervisor-1]),if filled(joint){supervisor(joint,get("co_details"),[Name of Supervisor-2])}else{[]})
    })
    section([CERTIFICATE],{
      if filled(s("certificate")){s("certificate")}else{
        [The Final Ph.D. Thesis Viva-Voce examination of #author#if filled(uid){[, UID #uid]} has been held#if filled(get("viva_date")){[ on #get("viva_date")]} and his/her case is recommended for the award of Doctor of Philosophy#if filled(dept){[ in #dept]}.]
      }
      v(20mm)
      strong[Signature of Examiner(s)]
      if filled(get("examiner")){parbreak();get("examiner")}
      v(20mm)
      grid(columns:(1fr,1fr),align:left+top,[*Signature of Supervisor* #linebreak() #guide],if filled(joint){[*Signature of Co-Supervisor* #linebreak() #joint]}else{[]})
      v(25mm)
      strong[Signature of DRC Members]
      if filled(get("drc_members")){parbreak();get("drc_members")}
      v(20mm)
      strong[Signature of DRC Chairman]
      if filled(get("chair")){parbreak();get("chair")}
      v(12mm)
      align(right,[Place: #get("place")])
      align(right,[Date: #get("viva_date")])
    })
  }
  if named and filled(s("acknowledgements")){section([ACKNOWLEDGMENT],s("acknowledgements"))}
  if filled(s("abstract")){section([ABSTRACT],{s("abstract");if filled(meta.keywords){parbreak();[Keywords: #meta.keywords]}})}
  if have{
    section([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
      show outline.entry:set outline.entry(fill:none)
      show outline.entry.where(level:1):it=>block(width:100%,link(it.element.location(),{
        set text(weight:"bold")
        if it.element.numbering!=none{
          if it.element.numbering=="A.1.1.1"{[APPENDIX – #it.prefix()]}else{[Chapter #it.prefix():]}
          h(.5em)
        }
        it.body()
        h(1fr)
        it.page()
      }))
      outline(title:none,depth:4,target:heading.where(outlined:true))
    },listed:false)
    context{
      if query(figure.where(kind:image)).len()>0{section([LIST OF FIGURES],{show outline.entry:set outline.entry(fill:none);outline(title:none,target:figure.where(kind:image))})}
      if query(figure.where(kind:table)).len()>0{section([LIST OF TABLES],{show outline.entry:set outline.entry(fill:none);outline(title:none,target:figure.where(kind:table))})}
    }
    if filled(s("abbreviations")){section([LIST OF ACRONYMS & ABBREVIATIONS],s("abbreviations"))}
    if filled(s("symbols")){section([LIST OF SYMBOLS],s("symbols"))}
    if named and filled(s("publications")){section([LIST OF PUBLICATIONS],s("publications"))}
    pagebreak(weak:true)
    metadata("cu-print-gap")
    pagebreak(weak:true,to:"odd")
    counter(page).update(1)
  }
  set page(numbering:if have{"1"}else{none},footer:if have{folio("1")}else{none})
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:true)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:7pt)
  show figure.caption:set text(size:10pt,top-edge:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
  show figure.caption:c=>context block(width:100%,sticky:c.position==top,above:if c.position==bottom{3pt}else{0pt},below:if c.position==top{4pt}else{0pt},align(center,[#if c.numbering!=none{strong[#c.supplement #c.counter.display(c.numbering): ]}#c.body]))
  set table(align:left+top,inset:(left:4pt,right:4pt,top:3pt,bottom:6pt))
  show table:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show math.equation.where(block:true):set block(above:12pt,below:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  let start()={
    pagebreak(weak:true)
    metadata("cu-print-gap")
    pagebreak(weak:true,to:"odd")
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
  }
  if filled(s("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    set par(spacing:19.05pt)
    show heading.where(level:1):it=>{
      start()
      centered([CHAPTER #counter(heading).display("1")],size:16pt,bold:true)
      centered(upper(it.body),size:16pt,bold:true)
    }
    show heading.where(level:2):set text(size:14pt,top-edge:14pt)
    show heading.where(level:2):set block(above:15mm,below:15mm,sticky:true)
    show heading.where(level:3):set block(above:15mm,below:15mm,sticky:true)
    show heading.where(level:4):set block(above:15mm,below:15mm,sticky:true)
    s("body")
  }
  if filled(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    show heading.where(level:1):it=>{
      start()
      centered([APPENDIX #counter(heading).display("A")],size:16pt,bold:true)
      centered(upper(it.body),size:16pt,bold:true)
    }
    s("appendix")
  }
  if filled(s("bibliography")){
    section([REFERENCES],{
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt,justify:false)
      render-bib(s("bibliography"),hanging-indent:18pt,entry-spacing:12pt)
    })
  }
}
