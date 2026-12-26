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
  let level=g("degree",d:"doctor")
  let joint=level=="cotutelle"
  let dual=level=="dual-master"
  let doctor=level in ("doctor","cotutelle")
  let a4=joint and g("paper",d:"letter")=="a4"
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(paper:if a4{"a4"}else{"us-letter"},margin:(top:25mm,bottom:25mm,left:30mm,right:30mm),numbering:none)
  set text(font:("Arial",)+latin-sans,lang:"fr",region:"CA",size:14pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3.3pt,spacing:3.3pt,justify:false)
  align(center,{
    v(40mm)
    text(size:20pt,weight:"bold",meta.title)
    if g("subtitle")!=""{parbreak();text(size:17pt,weight:"bold",g("subtitle"))}
    v(17mm)
    strong(if joint{[Thèse en cotutelle]}else if doctor{[Thèse]}else{[Mémoire]})
    if (joint or dual) and g("program")!=""{
      parbreak()
      strong([#g("program")#if g("major")!=""{[ – #g("major")]}])
    }
    v(25mm)
    if names.len()>0{strong(names.join(" · "))}
    v(31mm)
    if named and (g("advisor")!="" or g("coadvisor")!="" or g("joint_advisor")!=""){
      [Sous la direction de :]
      v(5mm)
      if g("advisor")!=""{
        if dual{[#g("advisor"), Université Laval]}else{[#g("advisor"), directeur ou directrice de recherche]}
        parbreak()
      }
      if (joint or dual) and g("joint_advisor")!=""{
        if dual{[#g("joint_advisor")#if g("partner")!=""{[, #g("partner")]}]}else{[#g("joint_advisor"), directeur ou directrice de cotutelle]}
        parbreak()
      }
      if not dual{
        for field in ("coadvisor","coadvisor2"){
          if g(field)!=""{[#g(field), codirecteur ou codirectrice de recherche];parbreak()}
        }
      }
    }
  })
  next()
  set text(size:11pt)
  set page(numbering:"i",footer-descent:11mm,footer:context align(center,counter(page).display("i")))
  counter(page).update(2)
  set par(leading:6.8pt,spacing:11pt,justify:true,first-line-indent:0pt)
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[Chapitre #n.first()]}else{numbering("1.1",..n)}})
  show heading:set text(size:18pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:14pt,below:14.2pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(above:12pt,below:6.8pt,sticky:true)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:3):set block(above:10pt,below:6.8pt,sticky:true)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:8pt,below:6.8pt,sticky:true)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,it))
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Équation])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show list:set par(leading:2pt,spacing:2pt)
  show enum:set par(leading:2pt,spacing:2pt)
  show quote.where(block:true):set par(leading:2pt,spacing:2pt)
  show quote.where(block:true):it=>block(inset:(x:10mm),it.body)
  let part(t,x,listed:true)={
    next()
    heading(numbering:none,outlined:listed,t)
    x
  }
  if "abstract" in slots{part([Résumé],{s("abstract");if meta.keywords.len()>0{parbreak();[#strong[Mots-clés :] #meta.keywords]}})}
  if "abstract-en" in slots{part([Abstract],{
    set text(lang:"en",region:"CA")
    s("abstract-en")
    if g("keywords_en")!=""{parbreak();[#strong[Keywords:] #g("keywords_en")]}
  })}
  context if query(heading.where(outlined:true)).len()>0{part([Table des matières],{
    set par(leading:2pt,spacing:2pt,justify:false)
    outline(title:none,depth:4,indent:1em)
  })}
  context if query(figure.where(kind:image)).len()>0{part([Liste des figures],{
    set par(leading:2pt,spacing:2pt,justify:false)
    outline(title:none,target:figure.where(kind:image))
  })}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],{
    set par(leading:2pt,spacing:2pt,justify:false)
    outline(title:none,target:figure.where(kind:table))
  })}
  if "abbreviations" in slots{part([Liste des abréviations, sigles, acronymes],s("abbreviations"))}
  if named and "dedication" in slots{next();align(right,emph(s("dedication")))}
  if "epigraph" in slots{next();align(right,emph(s("epigraph")))}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  if g("ai_declaration")!="" or "foreword" in slots or "data_statement" in slots{
    part([Avant-propos],{
      if g("ai_declaration")!=""{g("ai_declaration");parbreak()}
      s("foreword")
      if "data_statement" in slots{parbreak();s("data_statement")}
    })
  }
  next()
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  show heading.where(level:1):it=>{
    if it.numbering==none{it}else{
      next()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,above:14pt,below:14.2pt,sticky:true,[Chapitre #counter(heading).display("1") #it.body])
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
  let refs()={
    if slots.bibliography not in (none,[],[ ]){
      part([Bibliographie],{
        set par(leading:2pt,spacing:3pt)
        render-bib(slots.bibliography,hanging-indent:1em)
      })
    }
  }
  if g("bib_position",d:"before")=="before"{refs()}
  if "appendix" in slots{
    next()
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[Annexe #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    counter(heading).update(0)
    set par(leading:2pt,spacing:3pt)
    show heading.where(level:1):it=>{
      if it.numbering==none{it}else{
        next()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context block(width:100%,above:14pt,below:6pt,sticky:true,[Annexe #counter(heading).display("A") #it.body])
      }
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if g("bib_position",d:"before")=="after"{refs()}
  if "index" in slots{part([Index],s("index"))}
}
