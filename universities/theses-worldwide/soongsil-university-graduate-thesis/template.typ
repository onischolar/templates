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
  let school=[숭실대학교 대학원]
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=if names.len()>0{names.join(" · ")}else{""}
  let advisor=if named{g("advisor")}else{""}
  let members=if named{g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let date=g("submission_date")
  let lead=11pt
  let next()=pagebreak(weak:true)
  let c(x,z:14pt,w:"bold")=block(width:100%,{
    set text(size:z,weight:w)
    set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
    align(center,x)
  })
  let cover()={
    align(left,text(size:14pt,weight:"bold",[#degree 학위 논문]))
    v(48mm)
    c(meta.title,z:18pt)
    if g("subtitle")!=""{c(g("subtitle"),w:"regular")}
    if g("title_en")!=""{
      v(8mm)
      c(g("title_en"),z:18pt)
      if g("subtitle_en")!=""{c(g("subtitle_en"),w:"regular")}
    }
    v(1fr)
    c(date)
    v(15mm)
    c(school,z:18pt)
    if g("department")!=""{v(6mm);c(g("department"))}
    if author!=""{v(6mm);c(author)}
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:30mm,bottom:35mm,x:30mm),numbering:none,header:none,footer:none)
  set text(font:("신명조",)+latin-serif,lang:"ko",region:"KR",size:11pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:1em,all:true))
  cover()
  next()
  box(width:0pt,height:0pt)
  pagebreak(weak:false)
  cover()
  next()
  align(left,text(size:14pt,weight:"bold",[#degree 학위 논문]))
  v(48mm)
  c(meta.title,z:18pt)
  if g("subtitle")!=""{c(g("subtitle"),w:"regular")}
  if advisor!=""{v(8mm);c([지도교수 #advisor],w:"regular")}
  v(1fr)
  c([이 논문은 #degree 학위 논문으로 제출함])
  v(12mm)
  c(date)
  v(15mm)
  c(school,z:18pt)
  if g("department")!=""{v(6mm);c(g("department"))}
  if author!=""{v(6mm);c(author)}
  next()
  v(10mm)
  c([#if author!=""{[#(author+"의") ]}#degree 학위 논문을 인준함],z:18pt)
  v(15mm)
  align(center,block(width:92%,{
    set text(size:14pt,weight:"bold")
    set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
    let n=if phd{5}else{3}
    for i in range(n){
      grid(columns:(31mm,1fr,8mm),column-gutter:3mm,align:left+horizon,
        if i==0{[심사위원장]}else{[심사위원]},
        box(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),if i < members.len(){members.at(i)}else{[]}),
        [인],
      )
      if i < n - 1{v(11mm)}
    }
  }))
  v(1fr)
  c(g("approval_date",d:date))
  v(12mm)
  c(school,z:18pt)
  next()
  if named and "acknowledgements" in slots{
    c([감사의 글],z:14pt)
    v(lead)
    s("acknowledgements")
    next()
  }
  set page(margin:(top:30mm,bottom:37mm,x:20mm),numbering:"i",footer-descent:8mm,footer:context align(center,counter(page).display("- i -")))
  counter(page).update(1)
  set heading(numbering:(..args)=>{
    let a=args.pos()
    if a.len()==1{[제 #a.first() 장#h(.5em)]}else{numbering("1.1",..a)}
  })
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(font:("견명조",)+latin-serif)
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:2):set block(above:lead,below:14.17pt,sticky:true)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:("중고딕",)+zh-sans,size:11pt)
  show figure.where(kind:table):set figure(supplement:[표],numbering:n=>[#counter(heading).get().first()-#n])
  show figure.where(kind:image):set figure(supplement:[그림],numbering:n=>[#counter(heading).get().first()-#n])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,context {
    if it.numbering!=none{[#("[")#it.supplement #it.counter.display(it.numbering)#("]") ]} 
    it.body
  }))
  set math.equation(numbering:n=>[(#counter(heading).get().first()-#n)],supplement:[식])
  set table(align:left+top)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:0pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let contents(t,target)={
    c(text(font:("중고딕",)+zh-sans,t),z:16pt)
    v(15mm)
    outline(title:none,target:target,indent:1em)
  }
  context if query(heading.where(outlined:true)).len()>0{
    contents([목 차],heading.where(outlined:true))
  }
  context if query(figure.where(kind:table)).len()>0{
    next()
    show outline.entry:it=>link(it.element.location(),it.indented([#("[")#it.prefix()#("]")],[#it.body() #box(width:1fr,repeat[.]) #it.page()]))
    contents([표 목 차],figure.where(kind:table))
  }
  context if query(figure.where(kind:image)).len()>0{
    next()
    show outline.entry:it=>link(it.element.location(),it.indented([#("[")#it.prefix()#("]")],[#it.body() #box(width:1fr,repeat[.]) #it.page()]))
    contents([그 림 목 차],figure.where(kind:image))
  }
  if "abstract" in slots{
    next()
    {
      show heading:set text(size:14pt,weight:"bold")
      heading(numbering:none,[국문초록])
    }
    v(10mm)
    align(right,block({
      g("department")
      v(lead)
      school
    }))
    v(lead)
    s("abstract")
  }
  if "abstract-en" in slots{
    next()
    set text(lang:"en",region:"US")
    {
      show heading:set text(size:14pt,weight:"bold")
      heading(numbering:none,[ABSTRACT])
    }
    v(10mm)
    align(right,block({
      if g("department_en")!=""{g("department_en");v(lead)}
      [Graduate School of Soongsil University]
    }))
    v(lead)
    s("abstract-en")
  }
  next()
  set page(margin:(top:35mm,bottom:37mm,x:20mm),numbering:"1",footer-descent:8mm,footer:context align(center,counter(page).display("- 1 -")))
  counter(page).update(1)
  let reset()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
  }
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{
        pagebreak(weak:true)
        reset()
      }
      block(width:100%,above:lead,below:28.35pt,sticky:true,align(center,it))
    }
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]){
    next()
    align(center,heading(numbering:none,text(font:("중고딕",)+zh-sans,[참고문헌])))
    render-bib(slots.bibliography,hanging-indent:2em)
  }
  if "appendix" in slots{
    next()
    v(1fr)
    align(center,heading(numbering:none,text(font:("중고딕",)+zh-sans,[부 록])))
    v(1fr)
    next()
    set heading(numbering:"A.1", supplement: [부록])
    counter(heading).update(0)
    show heading.where(level:1):it=>{
      reset()
      it
    }
    show figure.where(kind:table):set figure(numbering:n=>[#numbering("A",counter(heading).get().first())-#n])
    show figure.where(kind:image):set figure(numbering:n=>[#numbering("A",counter(heading).get().first())-#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first())-#n)])
    s("appendix")
  }
}
