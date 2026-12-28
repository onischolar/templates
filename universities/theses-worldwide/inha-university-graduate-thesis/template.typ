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
  let decimal=g("heading_scheme",d:"korean")=="decimal"
  let paper=g("paper",d:"b5")
  let width=if paper=="a4"{210mm}else if paper=="bound"{188mm}else{182mm}
  let height=if paper=="a4"{297mm}else{257mm}
  let school=[인하대학교 대학원]
  let size=11pt
  let pitch=float(g("line_spacing",d:"1.8"))*size
  let lead=pitch - size
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(width:width,height:height,margin:25mm,numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"ko",region:"KR",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let c(x,z:14pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,x)
  })
  let title()={
    c(meta.title,z:16pt,w:"bold")
    if g("subtitle")!=""{v(3pt);c(g("subtitle"),z:14pt)}
    if g("title_en")!=""{v(10pt);c(g("title_en"),z:14pt,w:"bold")}
    if g("subtitle_en")!=""{v(3pt);c(g("subtitle_en"),z:12pt)}
  }
  let cover-heading()={
    v(15mm)
    c([#g("degree_field")#degree#("학위 논문")])
    v(17mm)
    title()
    v(1fr)
    c(g("conferral_date"))
    v(1fr)
  }
  cover-heading()
  c(school)
  if g("department")!=""{v(8mm);c(g("department"))}
  if names.len()>0{v(8mm);c(author)}
  v(15mm)
  next()
  cover-heading()
  if advisor!=""{c([지도교수 #advisor],z:16pt)}
  v(10mm)
  c([이 논문을 #degree#("학위 논문으로 제출함")],z:16pt)
  v(22mm)
  next()
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if decimal{a.map(str).join(".")+if a.len()==1{"."}else{""}}
    else if a.len()==1{[제#a.first()장]}
    else if a.len()==2{[제#a.last()절]}
    else if a.len()==3{numbering("1.",a.last())}
    else{numbering("1)",a.last())}
  })
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):it=>if it.supplement==[summary] or (decimal and it.numbering!=none){align(left,it)}else{align(center,it)}
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
  let chapter-num=n=>[#counter(heading).get().first()-#n]
  show figure.where(kind:table):set figure(supplement:[표],numbering:chapter-num)
  show figure.where(kind:image):set figure(supplement:[그림],numbering:chapter-num)
  set figure.caption(separator:[. ])
  set figure(gap:6pt)
  set table(align:left+top)
  set math.equation(supplement:[식],numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x)={
    next()
    heading(numbering:none,t)
    x
  }
  // Current repository instructions list the table of contents before the unsigned approval.
  context if query(heading.where(outlined:true)).len()>0{
    heading(numbering:none,outlined:false,[목 차])
    outline(title:none,indent:1em)
  }
  next()
  v(34mm)
  c([이 논문을 #if names.len()>0{[#author#("의 ")]}#degree#("학위논문으로 인정함.")],z:14pt)
  v(15mm)
  c(g("approval_date"))
  v(1fr)
  align(center,block(width:58%,{
    set text(size:14pt)
    set par(first-line-indent:0pt,justify:false,leading:3pt)
    for i in range(if phd{5}else{3}){
      grid(columns:(auto,1fr,auto),column-gutter:4mm,align:left+bottom,
        if i==0{[주심]}else if i==1{[부심]}else{[위원]},
        members.at(i,default:""),
        [(인)]
      )
      line(length:100%,stroke:.5pt)
      v(9mm)
    }
  }))
  v(1fr)
  next()
  set page(numbering:"i",footer-descent:50%,footer:context align(center,text(size:10pt,[– #counter(page).display("i") –])))
  counter(page).update(1)
  if "abstract" in slots{
    heading(numbering:none,supplement:[summary],[국문요약])
    c(meta.title,z:14pt)
    v(lead)
    s("abstract")
    if meta.keywords.len()>0{v(lead);[주제어: #meta.keywords]}
    next()
  }
  if "abstract-en" in slots{
    heading(numbering:none,supplement:[summary],[Abstract])
    {
      set text(lang:"en",region:"US")
      c(g("title_en",d:meta.title),z:14pt)
      v(lead)
      s("abstract-en")
      if g("keywords_en")!=""{v(lead);[Keywords: #g("keywords_en")]}
    }
    next()
  }
  let list-page(t,k)=context{
    let target=figure.where(kind:k)
    if query(target).any(f=>f.outlined){part(t,outline(title:none,target:target))}
  }
  list-page([표 목차],table)
  list-page([그림 목차],image)
  if "symbols" in slots{part([기호 설명],s("symbols"))}
  next()
  set page(numbering:"1",footer:context align(center,text(size:10pt,[– #counter(page).display("1") –])))
  counter(page).update(1)
  {
    show heading.where(level:1):it=>{
      next()
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      align(if decimal{left}else{center},it)
    }
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]){part([참고문헌],render-bib(slots.bibliography,hanging-indent:2em))}
  if "appendix" in slots{
    part([부록],{
      set heading(numbering:"A.1", supplement: [부록])
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        align(left,it)
      }
      let app=n=>[#numbering("A",counter(heading).get().first())-#n]
      show figure.where(kind:table):set figure(numbering:app)
      show figure.where(kind:image):set figure(numbering:app)
      set math.equation(numbering:app)
      s("appendix")
    })
  }
  if "index" in slots{part([색인],s("index"))}
}
