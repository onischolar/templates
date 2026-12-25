#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:)) = {
  let val(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let title=meta.title
  let guide=if named{val("supervisor")}else{""}
  let co=if named{val("co_supervisor")}else{""}
  let reg=if named{val("registration")}else{""}
  let dept=val("department")
  let area=val("discipline")
  let have=filled(slot("body")) or filled(slot("abstract")) or filled(slot("appendix")) or filled(slot("bibliography"))
  let uni=[SIKSHA ‘O’ ANUSANDHAN]
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,[(Continued)]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{[PhD Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:20mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
  let centered(b,size:12pt,bold:false)=align(center,text(size:size,weight:if bold{"bold"}else{"regular"},b))
  let institution()={
    if filled(dept){centered(upper(dept),size:14pt,bold:true)}
    centered(uni,size:16pt,bold:true)
    centered([(Deemed to be University)],size:14pt)
    centered([Bhubaneswar, Odisha, India],size:14pt)
    if filled(val("year")){v(5mm);centered(str(val("year")),size:14pt,bold:true)}
  }
  let guideblock(name,role,detail:none)={
    set par(leading:4pt,spacing:4pt,justify:false)
    align(center,{
      if filled(name){strong(name);linebreak()}
      role
      if filled(detail){linebreak();detail}
    })
  }
  let signature(name,role,detail:none)={
    align(center,{
      line(length:45mm,stroke:.5pt)
      linebreak()
      guideblock(name,role,detail:detail)
    })
  }
  {
    set par(leading:7pt,spacing:7pt,justify:false)
    v(18mm)
    centered(upper(title),size:20pt,bold:true)
    v(1fr)
    if filled(candidate){centered(candidate,size:16pt,bold:true)}
    if filled(reg){centered([Registration No. #reg],size:14pt)}
    v(1fr)
    institution()
    v(13mm)
  }
  let frontmatter=have or filled(candidate)
  if frontmatter{
    pagebreak(weak:true)
    {
      set par(leading:6pt,spacing:6pt,justify:false)
      centered(upper(title),size:18pt,bold:true)
      v(12mm)
      centered([Thesis submitted in partial fulfillment of the requirements],size:14pt,bold:true)
      centered([for the award of the degree of Doctor of Philosophy#if filled(area){[ in]}],size:14pt,bold:true)
      if filled(area){centered(area,size:14pt,bold:true)}
      v(12mm)
      if filled(candidate){
        centered([Submitted by])
        centered(candidate,size:14pt,bold:true)
        if filled(reg){centered([Registration Number: #reg])}
      }
      if named and (filled(guide) or filled(co)){
        v(12mm)
        centered([Under the Supervision of],bold:true)
        if filled(co){
          grid(columns:(1fr,1fr),column-gutter:8mm,align:center+top,
            guideblock(co,[(Co-supervisor)],detail:val("co_details")),
            guideblock(guide,[(Supervisor)],detail:val("supervisor_details")))
        }else{guideblock(guide,[(Supervisor)],detail:val("supervisor_details"))}
      }
      v(1fr)
      institution()
      v(9mm)
    }
    pagebreak(weak:true)
    counter(page).update(1)
  }
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set page(numbering:if frontmatter{"i"}else{none},footer:if frontmatter{folio("i")}else{none})
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  let front(label,b,outlined:true,first:false)={
    if not first{pagebreak(weak:true)}
    {
      show heading.where(level:1):set align(center)
      heading(numbering:none,outlined:outlined,label)
      parbreak()
      b
    }
  }
  let place-date()={
    [Date: #val("date")]
    parbreak()
    [Place: #val("place")]
  }
  if named and filled(candidate){
    front([CERTIFICATE],{
      if filled(slot("certificate")){slot("certificate")}else{
        [This is to certify that #if filled(title){[the thesis entitled “#title”]}else{[this thesis]}, submitted by #candidate#if filled(reg){[ (Registration Number #reg)]}, in partial fulfillment of the requirements for the award of the degree of Doctor of Philosophy#if filled(area){[ in #area]} from Siksha ‘O’ Anusandhan (Deemed to be University), represents original independent research carried out under my/our supervision. The work has not been submitted elsewhere for another degree or diploma.]
        parbreak()
        [In my/our opinion, the thesis meets the requirements for submission under the applicable university regulations.]
      }
      v(20mm)
      if filled(co){
        grid(columns:(1fr,1fr),column-gutter:8mm,align:center+top,
          signature(co,[(Co-supervisor)],detail:val("co_details")),
          signature(guide,[(Supervisor)],detail:val("supervisor_details")))
      }else{align(right,signature(guide,[(Supervisor)],detail:val("supervisor_details")))}
      v(10mm)
      [Date: #val("date")]
    },first:true)
    front([DECLARATION],{
      if filled(slot("declaration")){slot("declaration")}else{
        [I, #candidate, declare that #if filled(title){[the thesis entitled “#title”]}else{[this thesis]} submitted to Siksha ‘O’ Anusandhan (Deemed to be University) for the degree of Doctor of Philosophy#if filled(area){[ in #area]} is my original work. It has not previously been submitted in whole or in part for a degree or diploma elsewhere. All contributions and sources have been acknowledged.]
        parbreak()
        [I confirm that the work complies with the University’s academic integrity requirements.]
      }
      v(26mm)
      grid(columns:(1fr,1fr),column-gutter:8mm,align:(left+top,right+top),place-date(),{
        line(length:48mm,stroke:.5pt)
        linebreak()
        candidate
        if filled(reg){linebreak();[Reg. No. #reg]}
      })
    })
    front([APPROVAL SHEET],{
      if filled(slot("approval")){slot("approval")}else{
        [The thesis#if filled(title){[ entitled “#title”]}, submitted by #candidate#if filled(reg){[ (Registration No. #reg)]}, is presented for approval for the degree of Doctor of Philosophy#if filled(area){[ in #area]} under Siksha ‘O’ Anusandhan (Deemed to be University), Bhubaneswar, Odisha, India.]
        v(16mm)
        align(right,signature("",[Examiners]))
        v(16mm)
        align(right,signature(guide,[Supervisor(s)]))
        v(16mm)
        align(right,signature(val("chair"),[Chairman]))
        v(12mm)
        place-date()
      }
    })
  }
  if named and filled(slot("acknowledgements")){
    front([ACKNOWLEDGEMENT],{
      slot("acknowledgements")
      if filled(candidate){
        v(10mm)
        grid(columns:(1fr,1fr),align:(left+top,right+top),place-date(),{
          candidate
          if filled(reg){linebreak();[Reg. No. #reg]}
        })
      }
    },first:not filled(candidate))
  }
  if filled(slot("abstract")){
    front([ABSTRACT],{
      slot("abstract")
      if filled(meta.keywords){parbreak();[#strong[Keywords:] #meta.keywords]}
    },first:not(filled(candidate) or (named and filled(slot("acknowledgements")))))
  }
  if have{
    front([CONTENTS],{
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      grid(columns:(1fr,20mm),align:(left,center),strong[Descriptions],strong[Page No.])
      line(length:100%,stroke:.5pt)
      outline(title:none,target:heading.where(outlined:true),depth:4)
    },outlined:false,first:not(filled(candidate) or filled(slot("acknowledgements")) or filled(slot("abstract"))))
    context{
      if query(figure.where(kind:table)).len()>0{front([LIST OF TABLES],outline(title:none,target:figure.where(kind:table)))}
      if query(figure.where(kind:image)).len()>0{front([LIST OF FIGURES],outline(title:none,target:figure.where(kind:image)))}
    }
    if filled(slot("symbols")){front([LIST OF SYMBOLS],slot("symbols"))}
    if filled(slot("abbreviations")){front([LIST OF ABBREVIATIONS],slot("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if have{"1"}else{none},footer:if have{folio("1")}else{none})
  set par(first-line-indent:8mm,leading:6pt,spacing:6pt,justify:true)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let chapter(it,appendix:false)={
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    centered([#if appendix{[Appendix]}else{[Chapter –]} #counter(heading).display(if appendix{"A"}else{"1"})],bold:true)
    centered(it.body,bold:true)
  }
  if filled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Chapter #n.pos().first():]}else{numbering("1.1.1.1",..n.pos())})
    show heading.where(level:1):it=>chapter(it)
    slot("body")
  }
  if filled(slot("bibliography")){
    front([REFERENCES],{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      render-bib(slot("bibliography"),hanging-indent:18pt)
    })
  }
  if named and filled(slot("publications")){front([LIST OF PUBLICATIONS],slot("publications"))}
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    show heading.where(level:1):it=>chapter(it,appendix:true)
    slot("appendix")
  }
}
