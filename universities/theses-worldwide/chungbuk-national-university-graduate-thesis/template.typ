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
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(" · ")
  let en-author=if named{meta.authors.map(a=>a.at("name_en",default:a.name)).join(" · ")}else{""}
  let advisor=if named{g("advisor")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let school=[충 북 대 학 교 대 학 원]
  let degree-title=[#g("degree_field")#degree 학위논문]
  let size=11pt
  let lead=8.8pt
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(width:190mm,height:260mm,margin:30mm,numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let c(x,z:14pt)=block(width:100%,{
    set text(size:z)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,x)
  })
  c(degree-title)
  v(20mm)
  c(meta.title,z:16pt)
  if g("title_en")!=""{v(10mm);c(g("title_en"))}
  v(1fr)
  c(school)
  if g("department")!=""{v(10mm);c(g("department"))}
  if names.len()>0{v(10mm);c(author)}
  v(20mm)
  c(g("conferral_date"),z:12pt)
  next()
  c(degree-title)
  v(20mm)
  c(meta.title,z:16pt)
  if g("title_en")!=""{v(10mm);c(g("title_en"))}
  v(1fr)
  if advisor!=""{c([지도교수 #advisor]);v(15mm)}
  if g("department")!=""{c(g("department"));v(10mm)}
  if names.len()>0{c(author);v(15mm)}
  c([이 논문을 #g("degree_field")#degree 학위논문으로 제출함.],z:12pt)
  v(20mm)
  c(g("submission_date"),z:12pt)
  next()
  v(10mm)
  c([본 논문을 #if names.len()>0{[#author#("의 ")]}#g("degree_field")#degree 학위논문으로 인정함.])
  v(25mm)
  block(width:100%,{
    set text(size:16pt)
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    for i in range(if phd{5}else{3}){
      grid(columns:(104pt,1fr,20mm),column-gutter:2mm,align:left+bottom,
        if i==0{[심사위원장]}else if phd and i==1{[심사부위원장]}else{[심사위원]},
        members.at(i,default:""),
        block(width:100%,height:14pt,stroke:(bottom:0.4pt))
      )
      v(6mm)
    }
  })
  v(1fr)
  c(school)
  v(20mm)
  c(g("approval_date"),z:12pt)
  next()
  set heading(numbering:(..args)=>{
    let a=args.pos()
    let n=a.last()
    let depth=a.len()
    if depth==1{numbering("I.",n)}
    else if depth==2{numbering("1.",n)}
    else if depth==3{numbering("(1)",n)}
    else{numbering("①",n)}
  })
  show heading:set text(font:latin-sans,size:15pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):it=>align(center,it)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt)
  show figure.where(kind:table):set figure(supplement:[표],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[그림],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>context {
    let f=it
    let n=counter(figure.where(kind:f.kind)).display(f.numbering)
    block(width:100%,sticky:true,align(center,[<#f.supplement #n> #f.body]))
  }
  set math.equation(supplement:[식],numbering:"(1)")
  set table(align:left+top)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x)={
    next()
    heading(numbering:none,t)
    x
  }
  set page(margin:(top:30mm,bottom:30mm,left:30mm,right:20mm),numbering:"i",footer:context align(center,text(size:10pt,counter(page).display("i"))))
  counter(page).update(1)
  context if query(heading.where(outlined:true)).len()>0{
    align(center,heading(numbering:none,outlined:false,[차 례]))
    outline(title:none,indent:1em)
  }
  if "abstract-en" in slots or "abstract" in slots{
    next()
    {
      set text(lang:"en",region:"US",size:10pt)
      set par(leading:8pt,spacing:8pt)
      counter(footnote).update(0)
      c([#g("title_en",d:meta.title)#footnote(numbering:"*",[A thesis for the degree of #if phd{[Doctor]}else{[Master]}#if g("conferral_date_en")!=""{[ in #g("conferral_date_en")]}#(".")])])
      v(10mm)
      if names.len()>0{c(en-author,z:12pt)}
      v(10mm)
      if g("department_en")!=""{c([Department of #g("department_en")],z:11pt)}
      c([Graduate School, Chungbuk National University],z:11pt)
      c([Cheongju, Korea],z:11pt)
      if named and g("advisor_en")!=""{c([Supervised by Professor #g("advisor_en")],z:11pt)}
      v(15mm)
      {show heading:set text(font:latin-serif,size:11pt);align(center,heading(numbering:none,[Abstract]))}
      if "abstract-en" in slots{s("abstract-en")}else{s("abstract")}
      if g("keywords_en")!=""{v(lead);[Key words: #g("keywords_en")]}
    }
  }
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page([표차례],table)
  list-page([그림차례],image)
  if "symbols" in slots{part([기 호],s("symbols"))}
  next()
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  counter(page).update(1)
  counter(footnote).update(0)
  slots.body
  if slots.bibliography not in (none,[],[ ]){part([참고문헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "appendix" in slots{
    part([부록],{
      set heading(numbering:"A.1", supplement: [부록])
      counter(heading).update(0)
      s("appendix")
    })
  }
  if named and "acknowledgements" in slots{part([감사의 글],s("acknowledgements"))}
}
