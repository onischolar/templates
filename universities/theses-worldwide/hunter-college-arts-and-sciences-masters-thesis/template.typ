#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let person=if named{meta.authors.map(a=>a.name).first(default:"")}else{""}
  let next()=pagebreak(weak:true)
  let nodes(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let size=12pt
  let font=if m("typeface")=="Arial"{("Arial",)+latin-sans}else if m("typeface")=="Courier"{("Courier New",)+mono-stack}else{("Times New Roman",)+latin-serif}
  set document(title:meta.title,author:if has(person){(person,)}else{()},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center+bottom,footer-descent:0pt)
  set text(font:font,lang:"en",size:size,fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:size*1.3,spacing:size*1.3,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:size,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:size*1.5,below:size,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show footnote.entry:set text(size:size)
  show footnote.entry:set par(leading:0pt,spacing:size,first-line-indent:0pt)
  show quote.where(block:true):set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let sub(t,b,listed:true)=if has(b){
    next()
    {
      show heading:h=>block(width:100%,above:0pt,below:size,sticky:true,align(center,h.body))
      heading(level:1,numbering:none,outlined:listed,t)
    }
    b
  }
  let present=("abstract","dedication","acknowledgements","body","appendix","bibliography","bib_manual").any(k=>has(s(k)))
  let cover(x)=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    align(center,x)
  })
  cover({
    v(1.35in)
    meta.title
    v(12pt)
    [by]
    if has(person){parbreak();person}
    v(.6in)
    [Submitted in partial fulfillment \ of the requirements for the degree of]
    parbreak()
    [#m("degree",d:"Master of Arts")#if has(m("program")){[ #m("program")]}, Hunter College]
    parbreak()
    [The City University of New York]
    v(.35in)
    m("year")
    if named and (has(m("advisor")) or has(m("reader"))){
      v(.85in)
      let pair(date,name,label)=if has(name){
        grid(columns:(1.65in,1fr),column-gutter:.42in,align:left+bottom,
          block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),date),
          block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),name),
          [Date],label)
      }
      pair(m("advisor_date"),m("advisor"),[Thesis Sponsor])
      v(18pt)
      pair(m("reader_date"),m("reader"),[Second Reader])
    }
  })
  if present{
    if not meta.is_blind and has(s("dedication")){sub([Dedication],s("dedication"))}
    if not meta.is_blind and has(s("acknowledgements")){sub([Acknowledgments],s("acknowledgements"))}
    if has(s("abstract")){sub([Abstract],s("abstract"))}
    if nodes(s("body")).any(x=>x.func()==heading) or has(s("appendix")){
      sub([Table of Contents],{
        set par(leading:2pt,spacing:5pt,first-line-indent:0pt)
        show outline.entry:e=>context{
          if e.element.level==1 and e.element.numbering=="A.1"{
            link(e.element.location(),e.indented([], [Appendix #e.prefix(): #e.body() #box(width:1fr,e.fill) #e.page()]))
          }else{e}
        }
        outline(title:none,depth:4)
      },listed:false)
    }
    for (t,k) in (([List of Figures],image),([List of Tables],table)){
      context if query(figure.where(kind:k)).any(f=>f.outlined){
        sub(t,{
          set par(leading:2pt,spacing:5pt,first-line-indent:0pt)
          outline(title:none,target:figure.where(kind:k))
        },listed:false)
      }
    }
    if has(s("body")){
      next()
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter])
      show heading.where(level:1):h=>{next();h}
      show heading.where(level:2):set heading(supplement:[Section])
      s("body")
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        next()
        block(width:100%,above:0pt,below:size,sticky:true,align(center,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body])))
      }
      if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading(level:1)[Supplementary material]}
      s("appendix")
    }
    if has(s("bibliography")) or has(s("bib_manual")){
      sub([References],{
        set par(leading:0pt,spacing:size,first-line-indent:0pt)
        if has(s("bibliography")){render-bib(s("bibliography"),size:size,hanging-indent:.5in,leading:0pt,entry-spacing:size)}
        else{s("bib_manual")}
      })
    }
  }
}
