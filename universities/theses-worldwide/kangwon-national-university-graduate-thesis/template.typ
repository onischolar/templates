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
  let school=[강원대학교대학원]
  let degree-title=[#g("degree_field") #degree 학위논문]
  let size=11pt
  let lead=6.6pt
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(width:210mm,height:297mm,margin:(top:40mm,bottom:30mm,x:30mm),numbering:none,header:none,footer:none)
  set text(font:("신명조",)+latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let c(x,z:15pt,w:"bold")=block(width:100%,{
    set text(size:z,weight:w)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,x)
  })
  c(degree-title)
  v(30mm)
  c(meta.title,z:19pt)
  v(18mm)
  if names.len()>0{c(author)}
  v(1fr)
  c(school,z:17pt)
  if g("department")!=""{v(10mm);c(g("department"))}
  v(10mm)
  c(g("conferral_date"))
  pagebreak()
  // The current official form expressly includes an unprinted leaf after the cover.
  pagebreak()
  set page(margin:(top:30mm,bottom:30mm,x:30mm))
  if advisor!=""{c([#advisor 교수지도])}
  c(degree-title)
  v(25mm)
  c(meta.title,z:19pt)
  if g("title_en")!=""{v(15mm);c(g("title_en"),z:17pt)}
  v(1fr)
  c(school,z:17pt)
  if g("department")!=""{v(10mm);c(g("department"))}
  if names.len()>0{v(10mm);c(author)}
  next()
  v(30mm)
  c([#if names.len()>0{[#author#("의 ")]}#degree 학위논문을\ 합격으로 판정함],z:17pt)
  v(20mm)
  c(g("approval_date"))
  v(1fr)
  block(width:100%,inset:(x:20mm),{
    set text(size:15pt,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    for i in range(if phd{5}else{3}){
      grid(columns:(90pt,1fr,auto),column-gutter:3mm,align:left+bottom,
        if i==0{[심사위원장]}else{[위 원]},
        members.at(i,default:""),
        [(인)]
      )
      v(10mm)
    }
  })
  next()
  set page(margin:(top:30mm,bottom:30mm,x:20mm))
  set heading(numbering:(..args)=>{
    let a=args.pos()
    let n=a.last()
    let depth=a.len()
    if depth==1{numbering("I.",n)}
    else if depth==2{numbering("1.",n)}
    else if depth==3{numbering("1)",n)}
    else if depth==4{numbering("(1)",n)}
    else{numbering("①",n)}
  })
  show heading:set text(size:15pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
  show figure.where(kind:table):set figure(supplement:[표],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[그림],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  set math.equation(supplement:[식],numbering:"(1)")
  set table(align:left+top)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x,listed:true)={
    next()
    align(center,heading(numbering:none,outlined:listed,t))
    x
  }
  if "abstract" in slots{
    c(meta.title,z:17pt)
    v(10mm)
    if names.len()>0{c(author)}
    v(10mm)
    c([강원대학교 대학원 #g("department")])
    v(15mm)
    text([초록])
    v(lead)
    s("abstract")
    if meta.keywords.len()>0{
      v(1fr)
      block(sticky:true,[□ 핵심주제어])
      block(width:100%,stroke:0.4pt,inset:5pt,{meta.keywords;v(lead)})
    }
  }
  if named and "acknowledgements" in slots{part([감사의 말],s("acknowledgements"),listed:false)}
  next()
  set page(margin:(top:30mm,bottom:30mm,x:30mm))
  context if query(heading.where(outlined:true)).len()>0{
    c([목 차],z:15pt)
    outline(title:none,indent:1em)
  }
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target),listed:false)}
  }
  list-page([표목차],table)
  list-page([그림목차],image)
  next()
  set page(margin:(top:30mm,bottom:30mm,x:20mm),numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  counter(page).update(1)
  {
    let first=heading.where(level:1)
    show first:it=>context {
      if counter(heading).get().first()==1{block(width:100%,below:15mm,align(center,it))}
      else{align(center,it)}
    }
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]){part([참고문헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "appendix" in slots{
    part([부록],{
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: [부록])
      s("appendix")
    })
  }
  if "abstract-en" in slots{
    next()
    set page(numbering:none,footer:none)
    {
      set text(lang:"en",region:"US",size:11pt)
      c(g("title_en",d:meta.title),z:17pt)
      v(10mm)
      if names.len()>0{c(en-author)}
      v(15mm)
      if g("department_en")!=""{c(emph([Department of #g("department_en")]))}
      c(emph([Graduate School, Kangwon National University]))
      v(15mm)
      c([Abstract])
      v(15mm)
      s("abstract-en")
      if g("keywords_en")!=""{
        v(1fr)
        block(sticky:true,[□ Keywords])
        block(width:100%,stroke:0.4pt,inset:5pt,{g("keywords_en");v(lead)})
      }
    }
  }
}
