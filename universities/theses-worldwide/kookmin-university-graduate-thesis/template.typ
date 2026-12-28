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
  let school=[국민대학교 일반대학원]
  let size=11pt
  let pitch=22pt
  let lead=pitch - size
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:30mm,numbering:none,header:none,footer:none)
  set text(font:("신명조",)+latin-serif,lang:"ko",region:"KR",size:size,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true))
  let c(x,z:17pt)=block(width:100%,{
    set text(size:z)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:3pt)
    align(center,x)
  })
  let bilingual-title(request:false)={
    c(meta.title,z:22pt)
    if g("subtitle")!=""{
      v(4pt)
      c([– #g("subtitle") –],z:if request{17pt}else{13pt})
    }
    if g("title_en")!=""{v(5pt);c(g("title_en"),z:if request{17pt}else{13pt})}
    if g("subtitle_en")!=""{v(4pt);c([– #g("subtitle_en") –],z:if request{17pt}else{13pt})}
  }
  let school-info(request:false)={
    c(school,z:22pt)
    if g("department")!="" or g("major")!=""{
      v(4mm)
      c([#g("department") #g("major")],z:if request{13pt}else{17pt})
    }
    if names.len()>0{v(8mm);c(author,z:22pt)}
    v(8mm)
    c(g("conferral_date"),z:if request{13pt}else{17pt})
  }
  let cover()={
    v(7mm)
    c([#degree 학위논문])
    v(16mm)
    bilingual-title()
    v(1fr)
    school-info()
    v(8mm)
  }
  if g("print_cover",d:"no")=="yes"{cover();next()}
  cover()
  next()
  v(5mm)
  bilingual-title(request:true)
  v(1fr)
  if advisor!=""{c([지도교수 #advisor]);v(8mm)}
  c([이 논문을 #degree 학위논문으로 제출함],z:16pt)
  v(5mm)
  c(g("submission_date"),z:13pt)
  v(1fr)
  school-info(request:true)
  v(7mm)
  next()
  v(20mm)
  if names.len()>0{c([#author#("의")])}
  c([#degree 학위논문으로 인준함],z:17pt)
  v(15mm)
  c(g("approval_date"),z:15pt)
  v(1fr)
  align(center,block(width:68%,{
    set text(size:15pt)
    set par(first-line-indent:0pt,justify:false,leading:3pt)
    grid(columns:(auto,1fr,auto),column-gutter:5mm,row-gutter:9mm,align:left+top,
      ..range(if phd{5}else{3}).map(i=>(
        if i==0{[심사위원장]}else{[심사위원]},
        block(width:100%,{
          let name=members.at(i,default:"")
          if name==""{box(height:15pt)}else{name}
          line(length:100%,stroke:.5pt)
        }),
        [(인)]
      )).flatten()
    )
  }))
  v(1fr)
  c(school,z:16pt)
  v(7mm)
  next()
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if a.len()==1{[제#a.first()장]}
    else{a.map(str).join(".")+"."}
  })
  show heading:set text(size:13pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):it=>align(center,it)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
  show figure.where(kind:table):set figure(supplement:[표],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[그림],numbering:"1")
  set figure.caption(separator:[. ])
  set figure(gap:6pt)
  set table(align:left+top)
  set math.equation(supplement:[식],numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x)={
    next()
    heading(numbering:none,t)
    x
  }
  context if query(heading.where(outlined:true)).len()>0{
    heading(numbering:none,outlined:false,[차 례])
    outline(title:none,indent:1em)
  }
  next()
  set page(numbering:"i",footer-descent:50%,footer:context align(center,text(size:11pt,counter(page).display("i"))))
  counter(page).update(1)
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page([표 차례],table)
  list-page([그림 차례],image)
  if "symbols" in slots{part([약기호표],s("symbols"))}
  if "abstract" in slots{
    part([국문요약],{
      c(meta.title,z:16pt)
      v(lead)
      s("abstract")
      if meta.keywords.len()>0{v(lead);[주제어 : #meta.keywords]}
    })
  }
  next()
  set page(numbering:"1",footer:context align(center,text(size:11pt,counter(page).display("1"))))
  counter(page).update(1)
  {
    show heading.where(level:1):it=>{next();align(center,it)}
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]){part([참고문헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "abstract-en" in slots{
    next()
    heading(numbering:none,text(size:16pt,[Abstract]))
    {
      set text(lang:"en",region:"US")
      c(g("title_en",d:meta.title),z:16pt)
      v(lead)
      align(right,{
        set text(size:13pt)
        set par(first-line-indent:0pt,justify:false)
        if names.len()>0{en-author;linebreak()}
        if g("department_en")!=""{g("department_en");linebreak()}
        [The Graduate School#linebreak()Kookmin University]
      })
      v(lead)
      s("abstract-en")
      if g("keywords_en")!=""{v(lead);[Keywords : #g("keywords_en")]}
    }
  }
  if "appendix" in slots{
    part([부록],{
      set heading(numbering:"A.1", supplement: [부록])
      counter(heading).update(0)
      s("appendix")
    })
  }
  if "index" in slots{part([색인],s("index"))}
}
