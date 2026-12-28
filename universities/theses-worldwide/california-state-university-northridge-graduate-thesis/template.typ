#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let kind=get("document_kind",d:"thesis")
  let type-name=if kind=="dissertation"{"dissertation"}else if kind=="project"{"graduate project"}else{"thesis"}
  let degree=[#get("degree_name")#if has(get("program")){[ in #get("program")]}]
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix"))
    or has(at("preface"))
    or has(at("abbreviations"))
    or has(at("illustrations"))
    or has(at("endnotes"))
    or (not meta.is_blind and (has(at("acknowledgements")) or has(at("dedication"))))
  )
  let sz=if get("font_size",d:"12")=="10"{10pt}else{12pt}
  let lead=sz*1.3
  let single=sz*.15
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let fmt-heading(c)=if get("heading_style",d:"bold")=="caps"{upper(c)}else if get("heading_style",d:"bold")=="plain"{c}else{strong(c)}
  let reference-title=if get("bibliography_heading")=="bibliography"{[Bibliography]}else if get("bibliography_heading")=="works-cited"{[Works Cited]}else{[References]}
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:latin-serif,size:sz,lang:"en",top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  {
    set align(center)
    [CALIFORNIA STATE UNIVERSITY, NORTHRIDGE]
    v(1fr)
    meta.title
    v(1fr)
    [A #type-name submitted in partial fulfillment of the requirements]
    if has(get("degree_name")) or has(get("program")) {
      linebreak()
      [For the degree of #degree]
    }
    if has(name){
      v(1fr)
      [By]
      linebreak()
      name
      if kind=="project" and not meta.is_blind and has(get("collaborators")){
        linebreak()
        [in collaboration with]
        for co in get("collaborators").split("\n").filter(x=>x!=""){linebreak();co}
      }
    }
    v(1fr)
    if has(get("graduation")){get("graduation")}
  }
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
    counter(page).update(2)
    if not meta.is_blind and has(get("copyright_year")) and has(name){
      [#metadata(none)<csun-copyright>]
      align(center+bottom,[Copyright by #name #get("copyright_year")])
      pagebreak(weak:true)
    }
    [#metadata(none)<csun-signature>]
    [The #type-name#if has(name){[ of #name]} is approved:]
    v(24pt)
    if not meta.is_blind {
      let members=get("committee").split("\n").filter(x=>x!="")
      for member in members{
        block(width:100%,{
          set par(first-line-indent:0pt,leading:single,spacing:single)
          v(32pt)
          grid(columns:(1fr,1.3in),column-gutter:.75in,
            {
              pdf.artifact(line(length:100%,stroke:.5pt))
              linebreak()
              member
            },
            {
              pdf.artifact(line(length:100%,stroke:.5pt))
              linebreak()
              [Date]
            }
          )
        })
      }
    }
    v(1fr)
    align(center,[California State University, Northridge])
    pagebreak(weak:true)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading:set text(size:sz,weight:"regular")
        show heading:set block(width:100%,above:0pt,below:lead,sticky:true)
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading:set align(center)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if has(at("preface")){major([Preface],at("preface"))}
    if not meta.is_blind and has(at("acknowledgements")){major([Acknowledgments],at("acknowledgements"))}
    if not meta.is_blind and has(at("dedication")){major([Dedication],at("dedication"))}
    major([Table of Contents],{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      context {
        for (anchor,t) in ((<csun-copyright>,[Copyright Page]),(<csun-signature>,[Signature Page])){
          let pos=query(anchor).first(default:none)
          if pos!=none{
            link(pos.location(),[#t #box(width:1fr,repeat([.],gap:.07em)) #numbering("i",counter(page).at(pos.location()).first())])
            parbreak()
          }
        }
      }
      show outline.entry:e=>block(above:if e.level==1{lead+3pt}else{lead},below:lead,link(e.element.location(),e.indented(
        if e.element.numbering==none { [] } else if e.element.supplement==[Appendix] {
          [Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]
        } else { [Chapter #counter(heading).at(e.element.location()).first(): ] },
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:3,indent:.35in)
    },outlined:false)
    for (k,label) in ((table,[List of Tables]),(image,[List of Figures])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0 {
          major(label,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            outline(title:none,target:target)
          })
        }
      }
    }
    for (k,n) in (("illustrations",[List of Illustrations]),("abbreviations",[List of Abbreviations])){
      if has(at(k)){major(n,at(k))}
    }
    if has(at("abstract")){
      major([Abstract],{
        {
          set align(center)
          set par(first-line-indent:0pt,leading:lead,spacing:lead)
          v(44pt)
          meta.title
          if has(name){
            v(52pt)
            [By]
            linebreak()
            name
          }
          if has(get("degree_name")) or has(get("program")){linebreak();degree}
        }
        v(2*lead)
        at("abstract")
        if meta.keywords_list.len()>0{parbreak();[Keywords: #meta.keywords_list.join(", ")]}
      })
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio("1"),footer-descent:24pt)
    counter(page).update(1)
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:"1.")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading:set text(size:sz,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,fmt-heading[
      Chapter #context counter(heading).display("1"): #it.body
    ]))
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):it=>underline(it)
    show heading.where(level:5):set text(style:"italic")
    show heading.where(level:6):set text(size:sz)
    show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set align(left)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show table.cell:set text(size:sz - 1pt)
    show footnote.entry:set text(size:sz)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:sz+single)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(at("body")){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("endnotes")){major([Endnotes],at("endnotes"))}
    if has(at("bibliography")){
      major(reference-title,{
        set par(first-line-indent:0pt,leading:single,spacing:sz+single)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:sz+single)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,fmt-heading[
        Appendix #context counter(heading).display("A"): #it.body
      ]))
      let nodes=seq(at("appendix"))
      if not nodes.any(is-top){heading(level:1,[Supplementary Material])}
      for node in nodes{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
  }
}
