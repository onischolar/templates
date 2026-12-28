#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let name=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let lead=15.6pt
  let next()=pagebreak(weak:true)
  let present=("abstract","acknowledgements","body","appendix","bibliography","bib_manual","vita").any(k=>has(at(k)))
  let people=if named and has(get("committee")){get("committee").split(";")}else{()}
  set document(title:meta.title,author:if has(name){(name,)}else{()},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show quote.where(block:true):set par(first-line-indent:.5in,leading:lead,spacing:lead)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let last-text(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(last-text).join("")}else if x.has("body"){last-text(x.body)}else{""}
  show figure.caption:c=>context [#c.supplement #c.counter.display(c.numbering). #c.body#if not last-text(c.body).ends-with("."){[.]}]
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let front(t,b,listed:true)={
    next()
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  // Official handbook p. 6: first and last blank binding leaves are mandatory.
  if present{block(height:1pt)[];next()}
  {
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    align(center,block(width:100%,{
      upper(meta.title)
      v(20pt)
      [A Thesis]
      v(16pt)
      [Submitted to the Graduate Faculty of \ McNeese State University \ in Partial Fulfillment of \ the Requirements for the]
      v(16pt)
      get("degree",d:"Master of Science")
      v(16pt)
      [By];parbreak()
      if has(name){name;parbreak()}
      if named and has(get("prior_degree")){get("prior_degree");parbreak()}
      if has(get("date")){get("date")}
    }))
    if named and (people.len()>0 or has(get("dean"))){
      v(22pt)
      let person(p)={
        let f=p.split("|")
        line(length:100%,stroke:.5pt)
        f.first()
        if f.len()>1{parbreak();f.slice(1).join("|")}
      }
      if people.len()>0{
        for (i,p) in people.enumerate(){
          v(20pt)
          grid(columns:(1.2in,1fr),align:left+top,if i==0{[APPROVED:]}else{[]},block(person(p)))
        }
      }
      if has(get("dean")){
        v(20pt)
        grid(columns:(1.2in,1fr),align:left+top,[ACCEPTED:],block(person(get("dean")+"|Dean – Doré School of Graduate Studies")))
      }
    }
  }
  if present{
    next()
    set page(numbering:"i",number-align:center+bottom,footer-descent:24pt)
    counter(page).update(2)
    if named and has(at("acknowledgements")){heading(level:1,numbering:none)[ACKNOWLEDGEMENTS];at("acknowledgements");next()}
    if has(at("abstract")){
      heading(level:1,numbering:none)[ABSTRACT]
      {
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
        if has(name){name;parbreak()}
        [#get("degree",d:"Master of Science")#if has(get("date")){[, #get("date")]}]
        if has(get("major")){parbreak();[Major: #get("major")]}
        parbreak()
        [Title of the Thesis: #meta.title]
      }
      v(lead)
      at("abstract")
      next()
    }
    heading(level:1,numbering:none,outlined:false)[TABLE OF CONTENTS]
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show outline.entry:e=>context {
        let h=e.element
        let prefix=e.prefix()
        if h.level==1{
          let body=if h.numbering=="1.1"{[CHAPTER #prefix: #upper(h.body)]}else if h.numbering=="1.1.1"{[APPENDIX #prefix: #upper(h.body)]}else{upper(h.body)}
          link(h.location(),e.indented([], [#body #box(width:1fr,e.fill) #e.page()]))
        }else{e}
      }
      outline(title:none,depth:5,indent:.5in)
    }
    for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
      context if query(figure.where(kind:k)).len()>0{
        front(t,{set par(first-line-indent:0pt,leading:lead,spacing:lead);outline(title:none,target:figure.where(kind:k))})
      }
    }
    next()
    set page(numbering:"1",number-align:center+bottom,footer-descent:24pt)
    counter(page).update(1)
    {
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter])
      let n(x)=numbering("1.1",counter(heading).get().first(),x)
      show figure.where(kind:image):set figure(numbering:n)
      show figure.where(kind:table):set figure(numbering:n)
      set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
      show heading.where(level:1):h=>{
        next()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context block(width:100%,sticky:true,above:0pt,below:lead,align(center,[CHAPTER #counter(heading).display("1"): #upper(h.body)]))
      }
      show heading.where(level:2):set heading(supplement:[Section])
      at("body")
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      front([REFERENCES],{
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)}else{at("bib_manual")}
      })
    }
    if has(at("appendix")){
      counter(heading).update(0)
      set heading(numbering:"1.1.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        next()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context block(width:100%,sticky:true,above:0pt,below:lead,align(center,[APPENDIX #counter(heading).display("1"): #upper(h.body)]))
      }
      let n(x)=[App. #counter(heading).get().first().#x]
      show figure.where(kind:image):set figure(numbering:n)
      show figure.where(kind:table):set figure(numbering:n)
      set math.equation(numbering:i=>[(#n(i))])
      let a=at("appendix")
      let nodes=if a.has("children"){a.children}else{(a,)}
      if not nodes.any(x=>x.func()==heading and x.depth==1){heading(level:1)[Supplementary material]}
      a
    }
    if named and has(at("vita")){front([VITA],at("vita"))}
    next()
    set page(numbering:none,header:none,footer:none)
    block(height:1pt)[]
  }
}
