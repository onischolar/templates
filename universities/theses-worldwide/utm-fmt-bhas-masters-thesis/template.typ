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
  let next()=pagebreak(weak:true)
  let cover()={
    align(center,{
      strong([UNIVERSITÉ DE TUNIS EL MANAR])
      v(5pt)
      strong([FACULTÉ DE MÉDECINE DE TUNIS])
      if g("academic_year")!=""{v(6pt);[Année universitaire #g("academic_year")]}
      v(1fr)
      text(size:18pt,weight:"bold",[MÉMOIRE])
      v(4pt)
      [Mastère de recherche]
      parbreak()
      strong([Biologie Humaine Appliquée à la Santé])
      if g("specialty")!=""{parbreak();g("specialty")}
      v(1fr)
      if g("defense_date")!=""{[Présenté et soutenu le #g("defense_date")]}
      if names.len()>0{parbreak();[par];parbreak();strong(names.join(" · "))}
      v(1fr)
    })
    grid(columns:(auto,1fr),column-gutter:12pt,row-gutter:10pt,align:left+top,
      [Titre :],text(size:16pt,weight:"bold",meta.title),
      ..if meta.keywords_list.len()>0{([Mots-clés :],meta.keywords_list.join(" – "))}else{()}
    )
    v(1fr)
    if named and g("jury")!=""{
      strong([Jury :])
      v(7pt)
      for row in g("jury").split("\n"){
        let cells=row.split("|")
        if cells.first()!=""{
          grid(columns:(1fr,2fr),column-gutter:10pt,align:left+top,cells.at(1,default:""),cells.first())
          v(4pt)
        }
      }
    }
    if named and g("advisor")!=""{[#strong[Directeur de recherche :] #g("advisor")]}
    v(1fr)
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25mm,numbering:none,header:none,footer:none)
  set text(font:("Tahoma",)+latin-sans,lang:"fr",region:"TN",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:5pt,justify:false,first-line-indent:0pt)
  cover()
  next()
  cover()
  next()
  set par(leading:8pt,spacing:14pt,justify:true,first-line-indent:10mm)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:11pt)
  show heading:set par(leading:8pt,spacing:8pt,justify:false,first-line-indent:0pt)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"I")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,it))
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  let part(t,x,listed:true)={
    next()
    align(center,heading(numbering:none,outlined:listed,t))
    x
  }
  let single(x)={
    set par(leading:3pt,spacing:6pt,justify:false,first-line-indent:0pt)
    x
  }
  if named and "dedication" in slots{part([Dédicaces],s("dedication"),listed:false)}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"),listed:false)}
  context if query(heading.where(outlined:true)).len()>0{part([Table des matières],single(outline(title:none,depth:4,indent:1em)),listed:false)}
  next()
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],single(outline(title:none,target:figure.where(kind:table))))}
  context if query(figure.where(kind:image)).len()>0{part([Liste des figures],single(outline(title:none,target:figure.where(kind:image))))}
  if "abbreviations" in slots{part([Liste des abréviations],single(s("abbreviations")))}
  show heading.where(level:1):it=>if it.numbering==none{it}else{
    next()
    context align(center+horizon,block(width:100%,text(size:18pt,weight:"bold",[#counter(heading).display("1"). #it.body])))
    next()
  }
  if "introduction" in slots{let intro-content=s("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{
      next()
      set heading(numbering:none)
      intro-content
    }else{part([Introduction générale],{set heading(numbering:none);s("introduction")})}}
  slots.body
  if "conclusion" in slots {
    let section-content=s("conclusion")
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      next()
      set heading(numbering:none)
      section-content
    } else { part([Conclusion générale et perspectives],{set heading(numbering:none);s("conclusion")}) }
  }
  if slots.bibliography not in (none,[],[ ]){
    part([Bibliographie],{
      set par(leading:3pt,spacing:14pt,first-line-indent:0pt,justify:false)
      render-bib(slots.bibliography,hanging-indent:5mm,entry-spacing:14pt)
    })
  }
  if "appendix" in slots{
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[Annexe #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    show heading.where(level:1):it=>if it.numbering==none{it}else{
      next()
      context block(width:100%,sticky:true,below:8pt,align(center,[Annexe #counter(heading).display("A") : #it.body]))
    }
    s("appendix")
  }
  if "abstract" in slots{part([Résumé],{
    s("abstract")
    if meta.keywords_list.len()>0{parbreak();[#strong[Mots clés :] #meta.keywords_list.join(", ")]}
  })}
  if "abstract-en" in slots{part([Abstract],{
    set text(lang:"en")
    s("abstract-en")
    if g("keywords_en")!=""{parbreak();[#strong[Keywords:] #g("keywords_en")]}
  })}
}
