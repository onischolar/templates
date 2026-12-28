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
  let lead=12pt*(float(g("line_spacing",d:"1.5"))-1)
  let next()=pagebreak(weak:true)
  let c(x,z:16pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(leading:5pt,spacing:0pt,first-line-indent:0pt,justify:false)
    align(center,x)
  })
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:20mm,bottom:25mm,x:25mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"fr",region:"FR",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:calc.max(4pt,lead),first-line-indent:(amount:1em,all:true),justify:true)
  v(5mm)
  c([UNIVERSITÉ DE STRASBOURG],z:18pt,w:"bold")
  if g("partner")!=""{c(g("partner"),z:16pt,w:"bold")}
  if g("doctoral_school")!=""{v(5mm);c(g("doctoral_school"),z:14pt,w:"bold")}
  if g("laboratory")!=""{c(g("laboratory"),z:14pt,w:"bold")}
  v(8mm)
  c([#text(size:26pt,weight:"bold",[THÈSE]) présentée par :],z:18pt,w:"bold")
  if author!=""{c(author,z:18pt,w:"bold")}
  if g("defense_date")!=""{v(3mm);c([soutenue le : #g("defense_date")],z:13pt)}
  v(5mm)
  c([pour obtenir le grade de :],z:13pt)
  c([Docteur de l’Université de Strasbourg],z:14pt,w:"bold")
  if g("discipline")!=""{c([Discipline (Spécialité) : #g("discipline")],z:14pt)}
  v(5mm)
  block(width:96%,stroke:.6pt,inset:5mm,{
    c(meta.title,z:22pt,w:"bold")
    if g("subtitle")!=""{c(g("subtitle"),z:18pt,w:"bold")}
  })
  if named{
    v(6mm)
    set text(size:13pt)
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    let group(t,k)=if g(k)!=""{
      strong(t)
      linebreak()
      for member in g(k).split("\n").filter(x=>x!=""){
        let a=member.split(" | ")
        grid(columns:(.38fr,.62fr),gutter:4mm,align:left+top,
          strong(a.first()),a.at(1,default:""))
      }
      v(3pt)
    }
    group([THÈSE dirigée par :],"supervisors")
    group([RAPPORTEURS :],"rapporteurs")
    group([AUTRES MEMBRES DU JURY :],"examiners")
  }
  next()
  set text(font:latin-serif)
  set page(margin:(top:25mm,bottom:25mm,x:25mm),numbering:"1",footer:context align(right,counter(page).display("1")),footer-descent:12mm)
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
  show figure.where(kind:image):set figure.caption(position:top,separator:[ : ])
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
  if "extended-abstract" in slots{part([Résumé étendu],s("extended-abstract"),listed:false)}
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
    if author!=""{c(author,z:20pt,w:"bold")}
    c(meta.title,z:20pt,w:"bold")
    v(8mm)
    let card(t,x)=block(width:100%,stroke:.6pt,inset:5pt,{
      text(size:18pt,t)
      v(4pt)
      x
    })
    if "abstract" in slots{
      card([Résumé],{
        s("abstract")
        if meta.keywords.len()>0{par([*Mots clés :* #meta.keywords])}
      })
    }
    if "abstract-en" in slots{
      v(8mm)
      set text(lang:"en",region:"GB")
      card([Abstract],{
        if g("title_en")!=""{par(strong(g("title_en")))}
        s("abstract-en")
        if g("keywords_en")!=""{par([*Keywords:* #g("keywords_en")])}
      })
    }
  }
}
