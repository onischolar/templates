#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"en").split("-").first()
  let tr(en,es)=if lang=="es"{es}else{en}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"initial")
  let first-author=if people.len()>0{people.first().name}else{""}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:30mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:7.5mm,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):it=>upper(it.body)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#text(weight:"regular",style:"italic",[#it.body.]) ]
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  set math.equation(numbering:"(1)")
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let note-number(n)={
    let notes=query(footnote.entry).map(it=>it.note)
    let own=notes.position(it=>it.numbering==note-number and counter(footnote).at(it.location()).first()==n)
    let k=if own==none{n}else{notes.slice(0,own + 1).filter(it=>it.numbering==note-number).len()}
    numbering("a",k)
  }
  show table:set footnote(numbering:note-number)
  let field(label,value)=if has(value){heading(numbering:none,label);value}
  let titles()={
    set par(first-line-indent:0pt)
    if has(m("title")){block(width:100%,sticky:true,strong(m("title")))}
    let other=if lang=="en"{m("title_es")}else{m("title_en")}
    if has(other) and other!=m("title"){block(width:100%,sticky:true,other)}
  }
  let author-info()=if people.len()>0{
    set par(first-line-indent:0pt)
    let affs(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    let units=people.map(affs).flatten().dedup()
    block(width:100%,{
      for (i,a) in people.enumerate(){
        if i>0{[, ]}
        a.name
        super(affs(a).map(u=>str(units.position(x=>x==u)+1)).join(","))
      }
    })
    for (i,u) in units.enumerate(){block(width:100%)[#super(str(i+1)) #u]}
    for a in people{
      if has(a.at("email",default:"")){block(width:100%)[#a.name: #a.email]}
      if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
    }
    if has(m("corresponding_address")){block(width:100%,m("corresponding_address"))}
  }
  let merge(a,b)={if has(a){a};if has(b) and b!=a{if has(a){parbreak()};b}}
  let abstracts()={
    set par(first-line-indent:0pt)
    let es=if lang=="es"{merge(s("abstract"),s("abstract-es"))}else{s("abstract-es")}
    let en=if lang=="en"{merge(s("abstract"),s("abstract-en"))}else{s("abstract-en")}
    let enkeys=if lang=="en"{(m("keywords_list",default:())+m("keywords_en_list",default:())).dedup()}else{m("keywords_en_list",default:())}
    let eskeys=if lang=="es"{(m("keywords_list",default:()).join(", "),m("keywords_es")).filter(has).dedup().join(", ")}else{m("keywords_es")}
    field([Abstract],if has(en){text(lang:"en",en)})
    if enkeys.len()>0{block(width:100%)[#strong[Keywords:] #enkeys.join(", ")]}
    field([Resumen],if has(es){text(lang:"es",es)})
    if has(eskeys){block(width:100%)[#strong[Palabras clave:] #eskeys]}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Appendix])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context [#tr([Appendix],[Apéndice]) #counter(heading).display("A") #it.body]
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    oni-run-in-headings(s("appendix"),levels:(4,))
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rmcg-art>])
      if not source-only{
        let destination=if mode=="revised"{if f.kind==table{tr([separate tables export],[exportación de tablas])}else{tr([separate figures export],[exportación de figuras])}}else{tr([end of the manuscript],[final del manuscrito])}
        block(width:100%)[#f.supplement #n — #destination]
      }
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<rmcg-art>
      #if not source-only and mode=="revised"{block(width:100%,tr([The unnumbered table is in the Separate tables export.],[La tabla sin número está en la exportación de tablas.]))}
    ])
    if source-only{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<rmcg-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if mode not in ("tables","figures") or not query(<rmcg-source-note>).any(x=>x.value==e.note.location()){e}
  let captions()=context{
    let entries=query(<rmcg-art>).map(x=>x.value).filter(x=>x.kind==image)
    if entries.len()>0{
      pagebreak(weak:true)
      heading(numbering:none,tr([Figure captions],[Leyendas de figuras]))
      set par(first-line-indent:0pt)
      for item in entries{
        block(width:100%)[#strong(item.num). #item.title]
        if has(item.translated){block(width:100%,item.translated)}
        if has(item.note){block(width:100%,item.note)}
        if has(item.footnotes){item.footnotes}
      }
    }
  }
  let replay(kind,labels-only:false)=context{
    let entries=query(<rmcg-art>).map(x=>x.value).filter(x=>x.kind==kind)
    for (i,item) in entries.enumerate(){
      if i>0 or mode=="initial"{pagebreak(weak:true)}
      set par(first-line-indent:0pt)
      if has(first-author){block(width:100%,first-author)}
      if kind==table{
        set footnote(numbering:note-number)
        if has(item.num) or has(item.translated){
          block(width:100%,sticky:true,below:6pt,{
            if has(item.num){[#strong(item.num). #item.title]}
            if has(item.translated){parbreak();item.translated}
          })
        }
        item.body
        if has(item.note){block(width:100%,item.note)}
        if has(item.footnotes){item.footnotes}
      }else{
        if has(item.num){block(width:100%,sticky:true,strong(item.num))}
        align(center,item.body)
        if mode=="figures"{
          if has(item.title){block(width:100%,item.title)}
          if has(item.translated){block(width:100%,item.translated)}
          if has(item.note){block(width:100%,item.note)}
          if has(item.footnotes){item.footnotes}
        }
      }
    }
  }
  if mode=="letter"{
    titles()
    if not blind{field(tr([Cover letter],[Carta al editor]),s("cover-letter"));field(tr([Revision letter],[Carta de revisión]),s("revision-letter"))}
  }else if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    titles()
    replay(if mode=="tables"{table}else{image})
    capture({s("body");s("tables");s("figures");appendix()},source-only:true)
  }else{
    if mode=="initial" and not blind and has(s("cover-letter")){
      set page(numbering:none)
      field(tr([Cover letter],[Carta al editor]),s("cover-letter"))
      pagebreak(weak:true)
      counter(page).update(1)
      set page(numbering:"1",number-align:bottom+right)
    }
    titles()
    author-info()
    abstracts()
    capture(oni-run-in-headings(s("body"),levels:(4,)))
    if not blind{field(tr([Acknowledgements],[Agradecimientos]),s("acknowledgements"))}
    if has(s("bibliography")){
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[Referencias]))
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
    }
    capture(appendix())
    capture(s("tables"))
    capture(s("figures"))
    if not blind and (has(s("revision-letter")) or (mode=="revised" and has(s("cover-letter")))){
      block(width:100%,tr([The cover and revision letters are in the Cover and revision letters export.],[Las cartas de presentación y revisión están en la exportación de cartas.]))
    }
    captions()
    if mode=="initial"{replay(image);replay(table)}
  }
}
