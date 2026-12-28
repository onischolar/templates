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
  let phd=g("degree_type",d:"masters")=="doctorate"
  let degree=if phd{"박사"}else{"석사"}
  let school=[서강대학교 대학원]
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=if names.len()>0{names.join(" · ")}else{""}
  let advisor=if named{g("advisor")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let date=g("submission_month")
  let size=if g("body_size",d:"11")=="10"{10pt}else{11pt}
  let lead=size*(float(g("line_spacing",d:"1.8"))-1)
  let next()=pagebreak(weak:true)
  let c(x,z:22pt,l:6pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(leading:l,spacing:l,first-line-indent:0pt,justify:false)
    align(center,x)
  })
  let affiliation()={
    c(school)
    if g("department")!=""{
      v(5mm)
      c([#g("department")#if g("major")!=""{[ (#g("major"))]}])
    }
    if author!=""{v(5mm);c(author)}
  }
  let titles()={
    c(meta.title,z:26pt,l:30.7pt)
    if g("subtitle")!=""{v(12mm);c(g("subtitle"),z:18pt)}
  }
  let cover()={
    if phd{c([박사학위논문],z:18pt);v(25mm)}else{v(34mm)}
    titles()
    v(1fr)
    c(date,z:16pt)
    v(27mm)
    affiliation()
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:20mm,bottom:40mm,x:35mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:2em,all:true),justify:true)
  cover()
  next()
  cover()
  next()
  v(30mm)
  titles()
  if advisor!=""{v(20mm);c([지도교수 #advisor],z:18pt)}
  v(1fr)
  c([이 논문을 #g("degree_field") #degree 학위논문으로 제출함],z:16pt)
  v(14mm)
  c(g("submission_date",d:date),z:16pt)
  v(12mm)
  affiliation()
  next()
  v(10mm)
  c(underline([논 문 인 준 서]),z:22pt)
  v(13mm)
  c([#if author!=""{[#(author+"의") ]}#g("degree_field") #degree 학위논문을 인준함.],z:16pt)
  v(15mm)
  c(g("approval_date",d:date),z:16pt)
  v(20mm)
  align(center,block(width:75%,{
    set text(size:16pt)
    set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
    let n=if phd{5}else{3}
    for i in range(n){
      grid(columns:(15mm,1fr,9mm),column-gutter:3mm,align:left+horizon,
        if i==0{[주심]}else{[부심]},
        box(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),if i < members.len(){members.at(i)}else{[]}),
        [인],
      )
      if i < n - 1{v(12mm)}
    }
  }))
  next()
  set page(margin:(top:53mm,bottom:53mm,x:35mm),numbering:"i",footer-descent:17mm,footer:context align(center,counter(page).display("i")))
  counter(page).update(1)
  set heading(numbering:"1.1")
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:size)
  show figure.where(kind:table):set figure(supplement:[표],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[그림],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[식])
  set table(align:left+top)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:0pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x,listed:true)={
    next()
    align(center,heading(numbering:none,outlined:listed,t))
    x
  }
  if named and "acknowledgements" in slots{part([감사의 글],s("acknowledgements"),listed:false);next()}
  context if query(heading.where(outlined:true)).len()>0{
    c([차례],z:16pt,w:"bold")
    outline(title:none,indent:1em)
    if query(figure.where(kind:image)).len()>0{
      next()
      c([그림 차례],z:16pt,w:"bold")
      outline(title:none,target:figure.where(kind:image))
    }
    if query(figure.where(kind:table)).len()>0{
      next()
      c([표 차례],z:16pt,w:"bold")
      outline(title:none,target:figure.where(kind:table))
    }
  }
  if "symbols" in slots{part([약기호표],s("symbols"))}
  if "abstract" in slots{
    next()
    heading(numbering:none,[국문초록(요약) 및 주제어(키워드)])
    v(6mm)
    c(meta.title,z:16pt,w:"bold")
    v(7mm)
    s("abstract")
    if meta.keywords.len()>0{
      v(1fr)
      block(breakable:false,[
        *주제어(키워드, 색인어)*         #meta.keywords
      ])
    }
  }
  next()
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{pagebreak(weak:true)}
      block(width:100%,above:lead,below:lead,sticky:true,align(center,it))
    }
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
  if "abstract-en" in slots{
    next()
    set text(lang:"en",region:"US")
    heading(numbering:none,[ABSTRACT])
    v(6mm)
    c(g("title_en",d:meta.title),z:16pt,w:"bold")
    v(7mm)
    s("abstract-en")
    if g("keywords_en")!=""{
      v(1fr)
      [Key words : #g("keywords_en")]
    }
  }
}
