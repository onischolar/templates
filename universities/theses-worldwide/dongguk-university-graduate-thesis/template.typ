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
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let size=11pt
  let pitch=float(g("line_spacing",d:"2.0"))*size
  let lead=pitch - size
  let school=[동국대학교 대학원]
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:40mm,y:55mm),numbering:none,header:none,footer:none)
  set text(font:("신명조",)+latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let c(x,z:16pt)=block(width:100%,{
    set text(size:z,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:4pt)
    align(center,x)
  })
  let cover-title(z:20pt)={
    c(meta.title,z:z)
    if g("subtitle")!=""{v(5pt);c([– #g("subtitle") –],z:16pt)}
  }
  let title-page()={
    c([#degree#("학위논문")])
    v(15mm)
    cover-title()
    v(10mm)
    if advisor!=""{c([지도교수 #advisor])}
    v(1fr)
    c([#school #g("department")])
    v(8mm)
    if names.len()>0{c(author)}
    v(8mm)
    c(g("conferral_date"))
  }
  title-page()
  next()
  title-page()
  next()
  if named and "approval" in slots{s("approval")}else{
    c([#degree#("학위논문")],z:16pt)
    v(4mm)
    cover-title(z:18pt)
    if names.len()>0{v(4mm);c(author,z:16pt)}
    if advisor!=""{v(4mm);c([지도교수 #advisor],z:14pt)}
    v(4mm)
    c([이 논문을 #degree#("학위 논문으로 제출함")],z:14pt)
    v(2mm)
    c(g("submission_date"),z:14pt)
    v(5mm)
    c([#if names.len()>0{[#author#("의 ")]}#g("degree_field") #degree#("학위 논문을 인준함")],z:14pt)
    v(2mm)
    c(g("approval_date"),z:14pt)
    v(1fr)
    align(center,block(width:68%,{
      set text(size:14pt,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:2pt)
      grid(columns:(auto,1fr),column-gutter:4mm,row-gutter:4mm,align:left+bottom,
        ..range(if phd{5}else{3}).map(i=>(
          if i==0{[위원장]}else{[위 원]},
          grid(columns:(1fr,auto),align:left+bottom,line(length:100%,stroke:.5pt),[(인)])
        )).flatten()
      )
    }))
    v(1fr)
    c(school)
  }
  next()
  set page(numbering:"i",footer-descent:50%,footer:context align(center,text(size:10pt,[– #counter(page).display("i") –])))
  counter(page).update(1)
  let hangul="가나다라마바사아자차카타파하".clusters()
  let letter(n)=hangul.at(calc.rem(n - 1,hangul.len()))
  set heading(numbering:(..n)=>{
    let a=n.pos()
    let k=a.last()
    if g("heading_scheme",d:"roman")=="korean"{
      if a.len()==1{[제#k#("장")]}
      else if a.len()==2{[제#k#("절")]}
      else if a.len()==3{numbering("1.",k)}
      else if a.len()==4{[#letter(k))]}
      else{numbering("(1)",k)}
    }else{
      if a.len()==1{numbering("I.",k)}
      else if a.len()==2{numbering("1.",k)}
      else if a.len()==3{[#letter(k).]}
      else if a.len()==4{numbering("1)",k)}
      else if a.len()==5{[#letter(k))]}
      else{numbering("(1)",k)}
    }
  })
  show heading:set text(weight:"bold",size:16pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):it=>if it.numbering==none{align(center,it)}else{align(left,it)}
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
  show figure.where(kind:table):set figure(supplement:[표],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[그림],numbering:"1")
  set figure.caption(separator:[. ],position:top)
  show figure.caption:set text(size:11pt)
  set figure(gap:6pt)
  set table(align:left+top)
  set math.equation(numbering:"(1)",supplement:[식])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2.7pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x)={
    next()
    heading(numbering:none,t)
    x
  }
  if "abstract" in slots{
    heading(numbering:none,outlined:false,[국문초록])
    c(meta.title,z:16pt)
    v(lead)
    s("abstract")
    if meta.keywords.len()>0{v(lead);[주제어: #meta.keywords]}
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    heading(numbering:none,outlined:false,[목 차])
    outline(title:none,indent:1em)
  }
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page([표 목 차],table)
  list-page([그림목차],image)
  next()
  set page(numbering:"1",footer:context align(center,text(size:10pt,[– #counter(page).display("1") –])))
  counter(page).update(1)
  {
    show heading.where(level:1):it=>{next();align(left,it)}
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]){part([참 고 문 헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "appendix" in slots{
    next()
    align(center+horizon,heading(numbering:none,[부록]))
    next()
    {
      set heading(numbering:"A.1", supplement: [부록])
      counter(heading).update(0)
      s("appendix")
    }
  }
  if "index" in slots{part([색인],s("index"))}
  if "abstract-en" in slots{
    part([ABSTRACT],{
      set text(lang:"en",region:"US")
      c(g("title_en",d:meta.title),z:16pt)
      v(lead)
      align(right,{
        set par(first-line-indent:0pt,justify:false)
        if names.len()>0{en-author;linebreak()}
        if g("department_en")!=""{g("department_en");linebreak()}
        [Graduate School of Dongguk University]
      })
      v(lead)
      s("abstract-en")
      if g("keywords_en")!=""{v(lead);[Keywords: #g("keywords_en")]}
    })
  }
}
