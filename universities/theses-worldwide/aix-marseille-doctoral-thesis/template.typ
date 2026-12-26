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
  let blue=rgb("#1f63de")
  let c(x,z:17pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(leading:3pt,spacing:0pt,first-line-indent:0pt,justify:false)
    align(center,x)
  })
  let lab(t,k)=if g(k)!=""{
    strong(t)
    linebreak()
    g(k)
    v(3pt)
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:25mm,bottom:20mm,x:25mm),numbering:none,header:none,footer:none)
  set text(font:("Calibri",) + latin-sans,lang:"fr",region:"FR",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  text(size:20pt,weight:"bold",[Aix-Marseille Université])
  if g("partner")!=""{align(right,g("partner"))}
  v(20mm)
  grid(columns:(1fr,auto),gutter:4mm,align:(left+horizon,right+horizon),
    line(length:100%,stroke:2pt+rgb("#fff379")),
    if named and g("nnt")!=""{[NNT : #g("nnt")]}else{[]},
  )
  v(4mm)
  text(font:("Arial",) + latin-sans,size:28pt,fill:blue,[THÈSE DE DOCTORAT])
  linebreak()
  text(size:17pt,[Soutenue à Aix-Marseille Université])
  if g("partner")!=""{linebreak();text(size:17pt,[en cotutelle avec #g("partner")])}
  if g("defense_date")!=""{linebreak();text(size:17pt,[le #g("defense_date")#if author!=""{[ par]}])}
  if author!=""{v(7mm);c(author,z:28pt,w:"bold")}
  v(8mm)
  c([#meta.title#if g("subtitle")!=""{[ : #g("subtitle")]}],z:24pt)
  v(11mm)
  {
    set text(size:11pt)
    set par(leading:3.5pt,spacing:3pt,first-line-indent:0pt,justify:false)
    let jury=if named and g("jury")!=""{
      [*Composition du jury*]
      linebreak()
      for member in g("jury").split("\n").filter(x=>x!=""){
        let a=member.split(" | ")
        grid(columns:(.59fr,.41fr),column-gutter:3mm,align:left+top,
          if a.len()>=2{[#a.first() #linebreak() #a.at(1)]}else{a.first()},
          a.at(2,default:""),
        )
      }
    }else{[]}
    grid(columns:(.47fr,.53fr),gutter:4mm,align:left+top,stroke:(right:none),
      {
        lab([Discipline],"discipline")
        lab([Spécialité],"specialty")
        lab([École doctorale],"doctoral_school")
        lab([Laboratoire/Partenaires de recherche],"laboratory")
      },
      jury,
    )
  }
  next()
  set page(margin:(top:15mm,bottom:20mm,x:25mm),numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:10mm)
  set text(font:("Cambria",) + latin-serif,size:12pt)
  set par(leading:0pt,spacing:4pt,first-line-indent:(amount:1em,all:true),justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(font:("Calibri",) + latin-sans,size:24pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:16pt,sticky:true)
  show heading.where(level:2):set text(size:22pt)
  show heading.where(level:3):set text(size:18pt)
  show heading.where(level:4):set text(size:16pt)
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:14pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:bottom,separator:" - ")
  show figure.where(kind:image):set figure.caption(position:bottom,separator:" - ")
  show figure.caption:set text(font:("Calibri",) + latin-sans,size:10pt)
  show figure.caption:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
  show figure.where(kind:table):set table(stroke:.5pt)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  let part(t,x,listed:true)={
    next()
    heading(numbering:none,outlined:listed,t)
    x
  }
  if named and "affidavit" in slots {
    part([Affidavit],{
      s("affidavit")
      v(10mm)
      if g("affidavit_place")!="" or g("affidavit_date")!=""{[Fait à #g("affidavit_place"), le #g("affidavit_date")]}
    })
  }
  if named and ("abstract" in slots or "publications" in slots or "conferences" in slots){
    part([Liste de publications et/ou brevets et participation aux conférences],{
      [1) Liste des publications et/ou brevets réalisés dans le cadre du projet de thèse :]
      s("publications")
      v(8mm)
      [2) Participation aux conférences et écoles d’été au cours de la période de thèse :]
      s("conferences")
    })
  }
  if "abstract" in slots{
    part([Résumé],{
      s("abstract")
      if meta.keywords.len()>0{v(8mm);[Mots clés : #meta.keywords]}
    })
  }
  if "abstract-en" in slots{
    part([Abstract],{
      set text(lang:"en",region:"GB")
      s("abstract-en")
      if g("keywords_en")!=""{v(8mm);[Keywords: #g("keywords_en")]}
    })
  }
  if named and "dedication" in slots{next();align(right,emph(s("dedication")))}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{
    next()
    heading(numbering:none,outlined:false,[Table des matières])
    outline(title:none,indent:1em)
  }
  context if query(figure.where(kind:image)).len()>0{
    part([Table des figures],outline(title:none,target:figure.where(kind:image)),listed:false)
  }
  context if query(figure.where(kind:table)).len()>0{
    part([Liste des tableaux],outline(title:none,target:figure.where(kind:table)),listed:false)
  }
  next()
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{next()}
      it
    }
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]){part([Bibliographie],render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{
    part([ANNEXES],{
      next()
      set heading(numbering:"A.1.")
      counter(heading).update(0)
      s("appendix")
    })
  }
}
