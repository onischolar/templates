#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let name=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=get("degree_type")=="dissertation"
  let degree=get("degree",d:if phd{"Doctor of Education"}else{"Master of Science"})
  let kind=if phd{"Dissertation"}else{"Thesis"}
  let lead=12pt
  let next()=pagebreak(weak:true)
  let active=("dedication","epigraph","acknowledgements","abstract","body","bibliography","bib_manual","appendix").any(k=>has(at(k)))
  let people=if named and has(get("committee")){get("committee").split(";")}else{()}
  set document(title:meta.title,author:if has(name){(name,)}else{()},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1.25in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:lead)
  show heading.where(level:1):set text(weight:"regular")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(center)
  show heading.where(level:2):set heading(numbering:none)
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:5pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:3pt,spacing:5pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
  show figure.caption:set block(width:100%,sticky:true)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let folio(n)=context align(center,text(font:("Times New Roman",)+latin-serif,counter(page).display(n)))
  let front(t,b,listed:false)={
    next()
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  if named and has(name) and get("copyright")=="yes"{
    align(center+horizon,block(width:100%,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      [Copyright \ by \ #name]
      if has(get("year")){parbreak();get("year")}
    }))
    next()
  }
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    v(58pt)
    upper(meta.title)
    v(16pt)
    [by]
    v(24pt)
    if has(name){[#name#if has(get("prior_degree")){[, #get("prior_degree")]}]}
    v(1fr)
    upper(kind)
    v(12pt)
    [Presented to the Faculty of \ The University of Houston-Clear Lake \ In Partial Fulfillment \ Of the Requirements \ For the Degree]
    v(16pt)
    upper(degree)
    if has(get("major")){parbreak();[in #get("major")]}
    v(1fr)
    [THE UNIVERSITY OF HOUSTON-CLEAR LAKE]
    if has(get("date")){parbreak();upper(get("date"))}
  }))
  if active{
    if named and has(name){
      next()
      {
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
        align(center,block(width:100%,{
          v(54pt)
          upper(meta.title)
          v(8pt)
          [by]
          v(8pt)
          name
        }))
        v(38pt)
        let sign(person,r)=if has(person){
          v(16pt)
          line(length:100%,stroke:.5pt)
          [#person, #r]
        }
        align(right,block(width:3.5in,{
          set align(left)
          [APPROVED BY]
          sign(get("chair"),"Chair")
          sign(get("cochair"),"Co-Chair")
          for p in people{sign(p,"Committee Member")}
        }))
        if has(get("college")) or has(get("associate_dean")) or has(get("dean")){
          v(24pt)
          [RECEIVED/APPROVED BY #upper(get("college")):]
          block(width:3.5in,{
            sign(get("associate_dean"),"Associate Dean")
            sign(get("dean"),"Dean")
          })
        }
      }
    }
    if named and has(at("dedication")){front([Dedication],at("dedication"))}
    if named and has(at("epigraph")){front([Epigraph],at("epigraph"))}
    next()
    set page(numbering:"i",footer:folio("i"),footer-descent:6pt)
    if named and has(at("acknowledgements")){heading(level:1,numbering:none,outlined:false)[Acknowledgements];at("acknowledgements");next()}
    if has(at("abstract")){
      v(38pt)
      heading(level:1,numbering:none,outlined:false)[ABSTRACT]
      align(center,block(width:100%,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        upper(meta.title)
        v(22pt)
        if has(name){name;parbreak()}
        [University of Houston-Clear Lake#if has(get("year")){[, #get("year")]}]
        if named and (has(get("chair")) or has(get("cochair"))){
          v(20pt)
          if has(get("chair")){[#kind Chair: #get("chair")];parbreak()}
          if has(get("cochair")){[Co-Chair: #get("cochair")]}
        }
      }))
      v(20pt)
      at("abstract")
      next()
    }
    heading(level:1,numbering:none,outlined:false)[TABLE OF CONTENTS]
    {
      set par(first-line-indent:0pt,leading:4pt,spacing:6pt)
      show outline.entry:e=>context{
        let h=e.element
        if h.level==1{
          let b=if h.numbering=="I"{[CHAPTER #e.prefix(): #upper(h.body)]}else if h.numbering=="A.1"{[APPENDIX #e.prefix(): #upper(h.body)]}else{h.body}
          link(h.location(),e.indented([], [#b #box(width:1fr,e.fill) #e.page()]))
        }else{e}
      }
      outline(title:none,depth:4,indent:.5in)
    }
    for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
      context if query(figure.where(kind:k)).len()>0{
        front(t,{set par(first-line-indent:0pt,leading:4pt,spacing:6pt);outline(title:none,target:figure.where(kind:k))},listed:true)
      }
    }
    next()
    set page(numbering:"1",footer:folio("1"),footer-descent:6pt)
    counter(page).update(1)
    counter(heading).update(0)
    {
      set heading(numbering:"I",supplement:[Chapter])
      show heading.where(level:1):h=>{
        next()
        context block(width:100%,sticky:true,above:0pt,below:lead,align(center,[CHAPTER #counter(heading).display("I") \ #upper(h.body)]))
      }
      show heading.where(level:2):set heading(supplement:[Section])
      at("body")
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      front([REFERENCES],{
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)}
        else{at("bib_manual")}
      },listed:true)
    }
    if has(at("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        next()
        context block(width:100%,sticky:true,above:0pt,below:lead,align(center,[APPENDIX #counter(heading).display("A") \ #upper(h.body)]))
      }
      let a=at("appendix")
      let nodes=if a.has("children"){a.children}else{(a,)}
      if not nodes.any(x=>x.func()==heading and x.depth==1){heading(level:1)[Supplementary material]}
      a
    }
  }
}
