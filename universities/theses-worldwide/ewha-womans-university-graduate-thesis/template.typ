#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x=="" {d}else{x}
  }
  let s(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(" · ")
  let advisor=if named{g("advisor")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let doctoral=g("degree_type",d:"masters")=="doctorate"
  let degree=if doctoral{"박사"}else{"석사"}
  let fs=float(g("body_size",d:"11"))*1pt
  let lead=fs*(float(g("line_spacing",d:"1.8"))-1)
  let next()=pagebreak(weak:true)
  let school=[이화여자대학교 대학원]
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:3.5cm,top:5cm,bottom:5cm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:fs,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:true)
  let c(x,z:16pt,bold:false)=block(width:100%,{
    set text(size:z,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,x)
  })
  let title()={
    c(meta.title,z:21pt,bold:true)
    if g("subtitle")!="" {v(4pt);c([– #g("subtitle") –],z:21pt,bold:true)}
  }
  {
    set text(size:16pt)
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    align(left,{
      school
      linebreak()
      if g("academic_year")!="" {[#g("academic_year")학년도];linebreak()}
      [#degree#("학위 청구논문")]
    })
  }
  v(1fr)
  title()
  v(1.5fr)
  if g("department")!=""{c(g("department"));v(5mm)}
  if named and names.len()>0{c(author);v(5mm)}
  c(g("graduation_year"))
  next()
  v(3.5cm)
  title()
  v(1fr)
  c([이 논문을 #degree#("학위 논문으로 제출함")])
  v(17mm)
  c(g("submission_date"),z:12pt)
  v(35mm)
  c(school,z:12pt)
  v(15mm)
  c([#g("department") #if named and names.len()>0 {author}])
  v(5mm)
  next()
  if named and "approval" in slots {s("approval")}else{
    v(2cm)
    c([#if named and names.len()>0 {[#author#("의 ")]}#degree#("학위 논문을 인준함")],z:21pt,bold:true)
    v(25mm)
    align(center,block(width:80%,{
      set text(size:12pt)
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(auto,1fr,25mm),column-gutter:4mm,row-gutter:7mm,align:left+top,
        [지도교수],block(width:100%,{advisor;line(length:100%,stroke:.5pt)}),grid.cell(align:left+bottom,line(length:100%,stroke:.5pt)),
        ..range(calc.max(if doctoral{5}else{3},members.len())).map(i=>(
          if i==0{[심사위원]}else{[]},
          block(width:100%,{members.at(i,default:"");line(length:100%,stroke:.5pt)}),
          grid.cell(align:left+bottom,line(length:100%,stroke:.5pt))
        )).flatten()
      )
    }))
    v(1fr)
    c(school)
  }
  next()
  let word=g("page_margin",d:"word")=="word"
  set page(margin:if word{(top:3.4cm,bottom:3cm,left:3.1cm,right:2.9cm)}else{(top:2cm,bottom:1.5cm,x:3cm)},numbering:none)
  if named and "acknowledgements" in slots{
    c([감사의 글],z:21pt,bold:true)
    s("acknowledgements")
    next()
  }
  set page(numbering:"i",footer-descent:if word{50%}else{35%},footer:context align(center,text(size:11pt,counter(page).display("i"))))
  counter(page).update(1)
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if g("heading_number",d:"roman")=="decimal"{a.map(str).join(".")+"."}
    else if a.len()==1{[ #numbering("I",a.first()). ]}
    else if a.len()==2{[#a.last().]}
    else{a.map(str).join(".")}
  })
  show heading:set text(weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(size:21pt)
  show heading.where(level:2):set text(size:15pt)
  show heading.where(level:3):set text(size:fs)
  show heading.where(level:1):it=>align(center,it)
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure(supplement:"<표",numbering:n=>str(n)+">")
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:"[그림",numbering:n=>str(n)+"]")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,justify:false)
  set table(align:left+top)
  set math.equation(supplement:[식],numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  show link:set text(fill:black)
  let part(t,x)={
    next()
    align(center,heading(numbering:none,t))
    x
  }
  context if query(heading.where(outlined:true)).len()>0{
    align(center,heading(numbering:none,outlined:false,[목 차]))
    outline(title:none,indent:1em)
  }
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page([표 목 차],table)
  list-page([그 림 목 차],image)
  if "symbols" in slots{part([기호 및 약어],s("symbols"))}
  if "abstract" in slots {
    part([논 문 개 요 (또는 논문초록)],{
      s("abstract")
      if meta.keywords.len()>0 {v(1fr);[주제어: #meta.keywords]}
    })
  }
  if "abstract-en" in slots{
    part([ABSTRACT],{
      set text(lang:"en",region:"US")
      s("abstract-en")
      if g("keywords_en")!=""{v(1fr);[Key Word: #g("keywords_en")]}
    })
  }
  next()
  set page(numbering:"1",footer:context align(center,text(size:11pt,counter(page).display("1"))))
  counter(page).update(1)
  {
    set par(first-line-indent:fs)
    show figure.caption:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    show footnote.entry:set par(first-line-indent:0pt)
    show heading.where(level:1):it=>{next();align(center,it)}
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]) {part([참고문헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "appendix" in slots{
    part([부록],{
      counter(heading).update(0)
      set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1{"<부록 "+str(a.first())+">"}else{a.map(str).join(".")}})
      s("appendix")
    })
  }
}
