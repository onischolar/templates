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
  let schools=(
    DSP:("599","Droit et Sciences politiques",rgb("#fff1aa"),black),
    EDGE:("597","Sciences économiques et sciences de gestion – Bretagne",rgb("#fffe65"),black),
    EGAAL:("600","Écologie, Géosciences, Agronomie, Alimentation",rgb("#007600"),white),
    ELICCE:("646","Éducation, Langages, Interactions, Cognition, Clinique, Expertise",rgb("#ffcf72"),black),
    ESC:("645","Espaces, Sociétés, Civilisations",rgb("#ffa455"),black),
    MATISSE:("601","Mathématiques, Télécommunications, Informatique, Signal, Systèmes, Électronique",rgb("#0070ed"),white),
    S3M:("638","Sciences de la Matière, des Molécules et Matériaux",rgb("#9f135a"),white),
    SPI:("647","Sciences pour l’Ingénieur",rgb("#88bfff"),black),
    SVS:("637","Sciences de la Vie et de la Santé",rgb("#e4ff7a"),black),
  )
  let school=schools.at(g("doctoral_school",d:"MATISSE"),default:schools.at("MATISSE"))
  let color=school.at(2)
  let ink=school.at(3)
  let motif()={
    place(top+left,dx:7mm,dy:64mm,polygon((0mm,0mm),(196mm,64mm),(196mm,125mm),(0mm,125mm),fill:color,stroke:none))
    place(top+left,dx:151mm,dy:84mm,polygon((0mm,28mm),(52mm,0mm),(52mm,39mm),fill:color.lighten(67%),stroke:none))
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:18mm,bottom:12mm,left:17.5mm,right:17.5mm),numbering:none,header:none,footer:none,background:motif())
  set text(font:latin-sans,lang:"fr",region:"FR",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  grid(columns:(1fr,1fr),gutter:12mm,align:left+top,
    [#strong[Collège doctoral de Bretagne]#linebreak()École doctorale #school.first() — #g("doctoral_school",d:"MATISSE")],
    align(right,text(size:19pt,weight:"bold",[Université de Rennes])))
  v(83pt)
  text(size:21pt,[THÈSE DE DOCTORAT DE])
  v(63pt)
  {
  set text(fill:ink)
  text(size:14pt,[UNIVERSITÉ DE RENNES])
  if g("partner")!=""{parbreak();text(size:12pt,[et #g("partner")])}
  v(18pt)
  block(width:110mm,{
    [ÉCOLE DOCTORALE N° #school.first()]
    linebreak()
    school.at(1)
    if g("discipline")!=""{linebreak();[Spécialité : #g("discipline")]}
  })
  if author!=""{
    v(8pt)
    [Par]
    linebreak()
    text(size:16pt,weight:"bold",author)
  }
  v(4pt)
  text(size:18pt,weight:"bold",meta.title)
  if g("subtitle")!=""{parbreak();text(size:14pt,g("subtitle"))}
  if g("volume")!=""{parbreak();[Volume #g("volume")]}
  if g("defense_date")!="" or g("defense_place")!=""{
    v(6pt)
    strong[Thèse présentée et soutenue#if g("defense_place")!=""{[ à #g("defense_place")]}#if g("defense_date")!=""{[, le #g("defense_date")]}]
  }
  if g("laboratory")!=""{parbreak();strong[Unité de recherche : #g("laboratory")]}
  if g("thesis_number")!=""{parbreak();[N° de thèse : #g("thesis_number")]}
  }
  if named{
    let list(k)=g(k).split("\n").filter(x=>x!="").map(x=>x.split(" | "))
    if list("rapporteurs").len()>0 or list("jury").len()>0{
      v(62pt)
      if list("rapporteurs").len()>0{
        strong[Rapporteurs avant soutenance :]
        v(3pt)
        {
          set text(size:10pt)
          grid(columns:(.25fr,.75fr),gutter:3mm,row-gutter:4pt,align:left+top,
            ..list("rapporteurs").map(a=>(a.first(),a.at(1,default:""))).flatten())
        }
      }
      if list("jury").len()>0{
        v(8pt)
        strong[Composition du Jury :]
        v(3pt)
        {
          set text(size:10pt)
          grid(columns:(.18fr,.25fr,.57fr),column-gutter:2mm,row-gutter:4pt,align:left+top,
            ..list("jury").map(a=>(a.at(2,default:""),a.first(),a.at(1,default:""))).flatten())
        }
      }
      if g("advisor")!=""{
        set text(size:10pt)
        let sup=if g("coadvisor")!=""{g("advisor")+(if g("partner")!=""{" / "}else{" et "})+g("coadvisor")}else{g("advisor")}
        [Direction de thèse : #sup]
      }
      if list("invited").len()>0{
        v(5pt)
        strong[Invité(s)]
        set text(size:10pt)
        grid(columns:(.25fr,.75fr),gutter:3mm,align:left+top,
          ..list("invited").map(a=>(a.first(),a.at(1,default:""))).flatten())
      }
    }
  }
  next()
  set page(margin:(top:20mm,bottom:20mm,left:25mm,right:25mm),background:none,
    numbering:"1",footer:context {set text(size:10pt,weight:"regular");align(center,counter(page).display("1"))})
  counter(page).update(2)
  set text(font:latin-serif,size:12pt,weight:"regular",fill:black)
  set par(leading:6pt,spacing:6pt,first-line-indent:10mm,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:18pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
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
  if named and "dedication" in slots{part([Dédicace],align(right,emph(s("dedication"))),listed:false)}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"),listed:false)}
  if "resume-extended" in slots{part([Résumé substantiel],s("resume-extended"))}
  context if query(heading.where(outlined:true)).len()>0{
    part([Table des matières],outline(title:none,depth:4,indent:1em),listed:false)
  }
  context if query(figure.where(kind:image)).len()>0{part([Table des figures],outline(title:none,target:figure.where(kind:image)),listed:false)}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],outline(title:none,target:figure.where(kind:table)),listed:false)}
  if "introduction" in slots{part([Introduction],s("introduction"),owned-heading:true)}
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{next()}
      it
    }
    slots.body
  }
  if "conclusion" in slots{part([Conclusion],s("conclusion"),owned-heading:true)}
  if slots.bibliography not in (none,[],[ ]){part([Bibliographie],render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{
    part([Annexes],{
      set heading(numbering:"A.1", supplement: [Annexe])
      counter(heading).update(0)
      s("appendix")
    })
  }
  if "abstract" in slots or "abstract-en" in slots{
    next()
    set page(margin:(top:18mm,bottom:18mm,left:18mm,right:18mm),numbering:none,footer:none)
    set text(font:latin-sans,size:10pt)
    set par(leading:2.5pt,spacing:4pt,first-line-indent:0pt,justify:true)
    grid(columns:(1fr,1fr),align:left+top,gutter:10mm,
      [#strong[Collège doctoral de Bretagne]#linebreak()École doctorale #school.first() — #g("doctoral_school",d:"MATISSE")],
      align(right,text(size:19pt,weight:"bold",[Université de Rennes])))
    v(18pt)
    let balanced(content)=context {
      let h=measure(content,width:(174mm - 6mm)/2).height
      if h < 460pt {
        block(width:100%,height:h/2+14pt,columns(2,gutter:6mm,content))
      }else{columns(2,gutter:6mm,content)}
    }
    line(length:100%,stroke:2pt+color)
    if "abstract" in slots{
      [#strong[Titre :] #meta.title]
      parbreak()
      if meta.keywords.len()>0{[#strong[Mots clés :] #meta.keywords];parbreak()}
      balanced([#strong[Résumé :] #s("abstract")])
    }
    if "abstract-en" in slots{
      v(14pt)
      line(length:100%,stroke:2pt+color)
      set text(lang:"en",region:"GB")
      if g("title_en")!=""{[#strong[Title :] #g("title_en")];parbreak()}
      if g("keywords_en")!=""{[#strong[Keywords :] #g("keywords_en")];parbreak()}
      balanced([#strong[Abstract :] #s("abstract-en")])
    }
    if g("laboratory_address")!=""{parbreak();[#g("laboratory") — #g("laboratory_address")]}
  }
}
