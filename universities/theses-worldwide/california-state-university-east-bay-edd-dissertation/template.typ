#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let name=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let size=if get("typeface")=="geneva"{10pt}else{12pt}
  let family=if get("typeface")=="courier"{("Courier",)+mono-stack}else if get("typeface")=="palatino"{("Palatino",)+latin-serif}else if get("typeface")=="geneva"{("Geneva",)+latin-sans}else if get("typeface")=="helvetica"{("Helvetica",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let lead=size*1.3
  let next()=pagebreak(weak:true)
  let names=if named and has(get("committee")){get("committee").split(";")}else{()}
  let active=("abstract","acknowledgements","preface","body","bibliography","bib_manual","appendix","endnotes").any(k=>has(at(k)))
  set document(title:meta.title,author:if has(name){(name,)}else{()},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(top:1.25in,bottom:1.25in,left:1.5in,right:1in),numbering:none)
  set text(font:family,size:size,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:size,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:lead*2,below:lead*1.5,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show quote.where(block:true):set par(leading:2pt,spacing:4pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:lead,first-line-indent:0pt)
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
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    v(32pt)
    upper(meta.title)
    v(46pt)
      [By];parbreak()
      if has(name){name;parbreak()}
      if named and has(get("prior_degrees")){for d in get("prior_degrees").split(";"){d;parbreak()}}
      v(1fr)
      [A Dissertation];parbreak()
      [Submitted in Partial Fulfillment of the Requirements for the Degree];parbreak()
      [Doctorate in Education]
      v(20pt)
      [Doctoral Program in Educational Leadership for Social Justice];parbreak()
      [California State University, East Bay];parbreak()
      if has(get("date")){get("date")}
  }))
  if active{
    next()
    set page(numbering:"i",number-align:center+bottom,footer-descent:12pt)
    counter(page).update(2)
    if has(name) and has(get("copyright_year")){
      align(center+horizon,[Copyright © #get("copyright_year") by #name])
      next()
    }
    if has(at("abstract")){heading(level:1,numbering:none)[Abstract];at("abstract");next()}
    if named{
      {
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
          align(center,block(width:100%,{
            v(24pt)
            [California State University, East Bay \ Doctoral Program in Educational Leadership for Social Justice]
            v(28pt)
            [This dissertation was presented \ by]
            v(22pt)
            if has(name){name}
            v(22pt)
            [It was defended on];parbreak()
            if has(get("defense_date")){get("defense_date");parbreak()}
            [and approved by:]
            for n in names{
              v(26pt)
              let fields=n.split(",")
              block(width:100%,breakable:false,{
                align(center,line(length:4in,stroke:.5pt))
                fields.first()
                if fields.len()>1{parbreak();fields.slice(1).join(",")}
              })
            }
          }))
      }
      next()
    }
    if named and has(at("acknowledgements")){heading(level:1,numbering:none)[Acknowledgments];at("acknowledgements");next()}
    heading(level:1,numbering:none,outlined:false)[Table of Contents]
    {
      set par(first-line-indent:0pt,leading:4pt,spacing:6pt)
      show outline.entry.where(level:1):set block(above:lead)
      show outline.entry:e=>context {
        let h=e.element
        if h.level==1 and h.numbering=="A.1"{link(h.location(),e.indented([], [Appendix #e.prefix(): #h.body #box(width:1fr,e.fill) #e.page()]))}else{e}
      }
      outline(title:none,depth:3)
    }
    for (t,k) in (([List of Figures],image),([List of Tables],table)){
      context if query(figure.where(kind:k,outlined:true)).len()>0{
        front(t,{set par(first-line-indent:0pt,leading:4pt,spacing:lead);outline(title:none,target:figure.where(kind:k,outlined:true))})
      }
    }
    if has(at("preface")){front([Preface],at("preface"))}
    next()
    set page(numbering:"1",number-align:right+top,header-ascent:18pt)
    counter(page).update(1)
    counter(heading).update(0)
    {
      set heading(numbering:"1.1",supplement:[Chapter])
      show heading.where(level:1):h=>{next();h}
      show heading.where(level:2):set heading(supplement:[Section])
      at("body")
    }
    if has(at("endnotes")){front([Endnotes],at("endnotes"))}
    if has(at("bibliography")) or has(at("bib_manual")){
      front([References],{
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:3pt,entry-spacing:lead)}
        else{at("bib_manual")}
      })
    }
    if has(at("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        next()
        context block(width:100%,sticky:true,above:0pt,below:lead,align(center,strong([#if h.numbering!=none{[Appendix #numbering("A",counter(heading).at(h.location()).first()): ]}#h.body])))
      }
      show figure:set figure(outlined:false)
      let a=at("appendix")
      let items=if a.has("children"){a.children}else{(a,)}
      if not items.any(x=>x.func()==heading and x.depth==1){heading(level:1)[Supplementary material]}
      a
    }
  }
}
