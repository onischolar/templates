#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let degree-title=[#degree 학위논문]
  let english-degree=if phd{"Ph. D. Dissertation"}else{"Master Thesis"}
  let school=[한 국 과 학 기 술 원]
  let school-en=[Korea Advanced Institute of Science and Technology]
  let names=if named{meta.authors.map(a=>a.name).filter(n=>n!=none and n!="")}else{()}
  let author=if names.len()>0{names.join(" · ")}else{""}
  let en-author=if named{meta.authors.map(a=>{let n=a.at("name_en",default:""); if n==none or n==""{a.name}else{n}}).filter(n=>n!=none and n!="").join(" · ")}else{""}
  let advisor=if named{g("advisor")}else{""}
  let advisor-en=if named{g("advisor_en")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let year=g("graduation_year")
  let size=10pt
  let lead=6pt
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:30mm,bottom:25.4mm,x:25.4mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let c(x,z:14pt)=block(width:100%,{
    set text(size:z)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,x)
  })
  v(10mm)
  c(degree-title,z:17pt)
  v(3mm)
  c(english-degree,z:15pt)
  v(20mm)
  c(meta.title,z:21pt)
  if g("title_en")!=""{v(4mm);c(g("title_en"),z:18pt)}
  if year!=""{v(3mm);c(year,z:18pt)}
  v(1fr)
  if names.len()>0{
    let other=(g("author_hanja"),if en-author!=author{en-author}else{""}).filter(x=>x!=none and x!="")
    c([#author#if other.len()>0{text(size:18pt,[ (#other.join(" "))])}],z:20pt)
  }
  v(21mm)
  c(school,z:20pt)
  v(3mm)
  c(school-en,z:18pt)
  v(12mm)
  next()
  v(15mm)
  c(degree-title,z:17pt)
  v(23mm)
  c(meta.title,z:21pt)
  if year!=""{v(4mm);c(year,z:18pt)}
  v(1fr)
  if names.len()>0{c(author,z:20pt)}
  v(20mm)
  c(school,z:20pt)
  if g("department")!=""{v(20mm);c(g("department"),z:20pt)}
  v(14mm)
  next()
  v(10mm)
  c(meta.title,z:21pt)
  if names.len()>0{v(10mm);c(author,z:16pt)}
  v(20mm)
  c([위 논문은 한국과학기술원 #degree 학위논문으로\ 학위논문 심사위원회의 심사를 통과하였음],z:16pt)
  if g("approval_date")!=""{v(12mm);c(g("approval_date"),z:16pt)}
  v(1fr)
  block(width:100%,inset:(x:20mm),{
    set text(size:16pt)
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    for i in range(if phd{5}else{3}){
      grid(columns:(96pt,1fr,auto),column-gutter:3mm,align:left+bottom,
        if i==0{[심사위원장]}else{[심사위원]},
        members.at(i,default:""),
        [(인)]
      )
      v(4mm)
    }
  })
  v(8mm)
  next()
  {
    set text(lang:"en",region:"US",size:14pt)
    c(g("title_en",d:meta.title),z:20pt)
    if en-author!=""{v(6mm);c(en-author)}
    if advisor-en!=""{v(5mm);c([Advisor: #advisor-en])}
    if named and g("coadvisor_en")!=""{c([Co-Advisor: #g("coadvisor_en")])}
    v(8mm)
    block(width:100%,inset:(x:10mm),{
      set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:true)
      [A #if phd{[dissertation]}else{[thesis]} submitted to the faculty of Korea Advanced Institute of Science and Technology in partial fulfillment of the requirements for the degree of #g("degree_en",d:if phd{"Doctor of Philosophy"}else{"Master of Science"})#if g("field_en")!=""{[ in #g("field_en")]}.]
    })
    v(8mm)
    c([Daejeon, Korea])
    if g("approval_date_en")!=""{c(g("approval_date_en"))}
    v(8mm)
    c([Approved by])
    v(6mm)
    align(center,block(width:52mm,height:12pt,stroke:(bottom:0.4pt)))
    if advisor-en!=""{c(advisor-en)}
    if named and g("advisor_title")!=""{c(g("advisor_title"),z:13pt)}
    if named and g("ethics_declaration")!=""{
      set text(size:12pt)
      show footnote.entry:set text(size:10pt)
      counter(footnote).update(0)
      c([The study was conducted in accordance with Code of Research Ethics#footnote(g("ethics_declaration")).],z:12pt)
    }
  }
  next()
  set heading(numbering:(..args)=>{
    let a=args.pos()
    if a.len()==1{[제 #a.first() 장]}else{numbering("1.1",..a)}
  })
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
  show figure.where(kind:table):set figure(supplement:[표],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[그림],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
  set math.equation(supplement:[식],numbering:"(1)")
  set table(align:left+top)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:0pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x,listed:true)={
    next()
    align(center,heading(numbering:none,outlined:listed,t))
    x
  }
  set page(numbering:"i",footer:context align(center,text(counter(page).display("i"))))
  counter(page).update(1)
  [#metadata("front") <kaist-front>]
  if "abstract" in slots or "abstract-en" in slots {
    block(width:100%,{
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
      grid(columns:(24mm,1fr),column-gutter:4mm,align:top+left,
        text(size:14pt,g("degree_code")),
        {
          set text(size:12pt)
          context {
            let a=query(<kaist-front>)
            let b=query(<kaist-main>)
            let c=query(<kaist-end>)
            let front=if a.len()>0 and b.len()>0{b.first().location().page()-a.first().location().page()}else{0}
            let main=if b.len()>0 and c.len()>0{c.first().location().page()-b.first().location().page()+1}else{0}
            let total=[#main+#numbering("i",calc.max(1,front))]
            if author!=""{[#author. ]}
            [#meta.title. #if g("department")!=""{[#g("department"). ]}#if year!=""{[#year. ]}#total 쪽.]
            if advisor!=""{[ 지도교수: #advisor.]}
            if named and g("coadvisor")!=""{[ 공동지도교수: #g("coadvisor").]}
            [ (한글 논문)]
            v(5pt)
            set text(lang:"en",region:"US")
            if en-author!=""{[#en-author. ]}
            [#g("title_en",d:meta.title). #if g("department_en")!=""{[#g("department_en"). ]}#if year!=""{[#year. ]}#total pages.]
            if advisor-en!=""{[ Advisor: #advisor-en.]}
            if named and g("coadvisor_en")!=""{[ Co-Advisor: #g("coadvisor_en").]}
            [ (Text in Korean)]
          }
        }
      )
    })
    v(14pt)
    if "abstract" in slots {
      {show heading:set text(size:11pt);heading(numbering:none,outlined:false,level:1,[한글 초록])}
      s("abstract")
      if meta.keywords.len()>0{block(width:100%,above:lead,[핵심 낱말: #meta.keywords])}
    }
    if "abstract-en" in slots {
      v(10pt)
      set text(lang:"en",region:"US")
      {show heading:set text(size:11pt);heading(numbering:none,outlined:false,level:1,[Abstract])}
      s("abstract-en")
      if g("keywords_en")!=""{block(width:100%,above:lead,[Keywords: #g("keywords_en")])}
    }
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    c([차 례],z:14pt)
    outline(title:none,indent:1em)
  }
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page([표 차례],table)
  list-page([그림 차례],image)
  next()
  set page(numbering:"1",footer:context align(center,text(counter(page).display("1"))))
  counter(page).update(1)
  counter(footnote).update(0)
  [#metadata("main") <kaist-main>]
  {
    show heading.where(level:1):it=>block(width:100%,above:lead,below:lead,sticky:true,align(center,it))
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]){part([참고문헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "appendix" in slots{
    part([부록],{
      set heading(numbering:"A.1", supplement: [부록])
      counter(heading).update(0)
      s("appendix")
    })
  }
  if named and "acknowledgements" in slots{part([사사],s("acknowledgements"))}
  if named and "cv" in slots{part([약력],s("cv"))}
  [#metadata("end") <kaist-end>]
}
