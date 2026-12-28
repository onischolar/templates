#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"es").split("-").first()
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  show: oni-figures.with(layout:p=>{
    if mode=="main" and p.kind in (table,image){
      block(width:100%,sticky:true)[#p.captions — #tr("Consulte el archivo separado de figuras y tablas.","See the separate figures and tables file.","Consulte o arquivo separado de figuras e tabelas.")]
    }else{oni-figure-layout(p)}
  })
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set par.line(numbering:if m("line_numbers",default:true){"1"}else{none},numbering-scope:"page",number-margin:left,number-align:right,number-clearance:8pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  set heading(numbering:none)
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:12pt,below:12pt)
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,strong(upper(t))))}
  let titles()={

    let eng=if lang=="en"{m("title")}else{m("title_en")}
    let spa=if lang=="es"{m("title")}else{m("title_es")}
    let por=if lang=="pt"{m("title")}else{""}
    if lang=="es"{title(spa);if eng!=spa{title(eng)}}else{title(eng);if spa!=eng{title(spa)}}
    if por!=eng and por!=spa{title(por)}
    if not has(eng) and not has(spa) and not has(por){title(m("title"))}
  }
  let field(label,value)=if has(value){block(width:100%,sticky:true,above:6pt,below:4pt,strong(label));value;parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let people-info()=if people.len()>0{
    let authorline=people.enumerate().map(((i,a))=>[
      #a.name
      #for u in units(a){
        let idx=orgs.position(v=>v==u)+1
        if people.slice(0,i).any(b=>units(b).contains(u)){super(str(idx))}
        else{footnote(u)}
      }
      #if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
    ]).join([, ])
    block(width:100%,align(center,authorline))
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
    let esp()={field([Resumen],if has(es-ab){text(lang:"es",es-ab)});if has(es-keys){block(width:100%)[#strong[Palabras clave:] #es-keys]}}
    let eng()={field([Abstract],if has(en-ab){text(lang:"en",en-ab)});if has(en-keys){block(width:100%)[#strong[Keywords:] #en-keys.join(", ")]}}
    let por()={field([Resumo],if has(pt-ab){text(lang:"pt",pt-ab)});if has(pt-keys){block(width:100%)[#strong[Palavras-chave:] #pt-keys]}}
    if lang=="es"{esp();eng()}else{eng();esp()}
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let lab=numbering(f.numbering,n)
    pdf.artifact([#metadata((kind:f.kind,lab:lab,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rmiq-art>])
  }
  let record-table(t)={
    pdf.artifact([#metadata((kind:table,lab:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<rmiq-art>])
  }
  let replay()=context{
    let items=query(<rmiq-art>).map(x=>x.value)
    for (i,item) in items.enumerate(){
      if item.kind==table and mode!="figure-legends"{
        let ctr=counter("rmiq-note-"+str(i))
        ctr.update(0)
        {
          show footnote:n=>context{
            ctr.step()
            context{
              let k=ctr.get().first()
              [#metadata((group:i,index:k,body:n.body))<rmiq-note>#super(str(k))]
            }
          }
          if item.lab!=none{block(width:100%,sticky:true,above:9pt,below:6pt,[#strong[#item.supplement #item.lab.] #item.title])}
          item.body
          if has(item.translated){block(width:100%,above:3pt,below:3pt,item.translated)}
          if has(item.note){block(width:100%,above:3pt,below:3pt,item.note)}
          if has(item.footnotes){item.footnotes}
        }
        context{
          for n in query(<rmiq-note>).map(v=>v.value).filter(v=>v.group==i){
            block(width:100%,above:4pt,below:4pt)[#super(str(n.index)) #n.body]
          }
        }
      }else if item.kind==image and mode!="tables"{
        if mode!="figure-legends"{block(width:100%,sticky:true,align(center,item.body))}
        if item.lab!=none{block(width:100%,above:5pt,below:4pt)[#strong[#item.supplement #item.lab.] #item.title]}
        if has(item.translated){block(width:100%,above:3pt,below:3pt,item.translated)}
        if has(item.note){block(width:100%,above:3pt,below:3pt,item.note)}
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
  if mode in ("artwork","figure-legends","tables"){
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
    if has(s("abstract")) or has(s("abstract-en")) or has(s("abstract-es")){pagebreak(weak:true);front()}
    if has(s("body")){pagebreak(weak:true)}
    let nc=counter("chungara-endnote")
    let note(n)=context{
      nc.step()
      context{
        let i=nc.get().first()
        [#metadata((index:i,body:n.body))<chungara-note>#super(str(i))]
      }
    }
    {
      show footnote:note
      set par(first-line-indent:(amount:0.5in,all:true))
      show footnote.entry:none
      show table:t=>if mode=="main"{pdf.artifact([#metadata(true)<chungara-raw-table>#block(width:100%,tr([Consulte la tabla en el archivo separado de tablas.],[See this table in the separate table file.],[Consulte a tabela no arquivo separado de tabelas.]))])}else{t}
      s("body")
      s("tables")
      s("figures")
      appendix()
      if mode=="main"{context{
        if query(<chungara-raw-table>).len()>0{
          block(width:100%,tr([Las tablas sin leyenda se incluyen en la exportación Tablas.],[Uncaptioned tables are included in the Tables export.],[As tabelas sem legenda estão na exportação Tabelas.]))
        }
      }}
      if not blind{
        if has(s("acknowledgements")){block(width:100%,above:9pt,below:4pt,sticky:true,emph(tr([Agradecimientos],[Acknowledgments],[Agradecimentos])));s("acknowledgements")}
        if has(s("funding")){block(width:100%,above:9pt,below:4pt,sticky:true,emph(tr([Financiamientos],[Funding],[Financiamentos])));s("funding")}
        field([CRediT],s("author-contributions"))
      }
    }
    if has(s("bibliography")){
      pagebreak(weak:true)
      heading(numbering:none,tr([Referencias Citadas],[Cited References],[Referências Citadas]))
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
    }
    context{
      let notes=query(<chungara-note>).map(v=>v.value)
      if notes.len()>0 or has(s("notes")){
        pagebreak(weak:true)
        heading(numbering:none,tr([Notas],[Notes],[Notas]))
        set text(size:10pt)
        for n in notes{block(width:100%)[#super(str(n.index)) #n.body]}
        if has(s("notes")){s("notes")}
      }
    }
  }
}
