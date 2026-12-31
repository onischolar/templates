#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let mode=m("document_mode",default:"main")
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let es=m("lang",default:"es").split("-").first()=="es"
  let tr(en,sp)=if es{sp}else{en}
  set document(title:m("title"),author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:tr("en","es"),top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:12.7mm,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if mode=="main" and m("line_numbers",default:true)
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set block(width:100%,above:15.6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:11pt,style:"italic")
  show heading.where(level:5):set text(size:11pt,style:"italic")
  show figure.where(kind:table):set figure(supplement:tr([Table],[Cuadro]))
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  set figure(gap:6pt)
  show: oni-figures.with(layout:p=>{
    let cap=if has(p.title){block(width:100%,sticky:p.kind==table,above:6pt,below:6pt,[#strong(p.number). #p.title])}else{none}
    if p.kind==table{cap}
    p.body
    if p.kind!=table{cap}
    if has(p.translated){block(width:100%,p.translated)}
    if has(p.note){block(width:100%,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:7.25pt,spacing:4pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let titles()={
    set par(first-line-indent:0pt)
    if has(m("title")){block(width:100%,sticky:true,text(size:14pt,weight:"bold",m("title")))}
    let other=tr(m("title_es"),m("title_en"))
    if has(other) and other!=m("title"){block(width:100%,sticky:true,text(size:12pt,weight:"bold",other))}
  }
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let people-info()=if people.len()>0{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    for a in people{
      block(width:100%,above:5pt,{
        strong(a.name)
        let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if units.len()>0{linebreak();units.join("; ")}
        if has(a.at("email",default:"")){linebreak();a.email}
        if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
      })
    }
    if has(m("author_addresses")){block(width:100%,m("author_addresses"))}
    if has(m("correspondence")){block(width:100%)[#tr([Corresponding author:],[Autor de correspondencia:]) #m("correspondence")]}
    else{for a in people.filter(a=>a.at("corresponding",default:false)){block(width:100%)[#tr([Corresponding author:],[Autor de correspondencia:]) #a.name]}}
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    field(tr([Abstract],[Resumen]),(s("abstract"),tr(s("abstract-en"),s("abstract-es"))).filter(has).join([ ]))
    if m("keywords_list",default:()).len()>0{block(width:100%)[#strong(tr([Keywords:],[Palabras clave:])) #m("keywords_list").join("; ")]}
    field(tr([Resumen],[Abstract]),tr(s("abstract-es"),s("abstract-en")))
    let ks=tr(m("keywords_es"),m("keywords_en_list",default:()).join("; "))
    if has(ks){block(width:100%)[#strong(tr([Palabras clave:],[Keywords:])) #ks]}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Appendix],[Apéndice]))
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
  let capture(content)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rig-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<rig-art>])
    show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<rig-source-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:e=>context if mode not in ("figures","tables") or not query(<rig-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind)=context{
    for (i,item) in query(<rig-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,sticky:kind==table,above:6pt,below:6pt,[#strong(item.num). #item.title])}else{none}
      if kind==table{cap;item.body}else{align(center,item.body);cap}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,text(size:10pt,item.note))}
      if has(item.footnotes){item.footnotes}
    }
  }
  titles()
  if mode=="title-page"{people-info()}
  else if mode=="letter"{
    heading(numbering:none,tr([Letter to the editor],[Carta al editor]))
    if not blind{
      people-info()
      if has(s("cover-letter")){s("cover-letter")}
      field(tr([Author contributions],[Contribuciones de autoría]),s("author-contributions"))
      field(tr([Conflicts of interest],[Conflictos de interés]),s("conflict-of-interest"))
      for a in people{block(width:100%,breakable:false,[#v(15mm)#line(length:70%,stroke:.5pt)#linebreak()#a.name])}
    }
  }else if mode in ("figures","tables"){
    set footnote.entry(separator:none)
    replay(if mode=="tables"{table}else{image})
    capture({s("body");s("figures");s("tables");appendix()})
  }else{
    people-info()
    abstracts()
    s("body")
    s("figures")
    s("tables")
    if not blind{field(tr([Acknowledgments],[Agradecimientos]),s("acknowledgements"))}
    field(tr([AI disclosure],[Declaración de uso de IA]),s("ai-disclosure"))
    if has(s("bibliography")){
      heading(numbering:none,tr([References],[Referencias]))
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
    }
    appendix()
    if not blind and (has(s("cover-letter")) or has(s("author-contributions")) or has(s("conflict-of-interest"))){block(width:100%,tr([The editor letter and author statements are included in the separate letter export.],[La carta al editor y declaraciones de autoría figuran en la exportación independiente de la carta.]))}
  }
}
