#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let name=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let lead=if get("font_choice").ends-with("11"){11pt}else{12pt}
  let font=if get("font_choice").starts-with("arial"){("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let next()=pagebreak(weak:true)
  let present=("abstract","preface","acknowledgements","body","appendix","bibliography","bib_manual").any(k=>has(at(k)))
  let people=if named and has(get("committee")){get("committee").split(";")}else{()}
  set document(title:meta.title,author:if has(name){(name,)}else{()},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1.25in),numbering:none)
  set text(font:font,size:lead,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:lead,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:lead*1.5,below:lead)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:5pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:3pt,spacing:5pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let front(t,b,listed:true)={
    next()
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  if named and has(name) and present{
    {
      set par(first-line-indent:0pt,leading:4pt,spacing:5pt)
      align(right,get("date"))
      v(24pt)
      [To the Dean of the School of Graduate, Continuing, and Online Education:]
      v(24pt)
      [We are submitting a thesis written by #name entitled #meta.title. We recommend acceptance in partial fulfillment of the requirements for the degree of #get("degree",d:"Master of Science").]
      v(28pt)
      let signature(person,role)=if has(person){
        align(right,block(width:3.4in,align(center,{
          line(length:100%,stroke:.5pt)
          [#person, #role]
        })))
        v(22pt)
      }
      signature(get("advisor"),"Thesis Adviser")
      for p in people{signature(p,"Committee Member")}
      signature(get("college_dean"),[Dean, #get("college")])
      signature(get("graduate_dean"),[Dean, School of Graduate, Continuing, and Online Education])
    }
    next()
  }
  set page(numbering:"i",number-align:center+bottom,footer-descent:0pt)
  counter(page).update(1)
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    v(55pt)
    upper(meta.title)
    v(40pt)
    [A Thesis \ Presented to the Faculty \ Of the]
    if has(get("college")){parbreak();get("college")}
    parbreak()
    [In Partial Fulfillment \ Of the \ Requirements for the Degree \ Of]
    parbreak()
    get("degree",d:"Master of Science")
    if has(get("major")){parbreak();[In #get("major")]}
    parbreak()
    [Winthrop University]
    v(36pt)
    if has(get("date")){get("date")}
    if has(name){v(35pt);[By];parbreak();name}
  }))
  if present{
    if has(at("abstract")){front([Abstract],at("abstract"))}
    if has(at("preface")){front([Preface],at("preface"))}
    if named and has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    front([Table of Contents],{
      set par(first-line-indent:0pt,leading:4pt,spacing:6pt)
      show outline.entry:e=>context {
        let h=e.element
        if h.level==1 and h.numbering=="A.1"{link(h.location(),e.indented([], [Appendix #e.prefix(): #h.body #box(width:1fr,e.fill) #e.page()]))}else{e}
      }
      outline(title:none,depth:4)
    },listed:false)
    for (t,k) in (([List of Tables],table),([List of Illustrations],image)){
      context if query(figure.where(kind:k)).len()>0{
        front(t,{set par(first-line-indent:0pt,leading:4pt,spacing:6pt);outline(title:none,target:figure.where(kind:k))})
      }
    }
    next()
    set page(numbering:"1",number-align:center+bottom,footer-descent:0pt)
    counter(page).update(1)
    {
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter])
      show heading.where(level:1):h=>{next();h}
      show heading.where(level:2):set heading(supplement:[Section])
      at("body")
    }
    if has(at("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        next()
        context block(width:100%,sticky:true,above:0pt,below:lead,align(center,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body])))
      }
      let a=at("appendix")
      let nodes=if a.has("children"){a.children}else{(a,)}
      if not nodes.any(x=>x.func()==heading and x.depth==1){heading(level:1)[Supplementary material]}
      a
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      front([References],{
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)}
        else{at("bib_manual")}
      })
    }
  }
}
