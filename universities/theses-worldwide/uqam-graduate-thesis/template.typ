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
  let doctor=g("degree",d:"doctor")=="doctor"
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(paper:"us-letter",margin:25mm,numbering:none,footer:none)
  set text(font:latin-sans,lang:"fr",region:"CA",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  let cover(title)=align(center,{
    [UNIVERSITÉ DU QUÉBEC À MONTRÉAL]
    v(1fr)
    upper(title)
    v(1fr)
    [#if doctor{[THÈSE]}else{[MÉMOIRE]}]
    v(10pt)
    [#if doctor{[PRÉSENTÉE]}else{[PRÉSENTÉ]}]
    v(10pt)
    [COMME EXIGENCE PARTIELLE]
    if g("program")!=""{v(10pt);upper(g("program"))}
    v(1.15fr)
    if names.len()>0{
      [PAR]
      v(10pt)
      upper(names.join(" · "))
    }
    v(1fr)
    if g("deposit_date")!=""{upper(g("deposit_date"))}
  })
  cover(meta.title)
  if g("french_title")!=""{
    next()
    cover(g("french_title"))
  }
  next()
  set text(size:11pt)
  set page(numbering:"i",footer:context align(center,counter(page).display("i")))
  counter(page).update(if g("french_title")!=""{3}else{2})
  set par(leading:9.2pt,spacing:27.2pt,justify:g("justify",d:"left")=="justified",first-line-indent:0pt)
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[CHAPITRE #n.first()]}else{numbering("1.1",..n)}})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set align(center)
  show heading:set par(leading:10.1pt,spacing:10.1pt,justify:false,first-line-indent:0pt)
  show heading:set block(above:0pt,below:34pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,weight:"regular")
  show heading.where(level:2):set align(left)
  show heading.where(level:2):set block(above:27pt,below:14.5pt,sticky:true)
  show heading.where(level:3):set text(size:11pt,weight:"regular")
  show heading.where(level:3):set align(left)
  show heading.where(level:3):set block(above:27pt,below:14.5pt,sticky:true)
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  show heading.where(level:4):set align(left)
  show heading.where(level:4):set block(above:27pt,below:14.5pt,sticky:true)
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt,weight:"regular")
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set align(left)
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:27pt,below:14.5pt,sticky:true)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,it))
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Équation])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,spacing:8pt)
  show quote.where(block:true):set par(leading:2.5pt,spacing:3pt)
  show quote.where(block:true):it=>block(inset:(x:10mm),above:18pt,below:18pt,it.body)
  let part(t,x,listed:true)={
    next()
    heading(numbering:none,outlined:listed,upper(t))
    x
  }
  let single(x)={
    set par(leading:2.5pt,spacing:8pt,justify:false)
    x
  }
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  if named and "dedication" in slots{part([Dédicace],align(right,block(width:50%,s("dedication"))))}
  if "foreword" in slots{part([Avant-propos],s("foreword"))}
  context if query(heading.where(outlined:true)).len()>0{part([Table des matières],single({show outline.entry.where(level:1):it=>link(it.element.location(),it.indented(it.prefix(),[#upper(it.body()) #box(width:1fr,it.fill) #it.page()]));outline(title:none,depth:5,indent:1em)}),listed:false)}
  context if query(figure.where(kind:image)).len()>0{part([Liste des figures],single(outline(title:none,target:figure.where(kind:image))))}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],single(outline(title:none,target:figure.where(kind:table))))}
  if "abbreviations" in slots{part([Liste des abréviations, des sigles et des acronymes],single(s("abbreviations")))}
  if "symbols" in slots{part([Liste des symboles et des unités],single(s("symbols")))}
  if "abstract" in slots{part([Résumé],{
    set par(leading:2.5pt,spacing:8pt)
    s("abstract")
    if meta.keywords.len()>0{v(18pt);[Mots clés : #meta.keywords]}
  })}
  if "abstract-en" in slots{part([Abstract],{
    set text(lang:"en",region:"CA")
    set par(leading:2.5pt,spacing:8pt)
    if g("english_title")!=""{strong(g("english_title"));parbreak()}
    s("abstract-en")
    if g("keywords_en")!=""{v(18pt);[Keywords: #g("keywords_en")]}
  })}
  next()
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  show heading.where(level:1):it=>{
    if it.numbering==none{it}else{
      next()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,above:0pt,below:34pt,sticky:true,align(center,[CHAPITRE #counter(heading).display("1")\ #upper(it.body)]))
    }
  }
  if "introduction" in slots{let intro-content=s("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{
      next()
      set heading(numbering:none)
      intro-content
    }else{part([Introduction],{set heading(numbering:none);s("introduction")})}}
  slots.body
  if "conclusion" in slots {
    let section-content=s("conclusion")
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      next()
      set heading(numbering:none)
      section-content
    } else { part([Conclusion],{set heading(numbering:none);s("conclusion")}) }
  }
  let appendix-part(k,tag)={
    if k in slots{
      next()
      set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#upper(tag) #numbering("A",n.first())]}else{numbering("A.1",..n)}})
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        if it.numbering==none{it}else{
          next()
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          context block(width:100%,above:0pt,below:34pt,sticky:true,align(center,[#upper(tag) #counter(heading).display("A")\ #upper(it.body)]))
        }
      }
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s(k)
    }
  }
  appendix-part("appendix",[Annexe])
  appendix-part("supplement",[Appendice])
  if slots.bibliography not in (none,[],[ ]){
    part(if g("bib_title",d:"bibliography")=="references"{[Références]}else{[Bibliographie]},{
      set par(leading:2.5pt,spacing:14.5pt,justify:false)
      render-bib(slots.bibliography,hanging-indent:12.7mm,entry-spacing:14.5pt)
    })
  }
  if "glossary" in slots{part([Glossaire],single(s("glossary")))}
  if "index" in slots{part([Index],single(s("index")))}
}
