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
  let logo(k,alt)={
    show image:set image(alt:alt)
    show figure.where(kind:image):set figure(numbering:none,outlined:false)
    show figure.where(kind:image):it=>it.body
    box(s(k))
  }
  let preview=m("export_mode",d:"preview")=="preview"
  let has-manuscript=has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("abstract")) or has(s("abstract-en")) or has(s("extended-abstract")) or has(s("acknowledgements")) or has(s("abbreviations"))
  set document(title:m("title",d:"Thèse de doctorat — Université de Rouen Normandie"),author:names)
  if preview or not has-manuscript{
    set page(paper:"a4",margin:15mm,numbering:none)
    set text(font:latin-sans,lang:"fr",region:"FR",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
    set par(leading:3pt,spacing:4pt,justify:false)
    align(center,{
      v(6mm)
      if has(s("cover-logo")){logo("cover-logo","Normandie Université")}
      else{text(size:20pt,weight:"bold",fill:rgb("#6a2879"),[Normandie Université])}
      v(10mm)
      block(width:100%,fill:rgb("#652477"),inset:3pt,text(size:13pt,fill:white,weight:"bold",[THÈSE]))
      strong([Pour obtenir le diplôme de doctorat])
      if has(m("discipline")){parbreak();strong([Spécialité #upper(m("discipline"))])}
      parbreak()
      strong([Préparée au sein de l’Université de Rouen Normandie])
      if has(m("partner")){parbreak();[en cotutelle avec #m("partner")]}
      if has(m("doctoral_school")){parbreak();m("doctoral_school")}
      v(4mm)
      if has(m("title")){
        block(width:100%,fill:rgb("#c9c9c9"),inset:7pt,{
          text(size:15pt,weight:"bold",m("title"))
          if has(m("subtitle")){parbreak();m("subtitle")}
        })
      }
      if names.len()>0{[Présentée et soutenue par];parbreak();text(size:14pt,weight:"bold",names.join(", "))}
      v(3mm)
      if has(m("defense_date")) or has(m("jury")){
        block(width:100%,fill:rgb("#f8a34d"),inset:4pt,
          text(size:11pt,weight:"bold",[Thèse soutenue publiquement #if has(m("defense_date")){[le #m("defense_date")]} devant le jury composé de]))
      }
    })
    if named and has(m("jury")){
      set text(size:10pt)
      set par(leading:2pt,spacing:2pt)
      for member in m("jury").split("\n").filter(x=>x!=""){
        let fields=member.split(" | ")
        grid(columns:(.3fr,.47fr,.23fr),gutter:3mm,align:left+top,
          fields.at(0,default:""),fields.at(1,default:""),fields.at(2,default:""))
        line(length:100%,stroke:.4pt+rgb("#f8a34d"))
      }
    }
    if has(m("advisor")) or has(m("laboratory")){
      v(4mm)
      text(size:11pt,weight:"bold",[Thèse dirigée par #m("advisor") #if has(m("laboratory")){[, #m("laboratory")]}])
    }
    v(1fr)
    if has(s("footer-logos")){align(center,logo("footer-logos","Logos de Université de Rouen Normandie, de l’école doctorale et des partenaires"))}
    else{align(center,text(size:13pt,weight:"bold",[Université de Rouen Normandie]))}
    v(4mm)
  }
  let summaries()=if has(s("abstract")) or has(s("abstract-en")){
    jump()
    set page(paper:"a4",margin:25mm,numbering:none)
    set text(font:latin-serif,lang:"fr",region:"FR",size:11pt,top-edge:1em,bottom-edge:0pt)
    set par(leading:3pt,spacing:5pt,justify:true)
    if has(s("abstract")){
      align(center,text(size:14pt,weight:"bold",m("title_fr",d:m("title"))))
      v(8pt)
      strong([Résumé])
      parbreak()
      s("abstract")
      if m("keywords_list",d:()).len()>0{parbreak();[*Mots clés :* #m("keywords_list",d:()).join(", ")]}
    }
    if has(s("abstract-en")){
      v(18pt)
      set text(lang:"en",region:"GB")
      if has(m("title_en")){align(center,text(size:14pt,weight:"bold",m("title_en")))}
      v(8pt)
      strong([Abstract])
      parbreak()
      s("abstract-en")
      if m("keywords_en_list",d:()).len()>0{parbreak();[*Keywords:* #m("keywords_en_list",d:()).join(", ")]}
    }
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom,background:none)
  counter(page).update(1)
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
