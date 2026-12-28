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
  let plum=rgb(99,0,60)
  let next()=pagebreak(weak:true)
  let cover-field(x,z:11pt,w:"regular",color:black)=block(width:100%,{
    set text(size:z,weight:w,fill:color)
    set par(leading:3pt,spacing:0pt,first-line-indent:0pt,justify:false)
    align(right,x)
  })
  let stripe()={
    place(top+left,rect(width:34mm,height:297mm,fill:plum,stroke:none))
    place(bottom+left,dx:10mm,dy:-16mm,
      rotate(-90deg,reflow:true,text(font:("Open Sans",)+latin-sans,size:16pt,fill:white,[THÈSE DE DOCTORAT])))
    if named and g("nnt")!=""{
      place(bottom+left,dx:24mm,dy:-16mm,
        rotate(-90deg,reflow:true,text(font:("Open Sans",)+latin-sans,size:9pt,fill:white,[NNT : #g("nnt")])))
    }
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:15mm,bottom:15mm,left:48mm,right:12mm),
    numbering:none,header:none,footer:none,background:stripe())
  set text(font:("Open Sans",)+latin-sans,lang:"fr",region:"FR",size:11pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:true)
  align(left,text(size:20pt,weight:"bold",fill:plum,[Université Paris-Saclay]))
  v(24mm)
  cover-field(meta.title,z:20pt,color:plum)
  if g("title_en")!=""{v(3mm);cover-field(emph(g("title_en")),z:12pt)}
  v(14mm)
  cover-field([Thèse de doctorat de l’Université Paris-Saclay#if g("partner")!=""{[ et de #g("partner")]}],z:12pt,w:"bold")
  v(6mm)
  if g("doctoral_school")!=""{cover-field([École doctorale #g("doctoral_school")])}
  if g("discipline")!=""{cover-field([Spécialité de doctorat : #g("discipline")])}
  if g("graduate_school")!=""{
    cover-field([Graduate School : #g("graduate_school")#if g("referrer")!=""{[. Référent : #g("referrer")]}])
  }
  v(5mm)
  if g("laboratory")!="" or (named and g("advisor")!=""){
    let details=()
    if g("laboratory")!=""{details.push([Thèse préparée dans la (ou les) unité(s) de recherche #strong(g("laboratory"))])}
    if named and g("advisor")!=""{details.push([sous la direction de #strong(g("advisor"))])}
    if named and g("coadvisor")!=""{details.push([la co-direction de #strong(g("coadvisor"))])}
    if named and g("supervision_notes")!=""{details.push(g("supervision_notes"))}
    cover-field(details.join([, ]),z:10pt)
  }
  v(10mm)
  if g("defense_date")!=""{cover-field([Thèse soutenue à Paris-Saclay, le #g("defense_date")#if author!=""{[, par]}],z:10pt,w:"bold")}
  if author!=""{v(5mm);cover-field(author,z:17pt,w:"bold",color:plum)}
  if named and g("jury")!=""{
    v(1fr)
    block(width:100%,{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      par(text(size:12pt,fill:plum,weight:"bold",[Composition du jury]))
      par(text(fill:plum,[Membres du jury avec voix délibérative]))
      v(3pt)
      let rows=g("jury").split("\n").filter(x=>x!="").map(x=>x.split("|"))
      grid(columns:(1fr,1fr),column-gutter:5mm,row-gutter:4pt,align:left+top,
        ..rows.map(row=>(
          {
            strong(row.at(0,default:""))
            if row.len()>1{linebreak();row.at(1)}
          },
          row.at(2,default:"")
        )).flatten()
      )
    })
  }
  next()
  set page(margin:20mm,background:none,numbering:none,footer:none)
  if "abstract" in slots or "abstract-en" in slots{
    set text(size:11pt)
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:true)
    align(left,text(fill:plum,size:16pt,weight:"bold",[Université Paris-Saclay]))
    if g("doctoral_school")!=""{align(left,text(fill:plum,g("doctoral_school")))}
    v(10mm)
    let abstract-card(title-label,title,keyword-label,keywords,abstract-label,content)=block(width:100%,stroke:.5pt+plum,inset:4mm,{
      par([#strong(title-label) #title])
      if keywords not in (none,"",[]){par([#strong(keyword-label) #keywords])}
      v(4pt)
      columns(2,gutter:5mm,[#strong(abstract-label) #content])
    })
    if "abstract" in slots{
      abstract-card([Titre :],meta.title,[Mots clés :],meta.keywords,[Résumé :],s("abstract"))
    }
    if "abstract-en" in slots{
      v(12mm)
      set text(lang:"en",region:"GB")
      abstract-card([Title :],g("title_en"),[Keywords :],g("keywords_en"),[Abstract :],s("abstract-en"))
    }
    next()
  }
  set page(margin:(top:30mm,bottom:30mm,x:25mm),numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:7mm)
  set text(font:("Open Sans",)+latin-sans,size:11pt)
  set par(leading:3.5pt,spacing:3.5pt,first-line-indent:(amount:1em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:17pt,weight:"regular",fill:plum)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:10pt,sticky:true)
  show heading.where(level:2):set text(size:13pt,weight:"bold",fill:black)
  show heading.where(level:3):set text(size:11pt,weight:"bold",fill:black)
  show heading.where(level:4):set text(size:11pt,weight:"regular",fill:black)
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt,weight:"regular",fill:black)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top,separator:[ : ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ : ])
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:10pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  let part(t,x,listed:true)={
    next()
    heading(numbering:none,outlined:listed,t)
    x
  }
  if named and "institutional" in slots{part([Informations institutionnelles],s("institutional"),listed:false)}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"),listed:false)}
  context if query(heading.where(outlined:true)).len()>0{
    next()
    heading(numbering:none,outlined:false,[Table des matières])
    outline(title:none,indent:1em)
  }
  next()
  {
    show heading.where(level:1):it=>{
      next()
      block(width:100%,above:10pt,below:10pt,sticky:true,{
        if it.numbering!=none{context [#numbering("1",counter(heading).at(it.location()).first()) - #upper(it.body)]}else{it}
      })
    }
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]){part([Bibliographie],render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{
    part([Annexes],{
      set heading(numbering:"A.1", supplement: [Annexe])
      counter(heading).update(0)
      s("appendix")
    })
  }
}
