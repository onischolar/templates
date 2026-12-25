#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  let val(k,default:"")=meta.at(k,default:default)
  let slot(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let title=meta.title
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree-key=val("degree",default:"phd")
  let research=degree-key in ("ms","phd")
  let degree=(btech:"Bachelor of Technology",mtech:"Master of Technology",ms:"Master of Science (by Research)",phd:"Doctor of Philosophy").at(degree-key,default:"Doctor of Philosophy")
  let short=(btech:"B.Tech",mtech:"M.Tech",ms:"M.S. (by Research)",phd:"Ph.D.").at(degree-key,default:"Ph.D.")
  let dept=val("department")
  let specialization=val("specialization")
  let roll=if named{val("roll")}else{""}
  let guide=if named{val("supervisor")}else{""}
  let co=if named{val("co_supervisor")}else{""}
  let have=filled(slot("body")) or filled(slot("abstract")) or filled(slot("appendix")) or filled(slot("bibliography"))
  let frontmatter=have or filled(candidate)
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,[(Continued)]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{[Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:38mm,right:25mm),numbering:none,header:none,footer:none,footer-descent:10pt)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  let centered(b,size:12pt,bold:false)=align(center,text(size:size,top-edge:size,weight:if bold{"bold"}else{"regular"},b))
  let emblem()=if filled(slot("emblem")){
    show figure:it=>it.body
    align(center,block(width:1.25in,slot("emblem")))
  }
  let cover(outer:false)={
    centered(upper(title),size:if outer{20pt}else{18pt},bold:true)
    v(1fr)
    if research{
      centered([A THESIS],bold:true)
      v(7mm)
      if filled(candidate){
        centered(emph[submitted by])
        v(7mm)
        centered(upper(candidate),size:14pt,bold:true)
      }
      v(14mm)
      centered(emph[for the award of the degree])
      centered(emph[of])
      v(5mm)
      centered(upper(degree),size:14pt,bold:true)
    }else{
      centered([A thesis submitted in partial fulfillment of the requirements for])
      centered([the award of the degree of])
      v(6mm)
      centered(short,size:14pt,bold:true)
      if filled(if degree-key=="btech"{dept}else{specialization}){
        centered([in])
        centered(if degree-key=="btech"{dept}else{specialization},size:14pt,bold:true)
      }
      v(1fr)
      if filled(candidate){
        centered([By])
        centered([#upper(candidate)#if degree-key=="btech" and filled(roll){[ (#roll)]}],size:14pt,bold:true)
      }
    }
    v(1fr)
    if filled(slot("emblem")){emblem();v(5mm)}
    if filled(dept){centered(upper(dept),size:if research{14pt}else{16pt},bold:true)}
    centered([NATIONAL INSTITUTE OF TECHNOLOGY],size:if research{14pt}else{16pt},bold:true)
    centered([TIRUCHIRAPALLI-620015],size:if research{14pt}else{16pt},bold:true)
    if filled(val("date")){v(4mm);centered(upper(val("date")),size:14pt,bold:true)}
    v(8mm)
  }
  cover(outer:true)
  if frontmatter{
    pagebreak(weak:true)
    counter(page).update(1)
    cover()
    pagebreak(weak:true)
  }
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set page(numbering:if frontmatter{"i"}else{none},footer:if frontmatter{folio("i")}else{none})
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:true)
  let signature(role,name:"")=align(center,{
    set par(leading:4pt,spacing:4pt,justify:false)
    line(length:42mm,stroke:.5pt)
    linebreak()
    if filled(name){strong(name);linebreak()}
    role
  })
  if named and filled(slot("dedication")){
    set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
    align(center+horizon,slot("dedication"))
    pagebreak(weak:true)
  }
  if named and filled(candidate){
    centered([BONAFIDE CERTIFICATE],size:14pt,bold:true)
    v(10mm)
    if filled(slot("bonafide")){slot("bonafide")}else{
      [This is to certify that #if filled(title){[the project titled #strong(upper(title))]}else{[this project]} is a bonafide record of the work done by]
      v(8mm)
      centered([#candidate#if filled(roll){[ (#roll)]}],bold:true)
      v(8mm)
      [in partial fulfillment of the requirements for the award of the degree of #degree#if filled(specialization){[ in #specialization]} of the #strong[NATIONAL INSTITUTE OF TECHNOLOGY, TIRUCHIRAPPALLI]#if filled(val("academic_year")){[ during the year #val("academic_year")]}.]
    }
    v(1fr)
    grid(columns:(1fr,1fr),column-gutter:8mm,align:left+top,
      signature([Guide],name:guide),
      signature([Head of the Department],name:val("head")))
    v(1fr)
    [Project Viva-voce held on #val("viva_date")]
    v(1fr)
    grid(columns:(1fr,1fr),column-gutter:8mm,align:left+top,
      signature([Internal Examiner],name:val("internal_examiner")),
      signature([External Examiner],name:val("external_examiner")))
    v(12mm)
    if research{
      pagebreak(weak:true)
      centered([THESIS CERTIFICATE],size:14pt,bold:true)
      v(10mm)
      if filled(slot("certificate")){slot("certificate")}else{
        [This is to certify that #if filled(title){[the thesis entitled #strong(upper(title))]}else{[this thesis]} submitted by #strong(candidate) to the National Institute of Technology, Tiruchirappalli for the award of the degree of #strong(degree) is a bonafide record of research work carried out by the candidate under my/our supervision. The contents of this thesis, in full or in parts, have not been submitted to any other Institute or University for the award of any degree or diploma.]
      }
      v(1fr)
      let guide-block(name,role,details)={
        line(length:50mm,stroke:.5pt)
        parbreak()
        if filled(name){strong(name);parbreak()}
        [#role]
        parbreak()
        if filled(details){details}else{
          if filled(dept){dept;parbreak()}
          [National Institute of Technology]
          parbreak()
          [Tiruchirappalli-620 015. India.]
        }
      }
      grid(columns:(1fr,1.3fr),column-gutter:8mm,align:left+top,{
        [Tiruchirappalli-620 015.]
        parbreak()
        [Date: #val("sign_date")]
      },guide-block(guide,[Guide],val("supervisor_details")))
      v(1fr)
      if filled(co){
        grid(columns:(1fr,1.3fr),column-gutter:8mm,align:left+top,[],guide-block(co,[Co-Guide],val("co_details")))
      }
      v(10mm)
    }
  }
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
  let section(b,body,listed:true,deep:false,doubled:false)={
    pagebreak(weak:true)
    if deep{v(25.8mm)}
    {
      show heading.where(level:1):set align(center)
      show heading.where(level:1):set text(size:14pt,top-edge:14pt)
      if doubled{
        show heading:set block(above:12pt,below:12pt,sticky:true)
        set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:true)
        heading(numbering:none,outlined:listed,b)
        parbreak()
        body
      }else{
        heading(numbering:none,outlined:listed,b)
        parbreak()
        body
      }
    }
  }
  if filled(slot("abstract")){
    section([ABSTRACT],{
      set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:true)
      slot("abstract")
      if filled(meta.keywords){parbreak();[#emph[Keywords:] #meta.keywords]}
    },doubled:true)
  }
  if named and filled(slot("acknowledgements")){section([ACKNOWLEDGEMENTS],slot("acknowledgements"))}
  if have{
    section([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
      show outline.entry.where(level:1):set text(weight:"bold")
      show outline.entry.where(level:1):it=>block(width:100%,link(it.element.location(),{
        if it.element.numbering!=none{
          if it.element.numbering=="A.1.1.1"{[APPENDIX #it.prefix()]}else{[CHAPTER #it.prefix()]}
          h(.5em)
        }
        upper(it.body())
        h(.5em)
        box(width:1fr,repeat(gap:.2em,[.]))
        h(.5em)
        it.page()
      }))
      outline(title:none,target:heading.where(outlined:true),depth:4)
    },deep:true)
    context{
      if query(figure.where(kind:table)).len()>0{section([LIST OF TABLES],outline(title:none,target:figure.where(kind:table)),deep:true)}
      if query(figure.where(kind:image)).len()>0{section([LIST OF FIGURES],outline(title:none,target:figure.where(kind:image)),deep:true)}
    }
    if filled(slot("abbreviations")){section([ABBREVIATIONS],slot("abbreviations"),deep:true)}
    if filled(slot("symbols")){section([NOTATIONS],slot("symbols"),deep:true)}
    if filled(slot("nomenclature")){section([NOMENCLATURE],slot("nomenclature"),deep:true)}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if have{"1"}else{none},footer:if have{folio("1")}else{none})
  set par(first-line-indent:1em,leading:8.7pt,spacing:8.7pt,justify:true)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set text(size:12pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  // The source sample is a bordered table, not a three-line-only table.
  set table(align:left+top,inset:(left:4pt,right:4pt,top:4pt,bottom:7pt),stroke:.5pt)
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
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      reset()
      centered([CHAPTER #counter(heading).display("1")],size:14pt,bold:true)
      centered(upper(it.body),size:14pt,bold:true)
    }
    show heading.where(level:2):it=>{
      align(left,[#counter(heading).display("1.1") #upper(it.body)])
    }
    slot("body")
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
      v(25.8mm)
      centered([APPENDIX #counter(heading).display("A")],size:14pt,bold:true)
      centered(upper(it.body),size:14pt,bold:true)
    }
    slot("appendix")
  }
  if filled(slot("bibliography")){
    section([REFERENCES],{
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
      render-bib(slot("bibliography"),hanging-indent:18pt)
    })
  }
  if research{
    if named and filled(slot("publications")){section([LIST OF PAPERS BASED ON THESIS],slot("publications"))}
    if named and filled(slot("vita")){section([BRIEF CURRICULUM VITAE],slot("vita"))}
    if named and filled(slot("committee")){section([DOCTORAL COMMITTEE],slot("committee"))}
  }
}
