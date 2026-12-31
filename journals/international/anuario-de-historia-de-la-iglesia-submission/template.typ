#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=meta.at("document_part",default:"main")
  let people=if named{meta.authors}else{()}
  let tr(es,en)=if meta.lang_code=="es"{es}else{en}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:1.8pt,spacing:1.8pt,first-line-indent:(amount:1em,all:true),justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show heading:set par(first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show quote.where(block:true):set text(size:10pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt)
  let section(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let supp()={
    s("supplement")
    s("supplementary")
  }
  if mode=="supplement"{
    heading(tr([Material complementario],[Supplementary material]))
    supp()
    return
  }
  let es-title=if meta.lang_code=="es"{meta.title}else{m("title_es")}
  let en-title=if meta.lang_code=="en"{meta.title}else{m("title_en")}
  let title-line(t)=if has(t){block(width:100%,below:6pt,align(center,text(weight:"bold",size:12pt,t)))}
  title-line(es-title)
  if en-title!=es-title{title-line(en-title)}
  if meta.title not in (es-title,en-title){title-line(meta.title)}
  if named{
    block(width:100%,align(center,people.map(a=>a.name).join([, ])))
    for a in people{
      for u in a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup(){block(width:100%,align(center,u))}
      let email=a.at("email",default:"")
      if has(email){block(width:100%,align(center,email))}
    }
  }
  let abstract-es=((if meta.lang_code=="es"{s("abstract")}else{none},s("abstract-es")).filter(has).dedup()).join(parbreak())
  let abstract-en=((if meta.lang_code=="en"{s("abstract")}else{none},s("abstract-en")).filter(has).dedup()).join(parbreak())
  if has(abstract-es){heading[Resumen];abstract-es;parbreak()}
  let kw-es=if meta.lang_code=="es"{meta.keywords_list.join(", ")}else{m("keywords_es")}
  if has(kw-es){block(width:100%,[*Palabras clave:* #kw-es])}
  if has(abstract-en){heading[Abstract];abstract-en;parbreak()}
  let kw-en=if meta.lang_code=="en"{meta.keywords_list.join(", ")}else{m("keywords_en")}
  if has(kw-en){block(width:100%,[*Keywords:* #kw-en])}
  if meta.lang_code not in ("es","en") and has(s("abstract")){heading(tr([Resumen],[Abstract]));s("abstract")}
  s("body")
  s("figures")
  s("tables")
  if has(s("appendix")){{set heading(numbering:"A.1",supplement:tr([Anexo],[Appendix]));counter(heading).update(0);s("appendix")}}
  if named{
    section(tr([Agradecimientos],[Acknowledgements]),"acknowledgements")
    section(tr([Financiación],[Funding]),"funding")
  }
  section(tr([Declaración de uso de IA],[AI disclosure]),if named{"ai-use"}else{"ai-use-blind"})
  if has(s("archival-sources")) or has(s("bibliography")) or has(s("bib_manual")){
    heading(tr([Referencias],[References]))
    if has(s("archival-sources")){heading(level:2,tr([Fuentes primarias],[Primary sources]));s("archival-sources")}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(level:2,tr([Fuentes secundarias],[Secondary sources]))
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:0.5in)}
      else{s("bib_manual")}
    }
  }
  if has(s("supplement")) or has(s("supplementary")){
    if mode=="complete"{heading(tr([Material complementario],[Supplementary material]));supp()}
    else{block(width:100%,tr([El material complementario se entrega como anexo electrónico. Seleccione «Material complementario» para exportarlo.],[Supplementary material is submitted as an electronic appendix. Select Electronic supplement to export it.]))}
  }
}
