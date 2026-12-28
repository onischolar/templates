#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let pt=meta.lang_code=="pt"
  let es=meta.lang_code=="es"
  let tr(a,b)=if pt{a}else if es{
    let labels=("Acknowledgments":[Agradecimientos],"Funding":[Financiación],"Author contributions":[Contribuciones de autoría],"Competing interests":[Conflictos de intereses],"Ethics":[Ética],"Data availability":[Disponibilidad de datos],"AI use":[Uso de IA],"References":[Referencias],"Appendix":[Apéndice],"Supplementary material":[Material suplementario],"Source not provided.":[Fuente no indicada.])
    labels.at(b.text,default:b)
  }else{b}
  let mode=g("document_part",d:"complete")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let local-note=counter("local-table-note")
  set footnote.entry(separator:[])
  show footnote.entry:e=>context{if not query(<local-note-origin>).any(m=>m.value==e.note.location()){e}}
  show:oni-figures.with(layout:p=>context{
    if p.number==none{oni-figure-layout(p)}
    else{
      let w=calc.min(16cm,calc.max(1cm,measure(p.body,width:16cm).width))
      let cap=block(width:w,sticky:true,above:6pt,below:6pt,{set par(justify:false,first-line-indent:0pt,leading:7.25pt);align(center,text(size:10pt)[#p.number – #if p.title!=none{p.title}])})
      p.words
      align(center,block(width:100%,align(center,cap)))
      if p.translated!=none{align(center,block(width:w,text(size:10pt,p.translated)))}
      if p.kind==table{
        let origin=here()
        local-note.update(0)
        {
          show footnote:f=>context{
            local-note.step()
            context{
              let n=local-note.get().first()
              pdf.artifact([#metadata(f.location())<local-note-origin>])
              pdf.artifact([#metadata((origin:origin,n:n,body:f.body))<local-table-note>])
              super(str(n))
            }
          }
          p.body
        }
        for m in query(<local-table-note>).map(x=>x.value).filter(x=>x.origin==origin){
          align(center,block(width:w,above:2pt,{set par(justify:false,first-line-indent:0pt);text(size:10pt)[#super(str(m.n)) #m.body]}))
        }
      }else{p.body}
      if p.note!=none{align(center,block(width:w,above:4pt,{set par(justify:false,first-line-indent:0pt,leading:7.25pt);align(center,text(size:10pt,p.note))}))}
      if p.note==none{align(center,text(size:10pt,style:"italic",tr([Fonte não indicada.],[Source not provided.])))}
      p.footnotes
    }
  })
  let submission=mode=="submission"
  set document(title:if submission{"ENEGEP — Article"}else{meta.title},author:if submission{()}else{authors.map(a=>a.name)},keywords:if submission{()}else{meta.keywords_list})
  let hdr()=align(right,block(width:100%,{set text(size:8pt);set par(justify:false,first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
    if has(g("conference_name")){strong(upper(g("conference_name")));linebreak()}
    if has(g("conference_theme")){g("conference_theme");linebreak()}
    if has(g("conference_details")){g("conference_details")}
  }))
  set page(paper:"a4",margin:(top:30mm,left:30mm,right:20mm,bottom:20mm),header:hdr(),header-ascent:3mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set block(above:8.7pt,below:8.7pt,sticky:true)
  show heading.where(level:3):set block(above:8.7pt,below:8.7pt,sticky:true)
  show quote.where(block:true):set block(inset:(left:4cm))
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(leading:7.25pt)
  set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure:set block(above:20.7pt,below:20.7pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,spacing:3pt,leading:3pt)
  let cover()={
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
    v(10pt)
    if has(meta.title){block(width:100%,align(right,text(size:18pt,weight:"bold",hyphenate:false,meta.title)))}
    if named{
      for a in authors{
        let units=a.affiliation_list.map(u=>u.name).filter(has).join("; ")
        block(width:100%,above:13.75pt,align(right,strong([#a.name#if has(units){[ (#units)]}])))
      }
    }
    if has(s("abstract")) or has(meta.keywords_list){
      v(37pt)
      block(width:100%,inset:(left:5.45cm,right:2mm),{
        set par(justify:true,leading:1.8pt,spacing:1.8pt)
        if has(s("abstract")){emph(s("abstract"))}
        if meta.keywords_list.len()>0{block(width:100%,above:12pt,emph([#strong(if pt{[Palavras-chave:]}else if es{[Palabras clave:]}else{[Keywords:]}) #meta.keywords_list.join(", ")]))}
      })
    }
  }
  if mode!="submission"{cover();if mode=="cover"{return};pagebreak(weak:true)}
  counter(page).update(1)
  set page(footer:align(right,text(size:12pt,context counter(page).display())),footer-descent:2mm)
  if submission and not meta.is_blind and has(s("body")){notice(if pt{[Prova de diagramação. Ative a revisão anônima antes de submeter o corpo do artigo.] }else if es{[Prueba de diseño. Active la revisión anónima antes de enviar el cuerpo del artículo.] }else{[Layout proof only. Enable anonymous review before submitting the article body.]})}
  if submission and (has(s("abstract")) or meta.keywords_list.len()>0 or has(meta.title)){notice(if pt{[Título, autores, resumo e palavras-chave constam da exportação Capa.] }else if es{[El título, los autores, el resumen y las palabras clave se exportan en Portada.] }else{[Title, authors, abstract and keywords are in the Cover export.]})}
  if submission{
    show footnote:f=>context{
      pdf.artifact([#metadata(f.location())<local-note-origin>])
      [#h(3pt)#emph([( #if pt{[Nota de rodapé não permitida:]}else if es{[Nota al pie no permitida:]}else{[Footnote not permitted:]} #f.body)])]
    }
    s("body");s("tables");s("figures")
  }else{s("body");s("tables");s("figures")}
  if named{sec("acknowledgements",tr([Agradecimentos],[Acknowledgments]));sec("funding",tr([Financiamento],[Funding]))}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},tr([Contribuições],[Author contributions]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflito de interesses],[Competing interests]))
  sec(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics]))
  sec(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability]))
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},tr([Uso de IA],[AI use]))
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,upper(tr([Referências],[References])))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:7.25pt,entry-spacing:17.25pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Apêndice],[Appendix]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([#tr([Apêndice],[Appendix]) #letter. #it.body]))
        if cuts.len()==0{heading(level:1,tr([Apêndice],[Appendix]))}
        parts.slice(start,end).join()
      }
    }
  }
  sec("supplementary",tr([Material suplementar],[Supplementary material]))
}
