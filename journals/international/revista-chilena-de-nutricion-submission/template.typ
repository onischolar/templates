#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind { ("ai-disclosure","ethics","consent").fold(slots, (out, key) => out + ((key): slots.at(key + "-blind", default: none))) } else { slots }
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],(),[ ])
  let en=m("lang",default:"es-CL").split("-").first()=="en"
  let tr(es,eng)=if en{eng}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  let unit(a)=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(unit).flatten().dedup()
  let span=if en{m("title_es")}else{m("title")}
  let eng=if en{m("title")}else{m("title_en")}
  let es-abstract=if en{s("abstract-es")}else{(s("abstract"),s("abstract-es")).filter(has).join([ ])}
  let en-abstract=if en{(s("abstract"),s("abstract-en")).filter(has).join([ ])}else{s("abstract-en")}
  let es-keywords=if en{m("keywords_es")}else{m("keywords_list",default:()).join("; ")}
  let en-keywords=if en{m("keywords_list",default:()).join("; ")}else{m("keywords_en_list",default:()).join("; ")}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:30mm,right:30mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"es"},top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if m("line_numbers",default:true) and mode!="cover-letter"
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,sticky:true,above:18pt,below:15.6pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set text(size:12pt)
  show table:set par.line(numbering:none)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set par.line(numbering:none)
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:none)
  let line-label(t)={block(width:100%,sticky:true,strong(t))}
  let field(t,v)=if has(v){line-label(t);v;parbreak()}
  let title()={
    if has(span){block(width:100%,sticky:true,strong(span))}
    if has(eng) and eng!=span{block(width:100%,sticky:true,strong(eng))}
  }
  let titlepage()={
    title()
    if people.len()>0{
      block(width:100%,people.map(a=>[#a.name#if unit(a).len()>0{super(unit(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%)[#super(str(i+1)) #u]}
      let cor=people.filter(a=>a.at("corresponding",default:false))
      if cor.len()>0{
        line-label(tr([Autor de correspondencia],[Corresponding author]))
        for a in cor{
          a.name
          parbreak()
          for u in unit(a){u;parbreak()}
          if has(a.at("email",default:"")){a.email;parbreak()}
        }
        if has(m("corresponding_address")){m("corresponding_address");parbreak()}
        if has(m("corresponding_phone")){m("corresponding_phone");parbreak()}
      }
      if has(m("title_degrees")){field(tr([Grados académicos],[Academic degrees]),m("title_degrees"))}
      for a in people{
        if has(a.at("orcid",default:"")){block(width:100%)[#a.name — ORCID: #a.orcid]}
      }
    }
  }
  let abstract-section(t,v,k,lab)={
    if has(v) or has(k){
      pagebreak(weak:true)
      if has(v){field(t,v)}
      if has(k){block(width:100%)[#strong(lab) #k]}
    }
  }
  let capture(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=numbering(f.numbering,..f.counter.at(f.location()))
    pdf.artifact([#metadata((kind:f.kind,num:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rchnut-art>])
  }
  let capture-table(t)={
    pdf.artifact([#metadata((kind:table,num:none,supplement:tr([Tabla],[Table]),body:t,title:none,translated:none,note:none,footnotes:none))<rchnut-art>])
  }
  let figure-label(p)=if p.num!=none{[#p.supplement #p.num]}else{[]}
  let replay()=context{
    let items=query(<rchnut-art>).map(a=>a.value)
    let figures=items.filter(p=>p.kind==image)
    let tables=items.filter(p=>p.kind==table)
    if figures.any(p=>has(p.title) or has(p.translated) or has(p.note) or has(p.footnotes)){
      pagebreak(weak:true)
      heading(tr([Leyendas de figuras],[Figure legends]))
      for p in figures{
        if p.num!=none{
          block(width:100%,sticky:true)[#strong(figure-label(p)) #p.title]
        }
        if has(p.translated){block(width:100%,p.translated)}
        if has(p.note){block(width:100%,p.note)}
        if has(p.footnotes){p.footnotes}
      }
    }
    for p in figures{
      pagebreak(weak:true)
      if p.num!=none{line-label(figure-label(p))}
      align(center,p.body)
    }
    for p in tables{
      pagebreak(weak:true)
      if p.num!=none{
        block(width:100%,sticky:true,below:6pt)[#strong(figure-label(p)). #p.title#if has(p.translated){linebreak();p.translated}]
      }
      {set par.line(numbering:none);p.body}
      if has(p.note){p.note}
      if has(p.footnotes){p.footnotes}
    }
  }
  let coverletter()={
    title()
    if not blind{
      field(tr([Carta de presentación],[Cover letter]),s("cover-letter"))
      field(tr([Revisores sugeridos],[Suggested reviewers]),s("reviewer-suggestions"))
      if people.len()>0{
        for a in people{a.name;parbreak()}
      }
    }
  }
  if mode=="cover-letter"{coverletter();return}
  titlepage()
  let content-present=has(s("body")) or has(s("bibliography")) or has(s("appendix"))
  abstract-section([Resumen],if has(es-abstract){text(lang:"es",es-abstract)},es-keywords,[Palabras clave:])
  abstract-section([Abstract],if has(en-abstract){text(lang:"en",en-abstract)},en-keywords,[Keywords:])
  if content-present or ("introduction","methods","conclusions","funding","acknowledgements","conflicts","ethics","consent","data-availability","data-availability-blind","ai-disclosure","figures","tables","graphical-abstract").any(k=>has(s(k))){
    pagebreak(weak:true)
    {
      show figure:f=>if f.kind in (image,table){capture(f)}else{f}
      show table:capture-table
      if has(s("introduction")){heading(tr([Introducción],[Introduction]));s("introduction")}
      if has(s("methods")) or has(s("ethics")) or has(s("consent")){
        heading(tr([Material y Métodos],[Materials and Methods]))
        s("methods")
        field(tr([Aspectos éticos],[Ethical considerations]),s("ethics"))
        field(tr([Consentimiento informado],[Informed consent]),s("consent"))
      }
      s("body")
      field(tr([Conclusiones],[Conclusions]),s("conclusions"))
      if not blind{
        field(tr([Financiación],[Funding]),s("funding"))
        field(tr([Contribución de los autores],[Author contributions]),s("author-contributions"))
      }
      if (not blind and has(s("acknowledgements"))) or has(s("conflicts")){
        heading(tr([Agradecimientos],[Acknowledgements]))
        if not blind{s("acknowledgements")}
        field(tr([Conflictos de intereses],[Conflicts of interest]),s("conflicts"))
      }
      field(tr([Disponibilidad de datos],[Data availability]),if blind{s("data-availability-blind")}else{s("data-availability")})
      field(tr([Uso de la IA],[Use of AI]),s("ai-disclosure"))
    }
    if has(s("bibliography")){
      heading(tr([Referencias],[References]))
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)
    }
    if has(s("graphical-abstract")){
      pagebreak(weak:true)
      heading(tr([Resumen gráfico],[Graphical abstract]))
      {
        show figure:f=>{
          let p=oni-parts(f)
          if p==none{f}else{
            align(center,p.body)
            if has(p.title){p.title}
            if has(p.translated){p.translated}
            if has(p.note){p.note}
            if has(p.footnotes){p.footnotes}
          }
        }
        s("graphical-abstract")
      }
    }
    if has(s("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Apéndice],[Appendix]))
      show heading.where(level:1):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context [#tr([Apéndice],[Appendix]) #counter(heading).display("A") #h.body]
      }
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      show figure:f=>if f.kind in (image,table){capture(f)}else{f}
      show table:capture-table
      s("appendix")
    }
    {
      show figure:f=>if f.kind in (image,table){capture(f)}else{f}
      show table:capture-table
      s("figures")
      s("tables")
    }
    replay()
  }
  if not blind and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){
    if mode=="complete"{pagebreak(weak:true);coverletter()}
    else{block(width:100%,tr([La carta y los revisores sugeridos están en la exportación Carta de presentación.],[The cover letter and reviewer suggestions are in the Cover letter export.]))}
  }
}
