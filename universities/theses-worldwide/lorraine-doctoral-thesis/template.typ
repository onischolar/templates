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
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:15mm,bottom:15mm,left:15mm,right:15mm),numbering:none,header:none,footer:none)
  set text(font:("Arial",)+latin-sans,lang:"fr",region:"FR",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  grid(columns:(1fr,1fr),gutter:6mm,align:left+top,
    text(size:16pt,weight:"bold",[UNIVERSITÉ DE LORRAINE]),
    text(size:16pt,weight:"bold",g("doctoral_school")))
  if g("partner")!=""{v(8pt);text(size:15.5pt,weight:"bold",g("partner"))}
  v(18pt)
  align(center,{
    text(size:16pt,weight:"bold",underline[Thèse])
    v(12pt)
    strong[Présentée et soutenue publiquement pour l’obtention du titre de]
    v(18pt)
    text(size:14pt,weight:"bold",[DOCTEUR DE L’UNIVERSITÉ DE LORRAINE])
    if g("discipline")!=""{v(14pt);text(size:14pt,weight:"bold",[Mention : #g("discipline")])}
    if author!=""{v(14pt);text(size:14pt,[par #text(size:16pt,weight:"bold",author)])}
    if named and g("supervisors")!=""{
      v(10pt)
      let ns=g("supervisors").split("\n").filter(x=>x!="").map(x=>x.split(" | ").first())
      text(size:16pt,weight:"bold",[Sous la direction de #ns.join(" et ")])
    }
    v(18pt)
    text(size:18pt,weight:"bold",meta.title)
    if g("title_en")!=""{v(6pt);text(size:14pt,weight:"bold",g("title_en"))}
    if g("defense_date")!=""{v(14pt);text(size:14pt,weight:"bold",g("defense_date"))}
  })
  if named{
    let jurors=()
    let members(k)=g(k).split("\n").filter(x=>x!="").map(x=>x.split(" | "))
    for (k,role) in (("supervisors","Directeur(s) de thèse :"),("rapporteurs","Rapporteurs :"),("jury","Examinateurs :"),("invited","Membres invités :")){
      for a in members(k){
        let actual=a.at(2,default:"")
        let r=if k=="jury" and actual!=""{actual+":"}else{role}
        if k=="jury" and members("supervisors").any(x=>x.first()==a.first()){continue}
        if k=="jury" and members("rapporteurs").any(x=>x.first()==a.first()){continue}
        jurors.push((r,a.first(),a.at(1,default:"")))
      }
    }
    if jurors.len()>0{
      jurors=jurors.sorted(key:x=>if x.first().starts-with("Directeur"){0}else if x.first().starts-with("Président"){1}else if x.first().starts-with("Rapporteur"){2}else if x.first().starts-with("Membre"){4}else{3})
      v(15pt)
      text(font:("Arial",)+latin-sans,weight:"bold",[Membres du jury :])
      v(5pt)
      set text(size:10pt,weight:"bold")
      grid(columns:(.22fr,.28fr,.50fr),column-gutter:4mm,row-gutter:7pt,align:left+top,
        ..jurors.flatten())
    }
  }
  if g("laboratory")!=""{
    v(8pt)
    line(length:100%,stroke:.5pt)
    text(size:11pt,weight:"bold",g("laboratory"))
    if g("laboratory_address")!=""{linebreak();text(size:10pt,g("laboratory_address"))}
  }
  next()
  set page(margin:(top:20mm,bottom:20mm,left:23.5mm,right:21mm),
    numbering:"I",number-align:right+bottom,footer:context {set text(size:11pt);align(right,numbering("I",counter(page).get().first()))},footer-descent:7mm)
  counter(page).update(2)
  set text(font:latin-sans,size:12pt)
  set par(leading:10pt,spacing:10pt,first-line-indent:12.5mm,justify:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("I-",n.first())}
    else{numbering("1.",..n.slice(1))}
  })
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:10pt,sticky:true)
  show heading.where(level:1):it=>align(center,upper(it))
  show heading.where(level:2):set text(size:16pt)
  show heading.where(level:2):it=>underline(it)
  show heading.where(level:3):set text(size:14pt)
  show heading.where(level:3):it=>underline(it)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  show heading.where(level:4):it=>underline(it)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure:set figure.caption(position:bottom,separator:[ : ])
  show figure.caption:set text(size:9.5pt)
  show figure.caption:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,it))
  show figure.where(kind:table):set table(stroke:.5pt)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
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
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  if "abbreviations" in slots{part([Liste des abréviations],s("abbreviations"))}
  context if query(heading.where(outlined:true)).len()>0{
    part([Table des matières],outline(title:none,depth:4,indent:1em),listed:false)
  }
  context if query(figure.where(kind:image)).len()>0{part([Légendes des figures],outline(title:none,target:figure.where(kind:image)))}
  context if query(figure.where(kind:table)).len()>0{part([Légende des tableaux],outline(title:none,target:figure.where(kind:table)))}
  next()
  set page(numbering:"1",footer:context {set text(size:11pt);align(right,counter(page).display("1"))})
  counter(page).update(1)
  if "introduction" in slots{part([Introduction],s("introduction"),owned-heading:true)}
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{next()}
      it
    }
    slots.body
  }
  if "conclusion" in slots{part([Conclusion],s("conclusion"),owned-heading:true)}
  if slots.bibliography not in (none,[],[ ]){part([Références],render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{
    part([Annexes],{
      set heading(numbering:"A.1", supplement: [Annexe])
      counter(heading).update(0)
      s("appendix")
    })
  }
  if "abstract" in slots or "abstract-en" in slots{
    part([Résumé – Abstract],{
      if "abstract" in slots{
        heading(level:2,numbering:none,outlined:false,[Résumé])
        s("abstract")
        if meta.keywords.len()>0{parbreak();[Mots clés : #meta.keywords]}
      }
      if "abstract-en" in slots{
        heading(level:2,numbering:none,outlined:false,[Abstract])
        set text(lang:"en",region:"GB")
        s("abstract-en")
        if g("keywords_en")!=""{parbreak();[Keywords: #g("keywords_en")]}
      }
    })
  }
}
