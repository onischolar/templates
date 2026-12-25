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
  let title=if g("french_title")!=""{g("french_title")}else{meta.title}
  let bound=g("binding",d:"electronic")=="bound"
  let next()=pagebreak(weak:true)
  let ordinal(n)={
    let a=("Premier","Deuxième","Troisième","Quatrième","Cinquième","Sixième","Septième","Huitième","Neuvième","Dixième")
    if n<=a.len(){a.at(n - 1)}else{str(n)+"e"}
  }
  set document(title:title,author:names)
  set page(paper:"us-letter",margin:(left:if bound{40mm}else{30mm},right:30mm,top:30mm,bottom:30mm),header:none,footer:none,numbering:none)
  set text(font:latin-serif,lang:"fr",region:"CA",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,{
    [UNIVERSITÉ DE SHERBROOKE]
    v(8pt)
    [Faculté d’éducation]
    v(1fr)
    title
    if g("volume")!=""{parbreak();g("volume")}
    v(1fr)
    if names.len()>0{[par];parbreak();names.join(" · ")}
    v(1fr)
    [#if doctor{[Thèse présentée]}else{[Mémoire présenté]} à la Faculté d’éducation]
    parbreak()
    [en vue de l’obtention du grade de]
    if g("grade")!=""{parbreak();g("grade")}
    if g("program")!=""{parbreak();g("program")}
    v(1fr)
    if g("deposit_date")!=""{g("deposit_date")}
    if names.len()>0{parbreak();[#sym.copyright #names.join(" · ")#if g("year")!=""{[, #g("year")]}]}
  })
  if named and g("jury")!=""{
    next()
    align(center,{
      [UNIVERSITÉ DE SHERBROOKE]
      v(8pt)
      [Faculté d’éducation]
      v(1fr)
      title
      parbreak()
      names.join(" · ")
      v(1fr)
    })
    [a été #if doctor{[évaluée]}else{[évalué]} par un jury composé des personnes suivantes :]
    v(18pt)
    for row in g("jury").split("\n"){
      let cells=row.split("|")
      if cells.first()!=""{
        grid(columns:(1fr,1fr),column-gutter:12pt,align:(left,right+top),cells.first(),cells.at(1,default:""))
        v(12pt)
      }
    }
    v(1fr)
    [#if doctor{[Thèse acceptée]}else{[Mémoire accepté]} le #g("acceptance_date")]
  }
  next()
  set page(numbering:"1",header:context {
    let p=here().page()
    let suppressed=query(heading.where(level:1)).any(h=>h.location().page()==p and h.numbering!=none) or query(<no-folio>).any(m=>m.location().page()==p)
    if not suppressed{align(if bound and calc.even(p){left}else{right},counter(page).display("1"))}
  },footer:none)
  set par(leading:6pt,spacing:24pt,first-line-indent:15mm,justify:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[#ordinal(n.first()) chapitre]}else{numbering(if n.len()==2{"1."}else{"1.1"},..n.slice(1))}
  })
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:4)):set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:4)):set par(leading:2.5pt,spacing:2.5pt,first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:4)):set block(above:24pt,below:24pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:24pt,sticky:true)
  show heading.where(level:2):it=>context block(width:100%,sticky:true,above:24pt,below:24pt,[#if it.numbering!=none{counter(heading).display(it.numbering);[ ]}#upper(it.body)])
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):it=>text(weight:"regular",style:"italic",[#context if it.numbering!=none{counter(heading).display(it.numbering);[ ]}#it.body. ])
  show heading.where(level:6):it=>text(weight:"regular",style:"italic",[#context if it.numbering!=none{counter(heading).display(it.numbering);[ ]}#it.body. ])
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(separator:linebreak())
  show figure.caption:it=>block(width:100%,sticky:true,align(if it.supplement==[Tableau]{center}else{left},it))
  show figure.caption:set par(leading:2.5pt,spacing:2.5pt,first-line-indent:0pt)
  show figure.caption:set text(size:12pt,weight:"regular")
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2.5pt,spacing:2.5pt,first-line-indent:0pt)
  show quote.where(block:true):set par(leading:12pt,spacing:12pt,first-line-indent:0pt)
  show quote.where(block:true):it=>block(inset:(left:12.5mm),above:12pt,below:12pt,it.body)
  let part(t,x,listed:true)={
    next()
    v(15mm)
    if t in ([Dédicace],[Remerciements],[Table des matières]){[ #metadata(none) <no-folio> ]}
    heading(numbering:none,outlined:listed,upper(t))
    x
  }
  let compact(x)={
    set par(leading:3pt,spacing:6pt,first-line-indent:0pt,justify:false)
    x
  }
  if "abstract" in slots{part([Sommaire],s("abstract"))}
  if "abstract-en" in slots{part([Abstract],compact(s("abstract-en")))
  if "resume" in slots{part([Résumé],compact(s("resume")))}}
  context if query(heading.where(outlined:true)).len()>0{part([Table des matières],compact({show outline.entry.where(level:1):it=>link(it.element.location(),block(width:100%,[#strong(upper(it.prefix())) #strong(upper(it.body())) #box(width:1fr,it.fill) #it.page()]));outline(title:none,depth:6,indent:1em)}),listed:false)}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],compact(outline(title:none,target:figure.where(kind:table))))}
  context if query(figure.where(kind:image)).len()>0{part([Liste des figures],compact(outline(title:none,target:figure.where(kind:image))))}
  if "abbreviations" in slots{part([Liste des abréviations, des sigles et des acronymes],s("abbreviations"))}
  if named and "dedication" in slots{part([Dédicace],s("dedication"))}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  show heading.where(level:1):it=>if it.numbering==none{it}else{
    next()
    v(15mm)
    context block(width:100%,sticky:true,below:24pt,align(center,[#upper(counter(heading).display(it.numbering)) \ #upper(it.body)]))
  }
  if "introduction" in slots{let intro-content=s("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{
      next()
      set heading(numbering:none)
      intro-content
    }else{part([Introduction],{set heading(numbering:none);s("introduction")})}}
  oni-run-in-headings(slots.body,levels:(5,6))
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
  if slots.bibliography not in (none,[],[ ]){
    part([Références bibliographiques],{
      set par(leading:12pt,spacing:12pt,first-line-indent:0pt,justify:false)
      render-bib(slots.bibliography,hanging-indent:12.5mm,entry-spacing:12pt)
    })
  }
  if "appendix" in slots{
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[Annexe #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    oni-run-in-headings(s("appendix"),levels:(5,6))
  }
  if "glossary" in slots{part([Glossaire],compact(s("glossary")))}
  if "index" in slots{part([Index],compact(s("index")))}
}
