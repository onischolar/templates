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
  let joint=g("partner")!=""
  let letter=g("manuscript_format",d:"a4")=="letter"
  let paper=if letter{"us-letter"}else{"a4"}
  let blue=rgb("#004c93")
  set document(title:meta.title,author:names)
  set page(paper:paper,margin:(top:24mm,bottom:14mm,left:14mm,right:20mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"fr",region:"BE",size:14pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  block(height:36mm,width:100%,grid(columns:(1fr,1fr),column-gutter:10mm,align:(left+top,right+top),
    {
      text(size:16pt,weight:"bold",fill:blue,[Université libre de Bruxelles])
      if g("faculty")!=""{parbreak();text(size:13pt,weight:"bold",g("faculty"))}
    },
    if joint{text(size:13pt,weight:"bold",g("partner"))}
  ))
  v(4mm)
  let titlezone=context {
    let title={
      set text(fill:white)
      align(right,{
        text(size:18pt,weight:"bold",meta.title)
        if g("subtitle")!=""{v(4pt);text(size:14pt,weight:"bold",g("subtitle"))}
      })
    }
    let width=(if letter{215.9mm}else{210mm}) - 64mm
    let space=calc.max(0pt,(48mm-measure(title,width:width).height)/2)
    block(width:100%,fill:blue,inset:4mm,{
      v(space)
      title
      v(space)
    })
  }
  block(width:100%,inset:(left:22mm),{
    titlezone
    v(4pt)
    if author!=""{text(fill:blue,weight:"bold",[Thèse présentée par #author]);parbreak()}
    [en vue de l’obtention du grade académique de Doctorat#if g("discipline")!=""{[ en #g("discipline")]}#if joint{[ (ULB)]; if g("partner_degree")!=""{[ et en #g("partner_degree")]}else{[ et à #g("partner")]}}]
    if g("academic_year")!=""{parbreak();[Année académique #g("academic_year")]}
    v(16mm)
    align(right,{
      if named and g("advisor")!=""{
        text(fill:blue,[Sous la direction de #g("advisor")#if joint{[ (Université libre de Bruxelles)]}])
      }
      if g("laboratory")!=""{parbreak();g("laboratory")}
      if named and g("coadvisor")!=""{
        v(6pt)
        text(fill:blue,[et de #g("coadvisor")#if joint{[ (#g("partner"))]}])
      }
      if g("partner_unit")!=""{parbreak();g("partner_unit")}
    })
  })
  if named and g("jury")!=""{
    v(8mm)
    strong[Jury de thèse :]
    parbreak()
    set text(size:12pt)
    for row in g("jury").split("\n").filter(x=>x!=""){
      let a=row.split(" | ")
      [#a.first()#if a.at(1,default:"")!=""{[ (#a.at(1)#if a.at(2,default:"")!=""{[, #a.at(2)]})]}else if a.at(2,default:"")!=""{[ (#a.at(2))]}]
      parbreak()
    }
  }
  next()
  set page(margin:if letter{25.4mm}else{(top:28mm,bottom:28mm,left:20mm,right:20mm)},numbering:"1",footer:context{
    set text(size:if letter{12pt}else{11pt},font:if letter{latin-sans}else{latin-serif})
    align(center,if letter{counter(page).display("1")}else{[Page #counter(page).display("1") sur #counter(page).final().first()]})
  })
  counter(page).update(2)
  let base=if letter{12pt}else{11pt}
  let leading=if letter{10pt}else{7.1pt}
  set text(font:if letter{latin-sans}else{latin-serif},size:base,weight:"regular")
  set par(leading:leading,spacing:leading,first-line-indent:if letter{0pt}else{6mm},justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:if letter{18pt}else{16pt},weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:leading,sticky:true)
  show heading.where(level:2):set text(size:if letter{16pt}else{14pt})
  show heading.where(level:2):set block(above:12pt,below:leading+4pt,sticky:true)
  show heading.where(level:3):set text(size:if letter{14pt}else{12pt})
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:base,style:"italic")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:if letter{11pt}else{10pt})
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,it))
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:10pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  let part(t,x,listed:true,owned-heading:false)={
    next()
    show heading:set align(if letter{center}else{left})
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
    part(if letter{[RÉSUMÉ]}else{[Résumé]},{
      s("abstract")
      if meta.keywords.len()>0{parbreak();[#strong[Mots-clés :] #meta.keywords]}
    })
  }
  if "abstract-en" in slots{
    part(if letter{[ABSTRACT]}else{[Abstract]},{
      set text(lang:"en",region:"GB")
      if g("title_en")!=""{strong(g("title_en"));parbreak()}
      s("abstract-en")
      if g("keywords_en")!=""{parbreak();[#strong[Keywords:] #g("keywords_en")]}
    })
  }
  context if query(heading.where(outlined:true)).len()>0{part(if letter{[TABLE DES MATIÈRES]}else{[Table des matières]},outline(title:none,depth:4,indent:1em),listed:false)}
  context if query(figure.where(kind:image)).len()>0{part(if letter{[LISTE DES FIGURES]}else{[Liste des figures]},outline(title:none,target:figure.where(kind:image)))}
  context if query(figure.where(kind:table)).len()>0{part(if letter{[LISTE DES TABLEAUX]}else{[Liste des tableaux]},outline(title:none,target:figure.where(kind:table)))}
  if "abbreviations" in slots{part(if letter{[LISTE DES SIGLES ET ABRÉVIATIONS]}else{[Liste des sigles et abréviations]},s("abbreviations"))}
  if named and "dedication" in slots{part([Dédicace],align(right,emph(s("dedication"))),listed:false)}
  if named and "acknowledgements" in slots{part(if letter{[REMERCIEMENTS]}else{[Remerciements]},s("acknowledgements"))}
  next()
  show heading.where(level:1):it=>{
    if it.numbering==none{it}else{
      next()
      context block(width:100%,above:12pt,below:leading,sticky:true,align(if letter{center}else{left},[Chapitre #counter(heading).display("1") — #it.body]))
    }
  }
  if "introduction" in slots{part([Introduction],s("introduction"),owned-heading:true)}
  slots.body
  if "conclusion" in slots{part([Conclusion],s("conclusion"))}
  if slots.bibliography not in (none,[],[ ]){part(if letter{[BIBLIOGRAPHIE]}else{[Bibliographie]},render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{
    part([Annexes],{
      set heading(numbering:"A.1", supplement: [Annexe])
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        if it.numbering==none{it}else{
          context block(width:100%,above:12pt,below:leading,sticky:true,[Annexe #counter(heading).display("A") — #it.body])
        }
      }
      s("appendix")
    })
  }
}
