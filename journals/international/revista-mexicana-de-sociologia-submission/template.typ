#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"es",region:"MX",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0.5in,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15pt,below:8.7pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show quote.where(block:true):set text(style:"normal")
  show quote.where(block:true):set par(first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:7.25pt,spacing:7.25pt,first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Cuadro])
  set figure(gap:6pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let keyword(label,value)=if value.len()>0{block(width:100%,[#strong[#label:] #value.join("; ")])}
  {
    set par(first-line-indent:0pt,justify:false)
    if has(m("title")) {block(width:100%,sticky:true,align(center,strong(m("title"))))}
    if has(m("title_en")) {block(width:100%,sticky:true,align(center,text(lang:"en",m("title_en"))))}
    if not blind and (people.len()>0 or has(m("author_details")) or has(s("originality"))) {
      let details={
        for a in people {
          strong(a.name)
          parbreak()
          for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){u.name;parbreak()}}
          if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
          if has(a.at("email",default:"")){[Correo electrónico: #a.email];parbreak()}
        }
        if has(m("author_details")){m("author_details");parbreak()}
        if has(s("originality")){s("originality")}
      }
      block(width:100%,align(center, [#people.map(a=>a.name).join(", ")#footnote(numbering:"*",details)]))
      counter(footnote).update(0)
    }
    if has(s("abstract")){field([Resumen],s("abstract"))}
    keyword([Palabras clave],m("keywords_list",default:()))
    if has(s("abstract-en")){field([Abstract],text(lang:"en",s("abstract-en")))}
    keyword([Keywords],m("keywords_en_list",default:()))
  }
  if has(s("dedication")) {
    block(width:100%)[La revista no admite dedicatorias. Elimine este apartado antes de enviar el manuscrito.]
  }
  if has(s("epigraph")) {
    block(width:100%)[La revista no admite epígrafes. Elimine este apartado antes de enviar el manuscrito.]
  }
  s("body")
  if not blind {field([Agradecimientos],s("acknowledgements"))}
  if has(s("bibliography")){
    heading(numbering:none)[Bibliografía]
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0.5in)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Anexo #numbering("A.1",..n.pos())],supplement:[Anexo])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      it
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
}
