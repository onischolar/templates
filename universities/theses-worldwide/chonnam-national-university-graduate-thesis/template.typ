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
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(" · ")
  let en-author=if named{meta.authors.map(a=>a.at("name_en",default:a.name)).join(" · ")}else{""}
  let advisor=if named{g("advisor")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let examination=g("document_stage",d:"final")=="examination"
  let degree-type=if examination{[학위청구논문]}else{[학위논문]}
  let school=[전남대학교 대학원]
  let size=11pt
  let lead=11pt
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:45mm,bottom:40mm,x:35mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let c(x,z:16pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    align(center,x)
  })
  let cover()={
    c([#g("degree_field") #degree#degree-type],z:14pt)
    v(15mm)
    c(meta.title,z:26pt,w:"bold")
    v(30mm)
    c(school)
    if g("department")!=""{v(5mm);c(g("department"))}
    if names.len()>0{v(15mm);c(author)}
    v(1fr)
    c(g("conferral_date"))
  }
  cover()
  next()
  cover()
  next()
  set page(margin:(top:40mm,bottom:40mm,x:35mm))
  c(meta.title,z:26pt,w:"bold")
  v(20mm)
  c([이 논문을 #g("degree_field") #degree#("학위 논문으로 제출함")])
  v(6mm)
  c(school)
  if g("department")!=""{v(3mm);c(g("department"))}
  if names.len()>0{v(3mm);c(author)}
  if advisor!=""{v(3mm);c([지도교수 #advisor])}
  v(1fr)
  c([#if names.len()>0{[#author#("의 ")]}#g("degree_field") #degree#("의 학위논문을 인준함")])
  v(6mm)
  align(center,block(width:76%,{
    set text(size:16pt)
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    for i in range(if phd{5}else{3}){
      grid(columns:(80pt,1fr,auto),column-gutter:5mm,align:left+bottom,
        if i==0{[심사위원장]}else{[심사위원]},
        members.at(i,default:""),
        [(인)]
      )
      if i < (if phd{4}else{2}){v(8.2pt)}
    }
  }))
  v(4mm)
  c(g("conferral_date"))
  next()
  set page(margin:(top:35mm,bottom:25mm,left:35mm,right:30mm),numbering:"i",footer:context align(center,text(size:10pt,counter(page).display("i"))))
  counter(page).update(1)
  let korean(x)=("가","나","다","라","마","바","사","아","자","차","카","타","파","하").at(calc.rem(x - 1,14))
  set heading(numbering:(..n)=>{
    let a=n.pos()
    let x=a.last()
    if a.len()==1{numbering("1.",x)}
    else if a.len()==2{[#korean(x).]}
    else if a.len()==3{numbering("1)",x)}
    else if a.len()==4{[#korean(x))]}
    else if a.len()==5{numbering("(1)",x)}
    else{[(#korean(x))]}
  })
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
  show figure.where(kind:table):set figure(supplement:[표],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[그림],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  set figure(gap:6pt)
  set table(align:left+top)
  set math.equation(supplement:[식],numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x)={
    next()
    align(center,heading(numbering:none,t))
    x
  }
  context if query(heading.where(outlined:true)).len()>0{
    align(center,heading(numbering:none,outlined:false,[목차]))
    outline(title:none,indent:1em)
  }
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page([표 목차],table)
  list-page([그림 목차],image)
  if "abstract" in slots{
    next()
    c(meta.title)
    if names.len()>0{v(15mm);c(author)}
    v(10mm)
    c([#school #g("department")],z:11pt)
    if advisor!=""{c([(지도교수 : #advisor)],z:11pt)}
    v(15mm)
    {
      show heading:set text(size:11pt,weight:"regular")
      heading(numbering:none,[(초록)])
    }
    s("abstract")
    if meta.keywords.len()>0{v(lead);[주제어: #meta.keywords]}
  }
  next()
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  counter(page).update(1)
  slots.body
  if slots.bibliography not in (none,[],[ ]){part([참고문헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "abstract-en" in slots{
    next()
    {
      set text(lang:"en",region:"US")
      c(g("title_en",d:meta.title))
      if names.len()>0{v(15mm);c(en-author)}
      v(10mm)
      if g("department_en")!=""{c(g("department_en"),z:11pt)}
      c([Graduate School, Chonnam National University],z:11pt)
      if named and g("advisor_en")!=""{c([(Supervised by Professor #g("advisor_en"))],z:11pt)}
      v(15mm)
      {
        show heading:set text(size:11pt,weight:"regular")
        heading(numbering:none,[(Abstract)])
      }
      s("abstract-en")
      if g("keywords_en")!=""{v(lead);[Keywords: #g("keywords_en")]}
    }
  }
  if "appendix" in slots{
    part([부록],{
      set heading(numbering:"A.1", supplement: [부록])
      counter(heading).update(0)
      s("appendix")
    })
  }
}
