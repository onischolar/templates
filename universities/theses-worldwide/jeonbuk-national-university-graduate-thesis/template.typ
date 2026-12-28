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
  let school=[전 북 대 학 교 대 학 원]
  let size=11pt
  let lead=7.7pt
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(width:182mm,height:257mm,margin:(top:30mm,bottom:30mm,x:30mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let c(x,z:14pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,x)
  })
  let title()={
    c(meta.title,z:23pt,w:"bold")
    if g("subtitle")!=""{v(4mm);c([- #g("subtitle") -])}
  }
  let ending(date)={
    v(1fr)
    c(date)
    v(20mm)
    c(school,z:16pt)
    if g("department")!=""{v(10mm);c(g("department"))}
    if names.len()>0{v(10mm);c(author,z:16pt)}
  }
  c([#degree 학위논문])
  v(25mm)
  title()
  ending(g("conferral_date"))
  next()
  v(30mm)
  title()
  if g("title_en")!=""{v(5mm);c(g("title_en"))}
  if g("subtitle_en")!=""{v(4mm);c([- #g("subtitle_en") -])}
  ending(g("conferral_date"))
  next()
  v(30mm)
  title()
  v(10mm)
  if advisor!=""{c([지도교수 #advisor]);v(6mm)}
  c([이 논문을 #g("degree_field") #degree#(" 학위논문으로 제출함.")])
  ending(g("submission_date"))
  next()
  v(30mm)
  c([#if names.len()>0{[#author#("의 ")]}#degree#("학위논문을 인준함.")],z:16pt)
  v(30mm)
  align(center,block(width:100%,{
    set text(size:14pt)
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    for i in range(if phd{5}else{3}){
      grid(columns:(42pt,1fr,auto),column-gutter:3mm,align:left+bottom,
        if i==0{[위원장]}else{[위원]},
        members.at(i,default:""),
        [(인)]
      )
      if i < (if phd{4}else{2}){v(4mm)}
    }
  }))
  v(1fr)
  c(g("approval_date"))
  v(10mm)
  c(school,z:16pt)
  next()
  // The library requires the unprinted leaves and spine to be removed from the upload.
  set page(margin:(top:43mm,bottom:45mm,x:17.5mm),numbering:"i",footer:context align(center,text(size:10pt,[- #counter(page).display("i") -])))
  counter(page).update(1)
  set heading(numbering:"1.1")
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:11pt)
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
  if "abstract-en" in slots or "abstract" in slots{
    next()
    {
      set text(lang:"en",region:"US")
      {show heading:set text(size:14pt);align(center,heading(numbering:none,[ABSTRACT]))}
      c(g("title_en",d:meta.title))
      if g("subtitle_en")!=""{c(g("subtitle_en"))}
      v(10mm)
      if names.len()>0{c(en-author)}
      if g("department_en")!=""{c(g("department_en"))}
      c([The Graduate School])
      c([Jeonbuk National University])
      v(lead)
      if "abstract-en" in slots{s("abstract-en")}else{s("abstract")}
      if g("keywords_en")!=""{
        v(lead)
        text(size:14pt,[keywords : #g("keywords_en")])
      }else if "abstract-en" not in slots and meta.keywords.len()>0{
        v(lead)
        text(size:14pt,[keywords : #meta.keywords])
      }
    }
  }
  next()
  set page(numbering:"1",footer:context align(center,text(size:10pt,[- #counter(page).display("1") -])))
  counter(page).update(1)
  slots.body
  if slots.bibliography not in (none,[],[ ]){part([참고문헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "appendix" in slots{
    part([부록],{
      set heading(numbering:"A.1", supplement: [부록])
      counter(heading).update(0)
      s("appendix")
    })
  }
}
