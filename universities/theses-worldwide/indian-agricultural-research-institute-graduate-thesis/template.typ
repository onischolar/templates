#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:)) = {
  let val(k,default:"")=meta.at(k,default:default)
  let slot(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let title=meta.title
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree-key=val("degree",default:"msc")
  let degree=("msc":"MASTER OF SCIENCE","mtech":"MASTER OF TECHNOLOGY","phd":"DOCTOR OF PHILOSOPHY").at(val("degree",default:"msc"),default:"MASTER OF SCIENCE")
  let doctoral=degree-key=="phd"
  let guide=if named{val("chair")}else{""}
  let area=val("discipline")
  let division=val("division")
  let have=filled(slot("body")) or filled(slot("abstract")) or filled(slot("abstract_hi")) or filled(slot("appendix")) or filled(slot("bibliography"))
  let uni=[ICAR–INDIAN AGRICULTURAL RESEARCH INSTITUTE]
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,[(Continued)]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{[Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:40mm,right:25mm),header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:true)
  let centered(b,size:12pt,bold:false)=align(center,text(size:size,weight:if bold{"bold"}else{"regular"},b))
  let emblem()={
    if val("emblem",default:"show")=="show" and filled(slot("emblem")){
      show figure:it=>it.body
      align(center,block(width:42mm,slot("emblem")))
    }
  }
  {
    set par(leading:7pt,spacing:7pt,justify:false)
    v(18mm)
    if filled(val("title_hi")){centered(text(lang:"hi",font:latin-serif,val("title_hi")),size:16pt,bold:true)}
    centered(title,size:16pt,bold:true)
    v(1fr)
    if filled(candidate){
      if filled(val("name_hi")){centered(text(lang:"hi",font:latin-serif,val("name_hi")),size:14pt,bold:true)}
      centered(candidate,size:14pt,bold:true)
    }
    if named and filled(val("registration")){centered(val("registration"),bold:true)}
    v(12mm)
    emblem()
    v(1fr)
    if filled(division){centered(upper(division),size:14pt,bold:true)}
    centered(uni,size:14pt,bold:true)
    centered([NEW DELHI–110012],size:14pt,bold:true)
    if filled(val("year")){v(6mm);centered(str(val("year")),size:14pt,bold:true)}
    v(14mm)
  }
  let frontmatter=have or filled(candidate)
  if frontmatter{pagebreak(weak:true)}
  if frontmatter{
    set par(leading:6pt,spacing:6pt,justify:false)
    centered(title,size:16pt,bold:true)
    if filled(candidate){v(5mm);centered([By]);centered(upper(candidate),size:14pt,bold:true)}
    v(7mm)
    centered([A Thesis],size:14pt,bold:true)
    centered([Submitted to the Faculty of Post-Graduate School,])
    centered([ICAR–Indian Agricultural Research Institute, New Delhi])
    centered([in partial fulfilment of the requirements])
    centered([for the award of the degree of])
    v(6mm)
    centered(degree,size:14pt,bold:true)
    if filled(area){centered([in]);centered(upper(area),size:14pt,bold:true)}
    if filled(val("year")){v(4mm);centered(str(val("year")),size:14pt,bold:true)}
    if named{
      let committee=()
      if filled(guide){committee.push(([Chairman],guide))}
      if filled(val("co_chair")){committee.push(([Co-Chairman],val("co_chair")))}
      if filled(val("members")){
        for person in val("members").split(regex(";\\s*")).filter(s=>s!=""){committee.push(([Member],person))}
      }
      if committee.len()>0{
        v(10mm)
        strong[Approved by:]
        grid(columns:(34mm,1fr,40mm),column-gutter:3mm,row-gutter:7mm,align:left+top,
          ..committee.map(pair=>(pair.at(0),pair.at(1),line(length:38mm,stroke:.5pt))).flatten())
      }
    }
  }
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  let front(label,body,outlined:false,pretitle:none)={
    pagebreak(weak:true)
    {
      show heading.where(level:1):set align(center)
      if filled(pretitle){
        centered(pretitle,bold:true)
        line(length:100%,stroke:.5pt)
        v(3pt)
      }
      heading(numbering:none,outlined:outlined,label)
      parbreak()
      body
    }
  }
  if named and filled(candidate){
    pagebreak(weak:true)
    if filled(division){centered(upper(division),bold:true)}
    centered(uni,bold:true)
    centered([NEW DELHI–110012],bold:true)
    v(8mm)
    centered([CERTIFICATE],bold:true)
    if filled(slot("certificate")){slot("certificate")}else{
      [This is to certify that #if filled(title){[the thesis entitled “#title”]}else{[this thesis]} submitted to the Post-Graduate School of the ICAR–Indian Agricultural Research Institute, New Delhi, in partial fulfilment of the requirements for the award of the degree of #degree#if filled(area){[ in #area]}, embodies the original research work carried out by #candidate#if filled(val("registration")){[ (Roll No. #val("registration"))]} under my supervision. No part of this thesis has been submitted for another degree or diploma. All assistance and sources used in the work have been acknowledged.]
    }
    v(22mm)
    grid(columns:(1fr,1fr),column-gutter:10mm,align:(left+top,right+top),{
      [Place: #val("place")]
      parbreak()
      [Date: #val("date")]
    },{
      line(length:45mm,stroke:.5pt)
      linebreak()
      if filled(guide){[#guide];linebreak()}
      [Chairman]
      linebreak()
      [Advisory Committee]
      if filled(val("chair_details")){linebreak();val("chair_details")}
    })
  }
  if named and filled(slot("acknowledgements")){
    front([ACKNOWLEDGEMENTS],{
      slot("acknowledgements")
      v(8mm)
      if filled(candidate){align(right,[(#candidate)])}
    })
  }
  if named and filled(slot("dedication")){pagebreak(weak:true);align(center+horizon,slot("dedication"))}
  if have{
    front([CONTENTS],{
      show outline.entry:set outline.entry(fill:none)
      set par(leading:6pt,spacing:6pt,justify:false)
      grid(columns:(24mm,1fr,22mm),column-gutter:3mm,align:(center+top,left+top,center+top),strong[Chapter No.],strong[Chapters],strong[Page No.])
      line(length:100%,stroke:.5pt)
      show outline.entry:it=>link(it.element.location(),grid(columns:(24mm,1fr,22mm),column-gutter:3mm,align:(center+top,left+top,center+top),
        if it.element.numbering!=none{it.prefix()}else{[]},it.body(),it.page()))
      outline(title:none,target:heading.where(outlined:true),depth:1)
    })
    context{
      if query(figure.where(kind:table)).len()>0{front([LIST OF TABLES],outline(title:none,target:figure.where(kind:table)))}
      if query(figure.where(kind:image)).len()>0{front([LIST OF FIGURES],outline(title:none,target:figure.where(kind:image)))}
    }
    if filled(slot("abbreviations")){front([ACRONYMS],slot("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  let folio(fmt)=context align(center,move(dx:-7.5mm,text(size:11pt,top-edge:11pt,counter(page).display(fmt))))
  set page(numbering:if have{"1"}else{none},header:none,footer:if have{folio("1")}else{none},footer-descent:8pt)
  set par(first-line-indent:12mm,leading:8.7pt,spacing:8.7pt,justify:true)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let chapter(it)={
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    centered([CHAPTER #counter(heading).display("1")],bold:true)
    centered(upper(it.body),bold:true)
  }
  if filled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>chapter(it)
    slot("body")
  }
  if filled(slot("abstract")) or filled(slot("abstract_hi")){
    if doctoral{
      pagebreak(weak:true)
      counter(page).update(1)
    }
    set page(numbering:if doctoral{"a"}else{"1"},footer:if doctoral{folio("a")}else{folio("1")})
    if filled(slot("abstract")){
      front([ABSTRACT],{
        slot("abstract")
        if filled(meta.keywords){parbreak();[#strong[Keywords:] #meta.keywords]}
      },outlined:true,pretitle:if degree-key=="msc"{title}else{none})
    }
    if filled(slot("abstract_hi")){
      front(text(lang:"hi",font:latin-serif,[सारांश]),text(lang:"hi",font:latin-serif,slot("abstract_hi")),outlined:true,pretitle:if degree-key=="msc" and filled(val("title_hi")){text(lang:"hi",font:latin-serif,val("title_hi"))}else{none})
    }
  }
  let roman=filled(slot("bibliography"))
  if roman{pagebreak(weak:true);counter(page).update(1)}
  set page(numbering:if roman{"i"}else{if have{"1"}else{none}},header:none,footer:if roman{folio("i")}else{if have{folio("1")}else{none}})
  if roman{
    {
      show heading.where(level:1):set align(center)
      heading(numbering:none,outlined:true,[BIBLIOGRAPHY])
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
      render-bib(slot("bibliography"),hanging-indent:18pt)
    }
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      centered([APPENDIX #counter(heading).display("A")],bold:true)
      centered(upper(it.body),bold:true)
    }
    slot("appendix")
  }
}
