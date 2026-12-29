#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let code=m("lang_code",d:"es")
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let mode=m("document_mode",d:"main")
  let tr(es,en,pt)=if code=="en"{en}else if code=="pt"{pt}else{es}
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults.with(quote-inset:(left:5mm))
  show: oni-figures.with(layout:p=>{
    let cap()=if has(p.caption){p.caption}
    if p.kind==table{cap();p.body}else{p.body;cap()}
    if has(p.note){block(width:100%,above:4pt,text(size:9pt,style:"italic",p.note))}
    if has(p.footnotes){p.footnotes}
  })
  set page(paper:"a4",margin:(x:3cm,y:2.5cm),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:code)
  set par(first-line-indent:0pt,justify:true,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:"1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:8.7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set heading(numbering:none)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:2):set block(above:20.7pt,below:20.7pt)
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Gráfico],[Figure],[Gráfico]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set block(width:100%,above:5pt,below:5pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:set align(left)
  set table(stroke:(x:none,y:.5pt),inset:4pt,align:left+top)
  show table.cell:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt)
  let field(t,c,numbered:false)=if has(c){if numbered{heading(t)}else{heading(numbering:none,t)};c;parbreak()}
  let title()={
    set par(first-line-indent:0pt,justify:false)
    set align(center)
    block(width:100%,sticky:true,below:8.7pt,[
      #strong(meta.title)
      #if not blind and has(m("title_note")){footnote(numbering:n=>"*",m("title_note"))}
    ])
    if code!="en" and has(m("title_en")){block(width:100%,sticky:true,below:8.7pt,strong(m("title_en")))}
    if code!="es" and has(m("title_es")){block(width:100%,sticky:true,below:8.7pt,strong(m("title_es")))}
    if code!="pt" and has(m("title_pt")){block(width:100%,sticky:true,below:8.7pt,strong(m("title_pt")))}
    for (i,a) in people.enumerate(){
      let details=a.at("affiliation_list",default:()).map(x=>x.name).filter(has)
      let email=a.at("email",default:"")
      block(width:100%,below:8.7pt,[
        #a.name
        #if details.len()>0 or has(email){
          footnote(numbering:n=>"*"*(i+2),[ #details.join("; ") #if has(email){[ #email]}])
        }
      ])
    }
    counter(footnote).update(0)
  }
  let abstracts()={
    for (k,label,keylabel) in (("es",[Resumen],[Palabras clave]),("en",[Abstract],[Keywords]),("pt",[Resumo],[Palavras-chave])){
      let abs=if code==k{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
      let keys=if code==k{meta.keywords_list.join("; ")}else if k=="en"{meta.keywords_en_list.join("; ")}else if k=="es"{m("keywords_es")}else{m("keywords_pt")}
      field(label,abs)
      if has(keys){block(width:100%,[#strong(keylabel): #keys]);parbreak()}
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Anexo],[Appendix],[Anexo]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rucp-image>])
      if not source-only{
        block(width:100%,tr([Insertar #f.supplement #n aquí. El gráfico completo está en la exportación de figuras. Envíe también el archivo original.],[Insert #f.supplement #n here. The full figure is in the Figures export. Submit its original file too.],[Inserir #f.supplement #n aqui. O gráfico completo está na exportação de figuras. Envie também o arquivo original.]))
        if has(p.title){block(width:100%,above:3pt,below:3pt,text(size:10pt,weight:"bold",[#f.supplement #n. #p.title]))}
        if has(p.translated){p.translated}
        if has(p.note){block(width:100%,text(size:9pt,style:"italic",p.note))}
        if has(p.footnotes){p.footnotes}
      }
    }
    if source-only{
      show table:none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<rucp-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if mode!="figures" or not query(<rucp-source-note>).any(x=>x.value==e.note.location()){e}
  let replay()=context{
    for (i,p) in query(<rucp-image>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,p.body)
      if has(p.num) or has(p.title){block(width:100%,above:6pt,below:5pt,text(size:10pt,weight:"bold",[#p.num. #p.title]))}
      if has(p.translated){block(width:100%,p.translated)}
      if has(p.note){block(width:100%,text(size:9pt,style:"italic",p.note))}
      if has(p.footnotes){p.footnotes}
    }
  }
  let contents()={
    field(tr([Introducción],[Introduction],[Introdução]),s("introduction"),numbered:true)
    s("body")
    field(tr([Conclusiones],[Conclusions],[Conclusões]),s("conclusions"),numbered:true)
    s("figures")
    s("tables")
  }
  title()
  if mode=="figures"{
    replay()
    capture({contents();appendix()},source-only:true)
  }else{
    abstracts()
    if mode=="main"{capture(contents())}else{contents()}
    if not blind{field(tr([Agradecimientos],[Acknowledgements],[Agradecimentos]),s("acknowledgements"))}
    field(tr([Financiamiento],[Funding],[Financiamento]),if blind{s("funding-blind")}else{s("funding")})
    field(tr([Conflicto de intereses],[Conflict of interest],[Conflito de interesses]),if blind{s("conflict-of-interest-blind")}else{s("conflict-of-interest")})
    field(tr([Notas],[Notes],[Notas]),s("notes"))
    if has(s("bib_manual")) or slots.bib_entries.len()>0{
      heading(numbering:none,tr([Referencias bibliográficas],[References],[Referências bibliográficas]))
      if has(s("bib_manual")){s("bib_manual")}
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:1.25cm,leading:8.7pt,entry-spacing:8.7pt)
    }
    if mode=="main"{capture(appendix())}else{appendix()}
  }
}
