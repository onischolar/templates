#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:2.54cm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"es",region:"CL",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:0.5in,all:true),leading:1.8pt,spacing:1.8pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:12pt,below:5pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[ #strong(it.body). ]
  show heading.where(level:5):it=>[ #strong(emph(it.body)). ]
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:it=>context block(width:100%,sticky:it.position==top)[
    #strong[#it.supplement #it.counter.display(it.numbering)]
    #linebreak()
    #emph(it.body)
  ]
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let titles()={
    if has(m("title")){block(width:100%,sticky:true,align(center,strong(m("title"))))}
    if has(m("title_en")){block(width:100%,sticky:true,align(center,strong(m("title_en"))))}
  }
  let field(label,value)=if has(value){
    heading(level:1,numbering:none,label)
    value
    parbreak()
  }
  let persons()=if people.len()>0{
    set par(first-line-indent:0pt,spacing:4pt)
    for a in people{
      a.name
      parbreak()
      for u in a.at("affiliation_list",default:()){
        if has(u.at("name",default:"")){u.name;parbreak()}
      }
      if has(a.at("email",default:"")){a.email;parbreak()}
      if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
    }
  }
  let declarations()=if not blind{
    field([Contribución de los autores],s("contributions"))
    field([Conflicto de interés],s("conflict-of-interest"))
    field([Disponibilidad de datos],s("data-availability"))
    field([Consideraciones éticas],s("ethics"))
    field([Uso de inteligencia artificial],s("ai-disclosure"))
  }
  let authorfile()=if not blind{
    titles()
    persons()
    field([Currículum de autores],s("author-bio"))
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Anexo])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context align(center,[Anexo #counter(heading).display("A") #it.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode=="authors"{if blind{titles()}else{authorfile()}}
  else if mode=="declarations"{titles();if not blind{persons();declarations();field([Financiamiento],s("funding"))}}
  else{
    titles()
    persons()
    {
      set par(first-line-indent:0pt)
      field([Resumen],s("abstract"))
      if has(m("keywords_list",default:())){block(width:100%)[#emph[Palabras clave:] #m("keywords_list",default:()).join(", ")]}
      field([Abstract],if has(s("abstract-en")){text(lang:"en",s("abstract-en"))})
      if has(m("keywords_en_list",default:())){block(width:100%)[#emph[Keywords:] #m("keywords_en_list",default:()).join(", ")]}
    }
    if has(s("body")){oni-run-in-headings(s("body"))}
    s("tables")
    s("figures")
    if not blind{field([Agradecimientos],s("acknowledgements"))}
    if has(s("bibliography")){
      heading(numbering:none)[Referencias]
      render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:0.5in)
    }
    appendix()
    if not blind{
      field([Financiamiento],s("funding"))
      if mode=="complete"{
        if has(s("author-bio")){pagebreak(weak:true);field([Currículum de autores],s("author-bio"))}
        declarations()
      }else{
        if has(s("author-bio")){block(width:100%)[El currículum de los autores se incluye en la exportación «Currículum de autores».]}
        if ("contributions","conflict-of-interest","data-availability","ethics","ai-disclosure").any(k=>has(s(k))){
          block(width:100%)[Las declaraciones finales se incluyen en la exportación «Declaraciones».]
        }
      }
    }
  }
}
