#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  show: oni-figures.with(layout:p=>{
    if p.kind in (table,image){
      let cap=if has(p.title){block(width:100%,sticky:true,above:5pt,below:5pt,align(left,text(size:if p.kind==image{10pt}else{12pt},[#p.number#[: ]#p.title])))}else{none}
      cap
      p.body
      if has(p.translated){block(width:100%,align(left,p.translated))}
      if has(p.note){block(width:100%,above:4pt,align(left,text(size:10pt,p.note)))}
      p.footnotes
    }else{p.body;if has(p.caption){p.caption};if has(p.note){p.note};p.footnotes}
  })
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  let l=m("lang",default:"es").split("-").first()
  let tr(en,es,pt:none,fr:none,it:none)=if l=="es"{es}else if l=="pt"{if pt==none{es}else{pt}}else if l=="fr"{if fr==none{es}else{fr}}else if l=="it"{if it==none{es}else{it}}else{en}
  let title=m("title")
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:l,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:12pt,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:16pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:11pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura],pt:[Figura],fr:[Figure],it:[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla],pt:[Tabela],fr:[Tableau],it:[Tabella]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show quote.where(block:true):q=>block(inset:(x:2em),text(size:10pt,{set par(leading:1.5pt,spacing:1.5pt);q.body}))
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let title-lines()={
    set par(first-line-indent:0pt)
    if has(title){block(width:100%,sticky:true,align(center,strong(title)))}
    if l!="es" and has(m("title_es")){block(width:100%,sticky:true,align(center,text(lang:"es",m("title_es"))))}
    if l!="en" and has(m("title_en")){block(width:100%,sticky:true,align(center,text(lang:"en",m("title_en"))))}
  }
  let field(label,v)=if has(v){heading(numbering:none,label);v;parbreak()}
  let people-info()=if people.len()>0{
    let af(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    let units=people.map(af).flatten().dedup()
    block(width:100%,align(center,{
      for (i,a) in people.enumerate(){
        if i>0{[, ]}
        a.name
        super(af(a).map(u=>str(units.position(x=>x==u)+1)).join(","))
      }
    }))
    for (i,u) in units.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
    for a in people{
      if has(a.at("email",default:"")){block(width:100%)[#a.name: #a.email]}
      if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
    }
    if has(m("correspondence")){block(width:100%)[#tr([Correspondence:],[Correspondencia:],pt:[Correspondência:],fr:[Correspondance :],it:[Corrispondenza:]) #m("correspondence")]}
    if has(m("academic_details")){block(width:100%,m("academic_details"))}
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    let labs=(es:[Resumen],en:[Abstract],pt:[Resumo],fr:[Résumé],it:[Riassunto])
    let keys=(es:[Palabras clave:],en:[Key words:],pt:[Palavras-chave:],fr:[Mots-clés :],it:[Parole chiave:])
    for k in (l,..("es","en","pt","fr","it").filter(k=>k!=l)){
      let v=if k==l{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
      let kw=if k==l{m("keywords_list",default:()).join(", ")}else if k=="en"{m("keywords_en_list",default:()).join(", ")}else if k=="es"{m("keywords_es")}else{""}
      set text(lang:k)
      field(labs.at(k),v)
      if has(kw){block(width:100%)[#strong(keys.at(k)) #kw]}
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Appendix],[Apéndice],pt:[Apêndice],fr:[Annexe],it:[Appendice]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Appendix],[Apéndice],pt:[Apêndice],fr:[Annexe],it:[Appendice]) #counter(heading).display("A") #h.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<pdp-art>])
      if not source-only{
        block(width:100%,[
          #strong([#f.supplement #n.]) #p.title
          #linebreak()
          #tr([Insert #f.supplement #n here. Included in the separate #if f.kind==table{[Tables]}else{[Figures]} export.],[Insertar #f.supplement #n aquí. Se incluye en la exportación independiente de #if f.kind==table{[tablas]}else{[figuras]}.])
        ])
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<pdp-art>#if not source-only{block(width:100%,tr([This table is included in the separate Tables export.],[Esta tabla está en la exportación independiente de tablas.]))}])
    }
    if source-only{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<pdp-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if mode not in ("tables","figures") or not query(<pdp-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind)=context{
    for (i,item) in query(<pdp-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:true,align(left,text(size:if kind==image{10pt}else{12pt},[#item.num#[: ]#item.title])))}else{none}
      cap
      if kind==table{item.body}else{align(center,item.body)}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,align(left,text(size:10pt,item.note)))}
      if has(item.footnotes){item.footnotes}
    }
  }
  let license-sheet()={
    title-lines()
    heading(numbering:none,tr([Permission to publish],[Licencia de uso],pt:[Licença de uso],fr:[Licence d’utilisation],it:[Licenza d’uso]))
    if not blind{
      people-info()
      if has(s("rights-declaration")){s("rights-declaration");parbreak()}
      for a in people{
        block(width:100%,breakable:false,[#v(15mm)#line(length:70%,stroke:.5pt)#linebreak()#a.name])
      }
      if has(m("date")){m("date")}
    }
  }
  if mode=="title-page"{
    title-lines()
    if not blind{
      people-info()
      field(tr([Brief CV],[Resumen curricular],pt:[Resumo curricular],fr:[Notice biographique],it:[Curriculum breve]),s("author-biographies"))
    }
  }
  else if mode=="declaration"{license-sheet()}
  else if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    title-lines()
    replay(if mode=="tables"{table}else{image})
    capture({s("body");s("tables");s("figures");appendix()},source-only:true)
  }else{
    title-lines()
    people-info()
    abstracts()
    s("body")
    s("tables")
    s("figures")
    if has(s("conclusions")){heading(tr([Conclusions],[Conclusiones],pt:[Conclusões],fr:[Conclusions],it:[Conclusioni]));s("conclusions")}
    if not blind{
      field(tr([Acknowledgements],[Agradecimientos],pt:[Agradecimentos],fr:[Remerciements],it:[Ringraziamenti]),s("acknowledgements"))
      field(tr([Funding],[Financiamiento],pt:[Financiamento],fr:[Financement],it:[Finanziamento]),s("funding"))
    }
    if has(s("bibliography")){
      heading(numbering:none,tr([References],[Referencias bibliográficas],pt:[Referências],fr:[Références],it:[Riferimenti]))
      render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0pt)
    }
    appendix()
    if not blind{
      if has(s("rights-declaration")){block(width:100%,tr([The permission to publish is in its separate export.],[La licencia de uso está en su exportación independiente.],pt:[A licença está na exportação própria.],fr:[La licence figure dans son exportation distincte.],it:[La licenza è nell’esportazione separata.]))}
      if has(s("author-biographies")){block(width:100%,tr([The brief CV is in the separate author information export.],[El resumen curricular está en la exportación independiente de información de autoría.],pt:[O resumo curricular está na exportação de informações dos autores.],fr:[La notice biographique figure dans l’exportation des informations des auteurs.],it:[Il curriculum breve è nell’esportazione dei dati degli autori.]))}
    }
  }
}
