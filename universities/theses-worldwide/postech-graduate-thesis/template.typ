#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"Doctoral Thesis"}else{"Master’s Thesis"}
  let kind=if phd{"dissertation"}else{"thesis"}
  let degree-en=g("degree_en",d:if phd{"Doctor of Philosophy"}else{"Master of Science"})
  let school=[Pohang University of Science and Technology]
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=if names.len()>0{names.join(" · ")}else{""}
  let advisor=if named{g("advisor")}else{""}
  let author-ko=if named{g("author_ko")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let size=11pt
  let lead=7.7pt
  let next()=pagebreak(weak:true)
  let c(x,z:14pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,x)
  })
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:20mm,bottom:15mm,x:25mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"en",region:"US",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  v(30mm)
  c(degree,z:16pt)
  v(25mm)
  c(meta.title,z:21pt)
  v(1fr)
  block(width:100%,{
    set text(size:16pt)
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
    if author!=""{[#author#if author-ko!=""{[ (#oni-passage("ko",author-ko))]}]}
    if g("department")!=""{par(g("department"))}
    par(school)
    if g("graduation_year")!=""{par(g("graduation_year"))}
  })
  v(30mm)
  next()
  v(50mm)
  if g("title_ko")!=""{c(oni-passage("ko",g("title_ko")),z:21pt,w:"bold");v(12mm)}
  c(meta.title,z:21pt,w:"bold")
  next()
  v(12mm)
  c(meta.title,z:21pt)
  v(8mm)
  if author!=""{c([by]);v(12mm);c(author)}
  if g("department")!=""{c(g("department"))}
  c(school)
  v(13mm)
  c([A #kind submitted to the faculty of #school in partial fulfillment of the requirements for the degree of #degree-en#if g("department")!=""{[ in #g("department")]}])
  v(1fr)
  c([Pohang, Korea])
  if g("approval_date")!=""{c(g("approval_date"))}
  v(6mm)
  c([Approved by])
  v(7mm)
  align(center,block(width:50mm,height:13pt,stroke:(bottom:0.5pt)))
  if advisor!=""{c(advisor)}
  c([Academic Advisor])
  v(12mm)
  next()
  v(30mm)
  c(meta.title,z:21pt)
  if author!=""{v(12mm);c(author,z:16pt)}
  v(9mm)
  c([The undersigned have examined this #kind and hereby certify that it is worthy of acceptance for a #if phd{[doctoral]}else{[master’s]} degree from POSTECH])
  v(1fr)
  block(width:100%,inset:(x:10mm),{
    set text(size:14pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if g("defense_date")!=""{align(right,g("defense_date"));v(8mm)}
    for i in range(if phd{5}else{3}){
      block(width:100%,align(right,[#if i==0{[Committee Chair]}else{[Member]} #members.at(i,default:"") (Seal)]))
      v(3mm)
    }
  })
  v(10mm)
  next()
  set heading(numbering:(..args)=>{
    let a=args.pos()
    if a.len()==1{numbering("I.",a.first())}else{numbering("1.1",..a)}
  })
  show heading:set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set math.equation(supplement:[Equation],numbering:"(1)")
  set table(align:left+top)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x,listed:true)={
    next()
    align(center,heading(numbering:none,outlined:listed,t))
    x
  }
  set page(numbering:"I",footer:context align(center,text(counter(page).display("I"))))
  counter(page).update(1)
  if "abstract" in slots {
    v(20mm)
    block(width:100%,{
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      grid(columns:(24mm,1fr),column-gutter:4mm,align:top+left,
        {
          if g("degree_code")!=""{g("degree_code")}
          if named and g("student_id")!=""{par(g("student_id"))}
        },
        {
          if author-ko!=""{oni-passage("ko",author-ko);[ ]}
          if author!=""{[#author,];linebreak()}
          [#meta.title.]
          if g("title_ko")!=""{linebreak();oni-passage("ko",g("title_ko"));[.]}
          linebreak()
          context {
            let a=query(<postech-body>)
            let b=query(<postech-end>)
            let count=if a.len()>0 and b.len()>0{b.first().location().page()-a.first().location().page()+1}else{1}
            if g("department")!=""{[#g("department"), ]}
            if g("graduation_year")!=""{[#g("graduation_year"), ]}
            [#count P.]
          }
          if advisor!=""{[ Advisor: #advisor.]}
          [ Text in English.]
        }
      )
    })
    v(25mm)
    heading(numbering:none,outlined:false,level:1,underline([ABSTRACT]))
    s("abstract")
    next()
    set page(numbering:none,footer:none)
    box(width:0pt,height:0pt)
    pagebreak(weak:false)
    set page(numbering:"I",footer:context align(center,text(counter(page).display("I"))))
  }
  context if query(heading.where(outlined:true)).len()>0{
    c([Contents],z:14pt)
    outline(title:none,indent:1em)
  }
  next()
  set page(numbering:"- 1 -",footer:context align(center,counter(page).display("- 1 -")))
  counter(page).update(1)
  [#metadata("body") <postech-body>]
  {
    show heading.where(level:1):it=>block(width:100%,above:lead,below:lead,sticky:true,align(center,it))
    slots.body
  }
  if "korean-summary" in slots{
    part(oni-passage("ko",[요 약 문]),oni-passage("ko",s("korean-summary")))
  }
  if slots.bibliography not in (none,[],[ ]){part([REFERENCES],render-bib(slots.bibliography,hanging-indent:2em))}
  if "appendix" in slots{
    part([Appendix],{
      set heading(numbering:"A.1", supplement: [Appendix])
      counter(heading).update(0)
      s("appendix")
    })
  }
  if named and "acknowledgements" in slots{part([Acknowledgements],s("acknowledgements"))}
  if named and "cv" in slots{
    part([Curriculum Vitae],{
      if author!=""{[Name: #author];v(lead)}
      set heading(numbering:none,outlined:false)
      s("cv")
    })
  }
  if named and g("copyright_statement")!=""{
    v(2*lead)
    g("copyright_statement")
  }
  [#metadata("end") <postech-end>]
  if g("print_binding",d:false){
    next()
    set page(numbering:none,footer:none)
    pagebreak()
    pagebreak()
  }
}
