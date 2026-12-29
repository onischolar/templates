#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let es=m("lang_code",d:"es")=="es"
  let tr(a,b)=if es{a}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let mode=m("document_mode",d:"main")
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:(x:3cm,y:2.5cm),numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:tr("es","en"))
  set par(justify:false,first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20pt,below:15.6pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show footnote.entry:set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show quote.where(block:true):set pad(left:0.5in)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show: oni-figures
  let field(label,c)=if has(c){heading(numbering:none,label);c;parbreak()}
  let abs-for(k)=if k==tr("es","en"){(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let title-for(k)=if k==tr("es","en"){m("title")}else if k=="es"{m("title_es")}else{m("title_en")}
  let keys-for(k)=if k==tr("es","en"){meta.keywords_list.join("; ")}else if k=="es"{m("keywords_es")}else{meta.keywords_en_list.join("; ")}
  let identities()=if not blind{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("orcid",default:"")){block(width:100%,a.orcid)}
    }
  }
  let titles(note:none)={
    set par(first-line-indent:0pt)
    for (i,k) in tr(("es","en"),("en","es")).enumerate(){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,above:6pt,below:10pt,align(center,[#strong(t)#if i==0 and has(note){footnote(note)}]))}
    }
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    for k in tr(("es","en"),("en","es")){
      field(if k=="es"{[Resumen]}else{[Abstract]},abs-for(k))
      if has(keys-for(k)){block(width:100%)[#strong(if k=="es"{[Palabras clave:]}else{[Keywords:]}) #keys-for(k)]}
      
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(tr([Fuentes consultadas],[References]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:15.6pt,entry-spacing:15.6pt)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Anexo],[Appendix]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:tr([Anexo],[Appendix]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }

  let ai=if blind{s("ai-disclosure-blind")}else{s("ai-disclosure")}
  let note=if has(ai){ai}else if m("no_ai",d:false){[No se utilizaron herramientas de inteligencia artificial para la preparación de este artículo.]}
  if mode=="author-info"{
    titles()
    if not blind{
      identities()
      if has(m("postal_address")){field([Dirección postal],m("postal_address"))}
      if has(m("phone")){field([Teléfono],m("phone"))}
      field([Reseña curricular],s("author-bio"))
    }
  }else{
    titles(note:note)
    identities()
    abstracts()
    s("body")
    s("figures")
    s("tables")
    if not blind{
      field([Financiamiento],s("funding"))
      field([Agradecimientos],s("acknowledgements"))
    }
    refs()
    appendix()
    if not blind and (has(s("author-bio")) or has(m("postal_address")) or has(m("phone"))){block(width:100%)[Los datos personales y la reseña curricular se incluyen en la exportación de datos de autoría.]}
  }
}
