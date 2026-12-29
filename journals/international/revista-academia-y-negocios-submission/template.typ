#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let code=m("lang_code",d:"es")
  let primary=if code in ("es","en"){code}else{"en"}
  let es=primary=="es"
  let pt=code=="pt"
  let tr(a,b,c:none)=if es{a}else if pt and c!=none{c}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let mode=m("document_mode",d:"main")
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:(left:79pt,right:62pt,top:67pt,bottom:60pt),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:code)
  set par(justify:true,first-line-indent:0pt,leading:3.87pt,spacing:13.87pt)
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
  show: oni-figures.with(layout:p=>{
    let caption=if has(p.title){block(width:100%,sticky:p.kind==table,above:6pt,below:6pt,{
      set text(size:11pt)
      set align(left)
      if p.kind==table{strong([#p.number. #p.title])}else{[#strong[#p.number.] #p.title]}
      if has(p.translated){linebreak();p.translated}
    })}
    if p.kind==table{caption;p.body}else{align(center,p.body);caption}
    if has(p.note){block(width:100%,text(size:11pt,p.note))}
    if has(p.footnotes){p.footnotes}
  })
  let field(label,c)=if has(c){heading(numbering:none,label);c;parbreak()}
  let abs-for(k)=if k==primary{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let title-for(k)=if k==primary{m("title")}else if k=="es"{m("title_es")}else{m("title_en")}
  let key-for(k)=if k==primary{meta.keywords_list.join("; ")}else if k=="es"{m("keywords_es")}else{meta.keywords_en_list.join("; ")}
  let identities()=if not blind{
    for a in people{
      block(width:100%,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("orcid",default:"")){block(width:100%,a.orcid)}
    }
    if has(m("author_postal_addresses")){block(width:100%)[#tr([Direcciones postales:],[Postal addresses:]) #m("author_postal_addresses")]}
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
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:3.87pt,entry-spacing:3.87pt)
  }

  let titles()=for k in ("en","es"){
    let t=title-for(k)
    if has(t){block(width:100%,sticky:true,above:6pt,below:6pt,text(size:14pt,weight:"bold",t))}
  }
  let front()={
    titles()
    identities()
    if has(m("article_type")){
      let kind=m("article_type")
      block(width:100%)[#tr([Tipo:],[Type:]) #if es{("Research article":[Artículo de investigación], "Literature review":[Revisión de literatura], "Case study":[Estudio de caso]).at(kind,default:kind)}else{kind}]
    }
  }
  let parts=(("purpose",[Propósito:],[Purpose:]),("methods",[Metodología:],[Methodology:]),("results",[Resultados:],[Results:]),("implications",[Implicaciones:],[Implications:]),("originality",[Originalidad:],[Originality:]),("limitations",[Limitaciones:],[Research limitations:]),("social-implications",[Implicaciones sociales:],[Social implications:]))
  let abstract(k)={
    let a=abs-for(k)
    let keys=key-for(k)
    if has(a) or has(keys) or parts.any(p=>has(s("abstract-"+k+"-"+p.first())) or (k==primary and has(s("abstract-"+p.first())))){
      block(width:100%,sticky:true,above:12pt,below:6pt,strong(if k=="es"{[RESUMEN]}else{[ABSTRACT]}))
      if has(a){a;parbreak()}
      for (p,sp,en) in parts{
        let c=(if k==primary{s("abstract-"+p)}else{none},s("abstract-"+k+"-"+p)).filter(has).join([ ])
        if has(c){block(width:100%)[#strong(if k=="es"{sp}else{en}) #c]}
      }
      if has(keys){block(width:100%)[#strong(if k=="es"{[Palabras clave:]}else{[Keywords:]}) #keys]}
    }
  }
  front()
  abstract("en")
  abstract("es")
  s("body")
  s("figures")
  s("tables")
  field(tr([Declaración de conflictos de interés],[Declaration of conflicts of interest]),if blind{s("conflict-of-interest-blind")}else{s("conflict-of-interest")})
  if not blind{
    field(tr([Financiamiento],[Funding]),s("funding"))
    field(tr([Agradecimientos],[Acknowledgements]),s("acknowledgements"))
  }
  field(tr([Uso de inteligencia artificial],[Use of artificial intelligence]),if blind{s("ai-disclosure-blind")}else{s("ai-disclosure")})
  if not blind{field(tr([Contribución de los autores],[Author contributions]),s("author-contributions"))}
  refs()
  appendix()
}
