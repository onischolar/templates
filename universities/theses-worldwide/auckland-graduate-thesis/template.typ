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
  let doctoral=selected=="Doctor of Philosophy" or (selected=="Other degree" and m("degree_level",d:"doctoral")=="doctoral")
  let kind=if doctoral{"thesis"}else{lower(m("document_type",d:"Thesis"))}
  let fulfilment=if doctoral{m("fulfilment",d:"fulfilment")}else{"partial fulfilment"}
  let sans=m("font_family",d:"serif")=="sans"
  let sz=if sans{10pt}else{12pt}
  let lead=if m("spacing",d:"1.5")=="2"{sz*1.3}else{sz*.725}
  let mi=m("lang_code",d:"en")=="mi"
  let external=m("forms_mode",d:"preview")=="external"
  set document(title:m("title"),author:names)
  set text(font:if sans{("Arial",)+latin-sans}else{latin-serif},size:sz,lang:if mi{"mi"}else{"en"},region:"NZ",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    v(.6fr)
    if has(m("title")){block(width:100%,text(size:18pt,weight:"bold",m("title")))}
    v(1fr)
    if names.len()>0{names.join(", ")}
    v(1fr)
    [A #kind submitted in #fulfilment of the requirements for the degree of #degree#if has(m("school")){[ in #m("school")]}, the University of Auckland#if has(m("copyright_year")){[, #m("copyright_year")]}.]
    if m("stage",d:"final")=="examination"{
      v(lead)
      [This #kind is for examination purposes only and is confidential to the examination process.]
    }
    v(.6fr)
  })
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(if doctoral{1}else{2})}
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  front([Abstract],s("abstract"))
  if named and has(s("dedication")){
    if doctoral{
      fresh()
      set page(numbering:none)
      align(center,s("dedication"))
      fresh()
      counter(page).update(n=>calc.max(1,n - 1))
    }else{front([Dedication],s("dedication"))}
  }
  if named{
    if not doctoral{front([Preface],s("preface"))}
    if doctoral and has(s("preface")) {
      block(width:100%,above:6pt,below:6pt,[The doctoral thesis order does not include a separate Preface. Move research context to the Introduction or acknowledgements as appropriate.])
    }
    front([Acknowledgements],s("acknowledgements"))
  }
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:heading.where(outlined:true),depth:4,indent:1.5em)
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  front([Glossary],s("glossary"))
  if named and not external{
    front([Statement of Contribution],s("contribution"))
    front([Research Student Declaration on GenAI Use],s("genai-declaration"))
  }
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set par(spacing: lead + sz*0.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead + sz,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",if doctoral{it}else{upper(it)}))
    }
    show heading.where(level:2):set text(size:sz,weight:"bold")
    show heading.where(level:3):set text(size:sz,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    show quote.where(block:true):set block(inset:(left:10mm))
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:sz,leading:0pt,entry-spacing:lead,hanging-indent:.5in)
    }
  }
}
