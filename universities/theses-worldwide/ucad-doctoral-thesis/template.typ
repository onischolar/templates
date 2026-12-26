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
  let pitch=if g("spacing",d:"double")=="double"{27.6pt}else{20.7pt}
  let next()=pagebreak(weak:true)
  let field(t,k)=if g(k)!=""{[#t : #g(k)];parbreak()}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25mm,numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"fr",region:"SN",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,{
    [UNIVERSITÉ CHEIKH ANTA DIOP DE DAKAR]
    v(1fr)
    field([ÉCOLE DOCTORALE],"doctoral_school")
    field([FACULTÉ (OU ÉCOLE)],"faculty")
    if g("academic_year")!="" or g("order_no")!=""{
      grid(columns:(1fr,1fr),align:center,if g("academic_year")!=""{[Année : #g("academic_year")]},if g("order_no")!=""{[N° d’ordre : #g("order_no")]})
    }
    v(1fr)
    strong([THÈSE DE DOCTORAT])
    v(1fr)
    field([Spécialité],"specialty")
    v(1fr)
    if names.len()>0{[Présentée par :];parbreak();strong(names.join(" · "))}
    v(1fr)
  })
  [Titre : #strong(meta.title)]
  v(1fr)
  if named{
    let rows=(("Président","chair"),("Rapporteurs","rapporteurs"),("Examinateurs","examiners"),("Directeur de thèse","advisor")).filter(((_,k))=>g(k)!="")
    if g("defense_date")!="" or rows.len()>0{
      align(center,[Soutenue #if g("defense_date")!=""{[le #g("defense_date") ]}#if rows.len()>0{[devant le jury composé de :]}])
      v(8pt)
    }
    if rows.len()>0{
      grid(columns:(auto,1fr),column-gutter:10pt,row-gutter:8pt,align:left+top,..rows.map(((t,k))=>(([#t :]),g(k).split("\n").join(linebreak()))).flatten())
    }
  }else if g("defense_date")!=""{
    align(center,[Soutenue le #g("defense_date")])
  }
  next()
  set page(margin:25mm,numbering:"1",footer:context align(right,counter(page).display("1")))
  counter(page).update(1)
  set par(leading:pitch - 12pt,spacing:pitch - 12pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  show heading:set block(above:pitch - 12pt,below:pitch - 12pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,it))
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  let part(t,x,listed:true)={
    next()
    align(center,heading(numbering:none,outlined:listed,upper(t)))
    x
  }
  let single(x)={
    set par(leading:5pt,spacing:7pt,first-line-indent:0pt,justify:false)
    x
  }
  let fa()={
    s("abstract")
    if meta.keywords_list.len()>0{parbreak();[#strong[Mots clés :] #meta.keywords_list.join(", ")]}
  }
  let ea()={
    set text(lang:"en")
    s("abstract-en")
    if g("keywords_en")!=""{parbreak();[#strong[Key words:] #g("keywords_en")]}
  }
  if named and "dedication" in slots{part([Dédicace],s("dedication"))}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  if "abstract" in slots{part([Résumé],fa())}
  if "abstract-en" in slots{part([Summary],ea())}
  context if query(heading.where(outlined:true)).len()>0{part([Table des matières],single(outline(title:none,depth:4,indent:1em)),listed:false)}
  if "abbreviations" in slots{part([Sigles et abréviations],single(s("abbreviations")))}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],single(outline(title:none,target:figure.where(kind:table))))}
  context if query(figure.where(kind:image)).len()>0{part([Liste des figures],single(outline(title:none,target:figure.where(kind:image))))}
  set par(spacing:pitch - 6pt)
  show heading.where(level:2):set block(above:pitch - 6pt)
  show heading.where(level:3):set block(above:pitch - 6pt)
  show heading.where(level:4):set block(above:pitch - 6pt)
  show heading.where(level:1):it=>if it.numbering==none{it}else{
    next()
    context block(width:100%,sticky:true,below:pitch - 12pt,align(center,[CHAPITRE #counter(heading).display("1") : #upper(it.body)]))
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
    } else { part([Conclusion générale],{set heading(numbering:none);s("conclusion")}) }
  }
  if slots.bibliography not in (none,[],[ ]){
    part([Bibliographie],{
      set par(leading:4pt,spacing:7pt,first-line-indent:0pt,justify:false)
      render-bib(slots.bibliography,hanging-indent:12pt,entry-spacing:7pt)
    })
  }
  if "appendix" in slots{
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[Annexe #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    show heading.where(level:1):it=>if it.numbering==none{it}else{
      next()
      context block(width:100%,sticky:true,below:pitch - 12pt,align(center,[ANNEXE #counter(heading).display("A") : #upper(it.body)]))
    }
    s("appendix")
  }
  if named and ("abstract" in slots or "abstract-en" in slots){
    next()
    set page(numbering:none,footer:none,header:none)
    set text(size:11pt)
    set par(leading:4pt,spacing:7pt,first-line-indent:0pt,justify:true)
    if "abstract" in slots{
      if names.len()>0{[#strong[Nom et prénoms :] #names.join(" · ")];parbreak()}
      [#strong[Titre de la thèse :] #meta.title]
      v(10pt)
      strong([Résumé :])
      parbreak()
      fa()
    }
    if "abstract" in slots and "abstract-en" in slots{
      v(1fr)
      line(length:100%,stroke:.7pt)
      v(1fr)
    }
    if "abstract-en" in slots{
      if names.len()>0{[#strong[Name and first name:] #names.join(" · ")];parbreak()}
      if g("title_en")!=""{[#strong[Thesis title:] #g("title_en")]}
      v(10pt)
      strong([Summary])
      parbreak()
      ea()
    }
    v(1fr)
  }
}
