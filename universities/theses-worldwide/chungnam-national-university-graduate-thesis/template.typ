#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:[])
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let science=g("discipline",d:"science")=="science"
  let a4=g("paper")=="a4"
  let word=g("paper")=="word-b5"
  let w=if a4{210mm}else if word{182mm}else{190mm}
  let h=if a4{297mm}else if word{257mm}else{260mm}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(" · ")
  let en-author=if named{meta.authors.map(a=>a.at("name_en",default:a.name)).join(" · ")}else{""}
  let advisor=if named{g("advisor")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let size=11pt
  let lead=8.8pt
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(width:w,height:h,margin:(top:30mm,bottom:30mm,x:25mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let c(x,z:14pt,weight:"regular")=block(width:100%,{
    set text(size:z,weight:weight)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,x)
  })
  c(if phd{[박 사 학 위 논 문]}else{[석 사 학 위 논 문]},z:12pt)
  v(18mm)
  c(meta.title,z:22pt)
  v(1fr)
  c([충남대학교 대학원],z:12pt)
  v(5mm)
  if g("department")!=""{c(g("department"),z:12pt)}
  v(7mm)
  if names.len()>0{c(author)}
  v(9mm)
  if advisor!=""{c([지도교수 #advisor],z:12pt)}
  v(1fr)
  c(g("conferral_date"))
  next()
  v(15mm)
  c(meta.title,z:22pt)
  v(8mm)
  if advisor!=""{c([지도교수 #advisor])}
  v(1fr)
  c([이 논문을 #g("degree_field")#degree 학위\ 청구논문으로 제출함],z:16pt)
  v(9mm)
  c(g("submission_date"))
  v(7mm)
  c([충남대학교 대학원])
  if g("department")!=""{v(5mm);c(g("department"))}
  if names.len()>0{v(5mm);c(author)}
  next()
  c([#if names.len()>0{[#author#("의 ")]}#g("degree_field")#degree 학위\ 청구논문을 인준함],z:18pt)
  v(10mm)
  c(meta.title,z:16pt)
  v(1fr)
  c(g("approval_date"))
  v(6mm)
  c([논문심사위원회],z:16pt)
  v(5mm)
  block(width:100%,inset:(x:5mm),{
    set text(size:14pt)
    set par(first-line-indent:0pt,justify:false,leading:3pt)
    for i in range(if phd{5}else{3}){
      grid(columns:(42pt,1fr,auto),column-gutter:2mm,align:left+bottom,
        if i==0{[위원장]}else{[위 원]},
        block(width:100%,stroke:(bottom:0.4pt),inset:(bottom:1pt),members.at(i,default:"")),
        [(인 또는 서명)]
      )
      v(4mm)
    }
  })
  v(6mm)
  c([충 남 대 학 교 대 학 원],z:16pt)
  next()
  let mk=k=>("가","나","다","라","마","바","사","아","자","차","카","타","파","하").at(calc.rem(k - 1,14))
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    let n=a.last()
    let depth=a.len()
    if depth==1{numbering("I.",n)}
    else if depth==2{numbering("1.",n)}
    else if depth==3{[#mk(n).]}
    else if depth==4{numbering("1)",n)}
    else if depth==5{[#mk(n))]}
    else if depth==6{numbering("(1)",n)}
    else{[(#mk(n))]}
  })
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:11pt,weight:"regular")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  show heading.where(level:5):set text(size:11pt,weight:"regular")
  show heading.where(level:6):set text(size:11pt,weight:"regular")
  show heading.where(level:7):set text(size:11pt,weight:"regular")
  show heading.where(level:3):it=>block(inset:(left:2em),it)
  show heading.where(level:4):it=>block(inset:(left:4em),it)
  show heading.where(level:5):it=>block(inset:(left:6em),it)
  show figure.where(kind:table):set figure(supplement:if science{[Table]}else{[표]},numbering:n=>[#counter(heading).get().first()-#n])
  show figure.where(kind:image):set figure(supplement:if science{[Fig.]}else{[그림]},numbering:n=>[#counter(heading).get().first()-#n])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  set table(align:left+top)
  set math.equation(supplement:[식],numbering:n=>[(#counter(heading).get().first()-#n)])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show link:set text(fill:black)
  set page(margin:(top:if a4{40mm}else{30mm},bottom:if a4{40mm}else{30mm},x:25mm),numbering:"i",footer:context align(center,text(size:10pt,counter(page).display("i"))))
  counter(page).update(1)
  context if query(heading.where(outlined:true)).len()>0{
    c([목 차],z:16pt)
    outline(title:none,indent:1em)
  }
  context if query(figure.where(kind:table)).any(f=>f.outlined){
    v(lead)
    c([표 목차],z:14pt)
    outline(title:none,target:figure.where(kind:table))
  }
  context if query(figure.where(kind:image)).any(f=>f.outlined){
    v(lead)
    c([그림 목차],z:14pt)
    outline(title:none,target:figure.where(kind:image))
  }
  next()
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  counter(page).update(1)
  {
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      align(center,it)
    }
    slots.body
  }
  let part(t,x)={
    next()
    align(center,heading(numbering:none,t))
    x
  }
  if slots.bibliography not in (none,[],[ ]){
    part([참고문헌],render-bib(slots.bibliography,hanging-indent:2em))
  }
  if "abstract-en" in slots or "abstract" in slots{
    next()
    {
      show heading:set text(size:14pt)
      align(center,heading(numbering:none,[ABSTRACT]))
    }
    {
      set text(lang:"en",region:"US",size:10pt)
      counter(footnote).update(0)
      set par(leading:6pt,spacing:6pt)
      c([#g("title_en",d:meta.title)#footnote(numbering:"*",[A #if phd{[dissertation]}else{[thesis]} submitted to the committee of Graduate School, Chungnam National University in partial fulfillment of the requirements for the degree of #g("degree_en",d:if phd{"Doctorate"}else{"Master"})  #if g("conferral_date_en")!=""{[conferred in #g("conferral_date_en")]}#(".")])],z:10pt)
      v(9mm)
      if names.len()>0{c(en-author,z:10pt)}
      v(8mm)
      if g("department_en")!=""{c([Department of #g("department_en")],z:10pt)}
      c([Graduate School, Chungnam National University],z:10pt)
      c([Daejeon, Korea],z:10pt)
      if named and g("advisor_en")!=""{v(7mm);c([(Supervised by Professor #g("advisor_en"))],z:10pt)}
      v(10mm)
      if "abstract-en" in slots{s("abstract-en")}else{s("abstract")}
      if g("keywords_en")!=""{v(lead);[Keywords : #g("keywords_en")]}
    }
  }
  if "appendix" in slots{
    part([부록],{
      set heading(numbering:"A.1", supplement: [부록])
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        align(center,it)
      }
      show figure.where(kind:table):set figure(numbering:n=>[#numbering("A",counter(heading).get().first())-#n])
      show figure.where(kind:image):set figure(numbering:n=>[#numbering("A",counter(heading).get().first())-#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first())-#n)])
      s("appendix")
    })
  }
}
