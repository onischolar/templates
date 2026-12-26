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
  let author=if names.len()>0{g("author_name",d:names.join(" · "))}else{""}
  let next()=pagebreak(weak:true)
  let teal=rgb("#245266")
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:25mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"fr",region:"BE",size:14pt,top-edge:1em,bottom-edge:0pt,fill:teal)
  set par(leading:10pt,spacing:10pt,first-line-indent:0pt,justify:false)
  let cover()={
    grid(columns:(1fr,1fr),gutter:10mm,align:(left+top,right+top),
      text(size:20pt,font:latin-sans,weight:"bold",[Université de Liège]),
      {
        text(size:15pt,font:latin-sans,weight:"bold",fill:rgb("#b34238"),[Faculté de Médecine])
        if g("department")!=""{parbreak();text(size:11pt,g("department"))}
        if g("laboratory")!=""{parbreak();text(size:11pt,g("laboratory"))}
      })
    v(45mm)
    align(center,{
      text(size:16pt,weight:"bold",meta.title)
      if g("subtitle")!=""{parbreak();text(size:14pt,weight:"regular",g("subtitle"))}
    })
    v(1fr)
    align(center,{
      if author!=""{author}
      v(20pt)
      [Thèse présentée en vue de l’obtention du grade de Doctorat#if g("degree")!=""{[ en #g("degree")]}]
      if g("partner")!=""{parbreak();[En cotutelle avec #g("partner")]}
      if g("academic_year")!=""{v(8pt);[Année académique #g("academic_year")]}
    })
    v(4mm)
  }
  cover()
  next()
  cover()
  next()
  set text(size:12pt,fill:black,weight:"regular")
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(above:12pt,below:30.8pt,sticky:true)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,style:"italic")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:11pt,style:"italic")
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,it))
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Équation])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  let part(t,x,listed:true,owned-heading:false)={
    next()
    show heading:set align(center)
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
  let front(t,x)=part(t,x,listed:false)
  if "abstract" in slots{front([Résumé],{s("abstract");if meta.keywords.len()>0{parbreak();[#strong[Mots-clés :] #meta.keywords]}})}
  if "abstract-en" in slots{front([Abstract],{
    set text(lang:"en",region:"GB")
    if g("title_en")!=""{strong(g("title_en"));parbreak()}
    s("abstract-en")
    if g("keywords_en")!=""{parbreak();[#strong[Keywords:] #g("keywords_en")]}
  })}
  if named and (g("advisor")!="" or g("jury")!="" or g("defense_date")!=""){
    next()
    strong[Thèse soutenue à la Faculté de Médecine de l’Université de Liège]
    if g("private_defense")!=""{parbreak();[Défense privée soutenue le #g("private_defense")]}
    if g("defense_date")!=""{parbreak();[Défense publique soutenue le #g("defense_date")]}
    if g("advisor")!=""{parbreak();strong[Promoteur ou promotrice :];parbreak();g("advisor")}
    if g("coadvisor")!=""{parbreak();strong[Copromoteur ou copromotrice :];parbreak();g("coadvisor")}
    if g("jury")!=""{
      parbreak()
      strong[Devant le jury composé de :]
      parbreak()
      for row in g("jury").split("\n").filter(x=>x!=""){
        let a=row.split(" | ")
        [#if a.at(2,default:"")!=""{strong([#a.at(2) : ])}#a.first()#if a.at(1,default:"")!=""{[ (#a.at(1))]}]
        parbreak()
      }
    }
  }
  if named and "dedication" in slots{front([Dédicace],align(right,emph(s("dedication"))))}
  if named and "acknowledgements" in slots{front([Remerciements],s("acknowledgements"))}
  if named and "publications" in slots{front([Publications scientifiques],s("publications"))}
  context if query(heading.where(outlined:true)).len()>0{front([Table des matières],outline(title:none,depth:4,indent:1em))}
  if "abbreviations" in slots{front([Liste des abréviations],s("abbreviations"))}
  context if query(figure.where(kind:image)).len()>0{front([Liste des figures],outline(title:none,target:figure.where(kind:image)))}
  context if query(figure.where(kind:table)).len()>0{front([Liste des tableaux],outline(title:none,target:figure.where(kind:table)))}
  next()
  set page(numbering:"1",footer:context{
    set text(size:12pt)
    align(right,counter(page).display("1"))
  })
  counter(page).update(1)
  show heading.where(level:1):it=>{
    if it.numbering==none{it}else{
      next()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,above:12pt,below:8.7pt,sticky:true,align(center,[Chapitre #counter(heading).display("1") — #it.body]))
    }
  }
  if "introduction" in slots{part([Introduction générale],{set par(spacing:8.7pt+6pt);s("introduction")},owned-heading:true)}
  {set par(spacing:8.7pt+6pt);slots.body}
  if "conclusion" in slots{part([Conclusion générale],{set par(spacing:8.7pt+6pt);s("conclusion")} )}
  if slots.bibliography not in (none,[],[ ]){part([Bibliographie],render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{
    part([Annexes],{
      set heading(numbering:"A.1.")
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        if it.numbering==none{it}else{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          context block(width:100%,above:12pt,below:8.7pt,sticky:true,[Annexe #counter(heading).display("A") — #it.body])
        }
      }
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      set par(spacing:8.7pt+6pt)
      s("appendix")
    })
  }
}
