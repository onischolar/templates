#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"es-CR").split("-").first()
  let tr(es,en)=if lang=="en"{en}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  let running=if has(m("short_title")){m("short_title")}else{m("title")}
  let short={
    let selected=()
    for word in running.split(" "){
      if (selected+ (word,)).join(" ").len()>50{if selected.len()>0{break}else{continue}}
      selected.push(word)
    }
    selected.join(" ")
  }
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header-ascent:0.5in,header:context {
    set par(first-line-indent:0pt)
    grid(columns:(1fr,auto),column-gutter:1em,upper(short),counter(page).display())
  })
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]]
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set block(width:100%,sticky:true)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show: oni-figures
  let titled(t)=if has(t){block(width:100%,sticky:true,align(center,strong(t)))}
  let titles()={
    titled(m("title"))
    let other=if lang=="en"{m("title_es")}else{m("title_en")}
    if other!=m("title"){titled(other)}
  }
  let field(label,value)=if has(value){
    heading(numbering:none, label)
    value
  }
  let title-page()={
    set par(first-line-indent:0pt)
    v(3*27.6pt)
    titles()
    if people.len()>0{
      v(27.6pt)
      align(center,{
        for a in people{
          a.name
          parbreak()
          for u in a.at("affiliation_list",default:()){
            if has(u.at("name",default:"")){u.name;parbreak()}
          }
        }
      })
    }
    if has(m("submission_date")){align(center,m("submission_date"))}
    if not blind{
      if has(s("author-note")) or has(s("acknowledgements")) or people.any(a=>has(a.at("email",default:"")) or has(a.at("orcid",default:""))){
        v(27.6pt)
        field(tr([Nota de autor],[Author Note]),s("author-note"))
        for a in people{
          if has(a.at("email",default:"")){[#a.name: #a.email];parbreak()}
          if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
        }
        field(tr([Agradecimientos],[Acknowledgments]),s("acknowledgements"))
      }
    }
  }
  let merge(a,b)={if has(a){a};if has(b) and b!=a{if has(a){parbreak()};b}}
  let front()={
    set par(first-line-indent:0pt)
    let es=if lang=="es"{merge(s("abstract"),s("abstract-es"))}else{s("abstract-es")}
    let en=if lang=="en"{merge(s("abstract"),s("abstract-en"))}else{s("abstract-en")}
    let ek=if lang=="en"{(m("keywords_list",default:())+m("keywords_en_list",default:())).dedup().join(", ")}else{m("keywords_en_list",default:()).join(", ")}
    let sk=if lang=="es"{(m("keywords_list",default:()).join(", "),m("keywords_es")).filter(has).dedup().join(", ")}else{m("keywords_es")}
    if has(es) or has(sk){
      field([Resumen],es)
      if has(sk){block(width:100%)[#emph[Palabras clave:] #sk]}
    }
    if has(en) or has(ek){
      if has(es) and has(en){pagebreak(weak:true)}
      field([Abstract],en)
      if has(ek){block(width:100%)[#emph[Keywords:] #ek]}
    }
  }
  let appendices()=if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Appendix])
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context align(center,[#tr([Apéndice],[Appendix]) #counter(heading).display("A") #it.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A1",counter(heading).get().first(),n))])
    oni-run-in-headings(s("appendix"))
  }
  let replay()=context{
    let entries=query(<rcps-art>).map(x=>x.value)
    for kind in (table,image){
      for item in entries.filter(x=>x.kind==kind){
        pagebreak(weak:true)
        
        block(width:100%,sticky:true,above:0pt,below:6pt,{
          set par(first-line-indent:0pt)
          if has(item.num){strong(item.num)}
          parbreak()
          if has(item.title){emph(item.title)}
        })
        item.body
        if has(item.translated){block(width:100%,item.translated)}
        if has(item.note){block(width:100%,item.note)}
        if has(item.footnotes){item.footnotes}
      }
    }
  }
  let collect-tables(content)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rcps-art>])
      block(width:100%,tr([El elemento se presenta al final del manuscrito.],[This item appears at the end of the manuscript.]))
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<rcps-art>
    ])
    content
  }
  title-page()
  if mode!="title-page"{
    if has(s("abstract")) or has(s("abstract-es")) or has(s("abstract-en")) or m("keywords_list",default:()).len()>0 or m("keywords_en_list",default:()).len()>0 or has(m("keywords_es")){
      pagebreak(weak:true)
      front()
    }
    if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
      pagebreak(weak:true)
      titled(m("title"))
      collect-tables(oni-run-in-headings(s("body")))
      if not blind{field(tr([Contribución de autores],[Author Contributions]),s("author-contributions"))}
      field(tr([Conflicto de intereses],[Conflict of Interest]),s("conflict-of-interest"))
      if has(s("bibliography")){
        pagebreak(weak:true)
        heading(numbering:none,tr([Referencias],[References]))
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
      }
      collect-tables(appendices())
      collect-tables(s("tables"))
      collect-tables(s("figures"))
      replay()
    }
  }
}
