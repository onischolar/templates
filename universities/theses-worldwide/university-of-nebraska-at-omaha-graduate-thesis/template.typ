#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let degree=get("degree",d:"thesis")
  let phd=degree=="dissertation"
  let eds=degree=="field-project"
  let kind=if phd{[Dissertation]}else if eds{[EdS Field Project]}else{[Thesis]}
  let visible=not meta.is_blind
  let name=if visible and meta.authors.len()>0{meta.authors.first().name}else{""}
  let grad=get("graduation")
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix"))
    or has(at("funding"))
    or has(at("abbreviations"))
    or has(at("multimedia"))
    or (not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements"))))
  )
  let lead=15.6pt
  let single=1.8pt
  let committee=if visible and has(get("committee")){str(get("committee")).split("\n").filter(s=>s!="")}else{()}
  let front-marker=<uno-front-matter>
  let folio(numbering)=context align(right,counter(page).display(numbering))
  set document(title:if has(meta.title){meta.title}else{kind},author:if has(name){(name,)}else{()})
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),header:none,footer:none)
  {
    set align(center)
    upper(meta.title)
    v(lead)
    if phd{
      if has(name){[By];linebreak();name;linebreak()}
      [A DISSERTATION]
      linebreak()
      [Presented to the Faculty of]
      linebreak()
      [The Graduate College at the University of Nebraska]
      linebreak()
      [In Partial Fulfillment of Requirements]
      if has(get("degree_name")){linebreak();[For the Degree of #get("degree_name")]}
      if has(get("major")){linebreak();[Major: #get("major")]}
      if visible and has(get("advisor")){linebreak();[Under the Supervision of #get("advisor")]}
      linebreak()
      [Omaha, Nebraska]
      if has(grad){linebreak();grad}
    }else{
      [#if eds{[An]}else{[A]} #kind]
      linebreak()
      [Presented to the]
      if has(get("department")){linebreak();get("department")}
      linebreak()
      [and the]
      linebreak()
      [Faculty of the Graduate College]
      linebreak()
      [University of Nebraska]
      linebreak()
      [In Partial Fulfillment]
      linebreak()
      [of the Requirements for the Degree]
      if has(get("degree_name")){linebreak();get("degree_name")}
      linebreak()
      [University of Nebraska at Omaha]
      if has(name){linebreak();[by];linebreak();name}
      if has(grad){linebreak();grad}
    }
    if committee.len()>0{
      v(2*lead)
      strong[Supervisory Committee:]
      for mem in committee{
        linebreak()
        mem
      }
    }
  }
  if full{
    let abstract-present=has(at("abstract"))
    if abstract-present{
      pagebreak(weak:true)
      {
        set align(center)
        upper(meta.title)
        if has(name){
          v(lead)
          [#name#if has(get("degree_abbrev")){[, #get("degree_abbrev")]}]
        }
        v(lead)
        [University of Nebraska#if has(get("graduation_year")){[, #get("graduation_year")]}]
        if visible and has(get("advisor")){
          v(lead)
          [Advisor: #get("advisor")]
        }
      }
      v(2*lead)
      at("abstract")
    }
    set heading(numbering:none,outlined:true)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set align(center)
    show heading:set block(above:0pt,below:lead,sticky:true)
    set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
    let front(n,c,outlined:true)={
      pagebreak(weak:true)
      [#metadata(none)#front-marker]
      heading(outlined:outlined,n)
      c
    }
    // The two unnumbered front pages count; the remainder use upper-right Roman folios.
    set page(numbering:"i",header:folio("i"),header-ascent:24pt)
    if visible and has(get("copyright_year")){
      [#metadata(none)#front-marker]
      align(center+horizon,[Copyright #get("copyright_year")#if has(name){[, #name]}])
    }
    if visible and has(at("dedication")){front([Dedication],at("dedication"))}
    if visible and has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    if has(at("funding")){front([Grant Acknowledgement Information],at("funding"))}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([Table of Contents],{
          set par(first-line-indent:0pt,leading:lead,spacing:lead)
          show outline.entry:e=>block(above:if e.level==1{lead+4pt}else{lead},below:lead,link(e.element.location(),e.indented(e.prefix(),[#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()])))
          outline(title:none,depth:3,indent:.3in)
        },outlined:false)
      }
      if query(figure.where(kind:table)).len()>0{
        front([List of Tables],{
          set par(first-line-indent:0pt,leading:lead,spacing:lead)
          show outline.entry:e=>block(above:lead,below:lead,link(e.element.location(),e.indented([#e.prefix(): ],[#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()])))
          outline(title:none,target:figure.where(kind:table))
        })
      }
      if query(figure.where(kind:image)).len()>0{
        front([List of Figures],{
          set par(first-line-indent:0pt,leading:lead,spacing:lead)
          show outline.entry:e=>block(above:lead,below:lead,link(e.element.location(),e.indented([#e.prefix(): ],[#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()])))
          outline(title:none,target:figure.where(kind:image))
        })
      }
      if has(at("multimedia")){front([List of Multimedia Objects],at("multimedia"))}
      if has(at("abbreviations")){front([List of Abbreviations],at("abbreviations"))}
    }
    context{counter(page).update(if query(front-marker).len()>0{0}else{1})}
    pagebreak(weak:true)
  }
  set page(numbering:if full{"1"}else{none},header:if full{folio("1")}else{none},header-ascent:24pt)
  show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{pad(bottom:4pt,block(width:100%,align(left,[Table #context counter(figure.where(kind:table)).display("1") (continued)])))})
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:if get("chapter_scheme",d:"none")=="numbered"{"1.1"}else{none},outlined:true)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):h=>{
    pagebreak(weak:true)
    block(width:100%,above:0pt,below:lead,sticky:true,align(left,{
      if h.numbering!=none{
        context counter(heading).display(h.numbering)
        [ ]
      }
      h.body
    }))
  }
  show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
  show quote.where(block:true):set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set figure(numbering:"1",gap:6pt)
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(size:12pt,weight:"regular")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(center)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table:set par(leading:single,spacing:single,first-line-indent:0pt)
  set table(inset:(x:4pt,top:4pt,bottom:7pt),align:left+top)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
  counter(heading).update(0)
  at("body")
  if has(at("bibliography")){
    heading(numbering:none,[References])
    set par(leading:single,spacing:lead,first-line-indent:0pt)
    render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
  }
  if has(at("appendix")){
    pagebreak(weak:true)
    align(center+horizon,[Appendix])
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix],outlined:true)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      block(width:100%,above:0pt,below:lead,sticky:true,align(left,[Appendix #context counter(heading).display("A") #h.body]))
    }
    set par(leading:single,spacing:single,first-line-indent:0pt)
    at("appendix")
  }
}
