#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let l=m("lang",default:"es-MX").split("-").first()
  let tr(es,en,pt)=if l=="en"{en}else if l=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let mode=m("document_mode",default:"main")
  let authors=if blind{()}else{m("authors",default:())}
  let title=m("title")
  let titles=(es:if l=="es"{title}else{m("title_es")},en:if l=="en"{title}else{m("title_en")},pt:if l=="pt"{title}else{""})
  let keys(k)=if k==l{m("keywords_list",default:()).join(", ")}else if k=="en"{m("keywords_en_list",default:()).join(", ")}else{m("keywords_"+k)}
  let abs(k)=if k==l{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let absnames=(es:[Resumen],en:[Abstract],pt:[Resumo])
  let keynames=(es:[Palabras clave:],en:[Keywords:],pt:[Palavras-chave:])
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(y:25mm,x:30mm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:l,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:14.7pt)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else if n.pos().len()<=3{numbering("1.1",..n.pos())}else{[]})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:16.7pt,below:8.7pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show: oni-figures
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show quote.where(block:true):q=>block(width:100%,inset:(left:1cm),q.body)
  let field(label,v)=if has(v){heading(numbering:none,label);v}
  let title-lines()={
    for k in (l,..("es","en").filter(x=>x!=l)){
      if has(titles.at(k)){
        block(width:100%,above:6pt,below:6pt,sticky:true,align(center,text(weight:"bold",lang:k,titles.at(k))))
      }
    }
  }
  let author-lines(full:false)=if not blind{
    for a in authors{
      block(width:100%,sticky:true,align(center,a.name))
      for u in a.at("affiliation_list",default:()){
        if has(u.at("name",default:"")){block(width:100%,align(center,u.name))}
      }
      if full{
        if has(a.at("email",default:"")){block(width:100%)[#tr([Correo electrónico:],[Email:],[E-mail:]) #a.email]}
        if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
      }
    }
    if full and has(m("academic_details")){block(width:100%,m("academic_details"))}
    if full and has(m("correspondence")){block(width:100%)[#tr([Correspondencia:],[Correspondence:],[Correspondência:]) #m("correspondence")]}
  }
  let abstracts()={
    for k in (l,..("es","en").filter(x=>x!=l)){
      let a=abs(k)
      let ks=keys(k)
      if has(a) or has(ks){
        set text(lang:k)
        if has(a){
          block(width:100%,sticky:true,strong(absnames.at(k)))
          a
          parbreak()
        }
        if has(ks){block(width:100%)[#strong(keynames.at(k)) #ks]}
      }
    }
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none,tr([Referencias],[References],[Referências]))
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1.27cm)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Anexo],[Appendix],[Anexo]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Anexo],[Appendix],[Anexo]) #counter(heading).display("A") #h.body])
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let author-data()={
    title-lines()
    heading(numbering:none,tr([Datos de autores],[Author information],[Dados dos autores]))
    author-lines(full:true)
  }
  let acknow()={
    title-lines()
    if not blind{
      field(tr([Agradecimientos],[Acknowledgements],[Agradecimentos]),s("acknowledgements"))
      field(tr([Financiamiento],[Funding],[Financiamento]),s("funding"))
    }
  }
  if mode=="authors"{author-data()}
  else if mode=="acknowledgements"{acknow()}
  else{
    title-lines()
    author-lines()
    abstracts()
    s("body")
    s("figures")
    s("tables")
    field(tr([Consideraciones finales],[Final considerations],[Considerações finais]),s("conclusions"))
    if has(m("ai_disclosure")){field(tr([Declaración de uso de IA],[AI use declaration],[Declaração de uso de IA]),m("ai_disclosure"))}
    if not blind and (has(s("acknowledgements")) or has(s("funding"))){
      block(width:100%,tr([Los agradecimientos y el financiamiento se presentan en la exportación de Agradecimientos.],[Acknowledgements and funding are in the separate Acknowledgements export.],[Os agradecimentos e o financiamento estão na exportação separada de Agradecimentos.]))
    }
    refs()
    appendix()
  }
}
