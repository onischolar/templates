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
  let size=if m("font_size")=="10"{10pt}else if m("font_size")=="11"{11pt}else{12pt}
  let font=if m("typeface")=="Arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  set document(title:meta.title,author:if has(person){(person,)}else{()},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:"i",number-align:center+bottom,footer-descent:24pt)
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
  let present=("acknowledgements","declaration","nomenclature","abstract","body","bibliography","bib_manual","appendix").any(k=>has(s(k)))
  let cover(x)=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
    align(center,x)
  })
  page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none,header:none,footer:none,{
    cover({
      set text(size:12pt)
      set par(leading:12pt,spacing:0pt,first-line-indent:0pt)
      upper(meta.title)
      v(1.3in)
      if has(person){[BY];v(12pt);upper(person)}
      if has(m("school")){v(.5in);upper(m("school"))}
      v(.85in)
      {
        set par(leading:3pt,spacing:0pt,first-line-indent:0pt)
        [Submitted in partial fulfillment of the \ requirements for the degree of \ #m("degree",d:"Master of Science")#if has(m("major")){[ in #m("major")]} \ at the Illinois Institute of Technology]
      }
      v(1fr)
      if named and has(m("advisor")){
        align(right,block(width:3.15in,{
          grid(columns:(auto,1fr),column-gutter:5pt,align:left+bottom,[Approved],line(length:100%,stroke:.5pt),[],align(center,[Adviser]))
          v(10pt)
          align(right,m("advisor"))
        }))
      }
      v(.5in)
      {
        set par(leading:3pt,spacing:0pt,first-line-indent:0pt)
        [Chicago, Illinois]
        if has(m("date")){parbreak();m("date")}
      }
    })
  })
  if present{
    set page(numbering:"i",footer-descent:24pt)
    counter(page).update(2)
    // Copyright notice is optional, but this page is required by the current instructions.
    if named and has(m("copyright_year")){
      align(center+horizon,cover([© Copyright by \ #person \ #m("copyright_year")]))
      next()
    }else{
      v(1pt)
      pagebreak()
    }
    if named and has(s("acknowledgements")){sub([ACKNOWLEDGMENT],s("acknowledgements"))}
    if named and has(s("declaration")){sub([AUTHORSHIP STATEMENT],s("declaration"))}
    if nodes(s("body")).any(x=>x.func()==heading) or has(s("appendix")){
      sub([TABLE OF CONTENTS],{
        set par(leading:2pt,spacing:5pt,first-line-indent:0pt)
        show outline.entry:e=>context{
          if e.element.level==1 and e.element.numbering=="A.1"{
            link(e.element.location(),e.indented([], [Appendix #e.prefix(): #e.body() #box(width:1fr,e.fill) #e.page()]))
          }else{e}
        }
        outline(title:none,depth:4)
      },listed:false)
    }
    for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
      context if query(figure.where(kind:k)).any(f=>f.outlined){
        sub(t,{
          set par(leading:2pt,spacing:5pt,first-line-indent:0pt)
          outline(title:none,target:figure.where(kind:k))
        },listed:true)
      }
    }
    if has(s("nomenclature")){sub([LIST OF SYMBOLS],s("nomenclature"))}
    if has(s("abstract")){sub([ABSTRACT],s("abstract"))}
    if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("bib_manual")){
      next()
      set page(numbering:"1",number-align:right+top,header-ascent:24pt)
      counter(page).update(1)
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter])
      show heading.where(level:1):h=>context{
        next()
        if m("figure_numbering")=="Chapter"{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
        }
        block(width:100%,above:0pt,below:size*1.5,sticky:true,align(center,if h.numbering==none{upper(h.body)}else{[
          Chapter #counter(heading).at(h.location()).first()
          #linebreak()
          #upper(h.body)
        ]}))
      }
      show heading.where(level:2):set heading(supplement:[Section])
      set figure(numbering:if m("figure_numbering")=="Chapter"{n=>[#counter(heading).get().first().#n]}else{"1"})
      s("body")
      let references()=if has(s("bibliography")) or has(s("bib_manual")){
        sub([BIBLIOGRAPHY],{
          set par(leading:0pt,spacing:size,first-line-indent:0pt)
          if has(s("bibliography")){render-bib(s("bibliography"),size:size,hanging-indent:.5in,leading:0pt,entry-spacing:size)}
          else{s("bib_manual")}
        })
      }
      if m("appendix_order")=="After references"{references()}
      if has(s("appendix")){
        next()
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:1):h=>context{
          next()
          if m("figure_numbering")=="Chapter"{
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
          }
          block(width:100%,above:0pt,below:size,sticky:true,align(center,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()): #upper(h.body)])))
        }
        set figure(numbering:if m("figure_numbering")=="Chapter"{n=>[#numbering("A",counter(heading).get().first()).#n]}else{"1"})
        if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading(level:1)[Supplementary material]}
        s("appendix")
      }
      if m("appendix_order")!="After references"{references()}
    }
  }
}
