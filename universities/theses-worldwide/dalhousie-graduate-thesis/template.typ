#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let selected=m("degree",d:"Doctor of Philosophy")
  let degree=if selected=="Other degree" and has(m("degree_title")){m("degree_title")}else{selected}
  let font=if m("font_family",d:"serif")=="sans"{("Arial",)+latin-sans}else{latin-serif}
  let sz=int(m("body_size",d:"12"))*1pt
  let lead=if m("spacing",d:"2")=="2"{sz*1.3}else{sz*.725}
  let fr=m("lang_code",d:"en")=="fr"
  let tr(en,frtext)=if fr{frtext}else{en}
  set document(title:m("title"),author:names)
  set text(font:font,size:sz,lang:if fr{"fr"}else{"en"},region:"CA",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none,footer-descent:10%)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0.5in)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
    v(.55fr)
    if has(m("title")){block(width:100%,text(size:22pt,m("title")))}
    v(.4fr)
    if names.len()>0{[By];v(.25fr);names.join(", ")}
    v(.48fr)
    [Submitted in partial fulfillment of the requirements]
    parbreak()
    [for the degree of #degree]
    v(.35fr)
    [at]
    parbreak()
    [Dalhousie University]
    parbreak()
    [Halifax, Nova Scotia]
    if has(m("submission_date")){parbreak();m("submission_date")}
    v(.45fr)
    block(width:3in,[Dalhousie is located on Mi’kma’ki, the ancestral and unceded territory of the Mi’kmaq. We are all Treaty people.])
    v(.45fr)
    if named and names.len()>0{[© Copyright by #names.join(", ")#if has(m("copyright_year")){[, #m("copyright_year")]}]}
    v(.25fr)
  })
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(2)}
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:12pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);set par(first-line-indent:0pt);body}
  if named and has(s("dedication")){fresh();front-title(tr([Dedication],[Dédicace]),listed:false);s("dedication")}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title(tr([Table of Contents],[Table des matières]),listed:false)
    set text(size:12pt)
    set par(leading:0pt,spacing:lead,first-line-indent:0pt)
    show outline.entry:set block(below:lead)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,tr([List of Tables],[Liste des tableaux])),(image,tr([List of Figures],[Liste des figures]))){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      set par(leading:0pt,spacing:lead,first-line-indent:0pt)
      show outline.entry:set block(below:lead)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  if fr{front([Résumé],s("abstract-other"))}
  front([Abstract],s("abstract"))
  if not fr{front([Abstract in Other Language],s("abstract-other"))}
  front(tr([List of Abbreviations and Symbols Used],[Liste des abréviations et des symboles]),s("abbreviations"))
  front(tr([Glossary],[Glossaire]),s("glossary"))
  if named{front(tr([Acknowledgements],[Remerciements]),s("acknowledgements"))}
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{(if fr{"Chapitre "}else{"Chapter "})+str(ns.pos().first())+":"}else{numbering("1.1",..ns.pos())})
    show heading:set block(sticky:true,above:lead,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt,first-line-indent:0pt)
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(leading:3pt,justify:false,first-line-indent:0pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("endnotes")){heading(numbering:none,tr([Endnotes],[Notes de fin]));s("endnotes")}
    let print-references()=if has(s("bibliography")){
      heading(numbering:none,tr([Bibliography],[Bibliographie]))
      render-bib(s("bibliography"),size:sz,leading:0pt,entry-spacing:lead,hanging-indent:.5in)
    }
    let appendix()=if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{(if fr{"Annexe "}else{"Appendix "})+numbering("A",ns.pos().first())+":"}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:tr([Appendix],[Annexe]))
      show figure.where(kind:table):set figure(outlined:false)
      show figure.where(kind:image):set figure(outlined:false)
      s("appendix")
    }
    if m("final_order",d:"bibliography-first")=="appendix-first"{appendix();print-references()}else{print-references();appendix()}
  }
}
