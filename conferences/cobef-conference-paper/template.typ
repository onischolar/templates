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
      let cap=block(width:100%,sticky:p.above,above:6pt,below:6pt,align(center,text(size:10pt)[#p.number. #if p.title!=none{p.title}]))
      let titles={p.words;cap;if p.translated!=none{block(width:100%,p.translated)}}
      if p.kind==table{
        titles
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
          block(width:100%,align(left,text(size:10pt)[#super(str(m.n)) #m.body]))
        }
      }else{p.body;titles}
      if p.note!=none{block(width:100%,above:4pt,align(left,text(size:10pt,p.note)))}
      p.footnotes
    }
  })
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let pt=meta.lang_code=="pt"
  let tr(a,b)=if pt{a}else{b}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)

  let mode=g("document_part",d:"main")
  set page(paper:"a4",margin:20mm,numbering:none,header-ascent:2mm,header:context{
    let n=counter(page).get().first()
    set text(size:8pt,font:("Times New Roman",)+latin-serif)
    if n==1 or calc.odd(n){
      align(right,if has(g("conference_name")){g("conference_name")}else{tr([Congresso Brasileiro de Engenharia de Fabricação],[Brazilian Congress of Manufacturing Engineering])})
      if has(g("conference_details")){align(right,g("conference_details"))}
    }else{
      if named{align(left,authors.map(a=>a.name).join("; "))}
      align(left,if has(g("short_title")){g("short_title")}else{meta.title})
    }
  }) if mode=="main"
  set page(paper:"a4",margin:20mm,numbering:none) if mode=="abstract"
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:1.5pt,spacing:1.5pt,first-line-indent:(amount:.5cm,all:true),justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:11.5pt,below:11.5pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>upper(h)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure:set block(above:11.5pt,below:11.5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let notice(t)=block(width:100%,text(style:"italic",t))
  let identity(code)=if named{
    let unit(a)=a.affiliation_list.map(u=>if code=="en" and has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
    let all=authors.map(unit).flatten().dedup()
    for a in authors{
      let ns=unit(a).map(u=>str(all.position(x=>x==u)+1))
      block(width:100%,text(size:10pt)[#a.name#if has(a.at("email",default:"")){[, #a.email]}#if ns.len()>0{super(ns.join(","))}])
    }
    v(5pt)
    for (i,u) in all.enumerate(){block(width:100%,text(size:9pt)[#super(str(i+1)) #u])}
  }
  let front(t,a,kw,code)=block(width:100%,breakable:true,stroke:(left:2.25pt),inset:(left:.1cm,right:0pt,top:2pt,bottom:2pt),{
    set par(first-line-indent:0pt)
    if has(g("article_id")){block(width:100%,align(center,text(size:14pt,g("article_id"))))}
    if has(t){block(width:100%,sticky:true,below:10pt,align(center,{set par(justify:false,first-line-indent:0pt);text(size:14pt,weight:"bold",hyphenate:false,upper(t))}))}
    identity(code)
    if has(a){block(width:100%,above:8pt,emph([#strong(if code=="pt"{[Resumo:]}else{[Abstract:]}) #a]))}
    if has(kw){block(width:100%,above:8pt,emph([#strong(if code=="pt"{[Palavras-chave:]}else{[Keywords:]}) #kw]))}
  })
  if mode=="main"{v(10mm)}
  front(meta.title,s("abstract"),meta.keywords_list.join(", "),meta.lang_code)
  if has(s("abstract-"+meta.lang_code)) and s("abstract-"+meta.lang_code)!=s("abstract"){sec("abstract-"+meta.lang_code,tr([Resumo adicional],[Additional abstract]))}
  if mode=="abstract"{
    if ("body","appendix","bibliography","bib_manual","tables","figures","supplementary").any(k=>has(s(k))){notice(tr([O restante do trabalho está na exportação Artigo completo.],[The rest of the manuscript is available in the Full paper export.]))}
    return
  }
  s("body");s("tables");s("figures")
  if named{sec("acknowledgements",tr([Agradecimentos],[Acknowledgments]));sec("funding",tr([Financiamento],[Funding]))}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},tr([Contribuições],[Author contributions]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflito de interesses],[Competing interests]))
  sec(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics]))
  sec(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability]))
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},tr([Uso de IA],[AI use]))
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(tr([Referências],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:.5cm)}else{s("bib_manual")}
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
  heading(tr([Responsabilidade pelas informações],[Responsibility notice]))
  if named and authors.len()==1{tr([O autor é o único responsável pelas informações incluídas neste trabalho.],[The author is solely responsible for the material included in this paper.])}
  else{tr([Os autores são os únicos responsáveis pelas informações incluídas neste trabalho.],[The authors are solely responsible for the material included in this paper.])}
  let other=if pt{"en"}else{"pt"}
  let othertitle=g("title_"+other)
  let otherabs=s("abstract-"+other)
  let otherkw=g("keywords_"+other)
  if has(othertitle) or has(otherabs) or has(otherkw){
    v(12pt)
    front(othertitle,otherabs,otherkw,other)
    heading(numbering:none,if other=="en"{[Responsibility notice]}else{[Responsabilidade pelas informações]})
    if named and authors.len()==1{if other=="en"{[The author is solely responsible for the material included in this paper.]}else{[O autor é o único responsável pelas informações incluídas neste trabalho.]}}
    else{if other=="en"{[The authors are solely responsible for the material included in this paper.]}else{[Os autores são os únicos responsáveis pelas informações incluídas neste trabalho.]}}
  }else if has(s("body")){
    notice(tr([O título, resumo e palavras-chave em inglês devem ser incluídos ao final do trabalho.],[The Portuguese title, abstract and keywords must be included at the end of the paper.]))
  }
}
