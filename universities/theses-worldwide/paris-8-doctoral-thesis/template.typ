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
  let contents=m("contents",d:"front")
  let parts=m("structure",d:"chapters")=="parts"
  let ed=m("doctoral_school",d:"401")
  let schools=("224":"Cognition, Langage, Interaction","159":"Esthétique, Sciences et Technologies des Arts","31":"Pratiques et Théories du Sens","401":"Sciences Sociales")
  let headfont=("Verdana",)+latin-sans
  let logo(k,alt)={
    show image:set image(alt:alt)
    show figure.where(kind:image):set figure(numbering:none,outlined:false)
    show figure.where(kind:image):it=>it.body
    box(s(k))
  }
  set document(title:m("title",d:"Thèse de doctorat — Université Paris 8"),author:names)
  {
    set page(paper:"a4",margin:(left:22mm,right:20mm,top:17.5mm,bottom:10mm),numbering:none)
    set text(font:latin-sans,size:14pt,lang:"fr",region:"FR",top-edge:1em,bottom-edge:0pt)
    set par(leading:3pt,spacing:5pt,justify:false)
    grid(columns:(1fr,1fr),gutter:10mm,align:(left+top,right+top),
      if has(s("cover-logo")){logo("cover-logo","Université Paris 8 Vincennes – Saint-Denis")}else{text(size:17pt,weight:"bold",[Université Paris 8 Vincennes – Saint-Denis])},
      if has(s("partner-logo")){logo("partner-logo","Établissement partenaire ou laboratoire")}else{m("partner")})
    v(3mm)
    line(length:43%,stroke:1pt+rgb("#ae244d"))
    text(size:18pt,weight:"bold",[Thèse de doctorat #if has(m("discipline")){[en #m("discipline")]} #if has(m("partner")){[dans le cadre d’une cotutelle]}])
    v(10mm)
    align(center,{
      if has(m("title")){text(size:24pt,weight:"bold",m("title"));parbreak()}
      if has(m("subtitle")){text(size:18pt,weight:"bold",m("subtitle"));parbreak()}
      v(7pt)
      if names.len()>0{text(size:20pt,weight:"bold",names.join(", "));parbreak()}
      v(9pt)
      if has(m("defense_date")){[Soutenue #if has(m("partner")){[en cotutelle]} le #m("defense_date")];parbreak()}
      if has(m("advisor")){v(5pt);[sous la direction de #m("advisor")];parbreak()}
      if has(m("co_advisor")){[et de #m("co_advisor")]}
    })
    v(13mm)
    set text(size:11pt)
    let lab(title,k)=if has(m(k)){strong(title);parbreak();m(k);v(5pt)}
    grid(columns:(.43fr,1pt,.57fr),column-gutter:4mm,align:(left+top,center,left+top),
      {lab([Discipline],"discipline");strong([École doctorale]);parbreak();[N° #ed — #schools.at(ed,default:schools.at("401"))];v(5pt);lab([Laboratoire/Partenaires de recherche],"laboratory")},
      line(angle:90deg,length:63mm,stroke:1pt+rgb("#ae244d")),
      if has(m("jury")){strong([Composition du jury]);parbreak();for person in m("jury").split("\n").filter(x=>x!=""){
        let fields=person.split(" | ")
        grid(columns:(.53fr,.47fr),gutter:3mm,align:left+top,
          {fields.at(0,default:"");parbreak();fields.at(1,default:"")},
          fields.at(2,default:""))
        v(3pt)
      }})
    if has(s("footer-logos")){v(8mm);align(center,logo("footer-logos","Logos des organismes partenaires de la recherche"))}
  }
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:17.5mm,bottom:20mm),numbering:"1",number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"fr",region:"FR",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:6pt,spacing:9pt,justify:true,first-line-indent:0pt)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(sticky:true,above:19pt,below:13pt)
  show heading.where(level:1):h=>{
    jump()
    block(width:100%,above:0pt,below:16pt,sticky:true,align(center,text(font:headfont,size:20pt,weight:"bold",h)))
  }
  show heading.where(level:2):set text(font:headfont,size:18pt,weight:"bold")
  show heading.where(level:3):set text(font:headfont,size:14pt,weight:"bold")
  show heading.where(level:4):set text(font:headfont,size:14pt,weight:"regular")
  show heading.where(level:5):set text(font:("Courier New",)+mono-stack,size:14pt,weight:"regular")
  show heading.where(level:6):set text(font:headfont,size:12pt,weight:"regular",style:"italic")
  set figure(gap:7pt)
  show figure.caption:set text(size:11pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:3pt,spacing:5pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  let section(t,c,listed:true)=if has(c){jump();heading(numbering:none,outlined:listed,t);c}
  if has(s("abstract")){
    jump()
    set par(leading:3pt,spacing:7pt)
    if has(m("title_fr",d:m("title"))){strong([Titre :]);parbreak();m("title_fr",d:m("title"))}
    v(12pt)
    strong([Résumé :])
    parbreak()
    s("abstract")
    if m("keywords_list",d:()).len()>0{parbreak();v(10pt);[*Mots clés :* #m("keywords_list",d:()).join(", ")]}
  }
  if has(s("abstract-en")){
    jump()
    set text(lang:"en",region:"GB")
    set par(leading:3pt,spacing:7pt)
    if has(m("title_en")){strong([Title:]);parbreak();m("title_en")}
    v(12pt)
    strong([Abstract:])
    parbreak()
    s("abstract-en")
    if m("keywords_en_list",d:()).len()>0{parbreak();v(10pt);[*Keywords:* #m("keywords_en_list",d:()).join(", ")]}
  }
  section([Résumé substantiel en français],s("extended-abstract"))
  if named{section([Remerciements],s("acknowledgements"),listed:false)}
  let toc(t)=context if query(heading.where(outlined:true)).len()>0{
    jump()
    heading(numbering:none,outlined:false,t)
    set par(leading:3pt,spacing:4pt,justify:false)
    show outline.entry:e=>block(width:100%,above:if e.level==1{5pt}else{0pt},below:2pt,e)
    outline(title:none,target:heading.where(outlined:true),indent:1em)
  }
  if contents in ("front","both"){toc([Sommaire])}
  context for (kind,t) in ((image,[Liste des figures]),(table,[Liste des tableaux])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){section(t,outline(title:none,target:figure.where(kind:kind,outlined:true),indent:1em))}
  }
  section([Liste des principales abréviations],s("abbreviations"))
  section([Introduction],s("introduction"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    jump()
    counter(heading).update(0)
    [#metadata("Paris 8 body") <p8-body-start>]
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if parts{
        if ns.len()==1{[Partie #numbering("I",ns.first()) :]}else{
          let chapter=query(heading.where(level:2).after(locate(<p8-body-start>)).before(here(),inclusive:true)).len()
          if ns.len()==2{[Chapitre #chapter :]}else{numbering("1.1",chapter,..ns.slice(2))}
        }
      }else{
        if ns.len()==1{[Chapitre #ns.first() :]}else{numbering("1.1",..ns)}
      }
    })
    if has(s("body")){s("body")}
    section([Conclusion],s("conclusion"))
    if has(s("bibliography")){
      jump()
      heading(numbering:none,[Bibliographie])
      render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:9pt,hanging-indent:1em)
    }
    if has(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Annexe #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Annexe])
      s("appendix")
    }
  }
  if contents in ("end","both"){toc([Table des matières])}
}
