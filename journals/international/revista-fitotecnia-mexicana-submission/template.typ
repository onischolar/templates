#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"es-MX").split("-").first()
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  show: oni-figures.with(layout:p=>{
    if mode=="main" and p.kind==image{
      pdf.artifact([#metadata((kind:p.kind,lab:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rfm-main-art>])
      block(width:100%,sticky:true)[#p.captions — #tr("La figura y su leyenda se incluyen al final del manuscrito.","The figure and legend are included at the end of the manuscript.","A figura e a legenda são incluídas no final do manuscrito.")]
    }else{oni-figure-layout(p)}
  })
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(top:30mm,left:20mm,right:20mm,bottom:20mm),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:9pt,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):it=>block(width:100%,sticky:true,above:27.6pt,below:15.6pt,align(center,upper(it.body)))
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table],[Tabela]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:4pt,y:3pt),stroke:(_,y)=>if y==0{(top:0.5pt,bottom:0.5pt)})
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,strong(upper(t))))}
  let titles()={

    let eng=if lang=="en"{m("title")}else{m("title_en")}
    let spa=if lang=="es"{m("title")}else{m("title_es")}
    let por=if lang=="pt"{m("title")}else{""}
    title(spa)
    if spa!=eng{title(eng)}
    if por!=eng and por!=spa{title(por)}
    if not has(eng) and not has(spa) and not has(por){title(m("title"))}
  }
  let field(label,value,chapter:false)=if has(value){
    let label-body=strong(upper(label))
    block(width:100%,sticky:true,above:6pt,below:4pt,if chapter{align(center,label-body)}else{label-body})
    value
    parbreak()
  }
  let units(a)=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let people-info()=if people.len()>0{
    block(width:100%,align(center,people.map(a=>[#a.name#if units(a).len()>0 and orgs.len()>1{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))
    for (i,u) in orgs.enumerate(){block(width:100%,align(center,[ #if orgs.len()>1{super(str(i+1))} #u]))}
    for a in people{
      if has(a.at("orcid",default:"")){block(width:100%,align(center,[#a.name: ORCID #a.orcid]))}
      if a.at("corresponding",default:false) and has(a.at("email",default:"")){block(width:100%,align(center,[#text("*") #tr([Autor de correspondencia:],[Corresponding author:],[Autor correspondente:]) #a.email]))}
    }
  }
  let merge(a,b)={if has(a){a};if has(b) and b!=a{if has(a){parbreak()};b}}
  let front()={
    set par(first-line-indent:0pt)
    let es-ab=if lang=="es"{merge(s("abstract"),s("abstract-es"))}else{s("abstract-es")}
    let en-ab=if lang=="en"{merge(s("abstract"),s("abstract-en"))}else{s("abstract-en")}
    let pt-ab=if lang=="pt"{merge(s("abstract"),s("abstract-pt"))}else{s("abstract-pt")}
    let es-keys=if lang=="es"{(m("keywords_list",default:()).join(", "),m("keywords_es")).filter(has).dedup().join(", ")}else{m("keywords_es")}
    let en-keys=if lang=="en"{(m("keywords_list",default:())+m("keywords_en_list",default:())).dedup()}else{m("keywords_en_list",default:())}
    let pt-keys=if lang=="pt"{(m("keywords_list",default:()).join(", "),m("keywords_pt")).filter(has).dedup().join(", ")}else{m("keywords_pt")}
    let esp()={field([RESUMEN],if has(es-ab){text(lang:"es",es-ab)},chapter:true);if has(es-keys){block(width:100%)[#strong[Palabras clave:] #es-keys]}}
    let eng()={field([SUMMARY],if has(en-ab){text(lang:"en",en-ab)},chapter:true);if has(en-keys){block(width:100%)[#strong[Index words:] #en-keys.join(", ")]}}
    let por()={field([Resumo],if has(pt-ab){text(lang:"pt",pt-ab)},chapter:true);if has(pt-keys){block(width:100%)[#strong[Palavras-chave:] #pt-keys]}}
    if lang=="en"{eng();esp()}else{esp();eng()}
  }
  let authorfile()=if not blind{
    titles()
    people-info()
    field(tr([Carta de presentación],[Cover letter],[Carta]),s("cover-letter"))
    field(tr([Evaluadores sugeridos],[Suggested reviewers],[Revisores]),s("reviewer-suggestions"))
    for a in people{
      v(16mm)
      line(length:60mm,stroke:0.6pt)
      block(width:100%,a.name)
    }
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let lab=numbering(f.numbering,n)
    pdf.artifact([#metadata((kind:f.kind,lab:lab,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rfm-art>])
  }
  let record-table(t)={
    pdf.artifact([#metadata((kind:table,lab:none,supplement:tr([Cuadro],[Table],[Tabela]),body:t,title:none,translated:none,note:none,footnotes:none))<rfm-art>])
  }
  let replay()=context{
    let items=query(<rfm-art>).map(x=>x.value)
    for (i,item) in items.enumerate(){
      if item.kind==table and mode!="figure-legends"{
        let ctr=counter("rfm-note-"+str(i))
        ctr.update(0)
        {
          show footnote:n=>context{
            ctr.step()
            context{
              let k=ctr.get().first()
              [#metadata((group:i,index:k,body:n.body))<rfm-note>#super(str(k))]
            }
          }
          if item.lab!=none{block(width:100%,sticky:true,above:9pt,below:6pt,[#strong[#item.supplement #item.lab.] #item.title])}
          item.body
          if has(item.translated){block(width:100%,item.translated)}
          if has(item.note){block(width:100%,item.note)}
          if has(item.footnotes){item.footnotes}
        }
        context{
          for n in query(<rfm-note>).map(v=>v.value).filter(v=>v.group==i){
            block(width:100%,above:4pt,below:4pt)[#super(str(n.index)) #n.body]
          }
        }
      }else if item.kind==image and mode!="tables"{
        if mode!="figure-legends"{block(width:100%,sticky:true,align(center,item.body))}
        if item.lab!=none{block(width:100%,above:5pt,below:4pt)[#strong[#item.supplement #item.lab.] #item.title]}
        if has(item.translated){block(width:100%,item.translated)}
        if has(item.note){block(width:100%,item.note)}
        if has(item.footnotes){item.footnotes}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Appendix])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context align(center,[#tr([Apéndice],[Appendix],[Apêndice]) #counter(heading).display("A") #it.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode=="authors"{if blind{titles()}else{authorfile()}}
  else if mode in ("artwork","figure-legends","tables"){
    set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
    show footnote.entry:_=>[]
    titles()
    replay()
    {
      show figure:f=>if f.kind in (table,image){record(f)}else{none}
      show table:record-table
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:none
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({s("body");s("tables");s("figures");appendix()})
    }
  }else{
    set page(numbering:none)
    titles()
    people-info()
    if has(m("short_title")){block(width:100%,align(center,[#tr([Título breve:],[Running title:],[Título curto:]) #m("short_title")]))}
    if has(s("body")) or has(s("abstract")) or has(s("abstract-en")) or has(s("abstract-es")) or has(s("bibliography")) or has(s("appendix")){
      pagebreak(weak:true)
      counter(page).update(1)
      set page(numbering:"1",number-align:bottom+center)
      front()
      s("body")
      s("tables")
      s("figures")
      field(tr([Conclusiones],[Conclusions],[Conclusões]),s("conclusions"),chapter:true)
      if not blind{field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"),chapter:true)}
      if has(s("bibliography")){
        heading(numbering:none,tr([Bibliografía],[Bibliography],[Bibliografia]))
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
      }
      appendix()
      if mode=="main" and not blind and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){
        block(width:100%,tr([La carta y los evaluadores sugeridos están en la exportación Carta de presentación.],[The cover letter and suggested reviewers are in the Cover letter export.],[A carta e os revisores estão na exportação Carta.]))
      }
      if mode=="main"{
        context{
          let items=query(<rfm-main-art>).map(x=>x.value)
          for item in items{
            pagebreak(weak:true)
            block(width:100%,align(center,item.body))
          }
          if items.len()>0{
            pagebreak(weak:true)
            heading(numbering:none,tr([Leyendas de figuras],[Figure legends],[Legendas de figuras]))
            for item in items{
              block(width:100%,sticky:true,above:10pt,below:4pt,strong[#item.lab. #item.title])
              if has(item.translated){block(width:100%,item.translated)}
              if has(item.note){block(width:100%,item.note)}
              if has(item.footnotes){item.footnotes}
            }
          }
        }
      }
    }
    if not blind and mode=="complete" and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){pagebreak(weak:true);authorfile()}
    if not has(s("body")) and not has(s("abstract")) and not has(s("bibliography")) and mode=="main" and not blind and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){
      block(width:100%,tr([La carta y los evaluadores sugeridos están en la exportación Carta de presentación.],[The cover letter and suggested reviewers are in the Cover letter export.],[A carta e os revisores estão na exportação Carta.]))
    }
  }
}
