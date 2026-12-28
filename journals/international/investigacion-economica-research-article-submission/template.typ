#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let lang=m("lang",default:"es-MX").split("-").first()
  let tr(es,en)=if lang=="en"{en}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let title=m("title")
  let es-title=if lang=="es"{title}else{m("title_es")}
  let en-title=if lang=="en"{title}else{m("title_en")}
  let es-abstract=if lang=="es"{(s("abstract"),s("abstract-es")).filter(has).join([ ])}else{s("abstract-es")}
  let en-abstract=if lang=="en"{(s("abstract"),s("abstract-en")).filter(has).join([ ])}else{s("abstract-en")}
  let es-keys=if lang=="es"{m("keywords_list",default:()).join(", ")}else{m("keywords_es")}
  let en-keys=if lang=="en"{m("keywords_list",default:()).join(", ")}else{m("keywords_en_list",default:()).join(", ")}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1.27cm,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:"1.1.")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:22pt,below:15.6pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Gráfica],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table]))
  show: oni-figures.with(layout:p=>{
    if p.kind in (image,table){
      if has(p.title){
        block(width:100%,sticky:true,above:12pt,below:6pt,{
          set align(left)
          set par(first-line-indent:0pt,justify:false)
          [#strong(p.number). #p.title]
          if has(p.translated){linebreak();p.translated}
        })
      }
      p.body
      if has(p.note){
        block(width:100%,above:5pt,{set align(left);set par(first-line-indent:0pt,justify:false);p.note})
      }
      if has(p.footnotes){p.footnotes}
    }else{
      p.body
      if has(p.caption){p.caption}
      if has(p.note){p.note}
      if has(p.footnotes){p.footnotes}
    }
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let front(t,a,k,l)={
    set par(first-line-indent:0pt,justify:false)
    if has(t){block(width:100%,sticky:true,align(left,strong(upper(text(lang:l,t)))))}
    if has(a){block(width:100%,sticky:true,if l=="es"{[RESUMEN]}else{[ABSTRACT]});text(lang:l,a);parbreak()}
    if has(k){block(width:100%)[#strong(if l=="es"{[Palabras clave:]}else{[Keywords:]}) #k]}
    if has(m("jel")){block(width:100%)[#strong(if l=="es"{[Clasificación JEL:]}else{[JEL Classification:]}) #m("jel")]}
  }
  {
    set par(first-line-indent:0pt,justify:false)
    if has(title){block(width:100%,sticky:true,align(center,strong(upper(title))))}
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      for u in unit(a){block(width:100%,u)}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
    }
    if not blind and has(m("correspondence_phone")){block(width:100%)[#tr([Teléfono:],[Telephone:]) #m("correspondence_phone")]}
    if lang=="es"{
      front("",es-abstract,es-keys,"es")
      if has(en-title) or has(en-abstract) or has(en-keys){front(en-title,en-abstract,en-keys,"en")}
    }else{
      front("",en-abstract,en-keys,"en")
      if has(es-title) or has(es-abstract) or has(es-keys){front(es-title,es-abstract,es-keys,"es")}
    }
  }
  if has(s("body")) or has(s("conclusions")) or has(s("bibliography")) or has(s("appendix")) or has(s("figures")) or has(s("tables")){
    pagebreak(weak:true)
  }
  s("body")
  s("figures")
  s("tables")
  if has(s("conclusions")){heading(tr([Consideraciones finales],[Final considerations]));s("conclusions")}
  if not blind{
    if has(s("funding")){heading(numbering:none,tr([Financiamiento],[Funding]));s("funding")}
    if has(s("acknowledgements")){heading(numbering:none,tr([Agradecimientos],[Acknowledgements]));s("acknowledgements")}
  }
  if has(s("bibliography")){
    heading(numbering:none,tr([REFERENCIAS],[REFERENCES]))
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Apéndice],[Appendix]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,above:22pt,below:15.6pt,[#tr([Apéndice],[Appendix]) #counter(heading).display("A") #h.body])
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
}
