#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let en=m("lang",default:"en").split("-").first()=="en"
  let tr(es,eng)=if en{eng}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  let unit(a)=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(unit).flatten().dedup()
  show: oni-figures.with(layout:p=>{
    let caption=if has(p.translated){
      block(width:100%,sticky:p.above, [#p.number #if en{p.title;text(" / ");p.translated}else{p.translated;text(" / ");p.title}])
    }else{p.caption}
    if p.above{caption;p.body}else{p.body;caption}
    if has(p.note){block(width:100%,text(size:8pt,p.note))}
    p.footnotes
  })
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:30mm,y:24.9mm),numbering:"1",number-align:bottom+right)
  set text(font:("Calibri",)+latin-sans,size:9.5pt,lang:tr("es","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:18pt,all:true),leading:(9.5pt*0.15),spacing:(9.5pt*0.15+4pt))
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set block(width:100%,above:14pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(fill:rgb("#1B3A5C"),weight:"bold",size:10.5pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set block(above:8pt,below:3pt)
  show heading.where(level:3):set text(size:9.5pt,style:"italic")
  show heading.where(level:4):set text(size:9.5pt,style:"italic")
  show heading.where(level:5):set text(size:9.5pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:9pt,below:9pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let eng=if en{m("title")}else{m("title_en")}
  let esp=if en{m("title_es")}else{m("title")}
  let title()={
    if has(eng){block(width:100%,sticky:true,align(center,text(size:14pt,weight:"bold",eng)))}
    if has(esp) and esp!=eng{block(width:100%,sticky:true,align(center,text(size:12pt,esp)))}
  }
  let field(label,body)=if has(body){block(width:100%,sticky:true,above:7pt,below:4pt,strong(label));body;parbreak()}
  let front()={
    set par(first-line-indent:0pt)
    title()
    if people.len()>0{
      block(width:100%,align(center,people.map(a=>[#a.name#if unit(a).len()>0{super(unit(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]).join([, ])))
      for (i,u) in orgs.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
    }
    let e=if en{s("abstract")}else{s("abstract-en")}
    let es=if en{s("abstract-es")}else{s("abstract")}
    field([Abstract],e)
    field([Resumen],es)
    let ek=if en{m("keywords_list",default:())}else{m("keywords_en_list",default:())}
    let sk=if en{m("keywords_es")}else{m("keywords_list",default:()).join(", ")}
    if has(ek) or has(sk){block(width:100%)[#strong[Keywords: ] #ek.join(", ") #if has(sk){[(#sk)]}]}
  }
  let titlepage(include-manuscript-fields:true)={
    set page(margin:(x:18mm,y:16mm),columns:1)
    set par(first-line-indent:0pt)
    block(width:100%,align(center,text(size:14pt,weight:"bold",[Revista Mexicana de Ingeniería Biomédica])))
    block(width:100%,align(center,strong[Hoja de título / Title page]))
    field([1. Artículo / Article],table(columns:(34%,66%),stroke:0.5pt,[Título en inglés / English title],eng,[Título en español / Spanish title],esp,[Tipo de artículo / Article type],m("article_type")))
    if not blind{
      field([2. Afiliaciones / Affiliations],table(columns:(auto,1fr),stroke:0.5pt,table.header([N.º],[Institución / Institution]),..orgs.enumerate().map(((i,u))=>(str(i+1),u)).flatten()))
      field([3. Autores / Authors],table(columns:(auto,1fr,auto,1fr,1fr,auto),stroke:0.5pt,table.header([N.º],[Nombre / Name],[Af.],[ORCID],[Email],[Corresp.]),..people.enumerate().map(((i,a))=>(str(i+1),a.name,unit(a).map(u=>str(orgs.position(v=>v==u)+1)).join(", "),a.at("orcid",default:""),a.at("email",default:""),if a.at("corresponding",default:false){[X]}else{[]})).flatten()))
      if include-manuscript-fields{
        field([4. Contribución de los autores (CRediT) / Author contributions],s("author-contributions"))
        field([Financiamiento / Funding],s("funding"))
        field([Agradecimientos / Acknowledgements],s("acknowledgements"))
      }
    }
    field([Declaración ética / Ethics statement],s("ethics"))
    field([Conflicto de intereses / Conflict of interest],s("conflicts"))
    if include-manuscript-fields{
      field([Disponibilidad de datos / Data availability],if blind{s("data-availability-blind")}else{s("data-availability")})
    }
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let lab=numbering(f.numbering,n)
    pdf.artifact([#metadata((kind:f.kind,lab:lab,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rmib-art>])
  }
  let record-table(t)={
    pdf.artifact([#metadata((kind:table,lab:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<rmib-art>])
  }
  let replay()=context{
    let items=query(<rmib-art>).map(x=>x.value)
    for (i,item) in items.enumerate(){
      if item.kind==table{
        if item.lab!=none{
          block(width:100%,sticky:true,above:9pt,below:6pt,[#strong[#item.supplement #item.lab.] #if has(item.translated){if en{item.title;text(" / ");item.translated}else{item.translated;text(" / ");item.title}}else{item.title}])
        }
        item.body
        set text(size:8pt)
        if has(item.note){item.note}
        if has(item.footnotes){item.footnotes}
      }else{
        block(width:100%,sticky:true,align(center,item.body))
        if item.lab!=none{block(width:100%,above:5pt,below:4pt)[#strong[#item.supplement #item.lab.] #item.title]}
        if has(item.translated){item.translated}
        if has(item.note){item.note}
        if has(item.footnotes){item.footnotes}
      }
    }
  }
  let coverletter()={
    set page(columns:1,margin:25.4mm)
    set text(size:12pt)
    set par(first-line-indent:0pt)
    title()
    if not blind{
      s("cover-letter")
      v(22mm)
      line(length:65mm,stroke:0.7pt)
      block(width:100%,[Signature / Firma])
      for a in people.filter(a=>a.at("corresponding",default:false)){
        a.name
        parbreak()
      }
      block(width:100%,above:10pt,sticky:true,strong[AUTHOR INFORMATION / INFORMACIÓN DE AUTORES])
      for a in people{
        strong(a.name)
        parbreak()
        for u in unit(a){u;parbreak()}
        if has(a.at("email",default:"")){a.email;parbreak()}
        if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Appendix])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context [Appendix #counter(heading).display("A") #it.body]
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode=="title-page"{titlepage()}
  else if mode=="cover-letter"{coverletter()}
  else if mode=="graphical-abstract"{title();s("graphical-abstract")}
  else{
    if not has(s("body")) and not has(s("bibliography")) and not has(s("appendix")) and not ("cover-letter","graphical-abstract","funding","acknowledgements","author-contributions","ethics","conflicts","data-availability","data-availability-blind","ai-disclosure","tables","figures","conclusions").any(k=>has(s(k))){front();return}
    set page(columns:2)
    place(top,scope:"parent",float:true,front())
    {
      show figure.where(kind:table):record
      show table:record-table
      s("body")
      s("figures")
      s("tables")
      field([CONCLUSIONS],s("conclusions"))
    }
    context{
      if query(<rmib-art>).len()>0{
        set page(columns:1)
        replay()
      }
    }
    if not blind{
      field([FUNDING],s("funding"))
      field([ACKNOWLEDGEMENTS],s("acknowledgements"))
      field([AUTHOR CONTRIBUTIONS (CRediT)],s("author-contributions"))
    }
    field(tr([DISPONIBILIDAD DE DATOS],[DATA AVAILABILITY STATEMENT]),if blind{s("data-availability-blind")}else{s("data-availability")})
    field(tr([DECLARACIÓN DE USO DE INTELIGENCIA ARTIFICIAL],[ARTIFICIAL INTELLIGENCE USE DISCLOSURE]),s("ai-disclosure"))
    if has(s("bibliography")){
      heading(numbering:none)[REFERENCES]
      render-bib(s("bibliography"),size:9pt,leading:1.35pt,entry-spacing:3pt,hanging-indent:18pt)
    }
    appendix()
    if mode=="complete"{
      pagebreak(weak:true)
      titlepage(include-manuscript-fields:false)
      if not blind and has(s("cover-letter")){pagebreak(weak:true);coverletter()}
      if has(s("graphical-abstract")){pagebreak(weak:true);field([Graphical abstract / Resumen gráfico],s("graphical-abstract"))}
    }else{
      if has(s("ethics")) or has(s("conflicts")){block(width:100%)[#tr([Las declaraciones de ética y de conflictos de intereses están en la exportación Hoja de título.],[The ethics and conflict-of-interest statements are included in the Title page export.])]}
      if not blind and has(s("cover-letter")){block(width:100%,tr([La carta de postulación está en la exportación Carta.],[The cover letter is included in the Cover letter export.]))}
      if has(s("graphical-abstract")){block(width:100%)[#tr([El resumen gráfico está disponible en la exportación Resumen gráfico.],[The graphical abstract is available in the Graphical abstract export.])]}
    }
  }
}
