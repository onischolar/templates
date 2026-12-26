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
  let author=names.join(" · ")
  let neuro=g("degree",d:"life")=="neuro"
  let en=g("body_language",d:"fr")=="en"
  let l(fr,en-text)=if en{en-text}else{fr}
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,left:20mm,right:20mm),numbering:none)
  set text(font:latin-sans,size:11pt,lang:"fr",region:"CH",top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  if neuro{
    align(left,{
      text(size:10pt,weight:"bold",[Université de Lausanne])
      parbreak()
      text(size:10pt,[Faculté de biologie\ et de médecine\ École doctorale])
    })
    v(13mm)
  }else{
    align(center,{
      text(size:22pt,font:latin-sans,weight:"bold",fill:rgb("#007ba7"),[Université de Lausanne])
      parbreak()
      text(size:16pt,fill:rgb("#007ba7"),[Faculté de biologie\ et de médecine])
    })
    v(20mm)
  }
  align(center,{
    if named and g("department")!=""{text(size:if neuro{13pt}else{10pt},weight:if neuro{"regular"}else{"bold"},g("department"))}
    v(13mm)
    text(size:if neuro{14pt}else{15pt},weight:"bold",meta.title)
    v(if neuro{8mm}else{14mm})
    if neuro{
      strong[Thèse de doctorat]
      v(8mm)
      [#strong[présentée à la Faculté\ de Biologie et de médecine]\ de l’Université de Lausanne pour l’obtention du grade de]
      v(6mm)
      text(size:13pt,[Doctorat en neurosciences (PhD in Neuroscience)])
    }else{
      text(size:12pt,weight:"bold",[Thèse de doctorat ès sciences de la vie (PhD)])
      parbreak()
      [présentée à la]
      v(3mm)
      [Faculté de biologie et de médecine\ de l’Université de Lausanne]
    }
    if names.len()>0{
      v(4mm)
      [par]
      v(4mm)
      text(size:if neuro{17pt}else{15pt},weight:"bold",author)
      if not neuro and g("previous_degree")!=""{parbreak();g("previous_degree")}
    }
    v(8mm)
    if named and (g("jury")!="" or g("advisor")!=""){
      strong[Jury]
      v(4mm)
      if g("jury")!=""{
        for row in g("jury").split("\n").filter(x=>x!=""){
          let a=row.split(" | ")
          let role=a.at(2,default:"")
          let institution=a.at(1,default:"")
          [#a.first()#if role!=""{[, #role]}#if institution!=""{[ (#institution)]}]
          parbreak()
        }
      }else{[#g("advisor"), Direction de thèse]}
    }
  })
  v(1fr)
  align(center,{
    [Lausanne#if g("defense_year")!=""{if neuro{[ #g("defense_year")]}else{linebreak();g("defense_year")}}]
    if neuro{
      if named and g("thesis_number")!=""{v(4mm);[Thèse n° #g("thesis_number")]}
      v(6mm)
      text(size:12pt,weight:"bold",style:"italic",[Programme doctoral interuniversitaire en Neurosciences\ des Universités de Lausanne et Genève])
    }
  })
  v(7mm)
  next()
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"fr"},region:if en{"GB"}else{"CH"})
  set par(leading:8.7pt,spacing:8.7pt,justify:true,first-line-indent:0pt)
  set page(numbering:"1",footer:context align(right,counter(page).display("1")))
  counter(page).update(1)
  set heading(numbering:"1.1.")
  show heading:set text(size:24pt,weight:"bold")
  show heading:set block(above:15pt,below:8.7pt,sticky:true)
  show heading:set par(justify:false)
  show heading.where(level:2):set text(size:18pt,weight:"bold")
  show heading.where(level:3):set text(size:14pt,weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,style:"italic",weight:"regular")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:l([Tableau],[Table]),numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,it))
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:l([Équation],[Equation]))
  show footnote.entry:set text(size:10pt)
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
  if named and "imprimatur" in slots{
    // The actual faculty-issued imprimatur is supplied by the candidate.
    s("imprimatur")
  }
  if named and "acknowledgements" in slots{part(l([Remerciements],[Acknowledgements]),s("acknowledgements"))}
  if "abstract-en" in slots{part([Abstract],{
    set text(lang:"en",region:"GB")
    s("abstract-en")
    if g("keywords_en")!=""{parbreak();[#strong[Keywords:] #g("keywords_en")]}
  })}
  if "abstract" in slots{part([Résumé],{
    set text(lang:"fr",region:"CH")
    s("abstract")
    if meta.keywords.len()>0{parbreak();[#strong[Mots-clés :] #meta.keywords]}
  })}
  if "abbreviations" in slots{part(l([Liste des abréviations],[List of Abbreviations]),s("abbreviations"))}
  context if query(heading.where(outlined:true)).len()>0{part(l([Table des matières],[Table of Contents]),outline(title:none,depth:4,indent:1em),listed:false)}
  context if query(figure.where(kind:image)).len()>0{part(l([Liste des figures],[List of Figures]),outline(title:none,target:figure.where(kind:image)),listed:false)}
  context if query(figure.where(kind:table)).len()>0{part(l([Liste des tableaux],[List of Tables]),outline(title:none,target:figure.where(kind:table)),listed:false)}
  next()
  show heading.where(level:1):it=>{
    if it.numbering==none{it}else{
      next()
      it
    }
  }
  set par(spacing:14.7pt)
  if "introduction" in slots{part(l([Introduction générale],[General Introduction]),s("introduction"),owned-heading:true)}
  slots.body
  if "conclusion" in slots{part(l([Conclusion générale],[General Conclusion]),s("conclusion"))}
  if slots.bibliography not in (none,[],[ ]){part(l([Références],[References]),{set par(spacing:8.7pt);render-bib(slots.bibliography,hanging-indent:1em)})}
  if "appendix" in slots{part(l([Annexes],[Appendices]),{
    set heading(numbering:"A.1.")
    counter(heading).update(0)
    show heading.where(level:1):it=>context {
      if counter(heading).get().first()>1{next()}
      block(width:100%,above:15pt,below:8.7pt,sticky:true,[#counter(heading).display("A.") #it.body])
    }
    s("appendix")
  })}
}
