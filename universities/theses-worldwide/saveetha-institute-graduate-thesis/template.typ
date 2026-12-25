#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:)) = {
  let val(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0 {meta.authors.first().name} else {""}
  let guide=if named {val("supervisor")} else {""}
  let co=if named {val("co_supervisor")} else {""}
  let title=meta.title
  let have=filled(slot("body")) or filled(slot("abstract")) or filled(slot("appendix")) or filled(slot("bibliography"))
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,[(Continued)]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{[PhD Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(left:5cm,right:2.5cm,top:2.5cm,bottom:2.5cm),numbering:none,header:none,footer:none)
  set text(font:latin-sans,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:3pt,spacing:6pt,justify:true)
  let centerline(content,size:12pt,bold:false)=align(center,text(size:size,weight:if bold{"bold"}else{"regular"},content))
  {
    set par(leading:6pt,spacing:6pt,justify:false)
    v(18mm)
    centerline(upper(title),size:16pt,bold:true)
    v(1fr)
    centerline([A thesis submitted in partial fulfilment of the requirements for the degree of])
    v(8mm)
    centerline([DOCTOR OF PHILOSOPHY],bold:true,size:14pt)
    if filled(val("discipline")){centerline(val("discipline"),bold:true)}
    if filled(candidate){
      v(16mm)
      centerline([Submitted by])
      centerline(upper(candidate),bold:true,size:14pt)
      if filled(val("registration")){centerline([Registration No. #val("registration")])}
    }
    if filled(guide){
      v(12mm)
      centerline([Under the supervision of])
      centerline(guide,bold:true)
      if filled(co){centerline(co,bold:true)}
    }
    v(1fr)
    if filled(val("school")){centerline(upper(val("school")),bold:true)}
    centerline([SAVEETHA INSTITUTE OF MEDICAL AND TECHNICAL SCIENCES],size:14pt,bold:true)
    centerline([(Deemed to be University)])
    centerline([Saveetha Nagar, Thandalam, Chennai – 602105])
    if filled(val("month_year")){v(6mm);centerline(upper(val("month_year")),bold:true)}
    v(12mm)
  }
  let frontmatter=have or filled(candidate)
  if frontmatter{pagebreak(weak:true);counter(page).update(2)}
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set page(numbering:if frontmatter{"i"}else{none},footer:if frontmatter{folio("i")}else{none})
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading:set block(above:3pt,below:3pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  let front(label,content,outlined:false,first:false)={
    if not first {pagebreak(weak:true)}
    {
      show heading.where(level:1):set align(center)
      heading(numbering:none,outlined:outlined,label)
      parbreak()
      content
    }
  }
  let signature(name,role,detail:none)={
    set par(justify:false,leading:3pt,spacing:3pt)
    line(length:48mm,stroke:.5pt)
    linebreak()
    if filled(name){name;linebreak()}
    role
    if filled(detail){linebreak();detail}
  }
  if named and filled(candidate){
    front([CERTIFICATE],{
      if filled(slot("certificate")){slot("certificate")}else{
        [This is to certify that the thesis#if filled(title){[ entitled “#title”]}, submitted by #candidate#if filled(val("registration")){[ (Registration No. #val("registration"))]}, is submitted for the degree of Doctor of Philosophy at Saveetha Institute of Medical and Technical Sciences.]
        parbreak()
        [The research reported in this thesis is the scholar’s original work and was completed under the supervision of the undersigned.]
      }
      v(24mm)
      grid(columns:(1fr,1fr),column-gutter:6mm,align:left+top,
        signature(guide,[Supervisor],detail:val("supervisor_details")),
        signature(co,[Co-supervisor / Academic authority]))
      v(10mm)
      [Place: #val("place")]
      parbreak()
      [Date: #val("date")]
    },first:true)
    front([DECLARATION],{
      if filled(slot("declaration")){slot("declaration")}else{
        [I, #candidate, declare that #if filled(title){[the thesis entitled “#title”]}else{[this thesis]} is my original work submitted for the degree of Doctor of Philosophy at Saveetha Institute of Medical and Technical Sciences. All sources used have been acknowledged. The work has not previously been submitted for another degree.]
      }
      v(28mm)
      align(right,signature(candidate,[Research Scholar]))
      v(8mm)
      [Place: #val("place")]
      parbreak()
      [Date: #val("date")]
    })
  }
  if named and filled(slot("acknowledgements")){
    front([ACKNOWLEDGEMENT],slot("acknowledgements"),first:not filled(candidate))
  }
  if filled(slot("abstract")){
    front([ABSTRACT],{
      slot("abstract")
      if filled(meta.keywords){parbreak();[#strong[Keywords:] #meta.keywords]}
    },outlined:true,first:not (filled(candidate) or (named and filled(slot("acknowledgements")))))
  }
  if have{
    front([TABLE OF CONTENTS],{
      show outline.entry:set par(leading:3pt,spacing:3pt,justify:false)
      outline(title:none,depth:4,target:heading.where(outlined:true))
    },first:not (filled(candidate) or filled(slot("abstract")) or (named and filled(slot("acknowledgements")))))
    context {
      if query(figure.where(kind:table)).len()>0{
        front([LIST OF TABLES],outline(title:none,target:figure.where(kind:table)),outlined:true)
      }
      if query(figure.where(kind:image)).len()>0{
        front([LIST OF FIGURES],outline(title:none,target:figure.where(kind:image)),outlined:true)
      }
    }
    if filled(slot("abbreviations")){
      front([LIST OF ABBREVIATIONS],slot("abbreviations"),outlined:true)
    }
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if have{"1"}else{none},footer:if have{folio("1")}else{none})
  set par(first-line-indent:0pt,leading:3pt,spacing:10.5pt,justify:true)
  show heading:set block(above:18pt,below:3pt,sticky:true)
  set figure(numbering:n=>[#counter(heading).get().first().#n], gap:6pt)
  show figure:set block(above:9pt,below:9pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let chapter(it,appendix:false)={
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    centerline([#if appendix{[APPENDIX]}else{[CHAPTER]} #counter(heading).display(if appendix{"A"}else{"1"})],bold:true)
    v(3pt)
    centerline(upper(it.body),bold:true)
  }
  if filled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>chapter(it)
    slot("body")
  }
  if filled(slot("bibliography")){
    front([REFERENCES],{
      set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
      render-bib(slot("bibliography"),hanging-indent:18pt)
    },outlined:true)
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    show heading.where(level:1):it=>chapter(it,appendix:true)
    slot("appendix")
  }
  if named and filled(slot("publications")){
    front([PUBLICATIONS],slot("publications"),outlined:true)
  }
}
