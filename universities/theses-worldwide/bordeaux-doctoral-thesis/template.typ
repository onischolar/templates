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
  let joint=g("partner")!=""
  let next()=pagebreak(weak:true)
  let c(x,z:12pt,w:"regular")=block(width:100%,{
    set text(size:z,weight:w)
    set par(leading:3pt,spacing:0pt,first-line-indent:0pt,justify:false)
    align(center,x)
  })
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25mm,numbering:none,header:none,footer:none)
  set text(font:latin-sans,lang:"fr",region:"FR",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:3.65pt,spacing:5pt,first-line-indent:0pt,justify:true)
  c([Université de Bordeaux],z:18pt,w:"bold")
  v(8mm)
  c(if joint{[THÈSE EN COTUTELLE PRÉSENTÉE]}else{[THÈSE PRÉSENTÉE]})
  v(2mm)
  c([POUR OBTENIR LE GRADE DE])
  v(8mm)
  c([DOCTEUR DE],z:14pt,w:"bold")
  v(4mm)
  c([L’UNIVERSITÉ DE BORDEAUX],z:14pt,w:"bold")
  if joint{v(3mm);c([ET DE #if g("partner").starts-with("Université"){[L’]}#upper(g("partner"))],z:14pt,w:"bold")}
  v(7mm)
  if g("doctoral_school")!=""{c([ÉCOLE DOCTORALE : #g("doctoral_school")])}
  if g("partner_school")!=""{c(g("partner_school"))}
  if g("discipline")!=""{c([SPÉCIALITÉ : #g("discipline")])}
  if author!=""{v(6mm);c([Par #author],z:16pt)}
  v(8mm)
  c(meta.title,z:16pt,w:"bold")
  if g("subtitle")!=""{c(g("subtitle"),z:14pt,w:"bold")}
  if named and g("advisor")!=""{v(3mm);c([Sous la direction de : #g("advisor")])}
  if named and g("coadvisor")!=""{c([et de #g("coadvisor")])}
  v(12mm)
  if g("defense_date")!=""{align(left,[Soutenue le #g("defense_date")]);v(5mm)}
  if named{
    set text(size:10pt)
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    let group(t,k)=if g(k)!=""{
      text(size:12pt,t)
      linebreak()
      for member in g(k).split("\n").filter(x=>x!=""){
        let a=member.split(" | ")
        grid(columns:(.36fr,.38fr,.26fr),gutter:3mm,align:left+top,
          a.first(),a.at(1,default:""),a.at(2,default:""))
      }
      v(4mm)
    }
    group([Membres du jury :],"jury")
    group([Membres invités :],"invited")
  }
  next()
  set page(margin:25mm,numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:12mm)
  counter(page).update(1)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[Chapitre #n.first()]}else{numbering("1.1",..n)}
  })
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:3.65pt,sticky:true)
  show heading.where(level:1):set block(below:17.3pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(below:11.9pt)
  show heading.where(level:3):set text(size:13pt)
  show heading.where(level:3):set block(below:10.9pt)
  show heading.where(level:4):set text(font:latin-serif,size:12pt,style:"italic",weight:"regular")
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:latin-serif,size:12pt,style:"italic",weight:"regular")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:n=>[#counter(heading).get().first()-#n])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ : ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ : ])
  show figure.caption:set text(size:9pt,style:"italic")
  show figure.caption:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show figure.where(kind:table):set table(stroke:.5pt)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:10pt)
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
  if "abstract" in slots or "abstract-en" in slots{
    heading(numbering:none,[Résumés en français et en anglais])
    if "abstract" in slots{
      text(size:16pt,weight:"bold",meta.title)
      v(5mm)
      strong([Résumé])
      linebreak()
      s("abstract")
      if meta.keywords.len()>0{par([*Mots clés :* #meta.keywords])}
    }
    if "abstract-en" in slots{
      v(5mm)
      set text(lang:"en",region:"GB")
      if g("title_en")!=""{text(size:16pt,weight:"bold",g("title_en"));v(3mm)}
      strong([Abstract])
      linebreak()
      s("abstract-en")
      if g("keywords_en")!=""{par([*Keywords:* #g("keywords_en")])}
    }
    if g("laboratory")!=""{v(5mm);c([Unité de recherche],z:14pt,w:"bold");c(g("laboratory"));if g("laboratory_address")!=""{c(g("laboratory_address"))}}
    if g("license")!=""{v(4mm);align(center,[Conditions de réutilisation : #g("license")])}
  }
  if named and "dedication" in slots{part([Dédicace],s("dedication"))}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{
    next()
    heading(numbering:none,outlined:false,[Table des matières])
    outline(title:none,indent:1em)
  }
  if "abbreviations" in slots{part([Liste des abréviations],s("abbreviations"))}
  context if query(figure.where(kind:table)).len()>0{
    part([Liste des tableaux],outline(title:none,target:figure.where(kind:table)),listed:true)
  }
  context if query(figure.where(kind:image)).len()>0{
    part([Liste des figures],outline(title:none,target:figure.where(kind:image)),listed:true)
  }
  next()
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  if "introduction" in slots{
    part([Introduction générale],s("introduction"),owned-heading:true)
  }
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{
        next()
        counter(figure.where(kind:image)).update(0)
      }
      it
    }
    slots.body
  }
  if "conclusion" in slots{part([Conclusion générale],s("conclusion"),owned-heading:true)}
  if slots.bibliography not in (none,[],[ ]){part([Références/Bibliographie :],render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{
    part([Annexes],{
      set heading(numbering:"A.1", supplement: [Annexe])
      counter(heading).update(0)
      show figure.where(kind:image):set figure(numbering:n=>[#numbering("A",counter(heading).get().first())-#n])
      show heading.where(level:1):it=>{
        counter(figure.where(kind:image)).update(0)
        it
      }
      s("appendix")
    })
  }
  if named and "publications" in slots{part([Publications scientifiques :],s("publications"))}
}
