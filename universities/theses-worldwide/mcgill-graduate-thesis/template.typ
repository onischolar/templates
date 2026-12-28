#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let doctoral=m("degree",d:"doctoral")=="doctoral"
  let fr=m("lang_code",d:"en")=="fr"
  let degree=if has(m("degree_title")){m("degree_title")}else if doctoral{if fr{[Doctorat]}else{[Doctor of Philosophy]}}else{if fr{[Maîtrise]}else{[Master’s degree]}}
  let lineheight=if m("spacing",d:"2")=="1.5"{20.7pt}else{27.6pt}
  let lead=lineheight - 12pt
  let family=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let manuscript=m("thesis_kind",d:"traditional")=="publication"
  let bilingual(en,frtext)=if fr{frtext}else{en}
  set document(title:m("title"),author:names)
  set text(font:family,size:12pt,lang:if fr{"fr"}else{"en"},region:"CA",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:right+bottom)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set par(leading:6pt,spacing:6pt)
    if m("logo",d:"no")=="yes" and has(s("cover-logo")){
      show image:set image(alt:"McGill University logo supplied with permission")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    v(.5fr)
    if has(m("title")){block(width:100%,m("title"))}
    v(1.2fr)
    if names.len()>0{names.join(", ");parbreak()}
    if has(m("school")){m("school");parbreak()}
    bilingual([McGill University, Montreal],[Université McGill, Montréal])
    v(.55fr)
    if has(m("submission_date")){m("submission_date")}
    if has(m("first_published")){parbreak();bilingual([First Published:],[Première publication :]) + [ #m("first_published")]}
    v(.6fr)
    if fr{[Un mémoire ou une thèse soumis à l’Université McGill en accomplissement partiel des exigences du grade de #degree]}
    else{[A thesis submitted to McGill University in partial fulfillment of the requirements of the degree of #degree]}
    v(.4fr)
    if named and names.len()>0{
      if has(m("copyright_year")){[© #names.join(", ") #m("copyright_year")]}
      else{[© #names.join(", ")]}
    }
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:12pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title(bilingual([Table of Contents],[Table des matières]),listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  if has(s("abstract")){fresh();front-title([Abstract]);text(lang:"en",region:"CA",s("abstract"))}
  if has(s("abstract-fr")){fresh();front-title([Résumé]);text(lang:"fr",region:"CA",s("abstract-fr"))}
  front(bilingual([Abstract in the Thesis Language],[Résumé dans la langue de la thèse]),s("abstract-other"))
  if named{
    front(bilingual([Acknowledgements],[Remerciements]),s("acknowledgements"))
    if doctoral{front(bilingual([Contributions to Original Knowledge],[Contributions originales aux connaissances]),s("original-contribution"))}
    front(bilingual([Contribution of Author(s)],[Contribution des auteurs]),s("author-contributions"))
  }
  context for (kind,label) in ((image,bilingual([List of Figures],[Liste des figures])),(table,bilingual([List of Tables],[Liste des tableaux]))){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front(bilingual([List of Abbreviations],[Liste des abréviations]),s("abbreviations"))
  if named{front(bilingual([Generative AI statement],[Déclaration sur l’IA générative]),s("ai-disclosure"))}
  fresh()
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"1.1")
    set par(spacing: lead + 8pt)
    show heading:set block(sticky:true,above: lead + (8pt),below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:12pt,weight:"bold",it)))
    }
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      let title=if manuscript{bilingual([Reference List (excluding the manuscripts)],[Références (hors articles)])}else{bilingual([Reference List],[Références])}
      heading(numbering:none,title)
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{bilingual("Appendix ","Annexe ")+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:bilingual([Appendix],[Annexe]))
      s("appendix")
    }
  }
}
