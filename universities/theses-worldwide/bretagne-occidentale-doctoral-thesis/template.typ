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
  let jump()=pagebreak(weak:true)
  let schools=("all":(code:"595",school:"Arts, Lettres, Langues",fill:rgb("#ffa58b"),rule:rgb("#e85612"),dark:false),
    "dsp":(code:"599",school:"Droit et Sciences politiques",fill:rgb("#fff1aa"),rule:rgb("#cc9b00"),dark:false),
    "edge":(code:"597",school:"Sciences économiques et sciences de gestion - Bretagne",fill:rgb("#fffe65"),rule:rgb("#ffed00"),dark:false),
    "egaal":(code:"600",school:"Écologie, Géosciences, Agronomie, Alimentation",fill:rgb("#007600"),rule:rgb("#005d31"),dark:true),
    "elicce":(code:"646",school:"Éducation, Langages, Interactions, Cognition, Clinique, Expertise",fill:rgb("#ffcf72"),rule:rgb("#fcc752"),dark:false),
    "esc":(code:"645",school:"Espaces, Sociétés, Civilisations",fill:rgb("#ffa455"),rule:rgb("#f08a00"),dark:false),
    "mathstic":(code:"644",school:"Mathématiques et Sciences et Technologies de l’Information et de la Communication en Bretagne Océane",fill:rgb("#bed4e9"),rule:rgb("#8bb5dd"),dark:false),
    "s3m":(code:"638",school:"Sciences de la Matière, des Molécules et Matériaux",fill:rgb("#9f135a"),rule:rgb("#9c2a64"),dark:true),
    "sml":(code:"598",school:"Sciences de la Mer et du Littoral",fill:rgb("#005d6e"),rule:rgb("#005d66"),dark:true),
    "spi":(code:"647",school:"Sciences pour l’Ingénieur",fill:rgb("#88bfff"),rule:rgb("#3f85c1"),dark:false),
    "spi-enib":(code:"647",school:"Sciences pour l’Ingénieur",fill:rgb("#88bfff"),rule:rgb("#3f85c1"),dark:false),
    "svs":(code:"637",school:"Sciences de la Vie et de la Santé",fill:rgb("#e4ff7a"),rule:rgb("#c8d200"),dark:false),)
  let school=schools.at(m("doctoral_school",d:"all"),default:schools.at("all"))
  let logo(k,alt)={
    show image:set image(alt:alt)
    show figure.where(kind:image):set figure(numbering:none,outlined:false)
    show figure.where(kind:image):it=>it.body
    box(s(k))
  }
  set document(title:m("title",d:"Thèse de doctorat — Université de Bretagne Occidentale"),author:names)
  set text(font:("Arial",)+latin-sans,lang:"fr",region:"FR",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:4pt,justify:false)
  {
    set page(paper:"a4",margin:(left:17mm,right:17mm,top:10mm,bottom:12mm),numbering:none,background:none)
    if has(s("cover-logo")){logo("cover-logo","Logos officiels du Collège doctoral et de Université de Bretagne Occidentale")}
    else{
      grid(columns:(1fr,1fr),align:(left+top,right+top),gutter:8mm,
        text(size:10pt,weight:"bold",[COLLÈGE DOCTORAL BRETAGNE #linebreak()#school.school]),
        text(size:12pt,weight:"bold",[Université de Bretagne Occidentale]))
    }
    v(29mm)
    text(size:21pt,weight:"regular",[THÈSE DE DOCTORAT])
    v(5mm)
    block(width:100%,height:15mm,below:0pt,{
      place(top+left,dx:-17mm,polygon((0mm,0mm),(210mm,14mm),(210mm,15mm),(0mm,15mm),fill:school.fill,stroke:none))
    })
    block(above:0pt,width:100%,fill:school.fill,outset:(left:17mm,right:17mm),inset:(top:8mm,bottom:12mm),{
      set text(fill:if school.dark{white}else{black},size:11pt)
      text(size:13pt,if m("doctoral_school")=="spi-enib"{[DE L’ÉCOLE NATIONALE D’INGÉNIEURS DE BREST #linebreak() DÉLIVRÉE CONJOINTEMENT AVEC L’UNIVERSITÉ DE BRETAGNE OCCIDENTALE]}else{[DE L’UNIVERSITÉ DE BRETAGNE OCCIDENTALE]})
      if has(m("partner")){parbreak();[et de #m("partner")]}
      parbreak()
      [ÉCOLE DOCTORALE N° #school.code]
      parbreak()
      emph(school.school)
      if has(m("discipline")){parbreak();[Spécialité : #m("discipline")]}
      v(8pt)
      if names.len()>0{[Par];parbreak();text(size:17pt,weight:"bold",names.join(", "));parbreak()}
      if has(m("title")){text(size:16pt,weight:"bold",m("title"));parbreak()}
      if has(m("subtitle")){text(size:11pt,m("subtitle"));parbreak()}
      if has(m("volume")){parbreak();m("volume")}
      if has(m("thesis_no")){parbreak();[N° de thèse : #m("thesis_no")]}
      v(7pt)
      if has(m("defense_place")) or has(m("defense_date")){
        text(size:10pt,weight:"bold",[Thèse présentée et soutenue#if has(m("defense_place")){[ à #m("defense_place")]}#if has(m("defense_date")){[, #m("defense_date")]}])
        parbreak()
      }
      if has(m("laboratory")){text(size:10pt,weight:"bold",[Unité de recherche : #m("laboratory")])}
    })
    v(5mm)
    if named{
      set text(fill:black,size:9.3pt)
      set par(leading:2pt,spacing:2pt)
      let rows(title,key,columns)=if has(m(key)){
        strong(title)
        parbreak()
        for line in m(key).split("\n").filter(x=>x!=""){
          let xs=line.split(" | ")
          if columns==3{
            grid(columns:(.23fr,.25fr,.52fr),gutter:3mm,align:left+top,xs.at(0,default:""),xs.at(1,default:""),xs.slice(calc.min(xs.len(),2)).join(" | "))
          }else{
            grid(columns:(.32fr,.68fr),gutter:3mm,align:left+top,xs.at(0,default:""),xs.slice(calc.min(xs.len(),1)).join(" | "))
          }
        }
        v(6pt)
      }
      rows([Rapporteurs avant soutenance :],"reporters",2)
      rows([Composition du jury :],"jury",3)
      rows([Direction de thèse :],"advisor",2)
      rows([Invité(s) :],"guest",2)
    }
  }
  let summaries()=if has(s("abstract")) or has(s("abstract-en")){
    jump()
    set page(margin:(left:25mm,right:20mm,top:10mm,bottom:20mm),numbering:none,background:none)
    set text(font:("Arial",)+latin-sans,size:11pt,fill:black,lang:"fr")
    set par(leading:2pt,spacing:4pt,justify:true)
    if has(s("summary-logo")){logo("summary-logo","Logos officiels du Collège doctoral et de Université de Bretagne Occidentale")}
    else if has(s("cover-logo")){logo("cover-logo","Logos officiels du Collège doctoral et de Université de Bretagne Occidentale")}
    else{grid(columns:(1fr,1fr),align:(left+top,right+top),gutter:8mm,text(size:10pt,weight:"bold",[COLLÈGE DOCTORAL BRETAGNE]),text(size:12pt,weight:"bold",[Université de Bretagne Occidentale]))}
    v(12mm)
    let two-columns(content)=context{
      let total-height=measure(content,width:79mm).height
      if total-height<=200mm{
        block(width:100%,height:total-height/2+13pt,breakable:false,columns(2,gutter:7mm,content))
      }else{
        columns(2,gutter:7mm,content)
      }
    }
    if has(s("abstract")){
      line(length:80%,stroke:3pt+school.rule)
      v(6mm)
      [*Titre :* #m("title_fr",d:m("title"))]
      parbreak()
      if m("keywords_list",d:()).len()>0{[*Mots clés :* #m("keywords_list",d:()).join(", ")];parbreak()}
      two-columns([*Résumé :* #s("abstract")])
    }
    if has(s("abstract-en")){
      v(12mm)
      line(length:80%,stroke:3pt+school.rule)
      v(6mm)
      set text(lang:"en",region:"GB")
      if has(m("title_en")){[*Title :* #m("title_en")];parbreak()}
      if m("keywords_en_list",d:()).len()>0{[*Keywords :* #m("keywords_en_list",d:()).join(", ")];parbreak()}
      two-columns([*Abstract :* #s("abstract-en")])
    }
    if has(m("lab_address")){v(8mm);m("lab_address")}
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom,background:none)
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
  part([Résumé substantiel en français],s("extended-abstract"))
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
  summaries()
}
