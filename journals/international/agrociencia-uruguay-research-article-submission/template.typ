#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let spanish=not m("lang",default:"es-UY").starts-with("en")
  let people=if blind{()}else{m("authors",default:())}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let primary=rgb("#005A69")
  let secondary=rgb("#5B8B0F")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:2cm,top:1cm,bottom:1cm),footer-descent:40%,footer:context{
    align(if calc.odd(here().page()){right}else{left},counter(page).display("1"))
  })
  set text(font:("Arial Narrow",)+latin-sans,size:12pt,lang:if spanish{"es"}else{"en"},region:if spanish{"UY"}else{"US"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.8pt,spacing:7.8pt)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set block(width:100%,above:15pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold",fill:secondary)
  show heading.where(level:1):set text(size:14pt,fill:primary)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set footnote(numbering:"i")
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
  show figure: set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:4pt,justify:false)
  let section(label,body)=if has(body){
    heading(level:1,numbering:none,label)
    body
    parbreak()
  }
  let title-en=if spanish{m("title_en")}else{m("title")}
  let title-es=if spanish{m("title")}else{m("title_es")}
  let main-title=if has(title-en){title-en}else{m("title")}
  if has(main-title){
    block(width:100%,sticky:true,text(font:("Arial",)+latin-sans,15pt,weight:"bold",fill:primary,main-title))
  }
  if people.len()>0{
    block(width:100%,sticky:true,people.map(a=>[
      #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}
    ]).join([; ]))
    for (i,u) in orgs.enumerate(){
      text(size:10pt)[#super(str(i+1)) #u]
      linebreak()
    }
    for a in people{
      if has(a.at("orcid",default:"")){text(size:10pt)[#a.name · ORCID #a.orcid];linebreak()}
      if a.at("corresponding",default:false) and has(a.at("email",default:"")){
        text(size:10pt)[#if spanish{[Correspondencia]}else{[Correspondence]}: #a.name · #a.email]
        linebreak()
      }
    }
  }
  let front(label,ab,kw,kw-label,lang,title:none)={
    if has(title) and title!=main-title{block(width:100%,sticky:true,text(font:("Arial",)+latin-sans,13pt,fill:secondary,title))}
    if has(ab){
      block(width:100%,sticky:true,text(size:14pt,weight:"bold",fill:primary,label))
      text(lang:lang,ab)
      parbreak()
    }
    if has(kw){
      block(width:100%)[#text(weight:"bold",fill:primary,kw-label): #kw]
    }
  }
  front("Abstract",if spanish{s("abstract-en")}else{(s("abstract"),s("abstract-en")).filter(has).join([ ])},if spanish{m("keywords_en_list",default:()).join(", ")}else{m("keywords_list",default:()).join(", ")},"Keywords","en")
  front("Resumen",if spanish{(s("abstract"),s("abstract-es")).filter(has).join([ ])}else{s("abstract-es")},if spanish{m("keywords_list",default:()).join(", ")}else{m("keywords_es")},"Palabras clave","es",title:title-es)
  front("Resumo",s("abstract-pt"),m("keywords_pt"),"Palavras-chave","pt",title:m("title_pt"))
  s("body")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:if spanish{[Anexo]}else{[Appendix]})
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context [#if spanish{[Anexo]}else{[Appendix]} #counter(heading).display("A") #it.body]
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if not blind{section(if spanish{[Agradecimientos]}else{[Acknowledgments]},s("acknowledgements"))}
  section(if spanish{[Transparencia de datos]}else{[Data transparency]},if blind{m("data_availability_blind")}else{s("data-availability")})
  if not blind{section(if spanish{[Contribución de los autores]}else{[Author contributions]},s("author-contributions"))}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none,if spanish{[Referencias]}else{[References]})
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:7.8pt,hanging-indent:1.25cm)
  }
  if has(s("tables")){s("tables")}
  if has(s("figures")){s("figures")}
}
