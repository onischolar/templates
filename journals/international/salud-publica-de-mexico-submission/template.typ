#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let mode=m("document_mode",default:"manuscript")
  let blind=m("is_blind",default:false)
  let english=m("lang_code",default:"es")=="en"
  let tr(es,en)=if english {en}else{es}
  let people=if blind{()}else{m("authors",default:())}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:if english{"en"}else{"es"},top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:21.6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:28pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table]),numbering:"I")
  set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){block(width:100%,[#strong[#label:] #value])}
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,strong(t)))}
  let titlepage() = {
    title(m("title"))
    title(m("title_en"))
    pair(tr([Título breve],[Running title]),m("short_title"))
    if not blind {
      for a in people {
        block(width:100%,sticky:true,strong(a.name))
        for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){u.name;parbreak()}}
        if has(a.at("email",default:"")){pair(tr([Correo electrónico],[Email]),a.email)}
      }
      pair(tr([Grados académicos],[Academic degrees]),m("degrees"))
      pair(tr([Correspondencia],[Correspondence]),m("correspondence_address"))
    }
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Referencias],[References]))
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.25in)
  }
  let abstract-parts()={
    if has(s("abstract")) or m("keywords_list",default:()).len()>0 {
      pagebreak(weak:true)
      field(tr([Resumen],[Abstract]),s("abstract"))
      pair(tr([Palabras clave],[Keywords]),m("keywords_list",default:()).join("; "))
    }
    if has(s("abstract-en")) or m("keywords_en_list",default:()).len()>0 {
      pagebreak(weak:true)
      title(m("title_en"))
      field([Abstract],text(lang:"en",s("abstract-en")))
      pair([Keywords],m("keywords_en_list",default:()).join("; "))
    }
  }
  let arts-n(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record(f, mark:false)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=arts-n(f)
    let lab=numbering(f.numbering,n)
    pdf.artifact([#metadata((kind:f.kind,lab:lab,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<spm-art>])
    if mark {block(width:100%)[#f.supplement #lab: #tr([se presenta en el archivo independiente de cuadros o figuras.],[available in the separate table or figure export.])]}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,lab:none,supplement:tr([Cuadro],[Table]),body:t,title:none,translated:none,note:none,footnotes:none))<spm-art>])
  let replay(kind)=context {
    for (i,item) in query(<spm-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0 or mode not in ("tables","figures"){pagebreak(weak:true)}
      let cap=if item.lab!=none{block(width:100%,sticky:kind==table,[#strong[#item.supplement #item.lab.] #if has(item.title){item.title}])}
      if kind==table {cap;item.body}else{align(center,item.body);cap}
      if has(item.translated){item.translated}
      if has(item.note){item.note}
      if has(item.footnotes){item.footnotes}
    }
  }
  let source()={
    s("body")
    s("tables")
    s("figures")
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>[#tr([Apéndice],[Appendix]) #numbering("A.1",..n.pos())],supplement:tr([Apéndice],[Appendix]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      it
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode in ("tables","figures"){
    show footnote.entry:entry=>context{if not query(<spm-source-footnote>).any(m=>m.value==entry.note.location()){entry}}
    title(m("title"))
    replay(if mode=="tables"{table}else{image})
    {
      show figure:f=>if (mode=="tables" and f.kind==table) or (mode=="figures" and f.kind==image){record(f)}
      show table:t=>if mode=="tables"{record-table(t)}
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<spm-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({source();appendix()})
    }
  } else {
    titlepage()
    abstract-parts()
    if has(s("body")) {pagebreak(weak:true)}
    {
      show figure:f=>if f.kind in (image,table){record(f,mark:true)}else{f}
      show table:t=>pdf.artifact({record-table(t);block(width:100%)[#tr([Cuadro: disponible en el archivo independiente de cuadros.],[Table: available in the separate table export.])]})
      source()
    }
    if not blind{
      field(tr([Agradecimientos],[Acknowledgements]),s("acknowledgements"))
      field(tr([Financiamiento],[Funding]),s("funding"))
      field(tr([Conflicto de intereses],[Conflicts of interest]),s("conflict-of-interest"))
    }
    field(tr([Declaración de uso de IA],[AI use declaration]),s("ai-disclosure"))
    refs()
    {
      show figure:f=>if f.kind in (image,table){record(f,mark:true)}else{f}
      show table:t=>pdf.artifact({record-table(t);block(width:100%)[#tr([Cuadro: disponible en el archivo independiente de cuadros.],[Table: available in the separate table export.])]})
      appendix()
    }
    if mode!="text-only"{replay(table);replay(image)}
  }
}
