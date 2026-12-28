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
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:if joint{18mm}else{22mm},bottom:22mm,left:26mm,right:26mm),numbering:none,header:none,footer:none)
  set text(font:("Arial Narrow",)+latin-sans,lang:"fr",region:"FR",size:12pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  align(center,{
    text(size:18pt,fill:rgb("#e94249"),[THÈSE POUR OBTENIR LE GRADE DE DOCTEUR#linebreak()DE L’UNIVERSITÉ DE MONTPELLIER])
    if g("discipline")!=""{v(15pt);[En #g("discipline")]}
    if g("doctoral_school")!=""{v(15pt);[École doctorale #g("doctoral_school")]}
    if g("laboratory")!=""{v(15pt);[Unité de recherche #g("laboratory")]}
    if joint{v(15pt);[En partenariat international avec #g("partner")]}
    v(40pt)
    block(width:100%,height:auto,align(center,text(size:17pt,fill:rgb("#7395a7"),tracking:.5pt,meta.title)))
    v(48pt)
    if author!=""{text(size:15pt,[Présentée par #author])}
    if g("defense_date")!=""{parbreak();text(size:15pt,[Le #g("defense_date")])}
    if named and g("advisor")!=""{
      v(12pt)
      text(size:13pt,[Sous la direction de #g("advisor")])
      if g("coadvisor")!=""{linebreak();text(size:13pt,[et #g("coadvisor")])}
    }
  })
  if named and g("jury")!=""{
    v(22pt)
    align(center,[Devant le jury composé de])
    v(8pt)
    set text(size:10pt)
    let cells=()
    for person in g("jury").split("\n").filter(x=>x!=""){
      let a=person.split(" | ")
      cells.push(([#a.first()#if a.len()>1{[, #a.at(1)]}],a.at(2,default:"")))
    }
    grid(columns:(1fr,21mm),column-gutter:4mm,row-gutter:6pt,align:left+top,..cells.flatten())
  }
  next()
  set page(margin:(top:25mm,bottom:25mm,left:25mm,right:25mm),
    numbering:"1",footer:context {set text(size:10pt,weight:"regular");align(center,counter(page).display("1"))})
  counter(page).update(2)
  set text(font:latin-serif,size:12pt,weight:"regular",fill:black)
  set par(leading:6pt,spacing:6pt,first-line-indent:10mm,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:18pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,it))
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Équation])
  show heading.where(level:1):it=>{
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    it
  }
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
  if named and "dedication" in slots{part([Dédicace],align(right,emph(s("dedication"))),listed:false)}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"),listed:false)}
  if "abstract" in slots or "abstract-en" in slots{
    part([Résumé],{
      s("abstract")
      if meta.keywords.len()>0{parbreak();[Mots clés : #meta.keywords]}
      if g("laboratory_address")!=""{parbreak();[Unité de recherche : #g("laboratory") — #g("laboratory_address")]}
    },listed:false)
    if "abstract-en" in slots{
      part([Abstract],{
        set text(lang:"en",region:"GB")
        if g("title_en")!=""{block(strong(g("title_en")));v(6pt)}
        s("abstract-en")
        if g("keywords_en")!=""{parbreak();[Keywords: #g("keywords_en")]}
      },listed:false)
    }
  }
  if "resume-extended" in slots{part([Résumé substantiel],s("resume-extended"))}
  context if query(heading.where(outlined:true)).len()>0{
    part([Table des matières],outline(title:none,depth:4,indent:1em),listed:false)
  }
  context if query(figure.where(kind:image)).len()>0{part([Table des figures],outline(title:none,target:figure.where(kind:image)),listed:false)}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],outline(title:none,target:figure.where(kind:table)),listed:false)}
  if "introduction" in slots{part([Introduction],s("introduction"),owned-heading:true)}
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{next()}
      it
    }
    slots.body
  }
  if "conclusion" in slots{part([Conclusion],s("conclusion"),owned-heading:true)}
  if slots.bibliography not in (none,[],[ ]){part([Bibliographie],render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{
    part([Annexes],{
      set heading(numbering:"A.1", supplement: [Annexe])
      counter(heading).update(0)
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    })
  }
  if "index" in slots{part([Index],s("index"))}
  if "back-cover" in slots{
    next()
    set page(numbering:none,footer:none)
    s("back-cover")
  }
}
