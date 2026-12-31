#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    if p.kind!=table{oni-figure-layout(p)}
    else{
      p.words
      p.captions
      context{
        let key=here()
        let seq=counter("rca-table-note-seq")
        seq.update(0)
        {
          show footnote:f=>{
            seq.step()
            context{
              let n=seq.get().first()
              pdf.artifact([#metadata(f.location())<rca-note-suppress>])
              pdf.artifact([#metadata((key:key,n:n,body:f.body))<rca-table-note>])
              super(numbering("a",n))
            }
          }
          p.body
        }
        context for m in query(<rca-table-note>).map(x=>x.value).filter(v=>v.key==key){
          block(width:100%,text(size:10pt)[#super(numbering("a",m.n)) #m.body])
        }
      }
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  })
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let primary-abstract = {
    let primary = s("abstract")
    let explicit = s("abstract-" + lang)
    if has(primary) and has(explicit) and primary != explicit { primary; parbreak(); explicit }
    else if has(primary) { primary }
    else { explicit }
  }
  let tr(pt,en)=if lang=="pt"{pt}else{en}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.5cm)
  set text(font:("Times New Roman",)+latin-serif,lang:lang,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:6pt) if g("line_numbers",d:"on")=="on" and mode in ("main","complete")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>align(center,upper(h))
  show heading.where(level:2):set text(style:"italic")
  set footnote.entry(separator:[])
  show footnote.entry:e=>context{if not query(<rca-note-suppress>).any(m=>m.value==e.note.location()){e}}
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  show footnote.entry:set par.line(numbering:none)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  set figure.caption(position:top)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table:set par.line(numbering:none)
  show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  let section(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let statement(k,l,missing)={
    heading(numbering:none,l)
    if has(s(k)){s(k)}else{missing}
  }
  let a-title(t,code)=if has(t){
    block(width:100%,align(center,text(lang:code,weight:"bold",t)))
  }
  let abstraction(code,body,keys)={
    set text(lang:code)
    if has(body){heading(numbering:none,if code=="pt"{[Resumo]}else{[Abstract]});body}
    if has(keys){
      block(width:100%)[#strong(if code=="pt"{[Palavras-chave:]}else{[Keywords:]}) #keys]
    }
  }
  let supplementary()={
    section("supplementary",tr([Material suplementar],[Supplementary material]))
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Apêndice],[Appendix]))
      s("appendix")
    }
  }
  let declarations()={
    heading(numbering:none,tr([Declarações para submissão],[Submission declarations]))
    if named{
      statement("originality",tr([Originalidade e exclusividade],[Originality and exclusivity]),tr([Declaração não preenchida.],[Statement not provided.]))
      statement("competing-interests",tr([Conflito de interesses],[Conflict of interest]),tr([Declaração não preenchida.],[Statement not provided.]))
      section("funding",tr([Financiamento],[Funding]))
      section("ethics",tr([Aprovação ética],[Ethics approval]))
      section("author-contributions",tr([Contribuição dos autores],[Authors’ contributions]))
    }else{
      statement("anonymous-competing-interests",tr([Conflito de interesses],[Conflict of interest]),tr([Declaração não preenchida.],[Statement not provided.]))
    }
    statement("ai-use",tr([Uso de inteligência artificial],[Use of artificial intelligence]),tr([Declaração não preenchida.],[Statement not provided.]))
    statement(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability]),tr([Declaração não preenchida.],[Statement not provided.]))
    section("permissions",tr([Autorização de uso],[Permissions]))
  }
  if mode=="declarations"{declarations();return}
  if mode=="supplement"{supplementary();if has(s("bibliography")){heading(numbering:none,tr([Referências],[References]));render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:0pt)};return}
  a-title(if named and has(s("author-note")){[#meta.title#footnote(s("author-note"))]}else{meta.title},lang)
  if lang=="pt"{a-title(g("title_en"),"en")}else{a-title(g("title_pt"),"pt")}
  if named{
    block(width:100%,align(center,[
      #for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        if a.affiliation_list.len()>0 or has(a.at("orcid",default:"")){
          footnote({
            a.affiliation_list.map(u=>u.name).filter(has).join("; ")
            if has(a.at("orcid",default:"")){[ ORCID: #a.orcid]}
          })
        }
      }
    ]))
  }
  let keys=meta.keywords_list.map(x=>upper(x.at(0,default:""))+x.slice(1)+".").join(" ")
  abstraction(lang,primary-abstract,keys)
  let other=if lang=="pt"{"en"}else{"pt"}
  let tk=g(if lang=="pt"{"keywords_en"}else{"keywords_pt"})
  let transkeys=if has(tk){tk.split(regex("[;,] *")).filter(has).map(x=>upper(x.at(0,default:""))+x.slice(1).replace(regex("[.]$"),"")+".").join(" ")}else{""}
  abstraction(other,s(if lang=="pt"{"abstract-en"}else{"abstract-pt"}),transkeys)
  {
    set par(first-line-indent:(amount:1cm,all:true))
    show heading:h=>{
      h
      if lower(number-text(h.body)) in ("material e métodos","materiais e métodos","material and methods","materials and methods"){s("ai-use")}
    }
    s("body")
  }
  s("tables")
  s("figures")
  if named{
    section("acknowledgements",tr([Agradecimentos],[Acknowledgments]))
    section("author-contributions",tr([Contribuição dos autores],[Authors’ contributions]))
    section("funding",tr([Financiamento],[Funding]))
    section("ethics",tr([Aprovação ética],[Ethics approval]))
  }
  let data=if named{"data-availability"}else{"anonymous-data-availability"}
  if has(s("body")) or has(s(data)){
    statement(data,tr([Disponibilidade de dados],[Data availability]),tr([Declaração não preenchida.],[Statement not provided.]))
  }
  context{
    if has(s("ai-use")) and not query(heading).any(h=>lower(number-text(h.body)) in ("material e métodos","materiais e métodos","material and methods","materials and methods")){
      section("ai-use",tr([Uso de inteligência artificial],[Use of artificial intelligence]))
    }
  }
  if has(s("appendix")) or has(s("supplementary")){
    if mode=="complete"{supplementary()}else{block(width:100%,text(style:"italic",tr([O apêndice e o material suplementar estão na exportação Material suplementar.],[Appendix and supplementary material are in the Supplementary material export.])))}
  }
  if has(s("bibliography")){
    heading(numbering:none,tr([Referências],[References]))
    set par(justify:false)
    set par.line(numbering:none)
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:0pt)
  }
  if mode=="complete"{
    if named{
      section("originality",tr([Originalidade e exclusividade],[Originality and exclusivity]))
      section("competing-interests",tr([Conflito de interesses],[Conflict of interest]))
    }else{section("anonymous-competing-interests",tr([Conflito de interesses],[Conflict of interest]))}
    section("permissions",tr([Autorização de uso],[Permissions]))
  }
  else if named and (has(s("originality")) or has(s("competing-interests")) or has(s("permissions"))){
    block(width:100%,text(style:"italic",tr([As declarações para submissão estão na exportação Declarações.],[Submission declarations are in the Declarations export.])))
  }
}
