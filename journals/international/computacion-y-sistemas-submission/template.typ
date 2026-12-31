#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let l=m("lang",default:"en").split("-").first()
  let tr(es,en)=if l=="es"{es}else{en}
  let blind=m("is_blind",default:false)
  let mode=m("document_mode",default:"main")
  let people=if blind{()}else{m("authors",default:())}
  let title=m("title")
  let other-title=tr(m("title_en"),m("title_es"))
  let af(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:70.9pt,right:70.9pt,top:99.25pt,bottom:113.4pt),numbering:"1",number-align:bottom+center)
  set text(font:("Arial",)+latin-sans,size:10pt,lang:l,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:14.2pt,all:true),leading:1.5pt,spacing:1.5pt)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:18pt,below:12pt,sticky:true)
  show heading:set text(weight:"bold",size:10pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]),numbering:"1")
  show: oni-figures.with(layout:p=>{
    if p.kind in (image,table){
      let cap=if has(p.title){block(width:100%,above:5pt,below:5pt,sticky:p.kind==table,[
        #set text(size:9pt)
        #set par(first-line-indent:0pt,justify:false)
        #strong(p.number). #p.title
      ])}else{none}
      if p.kind==table{cap;p.body}else{p.body;cap}
      if has(p.translated){block(width:100%,p.translated)}
      if has(p.note){block(width:100%,text(size:9pt,p.note))}
      if has(p.footnotes){p.footnotes}
    }else{p.body;if has(p.caption){p.caption};if has(p.note){p.note};p.footnotes}
  })
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set footnote.entry(separator:line(length:35%,stroke:.4pt),indent:0pt)
  show footnote.entry:set text(size:8pt)
  let front()={
    show footnote:f=>context [ (#tr([Nota:],[Note:]) #f.body)]
    show footnote.entry:none
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:5pt)
    block(width:100%,sticky:true,above:0pt,below:9pt,align(center,text(size:14pt,weight:"bold",if l=="es" and has(m("title_en")){m("title_en")}else{title})))
    if people.len()>0{
      let units=people.map(af).flatten().dedup()
      block(width:100%,align(center,{
        for (i,a) in people.enumerate(){
          if i>0{[, ]}
          a.name
          if af(a).len()>0{super(af(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
        }
      }))
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #emph(u)]))}
      let emails=people.map(a=>a.at("email",default:"")).filter(has)
      if emails.len()>0{block(width:100%,align(center,emails.join("; ")))}
      if has(m("correspondence")){block(width:100%,align(center,m("correspondence")))}
      for a in people{
        if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.orcid]))}
      }
    }
  }
  let abstracts()={
    set text(size:9pt)
    set par(first-line-indent:0pt,justify:true,leading:1.35pt,spacing:6pt)
    let ks=m("keywords_list",default:()).join(", ")
    let enks=m("keywords_en_list",default:()).join(", ")
    let esks=m("keywords_es")
    let enabs=if l=="en"{s("abstract")}else{s("abstract-en")}
    let esabs=if l=="es"{s("abstract")}else{s("abstract-es")}
    if has(enabs){block(width:100%,[#strong[Abstract.] #enabs])}
    if has(if l=="en"{ks}else{enks}){block(width:100%)[#strong[Keywords.] #if l=="en"{ks}else{enks}]}
    let st=if l=="es"{title}else{m("title_es")}
    if has(st) and (l!="es" or has(m("title_en"))){block(width:100%,sticky:true,align(center,strong(st)))}
    if has(esabs){block(width:100%,[#strong[Resumen.] #esabs])}
    if has(if l=="es"{ks}else{esks}){block(width:100%)[#strong[Palabras clave.] #if l=="es"{ks}else{esks}]}
  }
  let field(t,v)=if has(v){heading(numbering:none,t);v;parbreak()}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Apéndice],[Appendix]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Apéndice],[Appendix]) #counter(heading).display("A") #h.body])
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode=="editor-suggestion"{
    block(width:100%,align(center,strong(title)))
    if not blind{field(tr([Sugerencia de editor],[Editor suggestion]),s("editor-suggestion"))}
  }else if not (has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("figures")) or has(s("tables")) or has(s("conclusions")) or has(s("acknowledgements")) or has(s("funding")) or has(s("ai-disclosure"))){
    front()
    abstracts()
    if not blind and has(s("editor-suggestion")){block(width:100%,tr([La sugerencia de editor se encuentra en su exportación independiente.],[The editor suggestion is in its separate export.]))}
  }else{
    set page(columns:2)
    set columns(gutter:25.8pt)
    place(top,scope:"parent",float:true,clearance:12pt,front())
    abstracts()
    s("body")
    s("figures")
    s("tables")
    if has(s("conclusions")){heading(tr([Conclusiones],[Conclusions]));s("conclusions")}
    if not blind{
      field(tr([Agradecimientos],[Acknowledgments]),s("acknowledgements"))
      field(tr([Financiamiento],[Funding]),s("funding"))
    }
    field(tr([Uso de inteligencia artificial generativa],[Usage of Generative AI]),s("ai-disclosure"))
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References]))
      render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:14.2pt)
    }
    appendix()
    if not blind and has(s("editor-suggestion")){block(width:100%,tr([La sugerencia de editor se encuentra en su exportación independiente.],[The editor suggestion is in its separate export.]))}
  }
}
