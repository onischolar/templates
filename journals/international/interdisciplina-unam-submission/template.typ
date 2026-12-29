#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let code=m("lang_code",d:"es")
  let es=code=="es"
  let pt=code=="pt"
  let tr(a,b,c:none)=if es{a}else if pt and c!=none{c}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let mode=m("document_mode",d:"main")
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:code)
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20pt,below:10pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.5pt,spacing:3pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],c:[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],c:[Tabela]))
  show: oni-figures
  let field(label,c)=if has(c){heading(numbering:none,label);c;parbreak()}
  let abs-for(k)=if k==code{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let title-for(k)=if k==code{m("title")}else if k=="es"{m("title_es")}else{m("title_en")}
  let key-for(k)=if k==code{meta.keywords_list.join("; ")}else if k=="es"{m("keywords_es")}else if k=="en"{meta.keywords_en_list.join("; ")}else{""}
  let identities()=if not blind{
    for a in people{
      block(width:100%,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("orcid",default:"")){block(width:100%,a.orcid)}
    }
    if has(m("academic_degree")){block(width:100%)[#tr([Grado académico:],[Academic degree:],c:[Grau acadêmico:]) #m("academic_degree")]}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Anexo],[Appendix],c:[Apêndice]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:tr([Anexo],[Appendix],c:[Apêndice]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(tr([Referencias bibliográficas],[References],c:[Referências bibliográficas]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:8.7pt,entry-spacing:8.7pt)
  }

  let front()={
    for k in (code,"en","es").dedup(){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,above:6pt,below:12pt,align(left,strong(t)))}
    }
    identities()
    for k in (code,"en","es","pt").dedup(){
      field(if k=="es"{[Resumen]}else if k=="pt"{[Resumo]}else{[Abstract]},abs-for(k))
      let keys=key-for(k)
      if has(keys){block(width:100%)[#strong(if k=="es"{[Palabras clave:]}else if k=="pt"{[Palavras-chave:]}else{[Keywords:]}) #keys]}
    }
  }
  let art(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let table-kind=f.kind==table
    let label=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((label:label,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,table-kind:table-kind))<inter-art>])
    if mode=="main"{block(width:100%)[#if table-kind{tr([Tabla],[Table],c:[Tabela])}else{tr([Figura],[Figure],c:[Figura])} #label. #data.title — #tr([se entrega en el archivo de figuras y tablas.],[submitted in the Figures and tables export.],c:[enviada no arquivo de figuras e tabelas.])]}
  }
  let capture(c,source-only:false)={
    show figure.where(kind:image):art
    show figure.where(kind:table):art
    show table:t=>{
      pdf.artifact([#metadata((label:none,body:t,title:none,translated:none,note:none,footnotes:none,table-kind:true))<inter-art>#if not source-only{block(width:100%,tr([La tabla se entrega en el archivo de figuras y tablas.],[The table is submitted in the Figures and tables export.],c:[A tabela é enviada no arquivo de figuras e tabelas.]))}])
    }
    if source-only{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(c)
    }else{c}
  }
  show footnote.entry:e=>context if mode!="artwork" or not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let mainbody()={
    s("body")
    s("figures")
    s("tables")
    if not blind{field(tr([Financiamiento],[Funding],c:[Financiamento]),s("funding"));field(tr([Agradecimientos],[Acknowledgements],c:[Agradecimentos]),s("acknowledgements"))}
    refs()
    appendix()
  }
  if mode=="complete"{front();mainbody()}
  else if mode=="main"{front();capture(mainbody())}
  else{
    block(width:100%,strong(meta.title))
    capture({s("body");s("figures");s("tables");appendix()},source-only:true)
    context{
      for p in query(<inter-art>).map(x=>x.value){
        let label=if p.table-kind{tr([Tabla],[Table],c:[Tabela])}else{tr([Figura],[Figure],c:[Figura])}
        if p.table-kind{block(width:100%,sticky:true)[ #if has(p.title){[#strong[#label #p.label.] #p.title]}]}
        align(center,p.body)
        if not p.table-kind{block(width:100%)[ #if has(p.title){[#strong[#label #p.label.] #p.title]}]}
        if has(p.translated){p.translated}
        if has(p.note){p.note}
        if has(p.footnotes){p.footnotes}
      }
    }
  }
}
