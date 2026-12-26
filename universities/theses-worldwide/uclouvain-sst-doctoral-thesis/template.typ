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
  let recto()={
    [#metadata("before")<ucl-before-recto>]
    pagebreak(to:"odd",weak:true)
    [#metadata("after")<ucl-after-recto>]
  }
  let blank(p)={
    let before=query(<ucl-before-recto>)
    let after=query(<ucl-after-recto>)
    range(calc.min(before.len(),after.len())).any(i=>before.at(i).location().page() < p and p < after.at(i).location().page())
  }
  let print=g("edition",d:"preview")=="print"
  let faculty=(
    loci:("Faculté d’architecture, d’ingénierie architecturale, d’urbanisme",rgb("#75787b"),rgb("#9c9ea8")),
    agro:("Faculté des bioingénieurs",rgb("#008294"),rgb("#008294")),
    sc:("Faculté des sciences",rgb("#004289"),rgb("#004289")),
    epl:("École polytechnique de Louvain",rgb("#4a96d1"),rgb("#4a96d1")),
  ).at(g("faculty",d:"epl"),default:("École polytechnique de Louvain",rgb("#4a96d1"),rgb("#4a96d1")))
  let navy=rgb("#002e5f")
  set document(title:meta.title,author:names)
  set page(width:170mm,height:240mm,margin:(top:15mm,bottom:15mm,left:20mm,right:20mm),numbering:none,header:none,footer:none)
  set text(font:("Montserrat",)+latin-sans,lang:"fr",region:"BE",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:4.4pt,spacing:4.4pt,first-line-indent:0pt,justify:false)
  if not print{
    let title={
      text(size:18pt,weight:"bold",upper(meta.title))
      if g("subtitle")!=""{parbreak();text(size:10pt,weight:"bold",upper(g("subtitle")))}
    }
    v(22pt)
    block(width:100%,inset:(left:7mm),title)
    context v(calc.max(0pt,212pt-15mm-22pt-measure(title,width:123mm).height))
    align(left,block(width:150mm,fill:faculty.at(1),inset:(left:7mm,right:7mm,top:4mm,bottom:4mm),{
      set text(fill:white)
      if author!=""{text(size:14pt,weight:"bold",author)}
      if g("defense_date")!=""{parbreak();g("defense_date")}
      v(3pt)
      [Thèse présentée en vue de l’obtention du grade de doctorat#if g("discipline")!=""{[ en #g("discipline")]}]
    }))
    v(1.5fr)
    align(right,{
      text(fill:navy,size:14pt,weight:"bold",[UCLouvain])
      parbreak()
      text(fill:navy,size:8.3pt,faculty.first())
      if g("laboratory")!=""{parbreak();text(fill:navy,size:8.3pt,g("laboratory"))}
      if g("partner")!=""{parbreak();text(fill:navy,size:8.3pt,g("partner"))}
    })
    next()
  }
  set text(font:latin-sans)
  let jury=if named{g("jury").split("\n").filter(x=>x!="").map(x=>x.split(" | "))}else{()}
  align(center,{
    v(10mm)
    text(font:latin-serif,size:20pt,weight:"bold",meta.title)
    if g("subtitle")!=""{parbreak();text(font:latin-serif,size:14pt,g("subtitle"))}
    v(15pt)
    if author!=""{text(font:latin-serif,size:18pt,author);parbreak()}
    [Université catholique de Louvain]
    parbreak()
    faculty.first()
    if g("laboratory")!=""{parbreak();g("laboratory")}
    if g("partner")!=""{parbreak();[En cotutelle avec #g("partner")]}
    v(16pt)
    [Thèse présentée en vue de l’obtention du grade de docteur#if g("discipline")!=""{[ en #g("discipline")]}]
    if g("defense_date")!=""{parbreak();g("defense_date")}
  })
  if named{
    if g("advisor")!=""{v(15pt);strong[Promoteur ou promotrice :];parbreak();g("advisor")}
    if g("coadvisor")!=""{parbreak();strong[Copromoteur ou copromotrice :];parbreak();g("coadvisor")}
    if jury.len()>0{
      v(10pt)
      strong[Jury de thèse]
      parbreak()
      let cells=()
      for a in jury{
        cells.push([#a.first()#if a.at(2,default:"")!=""{[ (#a.at(2))]}])
        cells.push(a.at(1,default:""))
      }
      grid(columns:(1fr,1fr),gutter:4mm,align:left+top,..cells)
    }
  }
  next()
  set page(numbering:"i",footer:context{
    set text(size:11pt)
    if not blank(here().page()){align(center,counter(page).display("i"))}
  })
  counter(page).update(1)
  set text(font:latin-sans,size:11pt)
  set par(leading:4.4pt,spacing:4.4pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:20pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:4.4pt,sticky:true)
  show heading.where(level:2):set text(size:13pt)
  show heading.where(level:2):set block(above:12pt,below:8.9pt,sticky:true)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:9pt,style:"italic")
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,it))
  set table(align:left+top,inset:(x:2pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  let part(t,x,listed:true)={
    next()
    heading(numbering:none,outlined:listed,t)
    x
  }
  if "abstract" in slots{part([Résumé],{s("abstract");if meta.keywords.len()>0{parbreak();[#strong[Mots-clés :] #meta.keywords]}})}
  if "abstract-en" in slots{part([Abstract],{
    set text(lang:"en",region:"GB")
    if g("title_en")!=""{strong(g("title_en"));parbreak()}
    s("abstract-en")
    if g("keywords_en")!=""{parbreak();[#strong[Keywords:] #g("keywords_en")]}
  })}
  if named and "dedication" in slots{part([Dédicace],align(right,emph(s("dedication"))),listed:false)}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{part([Table des matières],outline(title:none,depth:4,indent:1em),listed:false)}
  context if query(figure.where(kind:image)).len()>0{part([Table des figures],outline(title:none,target:figure.where(kind:image)))}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],outline(title:none,target:figure.where(kind:table)))}
  if "abbreviations" in slots{part([Liste des abréviations],s("abbreviations"))}
  if print{recto()}else{next()}
  set page(numbering:"1",footer:context{
    set text(size:11pt)
    if not blank(here().page()){
      align(center,[#"- " #counter(page).display("1") #"-"])
    }
  })
  counter(page).update(1)
  show heading.where(level:1):it=>{
    if it.numbering==none{it}else{
      if print{recto()}else{next()}
      it
    }
  }
  let mainpart(t,x,owned-heading:false)={
    if print{recto()}else{next()}
    let slot-nodes=if x.has("children"){x.children}else{(x,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
    }
    }else{
      heading(numbering:none,t)
      x
    }
  }
  if "introduction" in slots{mainpart([Introduction],{set par(spacing:4.4pt+5.5pt);s("introduction")},owned-heading:true)}
  {set par(spacing:4.4pt+5.5pt);slots.body}
  if "conclusion" in slots{mainpart([Conclusion],{set par(spacing:4.4pt+5.5pt);s("conclusion")} )}
  if slots.bibliography not in (none,[],[ ]){mainpart([Bibliographie],render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{
    mainpart([Annexes],{
      set heading(numbering:"A.1.")
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        if it.numbering==none{it}else{
          context block(width:100%,above:12pt,below:4.4pt,sticky:true,[Annexe #counter(heading).display("A") — #it.body])
        }
      }
      set par(spacing:4.4pt+5.5pt)
      s("appendix")
    })
  }
  if not print and (g("cover_summary")!="" or "abstract" in slots){
    next()
    set page(numbering:none,footer:none,header:none)
    set text(font:("Montserrat",)+latin-sans,size:8.5pt)
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
    text(size:14pt,weight:"bold",upper(meta.title))
    if g("subtitle")!=""{parbreak();text(size:10pt,weight:"bold",g("subtitle"))}
    if g("title_en")!=""{v(5pt);text(size:11pt,weight:"bold",g("title_en"))}
    if g("subtitle_en")!=""{parbreak();g("subtitle_en")}
    v(8pt)
    block(width:100%,height:6mm,fill:faculty.at(1))
    v(6pt)
    if g("cover_summary")!=""{g("cover_summary")}
    if named and g("bio")!=""{v(8pt);strong(author);parbreak();g("bio")}
    v(1fr)
    text(size:14pt,weight:"bold",fill:navy,[UCLouvain])
    parbreak()
    text(size:8.3pt,fill:navy,faculty.first())
    if g("laboratory")!=""{parbreak();text(size:8.3pt,fill:navy,g("laboratory"))}
  }
}
