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
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let advisor=if named{g("advisor")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let next()=pagebreak(weak:true)
  let school=[한국외국어대학교 대학원]
  let fs=11pt
  let pitch=25pt
  let lead=pitch - fs
  set document(title:meta.title,author:names)
  set page(width:19cm,height:26cm,margin:(x:2.5cm,y:2cm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:fs,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let c(x,z:16pt)=block(width:100%,{
    set text(size:z)
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:4pt)
    align(center,x)
  })
  let title(with-en:false)={
    c(meta.title,z:26pt)
    if g("subtitle")!=""{v(4pt);c([– #g("subtitle") –])}
    if with-en and g("title_en")!=""{v(5pt);c(g("title_en"))}
  }
  let bottom-info(date)={
    c(school)
    if g("department")!=""{v(6pt);c(g("department"),z:14pt)}
    if named and names.len()>0{v(6pt);c(author)}
    v(5pt)
    c(date,z:14pt)
  }
  let cover()={
    v(5mm)
    c([#degree#("학위논문")])
    v(16mm)
    title()
    v(1fr)
    bottom-info(g("conferral_date"))
    v(8mm)
  }
  if g("print_cover",d:"no")=="yes" {cover();next()}
  cover()
  next()
  v(5mm)
  c([#degree#("학위논문")])
  v(16mm)
  title(with-en:true)
  v(1fr)
  if advisor!=""{c([지도 #advisor 교수]);v(8mm)}
  c([이 논문을 #g("degree_field")#degree#("학위논문으로 제출합니다.")])
  v(1fr)
  bottom-info(g("submission_date",d:g("conferral_date")))
  v(8mm)
  next()
  if named and "approval" in slots{s("approval")}else{
    v(35mm)
    c([이 논문을 #if named and names.len()>0 {[#author#("의 ")]}#g("degree_field")#degree#("학위 논문으로 인정함")])
    v(35mm)
    c(g("approval_date",d:g("conferral_date")),z:14pt)
    v(30mm)
    align(center,block(width:84%,{
      set text(size:14pt)
      set par(first-line-indent:0pt,justify:false,leading:4pt)
      grid(columns:(auto,1fr,auto),column-gutter:5mm,row-gutter:6mm,align:left+top,
        ..range(calc.max(if phd{5}else{3},members.len())).map(i=>(
          if i==0{[심사위원장]}else{[심사위원]},
          block(width:100%,{members.at(i,default:"");line(length:100%,stroke:.5pt)}),
          [(인)]
        )).flatten()
      )
    }))
    v(1fr)
    c(school)
  }
  next()
  set page(margin:(x:2.5cm,y:3.25cm),numbering:none)
  if named and "acknowledgements" in slots{c([감사의 글]);s("acknowledgements");next()}
  set page(numbering:"i",footer-descent:50%,footer:context align(center,text(size:10pt,counter(page).display("i"))))
  counter(page).update(1)
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if g("heading_scheme",d:"roman")=="korean" {
      if a.len()==1{[제#a.first()장]}
      else if a.len()==2{[제#a.last()절]}
      else if a.len()==3{numbering("(1)",a.last())}
      else{a.map(str).join(".")}
    }else{
      if a.len()==1{numbering("I",a.first())+"."}
      else if a.len()==2{numbering("A",a.last())+"."}
      else if a.len()==3{numbering("(1)",a.last())}
      else{numbering("a",a.last())+"."}
    }
  })
  show heading:set text(weight:"bold",size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:fs)
  show heading.where(level:1):it=>align(center,it)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure(supplement:[표],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[도],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:lead,first-line-indent:0pt,justify:false)
  set table(align:left+top)
  set math.equation(supplement:[식],numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x)={
    next()
    heading(numbering:none,t)
    x
  }
  context if query(heading.where(outlined:true)).len()>0{
    heading(numbering:none,outlined:false,[목 차])
    outline(title:none,indent:1em)
  }
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page([표목차],table)
  list-page([도목차],image)
  next()
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  counter(page).update(1)
  {
    show heading.where(level:1):it=>{next();align(center,it)}
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]){part([참고문헌],render-bib(slots.bibliography))}
  if "appendix" in slots{
    part([부록],{
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: [부록])
      s("appendix")
    })
  }
  if "index" in slots{part([색인],s("index"))}
  if "abstract-en" in slots or "abstract" in slots{
    part([초 록],{
      set text(lang:"en",region:"US")
      c([ABSTRACT])
      v(lead)
      c(g("title_en",d:meta.title))
      v(lead)
      align(right,{
        set par(first-line-indent:0pt,justify:false)
        if named and en-author!=""{en-author;linebreak()}
        if g("department_en")!=""{[Department of #g("department_en")];linebreak()}
        [Graduate School#linebreak()Hankuk University of Foreign Studies]
      })
      v(lead)
      if "abstract-en" in slots {s("abstract-en")}else{s("abstract")}
      if g("keywords_en")!=""{v(lead);[Keywords: #g("keywords_en")]}
      else if meta.keywords.len()>0{v(lead);[Keywords: #meta.keywords]}
    })
  }
}
