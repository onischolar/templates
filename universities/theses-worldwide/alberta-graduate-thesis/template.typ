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
  let degree=if has(m("degree_title")){m("degree_title")}else{m("degree",d:"Doctor of Philosophy")}
  let sans=m("font_family",d:"serif")=="sans"
  let sz=if sans{10pt}else{12pt}
  let family=if sans{("Arial",)+latin-sans}else{latin-serif}
  let lineheight=if m("spacing",d:"1.5")=="2"{sz*2.3}else{sz*1.725}
  let lead=lineheight - sz
  let preview=m("cover_mode",d:"preview")=="preview" or not (has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")))
  set document(title:m("title"),author:names)
  set text(font:family,size:sz,lang:"en",region:"CA",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  if preview{
    align(center,{
      set par(leading:5pt,spacing:5pt)
      text(size:9pt,style:"italic",[Draft title page — replace with the completed official GPS title page for submission])
      v(.35fr)
      if has(m("title")){block(width:100%,m("title"))}
      v(.4fr)
      if names.len()>0{[by];parbreak();names.join(", ")}
      if has(m("orcid")){parbreak();[ORCID: #m("orcid")]}
      v(.55fr)
      [A thesis submitted in partial fulfillment of the requirements for the degree of]
      v(.35fr)
      degree
      if has(m("specialization")) and m("school")!="Neuroscience"{parbreak();[in];parbreak();m("specialization")}
      v(.5fr)
      if has(m("school")){m("school")}
      v(.5fr)
      [University of Alberta]
      v(1fr)
      if named and names.len()>0{
        [© #names.join(", ") #m("submission_date")]
        if has(m("cc_statement")){parbreak();m("cc_statement")}
      }
    })
    fresh()
  }
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(2)}
  let front-title(x,listed:true,space:lead)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:space,text(size:sz,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if has(s("abstract")){
    fresh()
    front-title([Abstract],space:sz)
    set par(leading:sz,spacing:sz,first-line-indent:.5in)
    s("abstract")
  }
  if has(s("abstract-other")){
    fresh()
    front-title([Abstract in the Thesis Language],space:sz)
    set par(leading:sz,spacing:sz,first-line-indent:.5in)
    s("abstract-other")
  }
  if named{
    front([Preface],s("preface"))
    front([Dedication],s("dedication"))
    front([Acknowledgments],s("acknowledgements"))
  }
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),depth:5,indent:1.5em)
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Symbols],s("symbols"))
  front([List of Abbreviations],s("abbreviations"))
  front([Glossary],s("glossary"))
  if has(s("other-preliminary")){fresh();s("other-preliminary")}
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:if m("heading_style",d:"numbered")=="none"{none}else{"1.1"})
    set par(first-line-indent:.5in)
    show heading:set block(sticky:true,above:lead,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:sz,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:sz,weight:"bold")
    show heading.where(level:3):set text(size:sz,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt,first-line-indent:0pt)
    show figure.caption:set text(size:sz)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:sz)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
    show footnote.entry:set text(size:sz)
    show footnote.entry:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      heading(numbering:none,[References])
      set par(first-line-indent:0pt)
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
