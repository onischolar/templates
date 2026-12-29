#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in ("",none,[],())
  let part=get("document_part",d:"preview")
  set footnote.entry(separator:none) if part in ("figures","tables","main")
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let names=au.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let unit(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let lead=15.6pt
  let band(s)=block(width:100%,above:lead,below:lead,sticky:true,strong(s))
  let refs=slots.at("bib_entries",default:())
  let notes=slots.at("acknowledgements",default:none)
  let impact=slots.at("practical-implications",default:none)
  let body-nodes=slots.body.fields().at("children",default:(slots.body,))
  let impact-heading(h)=h.func()==heading and {
    let t=lower(h.body.at("text",default:""))
    t.contains("application") or t.contains("practical relevance") or t.contains("practical implication") or t.contains("contribution")
  }
  let body-with-impact(required:false)={
    let placed=false
    for n in body-nodes{
      n
      if not placed and impact-heading(n){
        if has(impact){parbreak();impact;parbreak()}
        placed=true
      }
    }
    if not placed and (required or has(impact)){
      band("Practical implications and applications");if has(impact){impact;parbreak()}
    }
  }
  let abs=slots.at("abstract",default:none)
  let keys=get("keywords_list",d:())
  let main=part in ("preview","main")
  let bios=get("author_biographies").split("\n")
  let fnd=get("funding_statement")
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:names)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",region:"GB")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set figure(placement:none,gap:6pt)
  show figure.where(kind:table):set figure(numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:10pt)
  show: oni-figures
  set table(stroke:(x:none,y:.45pt),inset:(x:6pt,y:4pt))
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set par.line(numbering:none)
  let appendix=slots.at("appendix",default:none)
  let table-parts=slots.at("tables",default:none)
  let fig-parts=slots.at("figures",default:none)
  let art-record(f)=context {
    let p=oni-parts(f)
    let n=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
    let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    let body=if p==none{f.body}else{p.body}
    let label=if n==none{none}else{[#f.supplement #n]}
    let translated=if p==none{none}else{p.translated}
    let note=if p==none{none}else{p.note}
    let footnotes=if p==none{none}else{p.footnotes}
    pdf.artifact([#metadata((kind:f.kind,body:body,label:label,title:cap,translated:translated,note:note,footnotes:footnotes))<art-file>])
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,body:t,label:none,title:none,translated:none,note:none,footnotes:none))<art-file>])
  let art-source(content,both:false)={
    show figure:f=>if f.kind==image or (both and f.kind==table){art-record(f)}
    show table:t=>if both{raw-record(t)}
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
    show selector(list).or(enum).or(parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context{if part!="main" and not query(<source-note>).any(m=>m.value==f.note.location()){f}}
  let art-replay(kind)=context {
    for (i,p) in query(<art-file>).map(m=>m.value).filter(p=>p.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      let caption=block(width:100%,sticky:p.kind==table,{
        set par(first-line-indent:0pt)
        if p.label!=none{[#p.label. ]}
        if p.title!=none{p.title}
        if p.translated!=none{parbreak();p.translated}
      })
      if p.kind==table{
        caption
        p.body
      }else{
        align(center,p.body)
        caption
      }
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }
  }
  let article-art-source()={
    slots.body
    if has(impact){impact}
    if has(appendix){appendix}
    if has(table-parts){table-parts}
    if has(fig-parts){fig-parts}
  }
  if main{
    block(width:100%,sticky:true,strong(meta.title))
    for (i,a) in au.enumerate(){
      block(width:100%,above:lead,below:3pt,sticky:true,strong(names.at(i)))
      for u in units(a){unit(u);parbreak()}
      let em=a.at("email",default:"")
      if has(em){link("mailto:"+em,em.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)));parbreak()}
    }
    if has(abs){band("Abstract");if part=="main"{show footnote:f=>[(Footnote text: #f.body)];abs}else{abs};parbreak()}
    if keys.len()>0{[#strong[Keywords:] #keys.join("; ")];parbreak()}
    let nomen=get("notation")
    if has(nomen){band("Notation");nomen;parbreak()}
    {
      set heading(numbering:none)
      show heading:k=>block(width:100%,above:lead,below:lead,sticky:true,if k.level==1{strong(k.body)}else{emph(k.body)})
      if part=="main"{
        show figure:f=>context{
          if f.kind in (image,table){
            let n=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
            block(width:100%,above:6pt,below:6pt,emph([Insert #f.supplement #n here. #if f.kind==table{[Table is supplied separately.]}else{[Figure artwork is supplied separately.]}]))
          }else{f}
        }
        show figure.where(kind:image):set figure(alt:"Figure in separate artwork file.")
        show figure.where(kind:table):set figure(alt:"Table in separate table file.")
        show table:t=>pdf.artifact(block[Insert unnumbered table here. Table is supplied separately.])
        set par(spacing:lead+6pt)
        {
          show footnote:f=>[(Footnote text: #f.body)]
          show footnote.entry:none
          body-with-impact(required:true)
        }
        if has(appendix){band("Appendix");show footnote:f=>[(Footnote text: #f.body)];show footnote.entry:none;appendix;parbreak()}
        if has(table-parts){table-parts;parbreak()}
        if has(fig-parts){fig-parts;parbreak()}
      }else{
        set par(spacing:lead+6pt)
        body-with-impact()
        if has(appendix){band("Appendix");appendix;parbreak()}
        if has(table-parts){band("Separate tables");table-parts;parbreak()}
        if has(fig-parts){band("Separate figures");fig-parts;parbreak()}
      }
    }
    if refs.len()>0 or has(slots.at("bibliography",default:none)){
      band("References")
      (slots.at("bib_manual", default: none));if refs.len()>0{oni-bib-default(mode:"hanging",entries:refs,hanging-indent:24pt,leading:lead,entry-spacing:lead)}
    }
    context{
      let fs=query(figure).filter(f=>f.kind in (image,table) and f.caption!=none)
      if fs.len()>0{
        band("Figures and tables caption list")
        for f in fs{
          let n=numbering(f.numbering,..f.counter.at(f.location()))
          let p=oni-parts(f)
          [#f.supplement #n. #if p==none{f.caption.body}else{p.title}]
          if p!=none{
            if p.translated!=none{parbreak();p.translated}
            if p.note!=none{parbreak();p.note}
            p.footnotes
          }
          parbreak()
        }
      }
    }
  }
  if part in ("figures","tables"){
    set footnote.entry(separator:none)
    let kind=if part=="tables"{table}else{image}
    art-source(article-art-source(),both:part=="tables")
    art-replay(kind)
  }
  if not blind and part in ("preview","author-details") and (bios.any(has) or has(notes) or has(fnd)){
    if main{pagebreak(weak:true)}
    band(meta.title)
    for (i,a) in au.enumerate(){
      let v=bios.at(i,default:"")
      if has(v){[#strong(names.at(i)): #v];parbreak()}
    }
    if has(notes) or has(fnd){
      band("Acknowledgements")
      if has(notes){notes;parbreak()}
      if has(fnd){fnd;parbreak()}
    }
  }
}
