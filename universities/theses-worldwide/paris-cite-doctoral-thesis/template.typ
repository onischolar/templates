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
  let track=g("track",d:"standard")
  let lead=12pt*(float(g("line_spacing",d:"1.5"))-1)
  let family=if g("body_face",d:"sans")=="serif"{latin-serif}else{latin-sans}
  let next()=pagebreak(weak:true)
  let c(x,z:14pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(leading:z/2,spacing:0pt,first-line-indent:0pt,justify:false)
    align(center,x)
  })
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:18mm,bottom:20mm,x:25mm),numbering:none,header:none,footer:none)
  set text(font:family,lang:"fr",region:"FR",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:3pt,first-line-indent:0pt,justify:true)
  v(18mm)
  c([Université Paris Cité],z:22pt)
  if track=="cotutelle" and g("partner")!=""{
    c([En cotutelle avec #g("partner")],z:18pt)
  }
  if track=="ipgp"{
    c([Institut Physique du Globe de Paris],z:18pt)
    c([ED560 - Sciences de la Terre et de l’Environnement et Physique de l’Univers de Paris],z:12pt)
  }else{
    if g("doctoral_school")!=""{c([École doctorale #g("doctoral_school")],z:12pt,w:"bold")}
    if g("laboratory")!=""{c([Laboratoire #g("laboratory")],z:12pt)}
  }
  v(22pt)
  c(meta.title,z:26pt,w:"bold")
  if author!=""{v(16pt);c([Par #strong(author)],z:16pt)}
  v(16pt)
  c([Thèse de doctorat#if g("discipline")!=""{[ en #g("discipline")]}],z:14pt)
  if named and g("advisor")!=""{
    v(15pt)
    c([Dirigée par #strong(g("advisor"))])
    if g("coadvisor")!=""{c([Et par #strong(g("coadvisor"))])}
  }
  if g("defense_date")!=""{
    v(15pt)
    c([Présentée et soutenue #if g("defense_visibility",d:"public")=="closed"{[à huis clos]}else{[publiquement]} le #g("defense_date")],z:12pt)
  }
  if named and g("jury")!=""{
    v(12pt)
    block(width:100%,{
      set text(size:12pt)
      set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
      [Devant un jury composé de :]
      let rows=g("jury").split("\n").filter(x=>x!="").map(x=>x.split("|"))
      grid(columns:(1fr,1.2fr),column-gutter:4mm,row-gutter:4pt,align:top+left,
        ..rows.map(row=>(
          {
            row.at(0,default:"")
            if row.len()>1{linebreak();text(size:11pt,row.at(1))}
          },
          row.at(2,default:"")
        )).flatten()
      )
    })
  }
  next()
  set page(margin:25mm,numbering:"1",footer:context align(right,counter(page).display("1")),footer-descent:13mm)
  set heading(numbering:none)
  show ref: it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  }
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:calc.max(12pt,lead),below:lead,sticky:true)
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,weight:"regular")
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top,separator:[ : ])
  show figure.where(kind:image):set figure.caption(position:top,separator:[ : ])
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption: it=>block(width:100%,align(left,it))
  set table(stroke:.5pt,inset:(x:3pt,y:3pt))
  show table:set text(size:10pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
  set table(align:left+top)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  show link:set text(fill:black)
  let part(t,x,listed:true)={
    next()
    align(center,heading(numbering:none,outlined:listed,t))
    x
  }
  if "abstract" in slots or "abstract-en" in slots{
    set par(leading:3pt,spacing:5pt,first-line-indent:0pt,justify:true)
    let field(label,value)={
      v(8pt)
      par(strong(label))
      value
    }
    field([Titre :],meta.title)
    if "abstract" in slots{field([Résumé :],s("abstract"))}
    if meta.keywords.len()>0{field([Mots clefs :],meta.keywords)}
    if "abstract-en" in slots{
      set text(lang:"en",region:"GB")
      field([Title :],g("title_en"))
      field([Abstract :],s("abstract-en"))
      if g("keywords_en")!=""{field([Keywords :],g("keywords_en"))}
    }
    next()
  }
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"),listed:false)}
  if "warning" in slots{part([Avertissement],s("warning"),listed:false)}
  if "abbreviations" in slots{part([Liste des principales abréviations],s("abbreviations"),listed:false)}
  context if query(heading.where(outlined:true)).len()>0{
    next()
    align(center,heading(numbering:none,outlined:false,[Sommaire]))
    outline(title:none,depth:2,indent:auto)
  }
  next()
  {
    show heading.where(level:1):it=>{
      next()
      block(width:100%,above:12pt,below:lead,sticky:true,align(center,it))
    }
    set par(spacing:lead,first-line-indent:12pt)
    slots.body
  }
  if "appendix" in slots{
    part([Annexes],{
      set heading(numbering:"A.1", supplement: [Annexe])
      counter(heading).update(0)
      set par(spacing:lead,first-line-indent:12pt)
      s("appendix")
    })
  }
  if slots.bibliography not in (none,[],[ ]){part([Bibliographie],render-bib(slots.bibliography,hanging-indent:1em))}
  context if query(heading.where(outlined:true)).len()>0{
    next()
    align(center,heading(numbering:none,outlined:false,[Table des matières]))
    outline(title:none,indent:auto)
  }
  context if query(figure.where(kind:image)).len()>0{
    next()
    align(center,heading(numbering:none,outlined:false,[Table des illustrations]))
    outline(title:none,target:figure.where(kind:image))
  }
  context if query(figure.where(kind:table)).len()>0{
    next()
    align(center,heading(numbering:none,outlined:false,[Table des tableaux]))
    outline(title:none,target:figure.where(kind:table))
  }
}
