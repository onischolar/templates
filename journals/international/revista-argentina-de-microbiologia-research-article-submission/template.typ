#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  let lang=m("lang",default:"en").split("-").first()
  let tr(en,es)=if lang=="es"{es}else{en}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  let title()={
    if has(m("title")){block(width:100%,sticky:true,strong(m("title")))}
    if has(m("title_es")) and m("title_es")!=m("title"){block(width:100%,sticky:true,text(lang:"es",m("title_es")))}
    if has(m("short_title")){block(width:100%,[#strong[Short title:] #m("short_title")])}
    if has(m("short_title_es")){block(width:100%,[#strong[Título abreviado:] #m("short_title_es")])}
  }
  let field(label,value)=if has(value){
    heading(numbering:none,label)
    value
  }
  let people-info()=if people.len()>0{
    let affs(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    let units=people.map(affs).flatten().dedup()
    block(width:100%,{
      for (i,a) in people.enumerate(){
        if i>0{[, ]}
        a.name
        super(affs(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(","))
      }
    })
    for (i,u) in units.enumerate(){
      block(width:100%)[#super(numbering("a",i+1)) #u]
    }
    for a in people{
      if has(a.at("email",default:"")){block(width:100%)[#a.name: #a.email]}
      if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
    }
    if has(m("corresponding_address")){block(width:100%,m("corresponding_address"))}
  }
  let titlepage()={
    title()
    people-info()
    if not blind{
      field([Funding],s("funding"))
      field([Declarations of interest],s("conflict-of-interest"))
    }
  }
  let abstracts()={
    field([Abstract],s("abstract"))
    if m("keywords_list",default:()).len()>0{
      block(width:100%)[#strong[Keywords:] #m("keywords_list").join(", ")]
    }
    field([Resumen],if has(s("abstract-es")){text(lang:"es",s("abstract-es"))})
    if has(m("keywords_es")){
      block(width:100%)[#strong[Palabras clave:] #m("keywords_es")]
    }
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
    s("appendix")
  }
  let capture(content,source-only:false) = {
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<ram-art>])
      if not source-only{
        if f.kind==table{
          block(width:100%,tr([Insert #f.supplement #n here. The table appears after the references.],[Insertar #f.supplement #n aquí. La tabla aparece después de las referencias.]))
        }else{
          block(width:100%,tr([#f.supplement #n is supplied in the separate figures export. Its caption appears after the references.],[#f.supplement #n está en la exportación independiente de figuras. Su título aparece después de las referencias.]))
        }
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<ram-art>#if not source-only{block(width:100%,tr([The table appears after the references.],[La tabla aparece después de las referencias.]))}])
    }
    if source-only{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ram-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if mode not in ("tables","figures") or not query(<ram-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind)=context{
    for (i,item) in query(<ram-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 or (mode=="main" and kind==table){pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:kind==table,align(left,[#strong(item.num) #item.title]))}else{none}
      if kind==table{cap;item.body}else{align(center,item.body);cap}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,item.note)}
      if has(item.footnotes){item.footnotes}
    }
  }
  let figure-captions()=context{
    let items=query(<ram-art>).map(x=>x.value).filter(x=>x.kind==image)
    if items.len()>0{
      pagebreak(weak:true)
      heading(numbering:none,tr([Figure captions],[Títulos de figuras]))
      for item in items{
        block(width:100%,above:6pt,below:5pt,align(left,[#strong(item.num) #item.title]))
        if has(item.translated){block(width:100%,item.translated)}
        if has(item.note){block(width:100%,item.note)}
        if has(item.footnotes){item.footnotes}
      }
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover-letter"{title();if not blind{s("cover-letter")}}
  else if mode=="disclosures"{title();if not blind{s("ethical-disclosures");field([Declarations of interest],s("conflict-of-interest"))}}
  else if mode=="highlights"{title();s("highlights")}
  else if mode=="graphical-abstract"{title();s("graphical-abstract")}
  else if mode=="supplement"{title();appendix()}
  else if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    title()
    replay(if mode=="tables"{table}else{image})
    capture({s("body");s("tables");s("figures");appendix()},source-only:true)
  }else{
    title()
    if not blind{people-info()}
    abstracts()
    if mode=="complete"{s("body");s("tables");s("figures")}
    else{capture({s("body");s("tables");s("figures")})}
    field([Conclusions],s("conclusions"))
    if not blind{
      field([Acknowledgments],s("acknowledgements"))
      field([Funding],s("funding"))
    }
    if has(s("conflict-of-interest")) and not blind{field([Declarations of interest],s("conflict-of-interest"))}
    if has(s("bibliography")){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
    }
    if mode=="complete"{appendix()}
    else{
      capture(appendix())
    }
    if mode=="complete"{
      field([Highlights],s("highlights"))
      field([Graphical abstract],s("graphical-abstract"))
      if not blind{field([Cover letter],s("cover-letter"));field([Ethical disclosures],s("ethical-disclosures"))}
    }else{
      if has(s("highlights")){block(width:100%,[Highlights are included in the Highlights export.])}
      if has(s("graphical-abstract")){block(width:100%,[The graphical abstract is included in its separate export.])}
      if not blind{
        if has(s("cover-letter")){block(width:100%,[The cover letter is included in its separate export.])}
        if has(s("ethical-disclosures")){block(width:100%,[Ethical disclosures are included in their separate export.])}
      }
    }
    if mode!="complete"{figure-captions();replay(table)}
  }
}
