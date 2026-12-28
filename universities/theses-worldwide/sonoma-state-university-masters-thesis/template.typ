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
  let size=if m("font_size")=="10"{10pt}else{12pt}
  let font=if m("typeface")=="Helvetica"{("Helvetica",)+latin-sans}else if m("typeface")=="Geneva"{("Geneva",)+latin-sans}else{("Times New Roman",)+latin-serif}
  set document(title:meta.title,author:if has(person){(person,)}else{()},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:24pt)
  set text(font:font,lang:"en",size:size,fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:size*1.3,spacing:size*1.3,first-line-indent:(amount:.25in,all:true),justify:false)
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
    meta.title
    parbreak()
    [by]
    if has(person){parbreak();person}
    v(12pt)
    [A thesis submitted to]
    parbreak()
    [Sonoma State University in partial fulfillment of the requirements]
    parbreak()
    [for the degree of]
    parbreak()
    upper(m("degree",d:"Master of Science"))
    if has(m("program")){parbreak();[in];parbreak();m("program")}
    v(.8in)
    if named and has(m("committee")){
      align(left,{
        [Committee Members:]
        v(8pt)
        for q in m("committee").split(";"){q;parbreak()}
      })
    }
    v(16pt)
    m("date")
  })
  if present{
    if named and has(m("copyright_year")){
      next()
      v(2.8in)
      cover([Copyright #m("copyright_year") \ By #person])
    }
    if named and m("permission",d:"Not selected")!="Not selected"{
      next()
      set par(first-line-indent:0pt,leading:2pt,spacing:8pt)
      cover([Authorization for Reproduction of Master’s Thesis])
      v(36pt)
      let p=m("permission")
      if p=="Entire thesis"{[I grant permission for the print or digital reproduction of this thesis in its entirety, without further authorization from me, on the condition that the person or agency requesting reproduction absorb the cost and provide proper acknowledgment of authorship.]}
      else if p=="Parts only"{[I grant permission for the print or digital reproduction of parts of this thesis without further authorization from me, on the condition that the person or agency requesting reproduction absorb the cost and provide proper acknowledgment of authorship.]}
      else if p=="Entire thesis requires permission"{[Permission to reproduce this thesis in its entirety must be obtained from me.]}
      else if p=="Parts require permission"{[Permission to reproduce parts of this thesis must be obtained from me.]}
      else{[I do not approve the reproduction of this thesis, either in part or in its entirety.]}
      v(30pt)
      grid(columns:(1fr,1fr),[DATE: #m("date")],[NAME: #person],align:left+top)
    }
    if has(s("abstract")){
      next()
      cover({
        meta.title
        v(12pt)
        [Thesis by]
        if has(person){parbreak();person}
      })
      v(12pt)
      {
        set par(first-line-indent:0pt,leading:0pt,spacing:size)
        show heading:h=>block(width:100%,above:0pt,below:size,sticky:true,align(center,h.body))
        heading(level:1,numbering:none)[ABSTRACT]
        s("abstract")
        if has(m("program")){parbreak();[#m("degree") Program: #m("program")]}
        parbreak()
        [Sonoma State University]
        if has(m("date")){parbreak();[Date: #m("date")]}
      }
    }
    if named and has(s("acknowledgements")){sub([Acknowledgement],s("acknowledgements"))}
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
    for (t,k) in (([List of Tables],table),([List of Figures],image)){
      context if query(figure.where(kind:k)).any(f=>f.outlined){
        sub(t,{
          set par(leading:2pt,spacing:5pt,first-line-indent:0pt)
          outline(title:none,target:figure.where(kind:k))
        },listed:false)
      }
    }
    if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("bib_manual")){
      next()
      set page(numbering:"1",footer:none,header:context align(right,pad(right:.5in,counter(page).display("1"))),header-ascent:24pt)
      counter(page).update(1)
    if has(s("body")){
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter])
      show heading.where(level:1):h=>{next();h}
      show heading.where(level:2):set heading(supplement:[Section])
      s("body")
    }
    if has(s("appendix")){
      next()
      let count=nodes(s("appendix")).filter(h=>h.func()==heading and h.depth==1).len()
      align(center+horizon,if count>1{[APPENDICES]}else{[APPENDIX]})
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
}
