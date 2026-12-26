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
  let author=if named and names.len()>0{g("author_name",d:names.join(" · "))}else{""}
  let lead=6pt
  let next()=pagebreak(weak:true)
  let c(x,z:14pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(leading:z/2,spacing:0pt,first-line-indent:0pt,justify:false)
    align(center,x)
  })
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25mm,numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"fr",region:"FR",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:5pt,first-line-indent:(amount:35.45pt,all:true),justify:true)
  v(25mm)
  c([Sorbonne Université],z:22pt)
  if g("joint_university")!=""{v(4mm);c(g("joint_university"),z:22pt)}
  if g("doctoral_school")!=""{v(3mm);c(g("doctoral_school"))}
  if g("laboratory")!=""{c(emph(g("laboratory")),z:12pt)}
  v(30pt)
  c(meta.title,z:18pt,w:"bold")
  if g("subtitle")!=""{c(emph(g("subtitle")),z:18pt)}
  v(18pt)
  if author!=""{c([Par #author]);v(10pt)}
  c([Thèse de doctorat#if g("discipline")!=""{[ de #g("discipline")]}])
  if named and g("advisor")!=""{
    v(24pt)
    c([Dirigée par #g("advisor")])
  }
  v(24pt)
  if g("defense_date")!=""{c([Présentée et soutenue publiquement le #g("defense_date")],z:12pt)}
  if named and g("jury")!=""{
    v(12pt)
    block(width:100%,{
      set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
      [Devant un jury composé de :]
      for member in g("jury").split("\n").filter(x=>x!=""){
        par(member)
      }
    })
  }
  next()
  set page(numbering:"1",footer:context align(right,counter(page).display("1")),footer-descent:12.5mm)
  counter(page).update(1)
  set heading(numbering:none)
  show heading:set text(size:18pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:16pt,below:16pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:3):set block(above:14pt,below:14pt,sticky:true)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top,separator:[ : ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ : ])
  show figure.caption:set par(leading:6pt,spacing:5pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
  set table(align:left+top,stroke:.5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x,listed:true)={
    next()
    heading(numbering:none,outlined:listed,t)
    x
  }
  if named and "dedication" in slots{
    align(right,emph(s("dedication")))
    next()
  }
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"));next()}
  context if query(heading.where(outlined:true)).len()>0{
    heading(numbering:none,[Sommaire])
    outline(title:none,indent:1em)
  }
  next()
  {
    show heading.where(level:1):it=>{
      next()
      block(width:100%,above:16pt,below:16pt,sticky:true,
        if it.body==[Introduction]{align(center,it)}else{it})
    }
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]){part([Bibliographie],render-bib(slots.bibliography,hanging-indent:0pt))}
  if "appendix" in slots{part([Annexes],s("appendix"))}
  context if query(figure.where(kind:image)).len()>0{
    next()
    heading(numbering:none,[Table des illustrations])
    outline(title:none,target:figure.where(kind:image))
  }
  context if query(figure.where(kind:table)).len()>0{
    next()
    heading(numbering:none,[Table des tableaux])
    outline(title:none,target:figure.where(kind:table))
  }
  if "abstract" in slots or "abstract-en" in slots{
    next()
    set page(numbering:none,footer:none)
    set text(size:11pt)
    set par(leading:2pt,spacing:5pt,first-line-indent:0pt,justify:true)
    [#if author!=""{[ #author – ]}Thèse de doctorat#if g("defense_year")!=""{[ – #g("defense_year")]}]
    v(10pt)
    if "abstract" in slots{
      par([*Résumé :*])
      s("abstract")
      if meta.keywords.len()>0{v(6pt);[Mots clés : #meta.keywords]}
    }
    if "abstract-en" in slots{
      v(12pt)
      set text(lang:"en",region:"GB")
      if g("title_en")!=""{par(strong(g("title_en")));v(2pt)}
      par([*Abstract :*])
      s("abstract-en")
      if g("keywords_en")!=""{v(6pt);[Keywords : #g("keywords_en")]}
    }
    if g("laboratory_address")!=""{v(10pt);g("laboratory_address")}
  }
}
