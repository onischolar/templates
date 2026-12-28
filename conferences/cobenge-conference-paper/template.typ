#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults
  let local-note=counter("local-table-note")
  set footnote.entry(separator:[])
  show footnote.entry:e=>context{if not query(<local-note-origin>).any(m=>m.value==e.note.location()){e}}
  show:oni-figures.with(layout:p=>context{
    if p.number==none{oni-figure-layout(p)}
    else{
      let w=calc.min(17cm,calc.max(1cm,measure(p.body,width:17cm).width))
      let cap=block(width:w,sticky:true,above:6pt,below:6pt,{set par(justify:false,first-line-indent:0pt);text(size:10pt)[#p.number – #if p.title!=none{p.title}]})
      p.words
      align(center,cap)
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
      if p.note!=none{align(center,block(width:w,above:4pt,{set par(justify:false,first-line-indent:0pt);text(size:10pt,p.note)}))}
      p.footnotes
    }
  })
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let pt=meta.lang_code=="pt"
  let es=meta.lang_code=="es"
  let tr(a,b)=if pt{a}else if es{
    let labels=("Acknowledgments":[Agradecimientos],"Funding":[Financiación],"Author contributions":[Contribuciones de autoría],"Competing interests":[Conflictos de intereses],"Ethics":[Ética],"Data availability":[Disponibilidad de datos],"AI use":[Uso de IA],"References":[Referencias],"Appendix":[Apéndice],"Supplementary material":[Material suplementario])
    labels.at(b.text,default:b)
  }else{b}
  let mode=g("document_part",d:"complete")
  let submission=mode=="submission"
  let named=not meta.is_blind and not submission
  let authors=if named{meta.authors}else{()}
  set document(author:authors.map(a=>a.name),title:meta.title,keywords:if submission{()}else{meta.keywords_list})
  set page(paper:"a4",margin:(top:30mm,right:20mm,bottom:20mm,left:20mm),numbering:none)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:1.8pt,spacing:1.8pt,first-line-indent:(amount:1.25cm,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>context{
    block(width:100%,above:13.8pt,below:13.8pt,sticky:true,if h.numbering==none{upper(h.body)}else{grid(columns:(1.25cm,1fr),[#counter(heading).at(h.location()).first().],upper(h.body))})
  }
  show heading.where(level:2):h=>context{
    block(width:100%,above:13.8pt,below:2pt,sticky:true,if h.numbering==none{h.body}else{grid(columns:(1.25cm,1fr),numbering(h.numbering,..counter(heading).at(h.location()))+".",h.body)})
  }
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set heading(numbering:none)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):h=>block(width:100%,above:8pt,below:2pt,sticky:true,inset:(left:1.25cm),emph(strong(h.body)))
  show quote.where(block:true):set block(inset:(left:4cm,right:0pt))
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:1.65pt)
  set figure(gap:6pt)
  set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure:set block(above:13.8pt,below:13.8pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let notice(t)=block(width:100%,text(style:"italic",t))
  let title(t)=if has(t){block(width:100%,sticky:true,below:41.4pt,align(center,{set par(justify:false,first-line-indent:0pt);text(size:14pt,weight:"bold",upper(t))}))}
  let identity()=if named{
    for a in authors{
      block(width:100%)[#strong(a.name)#if a.affiliation_list.len()>0{linebreak();a.affiliation_list.map(u=>u.name).filter(has).join("; ")}#if has(a.at("email",default:"")){linebreak();a.email}]
    }
  }
  let localabs=s("abstract")
  let localkw=meta.keywords_list.join(", ")
  let enabs=if meta.lang_code=="en"{s("abstract")}else{s("abstract-en")}
  let enkw=if meta.lang_code=="en"{meta.keywords_list.join(", ")}else{g("keywords_en")}
  let online()={
    if named{identity()}
    if has(localabs){block(width:100%,above:8pt)[#strong(if pt{[Resumo:]}else if es{[Resumen:]}else{[Abstract:]}) #localabs]}
    if has(localkw){block(width:100%,above:4pt)[#strong(if pt{[Palavras-chave:]}else if es{[Palabras clave:]}else{[Keywords:]}) #localkw]}
    if not pt and has(s("abstract-pt")){block(width:100%,above:8pt)[#strong[Resumo:] #s("abstract-pt")]}
    if not pt and has(g("keywords_pt")){block(width:100%,above:4pt)[#strong[Palavras-chave:] #g("keywords_pt")]}
  }
  title(meta.title)
  if mode=="form"{online();return}
  if submission{
    if not meta.is_blind and has(s("body")){notice(if es{[Solo para comprobar el diseño. Active la revisión anónima antes de enviar el PDF.]}else{tr([Esta é apenas uma prova de diagramação. Ative a revisão anônima antes de enviar o PDF.],[Layout proof only. Enable anonymous review before submitting the PDF.])})}
    if meta.authors.len()>0 or has(localabs) or has(localkw){notice(if es{[Los datos de autoría, el resumen y las palabras clave se introducen en el formulario en línea. Seleccione Información del formulario para exportarlos.]}else{tr([Os dados de autoria, resumo e palavras-chave vão no formulário online. Use a exportação Informações do formulário.],[Author details and the original abstract and keywords belong in the online form. Select Online form information to export them.])})}
  }else{online()}
  s("body");s("tables");s("figures")
  if named{sec("acknowledgements",tr([Agradecimentos],[Acknowledgments]));sec("funding",tr([Financiamento],[Funding]))}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},tr([Contribuições],[Author contributions]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflito de interesses],[Competing interests]))
  sec(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics]))
  sec(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability]))
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},tr([Uso de IA],[AI use]))
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr([Referências],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:8pt,hanging-indent:0pt)}else{s("bib_manual")}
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
  let title-en=if meta.lang_code=="en"{meta.title}else{g("title_en")}
  if has(title-en) or has(enabs) or has(enkw){
    if has(title-en){block(width:100%,sticky:true,above:16pt,below:14pt,align(center,text(size:12pt,weight:"bold",upper(title-en))))}
    if has(enabs){block(width:100%,emph([#strong[Abstract:] #enabs]))}
    if has(enkw){block(width:100%,above:8pt,emph([#strong[Keywords:] #enkw]))}
  }else if has(s("body")){notice(if es{[El título, el Abstract y las Keywords en inglés se incluyen al final de la presentación.]}else{tr([O título, Abstract e Keywords em inglês devem ser incluídos ao final da submissão.],[The submission requires an English title, abstract and keywords at the end.])})}
  if pt and has(s("abstract-pt")) and s("abstract-pt")!=s("abstract"){
    if not submission{sec("abstract-pt",[Resumo adicional])}else{notice([Texto adicional em português: consulte a prova completa.])}
  }
}
