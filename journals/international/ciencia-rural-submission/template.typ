#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en)=if lang=="pt"{pt}else{en}
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.5cm)
  set text(font:("Times New Roman",)+latin-serif,lang:lang,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:15.6pt,spacing:15.6pt,first-line-indent:1.5cm)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set text(style:"italic")
  let tlabel=tr([Tabela],[Table])
  let flabel=tr([Figura],[Figure])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tlabel)
  show figure.where(kind:image):set figure(supplement:flabel)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:[])
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:1.8pt,first-line-indent:0pt)
  show footnote.entry:e=>context{
    if not query(<cr-art-note>).any(m=>m.value==e.note.location()){e}
  }
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  let author-details()=if named{
    let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
    let all=authors.map(units).flatten().dedup()
    let seen=()
    block(width:100%,align(center)[
      #for (i,a) in authors.enumerate(){
        if i>0{[  ]}
        strong(a.name)
        for u in units(a){
          let n=all.position(x=>x==u)+1
          if u not in seen{
            footnote(numbering:"1",{
              u
              let contacts=authors.filter(x=>x.at("corresponding",default:false) and u in units(x) and has(x.at("email",default:"")))
              if contacts.len()>0{[. #contacts.map(x=>x.email).join("; "). #tr([Autor para correspondência.],[Corresponding author.])]}
            })
            seen.push(u)
          }else{super(str(n))}
        }
        if a.at("corresponding",default:false){text("*")}
      }
    ])
    for a in authors{
      if has(a.at("orcid",default:"")){
        block(width:100%,align(center,text(size:12pt)[#a.name — ORCID: #a.orcid]))
      }
      if units(a).len()==0 and has(a.at("email",default:"")){
        block(width:100%,align(center,a.email))
      }
    }
  }
  let abstraction(code,value,keys)={
    set text(lang:code)
    set par(first-line-indent:0pt)
    let al=if code=="pt"{[RESUMO]}else{[ABSTRACT]}
    let kl=if code=="pt"{[Palavras-chave:]}else{[Key words:]}
    if has(value){heading(numbering:none,al);value}
    if has(keys){block(width:100%)[#strong(kl) #keys]}
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none,tr([REFERÊNCIAS],[REFERENCES]))
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
  }
  let supplementary()={
    heading(numbering:none,tr([MATERIAL SUPLEMENTAR],[SUPPLEMENTARY MATERIAL]))
    if has(g("supplement_url")){link(g("supplement_url"));parbreak()}
    s("supplementary")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Apêndice],[Appendix]))
      s("appendix")
    }
  }
  let record-art(f)=context{
    let p=oni-parts(f)
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    pdf.artifact([#metadata((kind:f.kind,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},n:n,numbering:f.numbering,supplement:f.supplement))<cr-art>])
  }
  let collect-art()={
    set par(first-line-indent:(amount:1.5cm,all:true))
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):record-art
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,footnotes:none,n:none,numbering:none,supplement:tlabel))<cr-art>])
    s("body");s("tables");s("figures")
  }
  let print-art()=context{
    let items=query(<cr-art>).map(m=>m.value)
    for kind in (table,image){
      for (i,item) in items.filter(x=>x.kind==kind).enumerate(){
        pagebreak(weak:true)
        set par(first-line-indent:0pt)
        let cap=if item.n!=none{
          block(width:100%,above:6pt,below:6pt,sticky:kind==table)[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none{item.title}]
        }
        if kind==table{
          cap
          {
            show footnote:f=>context{
              let n=counter(footnote).at(f.location()).first()
              pdf.artifact([#metadata(f.location())<cr-art-note>])
              pdf.artifact([#metadata((i:i,n:n,body:f.body))<cr-table-note>])
              super(str(n))
            }
            item.body
          }
          context for m in query(<cr-table-note>).map(x=>x.value).filter(v=>v.i==i){
            block(width:100%,text(size:12pt)[#super(str(m.n)) #m.body])
          }
        }else{align(center,item.body);cap}
        if item.translated!=none{block(item.translated)}
        if item.note!=none{block(item.note)}
        item.footnotes
      }
    }
  }
  if mode=="supplement"{supplementary();refs();return}
  block(width:100%,align(center,strong(meta.title)))
  let second=if lang=="pt"{"en"}else{"pt"}
  if has(g("title_"+second)){block(width:100%,align(center,text(lang:second,weight:"bold",g("title_"+second))))}
  author-details()
  abstraction(lang,s("abstract"),meta.keywords_list.join("; "))
  abstraction(second,s("abstract-"+second),g("keywords_"+second))
  collect-art()
  if named{section("acknowledgements",tr([AGRADECIMENTOS],[ACKNOWLEDGMENTS]))}
  if has(s("body")) or has(s("competing-interests")) or has(s("anonymous-competing-interests")){
    heading(numbering:none,tr([DECLARAÇÃO DE CONFLITO DE INTERESSES],[CONFLICT OF INTEREST STATEMENT]))
    let conflict=if named{s("competing-interests")}else{s("anonymous-competing-interests")}
    if has(conflict){conflict}else{tr([Declaração de conflito de interesses não informada.],[No conflict of interest statement provided.])}
  }
  if named{
    if has(s("body")) or has(s("author-contributions")){
      heading(numbering:none,tr([CONTRIBUIÇÕES DOS AUTORES],[AUTHORS' CONTRIBUTIONS]))
      if has(s("author-contributions")){s("author-contributions")}else{tr([Contribuições não informadas.],[No author contribution statement provided.])}
    }
    section("funding",tr([FONTES DE FINANCIAMENTO],[FUNDING SOURCES]))
  }
  section("verbal-report",tr([RELATÓRIO VERBAL],[VERBAL REPORT]))
  section("ethics",tr([COMITÊ DE ÉTICA E BIOSSEGURANÇA],[ETHICS AND BIOSAFETY COMMITTEE]))
  if has(s("body")) or has(s("bibliography")) or has(s("data-availability")) or has(s("anonymous-data-availability")){
    heading(numbering:none,tr([DECLARAÇÃO DE DISPONIBILIDADE DE DADOS],[DATA AVAILABILITY STATEMENT]))
    let value=if named{s("data-availability")}else{s("anonymous-data-availability")}
    if has(value){value}else{tr([Declaração não informada.],[No data availability statement provided.])}
  }
  if has(s("appendix")) or has(s("supplementary")) or has(g("supplement_url")){
    if mode=="complete"{supplementary()}
    else{
      heading(numbering:none,tr([MATERIAL SUPLEMENTAR],[SUPPLEMENTARY MATERIAL]))
      if has(g("supplement_url")){link(g("supplement_url"))}
      else{tr([O material suplementar está na exportação Material suplementar. Deposite-o em repositório permanente e informe o URL.],[The supplementary material is in the Supplementary material export. Deposit it in a permanent repository and provide the URL.])}
    }
  }
  if has(s("body")) or has(s("ai-use")){
    heading(numbering:none,tr([DECLARAÇÃO DE USO DE INTELIGÊNCIA ARTIFICIAL],[DECLARATION OF USE OF ARTIFICIAL INTELLIGENCE]))
    if has(s("ai-use")){s("ai-use")}else{tr([Declaração de uso de inteligência artificial não informada.],[No artificial intelligence use statement provided.])}
  }
  refs()
  print-art()
}
