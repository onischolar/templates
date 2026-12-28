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
    if mode=="final-text" and p.kind==image{
      block(width:100%,sticky:true)[#p.captions — #tr("La imagen figura en la exportación de figuras y tablas.","The image is in the figures and tables export.","A imagem está na exportação de figuras e tabelas.")]
      if has(p.note){block(width:100%,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:if m("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt)
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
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
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,strong(t)))}
  let titles()={

    let eng=if lang=="en"{m("title")}else{m("title_en")}
    let spa=if lang=="es"{m("title")}else{m("title_es")}
    let por=if lang=="pt"{m("title")}else{""}
    title(spa)
    if spa!=eng{title(eng)}
    if por!=eng and por!=spa{title(por)}
    if not has(eng) and not has(spa) and not has(por){title(m("title"))}
  }
  let field(label,value)=if has(value){block(width:100%,sticky:true,above:6pt,below:4pt,strong(label));value;parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let people-info()=if people.len()>0{
    block(width:100%,align(center,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))
    for (i,u) in orgs.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #emph(u)]))}
    for a in people{
      if has(a.at("orcid",default:"")){block(width:100%,align(center,[#a.name: ORCID #a.orcid]))}
      if a.at("corresponding",default:false) and has(a.at("email",default:"")){block(width:100%,align(center,[#text("*") #tr([Autor de correspondencia:],[Corresponding author:],[Autor correspondente:]) #a.email]))}
    }
  }
  let merge(a,b)={if has(a){a};if has(b) and b!=a{if has(a){parbreak()};b}}
  let front()={
    let es-ab=if lang=="es"{merge(s("abstract"),s("abstract-es"))}else{s("abstract-es")}
    let en-ab=if lang=="en"{merge(s("abstract"),s("abstract-en"))}else{s("abstract-en")}
    let es-keys=if lang=="es"{(m("keywords_list",default:()).join(", "),m("keywords_es")).filter(has).dedup().join(", ")}else{m("keywords_es")}
    let en-keys=if lang=="en"{(m("keywords_list",default:())+m("keywords_en_list",default:())).dedup()}else{m("keywords_en_list",default:())}
    if has(es-ab) or has(es-keys){
      pagebreak(weak:true)
      field([Resumen],es-ab)
      if has(es-keys){block(width:100%)[#strong[Palabras clave:] #es-keys]}
    }
    if has(en-ab) or has(en-keys){
      pagebreak(weak:true)
      title(if lang=="en"{m("title")}else{m("title_en")})
      field([Abstract],if has(en-ab){text(lang:"en",en-ab)})
      if has(en-keys){block(width:100%)[#strong[Keywords:] #en-keys.join(", ")]}
    }
  }
  let authorfile()=if not blind{
    set par.line(numbering:none)
    titles()
    people-info()
    field(tr([Carta de presentación],[Cover letter],[Carta]),s("cover-letter"))
    field(tr([Carta de originalidad y no duplicidad],[Originality letter],[Carta de originalidade]),s("originality-letter"))
    field(tr([Cesión de derechos],[Rights letter],[Cessão de direitos]),s("rights-letter"))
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
    pdf.artifact([#metadata((kind:f.kind,lab:lab,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rmcp-art>])
  }
  let record-table(t)={
    pdf.artifact([#metadata((kind:table,lab:none,supplement:tr([Cuadro],[Table],[Tabela]),body:t,title:none,translated:none,note:none,footnotes:none))<rmcp-art>])
  }
  let replay()=context{
    let items=query(<rmcp-art>).map(x=>x.value)
    for (i,item) in items.enumerate(){
      if item.kind==table{
        let ctr=counter("rmcp-note-"+str(i))
        ctr.update(0)
        {
          show footnote:n=>context{
            ctr.step()
            context{
              let k=ctr.get().first()
              [#metadata((group:i,index:k,body:n.body))<rmcp-note>#super(str(k))]
            }
          }
          if item.lab!=none{block(width:100%,sticky:true,above:9pt,below:6pt,[#strong[#item.supplement #item.lab.] #item.title])}
          item.body
          if has(item.translated){block(width:100%,item.translated)}
          if has(item.note){block(width:100%,item.note)}
          if has(item.footnotes){item.footnotes}
        }
        context{
          for n in query(<rmcp-note>).map(v=>v.value).filter(v=>v.group==i){
            block(width:100%,above:4pt,below:4pt)[#super(str(n.index)) #n.body]
          }
        }
      }else{
        block(width:100%,sticky:true,align(center,item.body))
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
  else if mode=="artwork"{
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
    titles()
    people-info()
    if not blind and mode!="complete" and (has(s("cover-letter")) or has(s("originality-letter")) or has(s("rights-letter"))){
      block(width:100%,tr([Las cartas se encuentran en la exportación «Carta y datos de autoría».],[The letters are available in the Author information export.],[As cartas estão na exportação Dados de autoria.]))
    }
    front()
    if has(s("body")){pagebreak(weak:true)}
    s("body")
    s("tables")
    s("figures")
    field(tr([Conclusiones e implicaciones],[Conclusions and implications],[Conclusões]),s("conclusions"))
    appendix()
    if (not blind and has(s("acknowledgements"))) or has(s("conflicts")){
      pagebreak(weak:true)
      if not blind{field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))}
      field(tr([Conflicto de interés],[Conflict of interest],[Conflito de interesse]),s("conflicts"))
    }
    if has(s("bibliography")){
      pagebreak(weak:true)
      heading(numbering:none,tr([Literatura citada],[Literature cited],[Literatura citada]))
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
    }
    if not blind and mode=="complete"{
      pagebreak(weak:true)
      authorfile()
    }
  }
}
