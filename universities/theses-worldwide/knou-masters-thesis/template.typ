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
  let author=if names.len()>0{names.join(" · ")}else{""}
  let author-en=if named{g("author_en",d:author)}else{""}
  let advisor=if named{g("advisor")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let school=[한국방송통신대학교 #g("graduate_school",d:"대학원")]
  let english-school=if g("graduate_school")=="경영대학원"{[Graduate School of Business Administration]}else{[Graduate School]}
  let next()=pagebreak(weak:true)
  let c(x,z:16pt,f:("신명조",)+latin-serif,w:"regular")=block(width:100%,{
    set text(size:z,font:f,weight:w)
    set par(leading:5pt,spacing:0pt,first-line-indent:0pt,justify:false)
    align(center,x)
  })
  let affiliation(date)={
    c(school)
    v(10mm)
    c(g("department"),z:14pt)
    if author!=""{v(10mm);c(author)}
    v(10mm)
    c(date,z:14pt)
  }
  let cover()={
    align(left,text(size:14pt,[석사학위논문]))
    v(22mm)
    c(meta.title,z:26pt)
    v(10mm)
    if g("title_en")!=""{c(g("title_en"),z:14pt,f:latin-sans)}
    v(1fr)
    affiliation(g("publication_year"))
  }
  set document(title:meta.title,author:names)
  set page(width:188mm,height:254mm,margin:(top:30mm,bottom:30mm,x:30mm),numbering:none,header:none,footer:none)
  set text(font:("신명조",)+latin-serif,lang:"ko",region:"KR",size:10pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:10pt,spacing:10pt,first-line-indent:(amount:10pt,all:true),justify:true)
  cover()
  next()
  box(width:0pt,height:0pt)
  pagebreak(weak:false)
  cover()
  next()
  v(30mm)
  c(meta.title,z:22pt)
  v(10mm)
  if g("title_en")!=""{c(g("title_en"),z:16pt)}
  if advisor!=""{v(10mm);c([지도교수 #advisor])}
  v(15mm)
  c([이 논문을 석사학위 논문으로 제출함])
  v(1fr)
  affiliation(g("submission_month"))
  next()
  v(30mm)
  if author!=""{align(left,text(size:16pt,[#(author+"의")]))}
  c([석사학위 논문을 인준함],z:22pt)
  v(25mm)
  align(center,block(width:83%,{
    set text(size:16pt)
    set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
    for i in range(3){
      grid(columns:(32mm,1fr,8mm),column-gutter:2mm,align:left+horizon,
        if i==0{[심사위원장]}else{[심사위원]},
        if i < members.len(){members.at(i)}else{[]},
        [인],
      )
      if i < 2{v(16mm)}
    }
  }))
  v(1fr)
  c(school)
  v(10mm)
  c(g("approval_month"),z:14pt)
  next()
  set page(margin:(top:25mm,bottom:35mm,x:25mm),numbering:"I",footer:context align(center,[-#counter(page).display("I")-]),footer-descent:20mm)
  counter(page).update(1)
  set heading(numbering:"I.1")
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:10pt,sticky:true)
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt)
  show figure.where(kind:table):set figure(supplement:[표],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[그림],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[식])
  set table(align:left+top)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:0pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x)={
    next()
    align(center,heading(numbering:none,t))
    x
  }
  if "abstract" in slots{
    c([논 문 요 약],z:22pt,f:latin-sans)
    v(10mm)
    c(meta.title,z:22pt,f:latin-sans)
    if author!=""{v(10mm);c(author)}
    v(10mm)
    c(school)
    c(g("department"),z:14pt)
    if advisor!=""{v(3mm);c([(지도교수 #advisor)])}
    v(15mm)
    text(size:10.5pt,s("abstract"))
    if meta.keywords.len()>0{parbreak();[주제어: #meta.keywords]}
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    c(text("- 목 차 -"),z:12pt)
    v(15mm)
    outline(title:none,indent:1em)
    if query(figure.where(kind:table)).len()>0{
      next()
      c(text("- 표 목 차 -"),z:12pt)
      outline(title:none,target:figure.where(kind:table))
    }
    if query(figure.where(kind:image)).len()>0{
      next()
      c(text("- 그 림 목 차 -"),z:12pt)
      outline(title:none,target:figure.where(kind:image))
    }
  }
  next()
  set page(numbering:"1",footer:context align(center,[-#counter(page).display("1")-]))
  counter(page).update(1)
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{next()}
      block(width:100%,above:10pt,below:10pt,sticky:true,align(center,it))
    }
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]){part([참고문헌],render-bib(slots.bibliography,hanging-indent:10pt))}
  if "appendix" in slots{
    part([부록],{
      set heading(numbering:"A.1", supplement: [부록])
      counter(heading).update(0)
      s("appendix")
    })
  }
  if "abstract-en" in slots{
    next()
    set text(lang:"en",region:"US",size:11.5pt)
    {
      show heading:it=>c([ABSTRACT],z:14pt,f:latin-sans)
      heading(numbering:none,[외국어초록])
    }
    v(10mm)
    c(g("title_en",d:meta.title),z:14pt,f:latin-sans)
    if author-en!=""{v(10mm);c([by],z:11.5pt);c(emph(author-en),z:15pt)}
    v(10mm)
    c(g("department_en"),z:11.5pt)
    c(english-school,z:11.5pt)
    c([Korea National Open University],z:11.5pt)
    if named and g("advisor_en")!=""{v(3mm);c([Supervised by Professor : #g("advisor_en")],z:11.5pt)}
    v(15mm)
    s("abstract-en")
    if g("keywords_en")!=""{parbreak();[Keywords: #g("keywords_en")]}
  }
  if named and "acknowledgements" in slots{part([감사의 글],s("acknowledgements"))}
  if named and "publication-consent" in slots{next();s("publication-consent")}
}
