#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:[])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let named=not meta.is_blind
  let author=names.join(" · ")
  let dent=g("degree",d:"md")=="dmd"
  let degree=if dent{[Docteur en médecine dentaire]}else{[Docteur en médecine]}
  let pink=rgb("#bb145b")
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-sans,size:12pt,lang:"fr",region:"CH",top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,justify:false)
  grid(columns:(1fr,1fr),gutter:8mm,align:(left+top,left+top),
    text(size:17pt,fill:pink,weight:"bold",[UNIVERSITÉ\ DE GENÈVE]),
    {
      text(size:14pt,weight:"bold",[UNIVERSITÉ DE GENÈVE])
      line(length:100%,stroke:0.5pt)
      text(fill:pink,weight:"bold",[FACULTÉ DE MÉDECINE])
      for field in ("section","department","service"){
        if named and g(field)!=""{parbreak();g(field)}
      }
    })
  v(22mm)
  if named and g("advisor")!=""{strong[Thèse préparée sous la direction de #g("advisor")]}
  line(length:100%,stroke:0.6pt+pink)
  v(15mm)
  align(center,text(size:16pt,weight:"bold",meta.title))
  v(1fr)
  align(center,{
    [Thèse\ présentée à la Faculté de Médecine\ de l’Université de Genève\ pour obtenir le grade de #degree]
    if names.len()>0{
      v(9mm)
      [par]
      parbreak()
      strong(author)
      if g("origin")!=""{parbreak();[de];parbreak();g("origin")}
    }
    if named and g("thesis_number")!=""{v(8mm);[Thèse n° #g("thesis_number")]}
    v(8mm)
    [Genève]
    if g("defense_year")!=""{parbreak();g("defense_year")}
  })
  v(3mm)
  next()
  set text(font:latin-serif,size:12pt)
  set par(leading:3pt,spacing:10pt,justify:true,first-line-indent:0pt)
  set page(numbering:"1",footer:context align(right,counter(page).display("1")))
  counter(page).update(2)
  set heading(numbering:"1.1.")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:15pt,below:3pt,sticky:true)
  show heading:set par(justify:false)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,style:"italic",weight:"regular")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,it))
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
  show footnote.entry:set text(size:10pt)
  let part(t,x,listed:true,owned-heading:false)={
    next()
    let slot-nodes=if x.has("children"){x.children}else{(x,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      x
    }
  }
  if named and "imprimatur" in slots{
    // Only the copy supplied by the author; no authorization is generated.
    s("imprimatur")
  }
  if "abstract" in slots{part([Résumé de la thèse],{
    s("abstract")
    if meta.keywords.len()>0{parbreak();[#strong[Mots-clés :] #meta.keywords]}
  })}
  if "abstract-en" in slots{part([Abstract],{
    set text(lang:"en",region:"GB")
    s("abstract-en")
    if g("keywords_en")!=""{parbreak();[#strong[Keywords:] #g("keywords_en")]}
  })}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{part([Table des matières],outline(title:none,depth:4,indent:1em),listed:false)}
  if "abbreviations" in slots{part([Abréviations],s("abbreviations"))}
  context if query(figure.where(kind:image)).len()>0{part([Liste des figures],outline(title:none,target:figure.where(kind:image)),listed:false)}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],outline(title:none,target:figure.where(kind:table)),listed:false)}
  next()
  if "introduction" in slots{part([Introduction],s("introduction"),owned-heading:true)}
  slots.body
  if "conclusion" in slots{part([Conclusion],s("conclusion"),owned-heading:true)}
  if slots.bibliography not in (none,[],[ ]){part([Bibliographie],render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{part([Annexes],{
    set heading(numbering:"A.1.")
    counter(heading).update(0)
    s("appendix")
  })}
}
