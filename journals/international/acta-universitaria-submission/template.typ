#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"complete")
  let es=m("lang",default:"es").split("-").first()=="es"
  let tr(en,sp)=if es{sp}else{en}
  set document(title:m("title"),author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:tr("en","es"),top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:10mm,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if mode in ("complete","main") and m("line_numbers",default:true)
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:1):set block(width:100%,above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):h=>strong[#h.body. ]
  show heading.where(level:5):h=>strong(emph[#h.body. ])
  show quote.where(block:true): q=>block(inset:(left:10mm),text(size:11pt,q.body))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show table.cell:set par(first-line-indent:0pt,leading:8pt,spacing:4pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,spacing:4pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let titles()={
    set par(first-line-indent:0pt)
    if has(m("title")){block(width:100%,sticky:true,align(center,strong(m("title"))))}
    let other=tr(m("title_es"),m("title_en"))
    if has(other) and other!=m("title"){block(width:100%,sticky:true,align(center,strong(other)))}
  }
  let people-info()=if people.len()>0{
    set par(first-line-indent:0pt)
    let af(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    let units=people.map(af).flatten().dedup()
    let marks(a)=af(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
    block(width:100%,{
      for (i,a) in people.enumerate(){
        if i>0{[, ]}
        if m("correspondence").contains(a.name){[\*]}
        a.name
        if has(marks(a)){super(marks(a))}
      }
    })
    for (i,u) in units.enumerate(){block(width:100%)[#super(str(i+1)) #u]}
    for a in people{
      if has(a.at("email",default:"")){block(width:100%)[#a.name: #a.email]}
      if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
    }
    if has(m("author_addresses")){block(width:100%,m("author_addresses"))}
    if has(m("correspondence")){block(width:100%)[#tr([\*Corresponding author:],[\*Autor de correspondencia:]) #m("correspondence")]}
  }
  let field(label,value)=if has(value){
    block(width:100%,sticky:true,strong(label))
    value
    parbreak()
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    field(tr([Abstract:],[Resumen:]),(s("abstract"),tr(s("abstract-en"),s("abstract-es"))).filter(has).dedup().join([ ]))
    if m("keywords_list",default:()).len()>0{block(width:100%)[#strong(tr([Keywords:],[Palabras clave:])) #m("keywords_list").join(", ")]}
    field(tr([Resumen:],[Abstract:]),tr(s("abstract-es"),s("abstract-en")))
    let ks=tr(m("keywords_es"),m("keywords_en_list",default:()).join(", "))
    if has(ks){block(width:100%)[#strong(tr([Palabras clave:],[Keywords:])) #ks]}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Appendix],[Apéndice]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,align(center,[#tr([Appendix],[Apéndice]) #counter(heading).display("A"). #h.body]))
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let capture(content)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<acta-art>])
      block(width:100%,align(center,tr([Insert #f.supplement #n here],[Insertar #f.supplement #n aquí])))
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<acta-art>#block(width:100%,align(center,tr([Insert table here; printed at the end.],[Insertar tabla aquí; se imprime al final.])))])
    content
  }
  let replay(kind)=context {
    for item in query(<acta-art>).map(x=>x.value).filter(x=>x.kind==kind){
      pagebreak(weak:true)
      let cap=if has(item.num) or has(item.title){block(width:100%,sticky:kind==table,above:6pt,below:6pt,align(center,[#strong(item.num): #item.title]))}else{none}
      if kind==table{cap;item.body}else{align(center,item.body);cap}
      if has(item.translated){block(width:100%,align(center,item.translated))}
      if has(item.note){block(width:100%,align(center,item.note))}
      if has(item.footnotes){item.footnotes}
    }
  }
  if mode=="rights"{
    titles()
    heading(tr([Rights authorization],[Carta de cesión no exclusiva de derechos]))
    if not blind{
      if has(s("rights-declaration")){s("rights-declaration")}
      for a in people{block(width:100%,breakable:false,[#v(15mm)#line(length:70%,stroke:.5pt)#linebreak()#a.name])}
    }
  }else if mode=="title-page"{titles();people-info()}
  else{
    if mode=="complete"{titles();people-info();pagebreak(weak:true)}
    titles()
    if mode=="main"{people-info()}
    abstracts()
    capture({oni-run-in-headings(s("body"));s("figures");s("tables")})
    if not blind{field(tr([Acknowledgments],[Agradecimientos]),s("acknowledgements"))}
    field(tr([Conflicts of interest],[Conflictos de interés]),s("conflict-of-interest"))
    if has(s("bibliography")){
      block(width:100%,sticky:true,strong(tr([References],[Referencias])))
      {
        show link:l=>{linebreak();l}
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
      }
    }
    capture(appendix())
    if not blind and has(s("rights-declaration")){block(width:100%,tr([The rights authorization is available in its separate export.],[La carta de cesión de derechos se incluye en su exportación independiente.]))}
    replay(table)
    replay(image)
  }
}
