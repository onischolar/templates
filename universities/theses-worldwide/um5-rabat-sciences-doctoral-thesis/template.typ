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
  let chaptered=g("numbering",d:"chapter")=="chapter"
  let compact=g("spacing",d:"standard")=="compact"
  let sz=if compact{11pt}else{12pt}
  let pitch=if compact{13.5pt}else{20.64pt}
  let next()=pagebreak(weak:true)
  let frame=align(center+horizon,rect(width:180mm,height:270mm,stroke:1.4pt,fill:none))
  let band()=line(length:100%,stroke:1pt+rgb("#487d82"))
  let masthead()={
    align(center,{
      text(size:10pt,weight:"bold",[ROYAUME DU MAROC])
      parbreak()
      text(size:10pt,style:"italic",[Université Mohammed V de Rabat])
      parbreak()
      text(size:10pt,weight:"bold",[Faculté des Sciences])
      v(7pt)
      text(size:11pt,weight:"bold",style:"italic",[CENTRE D’ÉTUDES DOCTORALES — SCIENCES ET TECHNOLOGIES])
    })
    band()
  }
  let address()={
    line(length:100%,stroke:.7pt)
    align(center,text(size:9pt,[Faculté des Sciences, avenue Ibn Battouta, BP 1014 RP, Rabat — Maroc \ www.fsr.um5.ac.ma]))
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:20mm,top:19mm,bottom:19mm),numbering:none,header:none,footer:none,background:frame)
  set text(font:latin-serif,lang:"fr",region:"MA",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:false)
  masthead()
  if g("order_no")!=""{align(right,[N° d’ordre : #g("order_no")])}
  align(center,{
    text(size:36pt,weight:"bold",[THÈSE])
    parbreak()
    [#emph[En vue de l’obtention du :] #text(size:18pt,weight:"bold")[DOCTORAT]]
  })
  v(1fr)
  for (k,title) in (("research_center","Centre de Recherche :"),("laboratory","Structure de Recherche :"),("discipline","Discipline :"),("specialty","Spécialité :")){
    if g(k)!=""{[#strong(title) #g(k)];parbreak()}
  }
  v(1fr)
  align(center,{
    if g("defense_date")!=""{[#strong[Présentée et soutenue le :] #g("defense_date")]}
    if names.len()>0{
      v(6pt)
      [par :]
      v(5pt)
      text(size:18pt,style:"italic",weight:"bold",names.join(" · "))
    }
  })
  v(1fr)
  band()
  v(5pt)
  align(center,text(size:18pt,weight:"bold",style:"italic",meta.title))
  v(5pt)
  band()
  v(1fr)
  if named and g("jury")!=""{
    strong([Devant le JURY :])
    v(5pt)
    set text(size:10pt)
    set par(leading:2pt,spacing:2pt)
    for row in g("jury").split("\n"){
      let cells=row.split("|")
      if cells.first()!=""{
        grid(columns:(1.1fr,.35fr,2.2fr,1.1fr),column-gutter:5pt,align:left+top,..range(4).map(i=>cells.at(i,default:"")))
        v(4pt)
      }
    }
  }
  v(1fr)
  if g("academic_year")!=""{align(center,strong([Année universitaire : #g("academic_year")]))}
  v(7pt)
  address()
  next()
  set page(margin:(x:if compact{30mm}else{25mm},top:25mm,bottom:25mm),background:none,numbering:"i",footer:context align(center,counter(page).display("i")))
  counter(page).update(1)
  set text(size:sz)
  set par(leading:pitch - sz,spacing:pitch - sz + (if compact{0pt}else{6pt}),first-line-indent:if compact{6mm}else{0pt},justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:sz)
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:pitch - sz+4pt,below:pitch - sz+2pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  show figure:set block(above:8pt,below:8pt)
  let chapter-number(n)={
    let c=counter(heading).get().first()
    if c==0{str(n)}else{numbering("1.1",c,n)}
  }
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:if chaptered{chapter-number}else{"1"})
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:if chaptered{chapter-number}else{"1"})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,it))
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:if chaptered{n=>[(#chapter-number(n))]}else{"(1)"},supplement:[Équation])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  let part(t,x,listed:true)={
    next()
    align(center,heading(numbering:none,outlined:listed,t))
    x
  }
  let single(x)={
    set par(leading:3pt,spacing:4pt,first-line-indent:0pt,justify:false)
    x
  }
  if named and "dedication" in slots{part([Dédicace],s("dedication"))}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  let french-abstract()={
    s("abstract")
    if meta.keywords_list.len()>0{parbreak();[#strong[Mots clés :] #meta.keywords_list.join(", ")]}
  }
  let english-abstract()={
    set text(lang:"en")
    s("abstract-en")
    if g("keywords_en")!=""{parbreak();[#strong[Keywords:] #g("keywords_en")]}
  }
  if "abstract" in slots{part([Résumé],french-abstract())}
  if "abstract-en" in slots{part([Abstract],english-abstract())}
  context if query(heading.where(outlined:true)).len()>0{part([Table des matières],single(outline(title:none,depth:4,indent:1em)),listed:false)}
  context if query(figure.where(kind:image)).len()>0{part([Liste des figures],single(outline(title:none,target:figure.where(kind:image))))}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],single(outline(title:none,target:figure.where(kind:table))))}
  if "abbreviations" in slots{part([Liste des abréviations],single(s("abbreviations")))}
  if named and "publications" in slots{part([Liste des publications],single(s("publications")))}
  next()
  set page(numbering:"1",header:context {
    let heads=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page())
    if heads.len()>0{
      align(right,text(size:9pt,style:"italic",heads.last().body))
      line(length:100%,stroke:.5pt)
    }
  },footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  show heading.where(level:1):it=>{
    if it.numbering==none{it}else{
      next()
      if chaptered{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      context block(width:100%,sticky:true,below:pitch - sz+6pt,[Chapitre #counter(heading).display("1") : #it.body])
    }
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
    part([Références bibliographiques],{
      set text(size:11pt)
      set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
      render-bib(slots.bibliography,hanging-indent:12pt,entry-spacing:4pt)
    })
  }
  if "appendix" in slots{
    next()
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[Annexe #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    counter(heading).update(0)
    show heading.where(level:1):it=>{
      if it.numbering==none{it}else{
        next()
        if chaptered{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }
        context block(width:100%,sticky:true,below:pitch - sz+6pt,[Annexe #counter(heading).display("A") : #it.body])
      }
    }
    show figure.where(kind:image):set figure(numbering:if chaptered{n=>numbering("A.1",counter(heading).get().first(),n)}else{"1"})
    show figure.where(kind:table):set figure(numbering:if chaptered{n=>numbering("A.1",counter(heading).get().first(),n)}else{"1"})
    set math.equation(numbering:if chaptered{n=>[(#numbering("A.1",counter(heading).get().first(),n))]}else{"(1)"})
    s("appendix")
  }
  if named and g("back_cover",d:"yes")=="yes" and ("abstract" in slots or "abstract-en" in slots){
    next()
    set page(margin:(x:20mm,top:19mm,bottom:19mm),numbering:none,header:none,footer:none,background:frame)
    set text(size:10pt)
    set par(leading:3pt,spacing:4pt,first-line-indent:0pt,justify:true)
    masthead()
    if "abstract" in slots{strong(emph([Résumé]));parbreak();french-abstract()}
    if "abstract-en" in slots{v(6pt);strong(emph([Abstract]));parbreak();english-abstract()}
    v(1fr)
    address()
  }
}
