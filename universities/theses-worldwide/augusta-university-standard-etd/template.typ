#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let next()=pagebreak(weak:true)
  let lead=15.6pt
  set document(title:meta.title,author:if has(name){(name,)}else{()},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(top:1in,bottom:1in,left:1.5in,right:1in),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set block(inset:(left:.5in))
  show heading.where(level:4):set block(inset:(left:.75in))
  show heading.where(level:5):set block(inset:(left:1in))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:3pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:c=>context align(left,[#strong[#c.supplement #c.counter.display(c.numbering): #c.body]])
  set table(align:left+top)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let front(title,body)={
    next()
    heading(level:1,numbering:none,outlined:false,title)
    body
  }
  page(paper:"us-letter",margin:(top:2in,bottom:1in,left:1.5in,right:1in),numbering:none,align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:16pt,spacing:16pt)
    text(size:16pt,upper(meta.title))
    v(22pt)
    [By];parbreak()
    text(size:16pt,name)
    v(24pt)
    [Submitted to the Faculty of The Graduate School \ of Augusta University in partial fulfillment \ of the Requirements of the Degree of];parbreak()
    get("degree",d:"Doctor of Philosophy")
    v(32pt)
    if has(get("date")){get("date")}
    if has(name) and has(get("year")){v(34pt);text(size:16pt,[© #get("year") by #name])}
  })))
  if not meta.is_blind and has(at("acknowledgements")){front([ACKNOWLEDGEMENTS],at("acknowledgements"))}
  if has(at("abstract")){
    next()
    {
      show heading.where(level:1):set align(left)
      heading(level:1,numbering:none,outlined:false,[ABSTRACT])
    }
    {
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      if has(name){text(size:14pt,upper(name));parbreak()}
      text(size:14pt,meta.title)
      if not meta.is_blind and has(get("advisor")){parbreak();[(Under the direction of #upper(get("advisor")))]}
    }
    v(24pt)
    at("abstract")
    if meta.keywords_list.len()>0{v(24pt);par(first-line-indent:0pt,[KEYWORDS: #meta.keywords_list.join(", ")])}
  }
  if has(at("body")) or has(at("appendix")) or has(at("bibliography")){
    front([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
      show outline.entry:e=>context {
        let h=e.element
        if h.level==1 and h.numbering=="A.1"{
          let base=query(<augusta-appendix-base>).first(default:none)
          let n=counter(heading).at(h.location()).first()
          let previous=if base==none{0}else{counter(heading).at(base.location()).first()}
          link(h.location(),e.indented([], [#numbering("I.",previous+n) Appendix #numbering("A",n): #h.body #box(width:1fr,e.fill) #e.page()]))
        }else if h.level==1{
          link(h.location(),e.indented([], [#e.prefix() #upper(h.body) #box(width:1fr,e.fill) #e.page()]))
        }else{e}
      }
      outline(title:none,depth:4)
    })
    for (t,k) in (([LIST OF FIGURES],image),([LIST OF TABLES],table)){
      context if query(figure.where(kind:k)).len()>0{
        front(t,{set par(first-line-indent:0pt,leading:3pt,spacing:4pt);outline(title:none,target:figure.where(kind:k))})
      }
    }
    next()
    set page(numbering:"1",number-align:center+bottom,footer-descent:8pt)
    counter(page).update(1)
    counter(heading).update(0)
    let label(ns)=numbering(("I.","A.","1.","a.").at(calc.min(ns.len(),4)-1),ns.last())
    {
      set heading(numbering:(..args)=>label(args.pos()),supplement:[Chapter])
      show heading.where(level:1):h=>{
        next()
        context block(width:100%,sticky:true,above:0pt,below:lead,align(center,strong([#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()))} #upper(h.body)])))
      }
      show heading.where(level:2):set heading(supplement:[Section])
      at("body")
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      next()
      heading(level:1,numbering:"I.",supplement:[Chapter])[REFERENCES]
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:3pt,entry-spacing:lead)}
      else{at("bib_manual")}
    }
    if has(at("appendix")){
      [#metadata(none)<augusta-appendix-base>]
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        next()
        context {
          let n=counter(heading).at(h.location()).first()
          let base=query(<augusta-appendix-base>).first(default:none)
          let previous=if base==none{0}else{counter(heading).at(base.location()).first()}
          block(width:100%,sticky:true,above:0pt,below:lead,align(center,strong([#numbering("I.",previous+n) Appendix #numbering("A",n): #h.body])))
        }
      }
      let a=at("appendix")
      let items=if a.has("children"){a.children}else{(a,)}
      if not items.any(x=>x.func()==heading and x.depth==1){heading(level:1)[Supplementary material]}
      a
    }
  }
}
