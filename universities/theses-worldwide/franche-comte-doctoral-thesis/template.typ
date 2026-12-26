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
  let logo(k,alt,fallback)=if has(s(k)){
    show image:set image(alt:alt)
    show figure.where(kind:image):set figure(numbering:none,outlined:false)
    show figure.where(kind:image):it=>it.body
    box(s(k))
  }else{fallback}
  set document(title:m("title",d:"Thèse de doctorat — Université Marie et Louis Pasteur"),author:names)
  {
    set page(paper:"a4",margin:12.7mm,numbering:none)
    set text(font:latin-sans,size:12pt,lang:"fr",region:"FR",fill:black,top-edge:1em,bottom-edge:0pt)
    set par(leading:2pt,spacing:6pt,justify:false)
    grid(columns:(1fr,1fr,.6fr),gutter:5mm,align:(center+top,center+top,right+top),
      logo("cover-logo","Université Marie et Louis Pasteur",text(size:15pt,weight:"bold",[Université Marie et Louis Pasteur])),
      logo("laboratory-logo","Logo du laboratoire",text(size:9pt,m("laboratory"))),
      logo("school-logo","Logo de l’école doctorale",text(size:9pt,m("doctoral_school"))))
    if has(m("partner")){v(4mm);align(right,logo("partner-logo","Logo de l’établissement de cotutelle",text(size:9pt,m("partner"))))}
    v(49mm)
    align(center,{
      strong([THÈSE DE DOCTORAT DE L’UNIVERSITÉ MARIE ET LOUIS PASTEUR#if has(m("partner")){[ et de #m("partner")]}])
      v(8mm)
      if has(m("school_number")){[École doctorale n°#m("school_number")];parbreak()}
      if has(m("doctoral_school")){m("doctoral_school");parbreak()}
      v(7mm)
      if has(m("discipline")){[Doctorat de #m("discipline")]}
      v(7mm)
      if names.len()>0{[Par];parbreak();names.join(", ")}
      v(7mm)
      if has(m("title")){m("title")}
      if has(m("subtitle")){parbreak();m("subtitle")}
      if has(m("volume")){parbreak();m("volume")}
    })
    v(6mm)
    if has(m("defense_place")) or has(m("defense_date")){[Thèse soutenue#if has(m("defense_place")){[ à #m("defense_place")]}#if has(m("defense_date")){[, #m("defense_date")]}]}
    if named and has(m("jury")){
      v(9mm)
      [Composition du Jury :]
      parbreak()
      set par(leading:2pt,spacing:2pt)
      for person in m("jury").split("\n").filter(x=>x!=""){
        let cells=person.split(" | ")
        grid(columns:(.31fr,.43fr,.26fr),gutter:4mm,align:left+top,cells.at(0,default:""),cells.at(1,default:""),cells.at(2,default:""))
        v(2pt)
      }
    }
  }
  let summaries()=if has(s("abstract")) or has(s("abstract-en")){
    jump()
    set page(paper:"a4",margin:(left:23.5mm,right:23.5mm,top:25mm,bottom:20mm),numbering:none)
    set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"fr",region:"FR",fill:black,top-edge:1em,bottom-edge:0pt)
    set par(leading:1.65pt,spacing:5pt,justify:true)
    let twocol(content)=context{
      let full-height=measure(content,width:76mm).height
      if full-height<=205mm{
        block(width:100%,height:full-height/2+13pt,breakable:false,columns(2,gutter:6mm,content))
      }else{columns(2,gutter:6mm,content)}
    }
    if has(s("abstract")){
      block(width:100%,stroke:.5pt+rgb("#ad5c87"),inset:3mm,{
        [*Titre :* #m("title_fr",d:m("title"))]
        parbreak()
        if m("keywords_list",d:()).len()>0{[*Mots clés :* #m("keywords_list",d:()).join(", ")];parbreak()}
        twocol([*Résumé :* #s("abstract")])
      })
    }
    if has(s("abstract-en")){
      v(7mm)
      set text(lang:"en",region:"GB")
      block(width:100%,stroke:.5pt+rgb("#ad5c87"),inset:3mm,{
        if has(m("title_en")){[*Title:* #m("title_en")];parbreak()}
        if m("keywords_en_list",d:()).len()>0{[*Keywords:* #m("keywords_en_list",d:()).join(", ")];parbreak()}
        twocol([*Abstract:* #s("abstract-en")])
      })
    }
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom,background:none)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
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
