#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  show:oni-figures
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let joint=m("cotutelle",d:"standard")=="joint"
  let where-abstract=m("abstract_location",d:"front")
  let jump()=pagebreak(weak:true)
  set document(title:m("title",d:"Thèse de doctorat — Université de Tours"),author:names)
  set page(paper:"a4",margin:(left:10mm,right:10mm,top:10mm,bottom:10mm),numbering:none)
  set text(font:("Arial",)+latin-sans,lang:"fr",region:"FR",size:11pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:4pt,first-line-indent:0pt,justify:false)
  let logo-slot(k,alt)={
    show image:set image(alt:alt)
    show figure.where(kind:image):set figure(numbering:none,outlined:false)
    show figure.where(kind:image):it=>it.body
    box(s(k))
  }
  align(center,{
    if m("logo",d:"provided")=="provided" and has(s("cover-logo")){
      logo-slot("cover-logo","Logos institutionnels du Collège doctoral Centre-Val de Loire")
    }else{
      grid(columns:(1fr,1fr,1fr),align:center+top,gutter:4mm,
        text(size:13pt,weight:"bold",[Université de Tours]),
        text(size:11pt,[INSA Centre-Val de Loire]),
        text(size:11pt,[Université d’Orléans]))
    }
    v(6mm)
    if not joint{text(size:16pt,weight:"bold",[UNIVERSITÉ DE TOURS]);parbreak()}
    if has(m("doctoral_school")){text(size:11pt,weight:"bold",style:"italic",[ÉCOLE DOCTORALE #m("doctoral_school")]);parbreak()}
    if has(m("laboratory")){strong(m("laboratory"));parbreak()}
    v(5mm)
    [#text(size:if joint{14pt}else{22pt},weight:"bold",if joint{[THÈSE EN COTUTELLE INTERNATIONALE]}else{[THÈSE]}) présentée par :]
    if names.len()>0{parbreak();text(size:18pt,weight:"bold",names.join(", "))}
    if has(m("defense_date")){parbreak();[soutenue le : #m("defense_date")]}
    parbreak()
    [pour obtenir le grade de : #text(size:14pt,weight:"bold",[Docteur de l’Université de Tours])]
    if joint and has(m("partner")){parbreak();text(size:14pt,weight:"bold",[et de #m("partner")])}
    if has(m("discipline")){parbreak();[Discipline / Spécialité : #m("discipline")]}
    v(6mm)
    if has(m("title")) or has(m("subtitle")){
      block(width:85%,stroke:.5pt,inset:6pt,{
        if has(m("title")){text(size:17pt,weight:"bold",m("title"))}
        if has(m("subtitle")){parbreak();text(size:13pt,m("subtitle"))}
      })
    }
    v(5mm)
  })
  if named{
    set par(leading:2pt,spacing:3pt)
    let members(title,k)=if has(m(k)){
      strong(title)
      parbreak()
      for member in m(k).split("
").filter(x=>x!=""){
        let cells=member.split(" | ")
        grid(columns:(.36fr,.64fr),column-gutter:4mm,align:left+top,cells.first(),cells.slice(1).join(" — "))
      }
      v(2mm)
    }
    members([THÈSE dirigée par :],"advisor")
    members([PRÉSIDENT DU JURY :],"president")
    members([RAPPORTEURS :],"reporters")
    if has(m("jury")){line(length:100%,stroke:.5pt);v(2mm)}
    members([JURY :],"jury")
    if has(s("lab-logo")){v(1fr);logo-slot("lab-logo","Logo du laboratoire et partenaires")}
  }
  let summaries()=if has(s("abstract")) or has(s("abstract-en")){
    jump()
    set page(margin:(left:25mm,right:15mm,top:15mm,bottom:15mm),numbering:none)
    set text(font:("Arial",)+latin-sans,size:10pt)
    set par(leading:1.8pt,spacing:4pt,justify:true)
    if names.len()>0{align(center,text(size:14pt,weight:"bold",names.join(", ")));v(5pt)}
    if has(s("abstract")){
      align(center,text(size:14pt,weight:"bold",m("title_fr",d:m("title"))))
      block(width:100%,stroke:.5pt,inset:5pt,{
        [Résumé :]
        parbreak()
        s("abstract")
        if m("keywords_list",d:()).len()>0{parbreak();[Mots clés : #m("keywords_list",d:()).join(", ")]}
      })
    }
    if has(s("abstract-en")){
      v(7pt)
      if has(m("title_en")){align(center,text(size:14pt,weight:"bold",m("title_en")))}
      block(width:100%,stroke:.5pt,inset:5pt,{
        set text(lang:"en")
        [Summary :]
        parbreak()
        s("abstract-en")
        if m("keywords_en_list",d:()).len()>0{parbreak();[Keywords: #m("keywords_en_list",d:()).join(", ")]}
      })
    }
    if has(m("lab_address")){v(8mm);align(center,strong(m("lab_address")))}
  }
  if where-abstract=="front"{summaries()}
  set page(margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt)
  set par(leading:6pt,spacing:11pt,justify:true,first-line-indent:0pt)
  let part(t,c,listed:true)=if has(c){
    jump()
    heading(numbering:none,outlined:listed,t)
    c
  }
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:17pt,below:10pt,sticky:true)
  show heading.where(level:1):h=>{
    jump()
    block(width:100%,above:0pt,below:12pt,sticky:true,text(size:16pt,weight:"bold",h))
  }
  show heading.where(level:2):set text(size:14pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:12pt,weight:"regular",style:"italic")
  set figure(gap:7pt)
  show figure.caption:set text(size:10pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:3pt,spacing:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  if named {part([Remerciements],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{
    jump()
    heading(numbering:none,outlined:false,[Table des matières])
    set par(leading:3pt,spacing:5pt,justify:false)
    show outline.entry:e=>block(width:100%,above:if e.level==1{5pt}else{0pt},below:2pt,e)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,t) in ((image,[Liste des figures]),(table,[Liste des tableaux])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      part(t,outline(title:none,target:figure.where(kind:kind,outlined:true),indent:1em))
    }
  }
  part([Liste des abréviations],s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    jump()
    counter(heading).update(0)
    set heading(numbering:"1.1")
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      jump()
      heading(numbering:none,[Bibliographie])
      render-bib(s("bibliography"),size:11pt,leading:4pt,entry-spacing:8pt,hanging-indent:1em)
    }
    if has(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Annexe #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Annexe])
      s("appendix")
    }
  }
  if where-abstract=="end"{summaries()}
}
