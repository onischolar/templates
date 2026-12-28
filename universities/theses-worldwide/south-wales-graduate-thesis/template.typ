#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none {d} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named {m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)} else {()}
  let degree=m("degree",d:"Doctor of Philosophy")
  let welsh=m("thesis_language",d:"en")=="cy"
  let tr(en,cy)=if welsh {cy} else {en}
  let degrees=(
    "Doctor of Philosophy":"Doethur mewn Athroniaeth",
    "Doctor of Business Administration":"Doethur mewn Gweinyddu Busnes",
    "Doctor of Counselling Psychology":"Doethur mewn Seicoleg Cwnsela",
    "Master of Philosophy":"Meistr mewn Athroniaeth",
    "Master of Arts by Research":"Meistr yn y Celfyddydau drwy Ymchwil",
    "Master of Science by Research":"Meistr mewn Gwyddoniaeth drwy Ymchwil",
  )
  let award=if welsh {degrees.at(degree,default:degree)} else {degree}
  let printed=m("print_mode",d:"digital")=="print"
  let tnr=m("font_choice",d:"arial")=="times"
  let face=if tnr {("Times New Roman",) + latin-serif} else {("Arial",) + latin-sans}
  let fs=if tnr {12pt} else {11pt}
  let lead=if m("line_spacing",d:"1.5")=="2" {fs*1.3} else {fs*.725}
  let gap=lead+6pt
  let flip()=pagebreak(weak:true)
  set document(title:if has(m("title")) {m("title")} else {"University of South Wales Research Degree Thesis"},author:names)
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:20mm,bottom:20mm),numbering:none,number-align:center+bottom)
  set text(font:face,size:fs,lang:if welsh {"cy"} else {"en"},region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  align(center,{
    set text(font:("Arial",) + latin-sans,size:12pt)
    set par(leading:3pt,spacing:10pt)
    v(46mm)
    if has(m("title")) {block(width:100%,upper(m("title")))}
    v(18mm)
    if names.len()>0 {upper(names.join(", "))}
    v(15mm)
    block(width:100%,tr(
      [A submission presented in partial fulfilment of the requirements of the University of South Wales / Prifysgol De Cymru for the degree of #award],
      [Cyflwyniad er cyflawni'n rhannol ofynion Prifysgol De Cymru / University of South Wales ar gyfer gradd #award],
    ))
    if has(m("collaborating_establishment")) {
      v(15mm)
      tr([This study was carried out in collaboration with #m("collaborating_establishment")],[Cynhaliwyd yr astudiaeth hon mewn cydweithrediad â #m("collaborating_establishment")])
    }
    v(17mm)
    if has(m("submission_date")) {m("submission_date")}
  })
  if has(s("abstract")) or has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("acknowledgements")) {
    flip()
    counter(page).update(1)
  }
  set page(numbering:"i")
  let front-title(t,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:h=>block(width:100%,sticky:true,above:0pt,below:gap,text(size:14pt,weight:"bold",h.body))
    heading(t)
  }
  let part(t,c)=if has(c){
    flip()
    front-title(t)
    c
  }
  if named {part(tr([Acknowledgements],[Diolchiadau]),s("acknowledgements"))}
  part(tr([Abstract],[Crynodeb]),s("abstract"))
  context if query(heading.where(outlined:true)).len()>0 {
    flip()
    front-title(tr([Table of Contents],[Tabl Cynnwys]),listed:false)
    show outline.entry:e=>block(width:100%,above:if e.level==1 {6pt} else {0pt},below:2pt,e)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,t) in ((image,tr([List of Figures],[Rhestr o Ffigurau])),(table,tr([List of Tables],[Rhestr o Dablau]))) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none) {
      flip()
      front-title(t)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  part(tr([Supplementary Materials],[Deunyddiau atodol]),s("additional_material"))
  part(tr([List of Abbreviations],[Rhestr o Dalfyriadau]),s("abbreviations"))
  if named {
    part(tr([Copyright Declaration],[Datganiad Hawlfraint]),s("copyright_declaration"))
    part(tr([Declaration of Originality],[Datganiad Gwreiddioldeb]),s("declaration"))
  }
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    flip()
    counter(page).update(1)
    set page(numbering:"1",footer:context {
      let pos=here().page()
      let starts=query(<usw-recto-before>)
      let ends=query(<usw-recto-after>)
      let empty-sheet=starts.zip(ends).any(pair=>pair.at(0).location().page() < pos and pos < pair.at(1).location().page())
      if not empty-sheet {align(center,counter(page).display("1"))}
    })
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:tr([Section],[Adran]))
    show heading:set block(sticky:true,above:gap+3pt,below:gap)
    show heading.where(level:1):h=>{
      if printed {
        [#metadata(none)<usw-recto-before>]
        pagebreak(weak:true,to:"odd")
        [#metadata(none)<usw-recto-after>]
      } else {flip()}
      block(width:100%,sticky:true,above:0pt,below:gap,text(size:15pt,weight:"bold",h))
    }
    show heading.where(level:2):set text(size:13pt,weight:"bold")
    show heading.where(level:3):set text(size:fs,weight:"bold")
    show heading.where(level:4):set text(size:fs,weight:"bold",style:"italic")
    set figure(gap:8pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:lead,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:image):set figure(supplement:tr([Figure],[Ffigur]))
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:11pt)
    show footnote.entry:set par(leading:0pt,spacing:2pt)
    show quote.where(block:true):set par(leading:0pt,spacing:3pt)
    if has(s("body")) {s("body")}
    if has(s("bibliography")) {
      heading(numbering:none,tr([References],[Cyfeiriadau]))
      render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:gap,hanging-indent:.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {tr("Appendix ","Atodiad ")+numbering("A",ns.pos().first())} else {numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:tr([Appendix],[Atodiad]))
      s("appendix")
    }
  }
}
