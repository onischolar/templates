#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  let lang=m("lang",default:"es-CR")
  let es=lang.split("-").first()=="es"
  let tr(en,sp)=if es{sp}else{en}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:20mm,y:25mm),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:lang.split("-").first(),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:7.5mm,all:true),leading:14.3pt,spacing:12pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if mode=="main" and m("line_numbers",default:true)
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:"I.A.1.a.")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:14pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:13pt,weight:"bold")
  show heading.where(level:1):h=>context block(width:100%,[#if h.numbering!=none{counter(heading).display("I.");[ ]}#upper(h.body)])
  show heading.where(level:2):set text(size:13pt,weight:"bold")
  show heading.where(level:2):h=>context block(width:100%,inset:(left:10mm),[#if h.numbering!=none{numbering("A.",counter(heading).get().at(1,default:1));[ ]}#h.body])
  show heading.where(level:3):set text(size:11pt,weight:"bold")
  show heading.where(level:4):set text(size:11pt,weight:"bold",style:"italic")
  show heading.where(level:5):set text(size:11pt,style:"italic")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure(supplement:tr([TABLE],[CUADRO]),numbering:"I")
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show: oni-figures.with(layout:p=>{
    let cap=if has(p.title) and p.kind==table{block(width:100%,above:6pt,below:6pt,sticky:true,align(center,text(size:10pt,[#upper(p.number)#linebreak()#upper(p.title)])))}else{none}
    cap
    p.body
    if p.kind!=table and has(p.title){block(width:100%,above:6pt,align(center,text(size:9pt,[#p.number. #p.title])))}
    if has(p.translated){block(width:100%,p.translated)}
    if has(p.note){block(width:100%,align(left,p.note))}
    p.footnotes
  })
  set table(align:center+top,inset:(x:5pt,y:4pt),stroke:(_,y)=>if y==0{(top:.5pt)}else{none})
  show table:t=>align(center,block(breakable:true,stroke:(bottom:.5pt),t))
  show raw:set text(font:mono-stack,size:0.9em)
  show raw.where(block:true):set par(justify:false,leading:0.45em)
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):q=>block(inset:(x:2em),{q.body;if q.attribution!=none{align(right,[— #q.attribution])}})
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set align(left)
  let title-lines()={
    set par(first-line-indent:0pt)
    if has(m("title")){block(width:100%,sticky:true,align(center,text(size:16pt,weight:"bold",m("title"))))}
    let other=tr(m("title_es"),m("title_en"))
    if has(other) and other!=m("title"){block(width:100%,sticky:true,align(center,text(size:13pt,weight:"bold",other)))}
  }
  let people-info()={
    set par(first-line-indent:0pt,leading:7.25pt,spacing:3pt)
    set text(size:10pt,style:"italic")
    if people.len()>0{
      for a in people{
        block(width:100%,above:6pt,align(center,{
          a.name
          let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
          if units.len()>0{linebreak();units.join("; ")}
          if has(a.at("email",default:"")){linebreak();a.email}
          if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
        }))
      }
      if has(m("author_roles")){block(width:100%,align(center,m("author_roles")))}
      if has(m("correspondence")){block(width:100%,align(center,m("correspondence")))}
    }
  }
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let keywords(xs)={
    let values=xs.filter(has)
    if values.len()>0{
      let chars=values.sorted(key:x=>lower(x)).join(", ").clusters()
      upper(chars.first())+chars.slice(1).join()
    }else{""}
  }
  let front-abstract(label,value,kl,keys)={
    set par(first-line-indent:0pt,leading:7.98pt,spacing:5pt)
    block(width:100%,inset:(left:17.5mm,right:23.4mm),{
      if has(value){block(sticky:true,above:6pt,text(size:12pt,weight:"bold",label));value;parbreak()}
      if has(keys){block(width:100%)[#strong(kl) #keys]}
    })
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Appendix],[Apéndice]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Appendix],[Apéndice]) #counter(heading).display("A"). #h.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode!="declaration"{title-lines();people-info()}
  if mode=="main"{
    front-abstract(tr([Abstract:],[Resumen:]),(s("abstract"),s(if es{"abstract-es"}else{"abstract-en"})).filter(has).join([ ]),tr([Keywords:],[Palabras clave:]),keywords(m("keywords_list",default:())))
    front-abstract(tr([Resumen:],[Abstract:]),tr(s("abstract-es"),s("abstract-en")),tr([Palabras clave:],[Keywords:]),tr(keywords(m("keywords_es").split(regex("[,;] *"))),keywords(m("keywords_en_list",default:()))))
    s("body")
    s("figures")
    s("tables")
    if not blind{field(tr([Acknowledgments],[Agradecimientos]),s("acknowledgements"))}
    if has(s("bibliography")){
      heading(numbering:none,tr([References],[Referencias]))
      render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:5pt)
    }
    appendix()
    if not blind{
      if has(s("author-contributions")){block(width:100%,tr([Author contributions are included in the separate CRediT export.],[Las contribuciones de autoría se incluyen en la exportación CRediT.]))}
      if has(s("reviewer-suggestions")){block(width:100%,tr([Reviewer suggestions are included in the separate reviewer export.],[Las sugerencias de revisión se incluyen en su exportación independiente.]))}
      if has(s("originality-declaration")){block(width:100%,tr([Publication authorization is included in the separate authorization export.],[La autorización de publicación se incluye en su exportación independiente.]))}
    }
  }else if not blind{
    if mode=="credit"{field(tr([CRediT author contributions],[Roles de las personas autoras (CRediT)]),s("author-contributions"))}
    else if mode=="reviewers"{field(tr([Suggested reviewers],[Personas revisoras sugeridas]),s("reviewer-suggestions"))}
    else{
      heading(numbering:none,[Autorización de publicación y uso de documento])
      let blank(v,w:45mm)=if has(v){v}else{line(length:w,stroke:.5pt)}
      block(width:100%)[Yo #blank(m("authorization_signer")), identificación número #blank(m("authorization_id")), de profesión #blank(m("authorization_profession")), concedo el permiso requerido a la Revista INGENIERÍA, ISSN 2215-2652, para utilizar el documento que lleva por título: #m("title"), para su publicación en la Revista de Ingeniería de la Universidad de Costa Rica, en virtud de que soy autor(a) y/o represento a las y los demás autores y estoy facultado para tal fin.]
      block(width:100%)[Declaro además que tengo todos los permisos correspondientes para el uso de las imágenes, gráficos y similares de terceros que están contenidos en el documento.]
      block(width:100%)[El uso del documento quedará sujeto a los objetivos, política editorial y procesos propios de la Revista Ingeniería.]
      block(width:100%)[Estoy de acuerdo con la utilización de la licencia abierta Creative Commons Atribución-NoComercial-Compartir igual 4.0 Internacional para la publicación del documento.]
      if has(s("originality-declaration")){s("originality-declaration")}
      block(width:100%,breakable:false)[#v(15mm)#grid(columns:(1fr,1fr,1fr),gutter:8pt,align:center, [#line(length:90%,stroke:.5pt)#linebreak()Firma], [#line(length:90%,stroke:.5pt)#linebreak()Identificación], [#line(length:90%,stroke:.5pt)#linebreak()Fecha #m("authorization_date")])]

    }
  }else if mode=="declaration"{heading(numbering:none,[Autorización de publicación y uso de documento]);title-lines()}
}
