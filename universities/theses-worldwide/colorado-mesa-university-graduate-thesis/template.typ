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
  let font=if m("typeface")=="Arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  set document(title:meta.title,author:if has(person){(person,)}else{()},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"i",number-align:center+bottom,footer-descent:22pt)
  set text(font:font,lang:"en",size:size,fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:size,spacing:size,first-line-indent:(amount:.5in,all:true),justify:false)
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
  let present=("abstract","acknowledgements","body","appendix","bibliography","bib_manual","clearance","declaration","authorization").any(k=>has(s(k)))
  let thesis=if m("document_kind")=="dissertation"{"dissertation"}else{"thesis"}
  let cover(x)=block(width:100%,{
    set par(first-line-indent:0pt,leading:size,spacing:0pt)
    align(center,x)
  })
  let private(k)=if named{m(k)}else{""}
  if present and named and (has(s("declaration")) or m("affirmation")=="Include"){
    cover([NON-PLAGIARISM AFFIRMATION])
    v(30pt)
    if has(s("declaration")){s("declaration")}
    else{
      [I, #person, a candidate for the degree of #m("degree"), affirm that I have not engaged in plagiarism in preparing this #thesis.]
      v(40pt)
      [PRINT NAME: #person]
      v(20pt)
      [SIGNATURE: #line(length:2.8in,stroke:.5pt)]
      v(20pt)
      [DATE: #line(length:2.8in,stroke:.5pt)]
    }
    next()
  }
  if present and named and (has(s("authorization")) or m("permission")!="Not selected"){
    cover([REPRODUCTION AND USE AUTHORIZATION])
    v(18pt)
    if has(s("authorization")){s("authorization")}
    else{
      set par(first-line-indent:0pt,leading:5pt,spacing:8pt)
      [PUBLIC INTEREST:]
      [In presenting this #thesis, I agree that CMU Tomlinson Library shall make it freely available for inspection.]
      v(18pt)
      if m("permission")=="Granted"{
        [REPRODUCTION PERMISSION GRANTED:]
        [I authorize the Library Director, Department Head or Director of Graduate Studies to act as my agent to grant permission for scholarly reproduction of my work. Financially motivated publication or copying requires my written permission.]
      }else{
        [REPRODUCTION PERMISSION DENIED:]
        [I do not authorize the Library Director, Department Head or Director of Graduate Studies to grant permission for reproduction of this work for scholarly purposes. My written permission is required.]
      }
      v(30pt)
      [Signature: #line(length:2.8in,stroke:.5pt)]
      v(18pt)
      [Date: #line(length:2.8in,stroke:.5pt)]
    }
    next()
  }
  cover({
    block(width:4.5in,align(center,upper(meta.title)))
    v(6*size*2)
    [By]
    if has(person){parbreak();person}
    v(5*size*2)
    [A #thesis \ submitted in partial fulfillment of the \ requirements for the degree of \ #m("degree",d:"Master of Science")#if has(m("department")){[ in the Department of #m("department")]} \ Colorado Mesa University \ Grand Junction, Colorado#if has(m("date")){[#linebreak()#m("date")]}]
  })
  if present{
    if named and has(m("copyright_year")){
      page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
        align(center+horizon,cover([Copyright ©#m("copyright_year") \ #person \ ALL RIGHTS RESERVED]))
      })
      counter(page).update(n=>n - 1)
    }
    if named and (has(person) or has(m("advisor")) or has(m("committee"))){
      next()
      cover({set par(leading:2pt);upper(meta.title);parbreak();person})
      v(18pt)
      {
        set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
        [The final copy of this #thesis has been examined and satisfies the presentation standards for scholarly work#if has(m("department")){[ in the Department of #m("department")]}. It meets the requirements for the degree of #m("degree").]
        v(8pt)
        [APPROVED:]
        parbreak()
        let sign(role,who)=if has(who){
          role
          v(18pt)
          grid(columns:(1.6fr,1fr,.7fr),column-gutter:8pt,align:left+bottom,
            line(length:100%,stroke:.5pt),
            line(length:100%,stroke:.5pt),line(length:100%,stroke:.5pt),
            who,[Signature],[Date])
          v(8pt)
        }
        sign([Committee Chair/Advisor:],m("advisor"))
        if has(m("committee")){
          [Committee Members:]
          for person in m("committee").split(";"){sign([],person)}
        }
        sign([Program Director:],m("program_director"))
        sign([ACCEPTED BY THE DEPARTMENT OF #m("department")],m("department_head"))
        sign([ACCEPTED BY THE OFFICE OF GRADUATE STUDIES],m("graduate_dean"))
      }
    }
    if has(s("abstract")){
      next()
      v(1in)
      {
        show heading:h=>block(width:100%,sticky:true,below:36pt,align(center,text(h.body,weight:"regular")))
        heading(level:1,numbering:none,outlined:false)[ABSTRACT]
      }
      cover(upper(meta.title))
      v(36pt)
      s("abstract")
    }
    if has(s("clearance")){sub([Clearance Letter],s("clearance"),listed:false)}
    if named and has(s("acknowledgements")){sub([Acknowledgments],s("acknowledgements"),listed:false)}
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
    if has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix")){
      next()
      set page(numbering:"1",number-align:right+top)
      counter(page).update(1)
    if has(s("body")){
      next()
      counter(heading).update(0)
      set heading(numbering:if m("heading_numbers")=="Numbered"{"1.1"}else{none},supplement:[Chapter])
      show heading.where(level:1):h=>{next();h}
      show heading.where(level:2):set heading(supplement:[Section])
      s("body")
    }
    if has(s("bibliography")) or has(s("bib_manual")){
      sub([References],{
        set par(leading:0pt,spacing:size,first-line-indent:0pt)
        if has(s("bibliography")){render-bib(s("bibliography"),size:size,hanging-indent:.5in,leading:0pt,entry-spacing:size)}
        else{s("bib_manual")}
      })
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
    }
  }
}
