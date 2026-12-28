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
  let lead=12pt*(float(g("line_spacing",d:"1.0"))-1)
  let next()=pagebreak(weak:true)
  let c(x,z:16pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(leading:5pt,spacing:0pt,first-line-indent:0pt,justify:false)
    align(center,x)
  })
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:20mm,bottom:25mm,x:25mm),numbering:none,header:none,footer:none)
  set text(font:latin-sans,lang:"fr",region:"FR",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:calc.max(4pt,lead),first-line-indent:(amount:1em,all:true),justify:true)
  c([Université de Lille],z:18pt,w:"bold")
  if g("partner")!=""{c(g("partner"),z:16pt,w:"bold")}
  if g("faculty")!=""{c(g("faculty"),z:14pt)}
  if g("doctoral_school")!=""{v(3mm);c(g("doctoral_school"),z:12pt)}
  if g("laboratory")!=""{c(g("laboratory"),z:12pt)}
  v(7mm)
  c([Thèse préparée et soutenue publiquement],z:14pt)
  if g("discipline")!=""{c([pour obtenir le grade de Docteur en #g("discipline")],z:14pt)}
  if author!=""{v(5mm);c(author,z:18pt,w:"bold")}
  v(8mm)
  c(meta.title,z:18pt,w:"bold")
  if g("subtitle")!=""{c(g("subtitle"),z:16pt,w:"bold")}
  if named and g("advisor")!=""{
    v(5mm)
    c([Thèse dirigée par],z:12pt)
    c([#g("advisor")#if g("coadvisor")!=""{[ et #g("coadvisor")]}],z:14pt,w:"bold")
  }
  if g("defense_date")!=""{v(4mm);c([Thèse soutenue le #g("defense_date")],z:13pt,w:"bold")}
  if named and g("jury")!=""{
    v(4mm)
    c([Composition du jury],z:13pt,w:"bold")
    v(3mm)
    set text(size:11pt)
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    for member in g("jury").split("\n").filter(x=>x!=""){
      let a=member.split(" | ")
      grid(columns:(.28fr,.47fr,.25fr),gutter:3mm,align:left+top,
        a.first(),a.at(1,default:""),a.at(2,default:""))
    }
  }
  if named and g("funding")!=""{v(4mm);c(g("funding"),z:11pt)}
  next()
  set text(font:latin-serif)
  set page(margin:(top:15mm,bottom:20mm,x:25mm),numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:10mm)
  set heading(numbering:"1.1")
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:calc.max(8pt,lead),below:lead,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:12pt)
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top,separator:[ : ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ : ])
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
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
  if "warning" in slots{part([Avertissement],s("warning"),listed:false)}
  if named and "dedication" in slots{align(right,emph(s("dedication")));next()}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"),listed:false)}
  if "abbreviations" in slots{part([Abréviations],s("abbreviations"),listed:false)}
  context if query(heading.where(outlined:true)).len()>0{
    next()
    align(center,heading(numbering:none,outlined:false,[Table des matières]))
    outline(title:none,indent:1em)
  }
  next()
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{next()}
      block(width:100%,above:calc.max(8pt,lead),below:lead,sticky:true,align(center,it))
    }
    slots.body
  }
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
    set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
    if "abstract" in slots{
      align(center,strong(meta.title))
      heading(numbering:none,outlined:false,[Résumé])
      s("abstract")
      if meta.keywords.len()>0{par([*Mots clés français :* #meta.keywords])}
    }
    if "abstract-en" in slots{
      v(5mm)
      line(length:100%,stroke:.5pt)
      v(5mm)
      set text(lang:"en",region:"GB")
      if g("title_en")!=""{align(center,strong(g("title_en")))}
      heading(numbering:none,outlined:false,[Abstract])
      s("abstract-en")
      if g("keywords_en")!=""{par([*Keywords:* #g("keywords_en")])}
    }
    if g("laboratory")!="" or g("doctoral_school")!=""{
      v(5mm)
      block(width:100%,stroke:.5pt,inset:4pt,{
        if g("laboratory")!=""{par([Unité de recherche/Research unit: #g("laboratory")])}
        if g("laboratory_address")!=""{par(g("laboratory_address"))}
        if g("doctoral_school")!=""{par([École doctorale/Doctoral school: #g("doctoral_school")])}
        par([Université/University: Université de Lille])
      })
    }
  }
}
