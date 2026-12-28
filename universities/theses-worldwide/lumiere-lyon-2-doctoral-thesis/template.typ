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
  let lead=6pt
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
  if named and g("nnt")!=""{align(left,text(size:10pt,[N° d’ordre NNT : #g("nnt")]))}
  c([Université Lumière Lyon 2],z:20pt)
  if g("partner")!=""{c(g("partner"),z:20pt)}
  v(4mm)
  if g("doctoral_school")!=""{c([École doctorale : #g("doctoral_school")],z:14pt,w:"bold")}
  if g("faculty")!=""{c(g("faculty"),z:14pt)}
  if g("department")!=""{c(g("department"),z:14pt,w:"bold")}
  if g("laboratory")!=""{c(emph(g("laboratory")),z:14pt)}
  v(7mm)
  c(meta.title,z:26pt,w:"bold")
  if g("subtitle")!=""{c(emph(g("subtitle")),z:22pt)}
  if author!=""{v(8mm);c(author,z:18pt)}
  {
    set text(font:latin-serif)
    if g("discipline")!=""{v(5mm);c([Discipline : #g("discipline")],z:16pt)}
    if g("specialty")!=""{c(emph(g("specialty")),z:12pt)}
    if named and g("advisor")!=""{v(6mm);c([Sous la direction de #g("advisor")],z:14pt)}
    if named and g("coadvisor")!=""{c([et de #g("coadvisor")],z:14pt)}
    if g("defense_date")!=""{v(4mm);c([Soutenue le #g("defense_date")])}
    if named and g("jury")!=""{
      v(5mm)
      align(left,[Composition du jury :])
      v(2mm)
      set text(size:12pt)
      set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
      for member in g("jury").split("\n").filter(x=>x!=""){
        let a=member.split(" | ")
        grid(columns:(.28fr,.47fr,.25fr),gutter:3mm,align:left+top,
          a.first(),a.at(1,default:""),a.at(2,default:""))
      }
    }
  }
  next()
  set text(font:latin-serif)
  set page(margin:25mm,numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:10mm)
  set heading(numbering:"1.1")
  show heading:set text(font:latin-sans,size:24pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:16pt,below:16pt,sticky:true)
  show heading.where(level:2):set text(size:20pt)
  show heading.where(level:3):set text(size:16pt)
  show heading.where(level:3):set block(above:14pt,below:14pt,sticky:true)
  show heading.where(level:4):set text(size:14pt,weight:"regular")
  show heading.where(level:4):set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:mono-stack,size:14pt,weight:"regular")
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:12pt,below:6pt,sticky:true)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top,separator:[ : ])
  show figure.where(kind:image):set figure.caption(position:top,separator:[ : ])
  show figure.caption:set text(font:latin-sans,size:12pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,it))
  show figure.caption:set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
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
  if "abstract" in slots{
    part([Résumé],{
      s("abstract")
      if meta.keywords.len()>0{v(5mm);[Mots clés : #meta.keywords]}
    },listed:false)
  }
  if "abstract-en" in slots{
    part([Abstract],{
      set text(lang:"en",region:"GB")
      if g("title_en")!=""{par(strong(g("title_en")))}
      s("abstract-en")
      if g("keywords_en")!=""{v(5mm);[Keywords: #g("keywords_en")]}
    },listed:false)
  }
  if named and "dedication" in slots{next();align(right,emph(s("dedication")));next()}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"),listed:false)}
  if "abbreviations" in slots{part([Abréviations],s("abbreviations"),listed:false)}
  context if query(heading.where(outlined:true)).len()>0{
    next()
    align(center,heading(numbering:none,outlined:false,[Table des matières]))
    outline(title:none,indent:1em)
  }
  if "introduction" in slots{part([Introduction],s("introduction"),owned-heading:true)}
  next()
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{next()}
      block(width:100%,above:16pt,below:16pt,sticky:true,align(center,it))
    }
    slots.body
  }
  if "conclusion" in slots{part([Conclusion],s("conclusion"),owned-heading:true)}
  if slots.bibliography not in (none,[],[ ]){part([Bibliographie],{set text(font:latin-sans);render-bib(slots.bibliography,hanging-indent:1em)})}
  if "appendix" in slots{
    part([Annexes],{
      set heading(numbering:"A.1", supplement: [Annexe])
      counter(heading).update(0)
      s("appendix")
    })
  }
}
