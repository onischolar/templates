#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let param(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let filled(x)=x not in (none,"",[],[ ],())
  let has(k)=filled(slot(k))
  let authors=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=authors.join(", ")
  let degree=if param("degree_type")=="masters"{"MASTER OF SCIENCE"}else if param("degree_type")=="deng"{"DOCTOR OF ENGINEERING"}else{"DOCTOR OF PHILOSOPHY"}
  let size=12pt
  let leading=15.6pt
  let single=1.8pt
  let next()=pagebreak(weak:true)
  let seq(c)=c.at("children",default:(c,))
  let major(c)=c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  let body-present=("introduction","body","conclusion","bibliography","appendix").any(has)
  let full=body-present or ("abstract","foreword","preface","acknowledgements","nomenclature","cover-seal").any(has)
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:("Times New Roman",)+latin-serif,size:size,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  set par(leading:single,spacing:single,first-line-indent:0pt)
  align(center,{
    if filled(meta.title){strong(upper(meta.title))}
    if filled(author){v(24pt);strong(author)}
    if full or filled(author){
      v(24pt)
      [Submitted in Partial Fulfillment of the Requirements]
      parbreak()
      [for the Degree of]
      v(8pt)
      emph(degree)
      if not meta.is_blind and (filled(param("chair")) or filled(param("committee"))){
        v(8pt)
        [Approved by:]
        if filled(param("chair")){parbreak();[#param("chair"), Chair]}
        for name in param("committee").split("\n").filter(filled){parbreak();name}
      }
      if has("cover-seal"){
        v(72pt)
        {
          show image:set image(width:1.5in,alt:"Rensselaer Polytechnic Institute seal")
          show figure:set figure(numbering:none,outlined:false)
          show figure:set block(above:0pt,below:0pt)
          show figure.caption:_=>none
          block(width:1.5in,slot("cover-seal"))
        }
        v(16pt)
      }else{v(1fr)}
      if filled(param("department")){emph(param("department"));parbreak()}
      [Rensselaer Polytechnic Institute]
      parbreak()
      [Troy, New York]
      if filled(param("date")){v(12pt);[#sym.bracket.l#param("date")#sym.bracket.r]}
      v(1fr)
    }
  })
  if full{
    next()
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:6pt)
    counter(page).update(2)
    next()
    if param("copyright")=="yes" and not meta.is_blind{
      align(center+bottom,{
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        if filled(param("copyright_year")){[#sym.copyright #param("copyright_year")];parbreak()}
        if filled(author){[By];parbreak();author;parbreak()}
        [All rights reserved]
        v(56pt)
      })
      next()
    }
    set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
    set heading(numbering:none,supplement:none)
    show heading:set text(size:16pt,weight:"bold")
    show heading:set par(leading:leading,spacing:leading,first-line-indent:0pt)
    show heading:set block(above:0pt,below:leading,sticky:true)
    show heading:set align(center)
    let front(t,listed:true)=heading(level:1,numbering:none,supplement:none,outlined:listed,bookmarked:true,t)
    if body-present{
      front([Table of Contents],listed:false)
      {
        set par(leading:single,spacing:single,first-line-indent:0pt)
        show outline.entry:set text(size:size,weight:"regular",style:"normal")
        show outline.entry:set block(above:2pt,below:2pt)
        show outline.entry:it=>{
          let h=it.element
          let prefix=if h.supplement==[Appendix] and it.level==1{[Appendix #it.prefix():]}else{it.prefix()}
          link(h.location(),it.indented(prefix,[#it.body() #box(width:1fr,repeat([.],gap:.14em)) #it.page()]))
        }
        outline(title:none,target:heading.where(outlined:true),depth:4,indent:18pt)
      }
      next()
    }
    let list-page(t,s)={
      front(t)
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set text(size:size,weight:"regular",style:"normal")
      show outline.entry:set block(above:8pt,below:8pt)
      outline(title:none,target:s)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{list-page([List of Tables],figure.where(kind:table,outlined:true))}
    context if query(figure.where(kind:image,outlined:true)).len()>0{list-page([List of Figures],figure.where(kind:image,outlined:true))}
    for (k,t) in (("nomenclature",[Nomenclature]),("equations",[List of Equations]),("foreword",[Foreword]),("preface",[Preface]),("acknowledgements",[Acknowledgement]),("abstract",[Abstract])){
      if has(k) and (not meta.is_blind or k not in ("foreword","preface","acknowledgements")){
        front(t)
        slot(k)
        next()
      }
    }
    if body-present{
      set page(numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:6pt)
      counter(page).update(1)
      next()
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading:set align(left)
      show heading:set text(size:size,weight:"bold")
      show heading:set block(above:leading+6pt,below:leading,sticky:true)
      show heading.where(level:1):set heading(numbering:"1.",supplement:[Chapter])
      show heading.where(level:1):set text(size:16pt)
      show heading.where(level:1):set align(center)
      show heading.where(level:1):set block(above:0pt,below:leading)
      show heading.where(level:2):set text(size:14pt)
      show heading.where(level:4):set text(style:"italic",weight:"regular")
      show heading.where(level:4):set block(inset:(left:18pt),sticky:true)
      set figure(numbering:"1",gap:4pt)
      set figure.caption(separator:[: ])
      show figure:set block(above:leading,below:leading)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show:oni-figures.with(layout:f=>{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        let cap(c)=block(width:100%,sticky:true,above:0pt,below:0pt,align(left,text(weight:"bold",c)))
        if f.above{
          f.words
          cap(f.captions)
          v(4pt)
          f.body
        }else{
          f.body
          v(4pt)
          cap(f.captions)
        }
        if f.note!=none{block(width:100%,above:4pt,f.note)}
        f.footnotes
      })
      set math.equation(numbering:"(1)")
      set footnote.entry(indent:0pt,clearance:10pt,gap:3pt)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:36pt),above:leading,below:leading)
      let started=state("rpi-chapter",false)
      let chapter()=context{if started.get(){next()};started.update(true)}
      let contents(c)=for x in seq(c){if major(x){chapter()};x}
      for (k,t) in (("introduction",[Introduction]),("body",[Introduction]),("conclusion",[Conclusion])){
        if has(k){
          if not seq(slot(k)).any(major) and (k!="body" or not has("introduction")){chapter();heading(level:1,t)}
          contents(slot(k))
        }
      }
      if has("bibliography"){
        next()
        front([References])
        render-bib(slot("bibliography"),size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if has("appendix"){
        next()
        started.update(false)
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Section])
        show heading.where(level:1):set heading(numbering:"A",supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:leading,sticky:true,align(center,[Appendix #context counter(heading).display("A"): #it.body]))
        if not seq(slot("appendix")).any(major){heading(level:1)[Supplementary material]}
        contents(slot("appendix"))
      }
    }
  }
}
