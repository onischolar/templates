#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let degree=if g("degree_type",d:"masters")=="doctorate"{"박사"}else{"석사"}
  let phd=degree=="박사"
  let school=[계명대학교 대학원]
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=if names.len()>0{names.join(" · ")}else{""}
  let en-names=if named{meta.authors.map(a=>{
    let n=a.at("name_en",default:"")
    if n==none or n==""{a.name}else{n}
  })}else{()}
  let author-en=if en-names.len()>0{en-names.join(" · ")}else{""}
  let advisor=if named{g("advisor")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let date=g("conferral_date")
  let lead=8.8pt
  let next()=pagebreak(weak:true)
  let c(x,z:14pt,l:5pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(leading:l,spacing:l,first-line-indent:0pt,justify:false)
    align(center,x)
  })
  set document(title:meta.title,author:names)
  set page(width:185mm,height:255mm,margin:(top:40mm,bottom:25mm,x:25mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:11pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  c(text(tracking:1.5pt,[#degree 학위논문]),z:12pt)
  v(14mm)
  c(meta.title,z:21pt)
  if g("subtitle")!=""{c(g("subtitle"),z:16pt)}
  v(1fr)
  c(school,z:14pt)
  if g("department")!=""{v(5mm);c(g("department"),z:12pt)}
  if author!=""{v(9mm);c(author,z:14pt)}
  v(1fr)
  if advisor!=""{c([지도교수 #advisor],z:14pt);v(18mm)}
  c(date,z:14pt)
  next()
  v(10mm)
  c(meta.title,z:21pt)
  if g("subtitle")!=""{c(g("subtitle"),z:16pt)}
  v(1fr)
  if advisor!=""{c([지도교수 #advisor],z:14pt);v(19mm)}
  c([이 논문을 #degree 학위 논문으로 제출함],z:12pt)
  v(19mm)
  c(date,z:14pt)
  v(1fr)
  c(school,z:14pt)
  if g("department")!=""{v(4mm);c(g("department"),z:12pt)}
  v(12mm)
  if author!=""{c(author,z:14pt)}
  next()
  c([#if author!=""{[#(author + "의") ]}#degree 학위 논문을 인준함],z:21pt)
  v(19mm)
  align(center,block(width:90%,{
    set text(size:14pt)
    set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
    let n=if phd{5}else{3}
    for i in range(n){
      grid(columns:(15mm,1fr,30mm),column-gutter:3mm,align:left+horizon,
        if i==0{[주 심]}else{[부 심]},
        box(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),if i < members.len(){members.at(i)}else{[]}),
        if i==1{text(size:11pt,[(지도교수)])}else if i==4{text(size:11pt,[(외부심사위원)])}else{[]},
      )
      if i < n - 1{v(11mm)}
    }
  }))
  v(1fr)
  c(school,z:16pt)
  v(12mm)
  c(g("approval_date",d:date),z:14pt)
  next()
  if named and "dedication" in slots{
    v(1fr)
    c(s("dedication"),z:15pt,l:27pt)
    v(1fr)
    next()
  }
  let ack(x,title)={
    c(title,z:15pt,l:45pt)
    v(19mm)
    x
    v(1fr)
    c(g("acknowledgement_date",d:date),z:11pt)
    v(12mm)
    if author!=""{c(author,z:13pt)}
    next()
  }
  if named and "acknowledgements" in slots{
    if g("ack_language",d:"ko")=="en"{
      set text(lang:"en",region:"US")
      ack(s("acknowledgements"),[Acknowledgements])
    }else{ack(s("acknowledgements"),[감사의 말씀])}
  }
  // Body and contents: general form 8/9; the faculty may require another hierarchy.
  set page(margin:(top:36mm,bottom:19mm,x:25mm),numbering:"i",footer:context align(center,counter(page).display("i")))
  counter(page).update(1)
  let roman=g("heading_scheme",d:"decimal")=="roman"
  set heading(numbering:(..args)=>{
    let a=args.pos()
    if roman{
      if a.len()==1{numbering("I.",a.first())}else{numbering("1.",..a.slice(1))}
    }else if a.len()==1{numbering("1.",a.first())}else{numbering("1.1",..a)}
  })
  show heading:set text(size:15pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:2):set block(above:32.5pt,below:32.5pt,sticky:true)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt,weight:"bold")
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
  context if query(heading.where(outlined:true)).len()>0{
    set par(leading:11pt,spacing:11pt,first-line-indent:0pt,justify:false)
    c([목 차],z:15pt)
    v(13mm)
    outline(title:none,indent:1em)
    if query(figure.where(kind:table)).len()>0{
      next()
      c([표목차],z:15pt)
      v(13mm)
      outline(title:none,target:figure.where(kind:table))
    }
    if query(figure.where(kind:image)).len()>0{
      next()
      c([그림목차],z:15pt)
      v(13mm)
      outline(title:none,target:figure.where(kind:image))
    }
  }
  next()
  set page(numbering:"1",footer:context align(center,counter(page).display("- 1 -")))
  counter(page).update(1)
  let part(t,x,listed:true)={
    next()
    align(center,heading(numbering:none,outlined:listed,t))
    x
  }
  {
    show heading.where(level:1):it=>block(width:100%,above:45pt,below:45pt,sticky:true,align(center,it))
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
  // Form 10 and form 11 are in this order after the body.
  if "abstract-en" in slots{
    next()
    set text(lang:"en",region:"US")
    c(g("title_en",d:meta.title),z:13pt,l:10.4pt)
    v(16pt)
    if author-en!=""{c(author-en,z:10pt)}
    if g("department_en")!=""{c(g("department_en"),z:9pt)}
    c([Graduate School],z:9pt)
    c([Keimyung University],z:9pt)
    if named and g("advisor_en")!=""{c([(Supervised by Professor #g("advisor_en"))],z:9pt)}
    v(11pt)
    show heading:set text(font:latin-sans,size:10pt,weight:"bold")
    show heading:set block(above:10pt,below:10pt,sticky:true)
    heading(numbering:none,outlined:true,[(Abstract)])
    set par(leading:22pt,spacing:22pt,first-line-indent:(amount:1em,all:true),justify:true)
    s("abstract-en")
  }
  if "abstract" in slots{
    next()
    c(meta.title,z:13pt,l:10.4pt)
    v(16pt)
    if author!=""{c(author,z:10pt)}
    c(school,z:9pt)
    if g("department")!=""{c(g("department"),z:10pt)}
    if advisor!=""{c([(지도교수 #advisor)],z:10pt)}
    v(11pt)
    show heading:set text(font:zh-sans,size:10pt,weight:"bold")
    show heading:set block(above:10pt,below:10pt,sticky:true)
    heading(numbering:none,outlined:true,[(초록)])
    set par(leading:22pt,spacing:22pt,first-line-indent:(amount:1em,all:true),justify:true)
    s("abstract")
  }
  if named and "cv" in slots{
    part([이력서],{
      set heading(numbering:none,outlined:false)
      show heading:set text(size:13pt)
      set par(leading:11pt,spacing:11pt)
      s("cv")
    })
  }
}
