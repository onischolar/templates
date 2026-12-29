#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let journal=m("journal",default:"radiology")
  let flagship=journal=="radiology"
  let out=m("output",default:"manuscript")
  let blind=m("is_blind",default:false)
  let identified=out!="figures" and not blind
  let art=m("article_type",default:"Original research")
  let authors=if identified{m("authors",default:())}else{()}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let title=m("title")
  set document(title:title,author:authors.map(a=>a.at("name",default:"")).filter(has))
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:14.3pt,spacing:14.3pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:14.3pt,below:14.3pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:5pt,spacing:5pt)
  show table.cell:set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)")
  let field(l,v)=if has(v){block(width:100%,[#strong(l) #v])}
  let section(l,k)=if has(s(k)){heading(numbering:none,l);s(k)}
  let full-title()={
    if has(title){block(width:100%,strong(title))}
    if authors.len()>0{
      block(width:100%,authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        let degree=m("author_degrees").split(";").at(i,default:"")
        if not has(degree){degree=a.at("degree",default:"")}
        [#a.at("name",default:"")#if has(degree){[, #degree]}#if marks.len()>0{super(marks.join(","))}]
      }).join([, ]))
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    if identified{
      field([Institution address:],m("origin_address"))
      for a in authors.filter(x=>x.at("corresponding",default:false)){
        field([Corresponding author:],a.at("name",default:""))
        field([Email:],a.at("email",default:""))
      }
      field([Complete postal address:],m("corresponding_address"))
      field([Funding:],s("funding"))
      field([Conflict of interest:],s("conflict-of-interest"))
      field([Acknowledgments:],s("acknowledgements"))
      field([Author contributions:],s("author-contributions"))
      field([Data sharing statement:],s("data-availability"))
    }
    if has(title) or authors.len()>0{field([Manuscript Type:],art)}
    field([Word Count for Text:],m("word_count"))
  }
  let abstract=(("abstract-background",[Background:]),("abstract-purpose",[Purpose:]),("abstract-methods",[Materials and Methods:]),("abstract-results",[Results:]),("abstract-conclusion",[Conclusion:]))
  let body-exists=has(s("body")) or has(s("abstract")) or abstract.any(x=>has(s(x.first()))) 
  let body-material()={
    s("body")
    s("tables")
    s("figures")
  }
  set footnote.entry(separator:none) if out=="figures"
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (out!="figures" or not query(<proof-source-note>).any(m=>m.value==e.note.location())){e}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{f}else{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<proof-item>])
        if not source-only{
          let dest=if f.kind==table{[is presented after the references.]}else if out=="preview"{[is presented with the figures.]}else{[is supplied in the separate figure file.]}
          block(width:100%,above:6pt,below:6pt,[#f.supplement #n #dest])
        }
      }
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<proof-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] is presented after the references.])}
    ])
    show image:it=>pdf.artifact([
      #metadata((kind:image,n:none,supplement:[Figure],body:it,title:none,translated:none,note:none,footnotes:none))<proof-item>
      #if not source-only{block(width:100%,above:6pt,if out=="preview"{[Image is presented with the figures.]}else{[Image is supplied in the separate figure file.]})}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<proof-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-with-notes(body,i,note:none)={
    counter("table-note-local").update(0)
    context{
      {show footnote:f=>{
        counter("table-note-local").step()
        context{
          let mark=numbering("a",counter("table-note-local").get().first())
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      };show table.cell:set par(leading:14.3pt,spacing:14.3pt,first-line-indent:0pt);body}
      if note!=none{block(note)}
      context for n in query(<table-note>).filter(q=>q.value.table==i){block(width:100%,above:4pt,[#super(n.value.mark) #n.value.body])}
    }
  }
  let replay(kind,legends:false)=context{
    for (i,item) in query(<proof-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      set par(leading:14.3pt,spacing:14.3pt,first-line-indent:0pt)
      let cap=if item.n!=none or item.title!=none{block(width:100%,above:6pt,below:6pt,sticky:kind==table,[#if item.n!=none{[#item.supplement #item.n. ]}#item.title])}
      if kind==table{
        set footnote.entry(separator:none)
        cap
        if item.translated!=none{block(sticky:true,item.translated)}
        table-with-notes(item.body,i,note:item.note)
      }else{
        if not legends{align(center,item.body)}
        cap
        if item.translated!=none{block(item.translated)}
      }
      if kind!=table and item.note!=none{block(item.note)}
      item.footnotes
    }
  }
  let figures-proof()={
    capture(body-material(),source-only:true)
    context if query(<proof-item>).any(q=>q.value.kind==image){heading(numbering:none)[Figures]}
    replay(image)
    section([Additional figure legends],"figure-legends")
  }
  let supplement()={
    if has(s("appendix")){
      heading(numbering:none)[Supplemental File for Review]
      counter(heading).update(0)
      set heading(numbering:"S1.1")
      show figure.where(kind:image):set figure(numbering:"S1")
      show figure.where(kind:table):set figure(numbering:"S1")
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      s("appendix")
    }
  }
  if out=="title"{full-title()}
  else if out=="figures"{
    figures-proof()
  }else if out=="supplement"{
    supplement()
    if has(s("appendix")) and has(s("bibliography")){pagebreak(weak:true);heading(numbering:none)[References];render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt)}
  }else{
    if out=="preview" and (has(title) or authors.len()>0){full-title();if body-exists{pagebreak(weak:true)}}
    if out in ("manuscript","revision") and identified {
      full-title()
    }else{
      if has(title){block(width:100%,strong(title))}
      if has(title){field([Article Type:],art)}
    }
    if has(s("summary")){field([Summary Statement:],strong(s("summary")))}
    if has(s("key-results")){section(if art=="Review"{[Essentials]}else if flagship{[Key Results]}else{[Key Points]},"key-results")}
    if has(m("abbreviations")){field([Abbreviations:],m("abbreviations"))}
    if (has(title) or has(s("summary")) or has(s("key-results"))) and body-exists{pagebreak(weak:true)}
    if has(s("abstract")) or abstract.any(x=>has(s(x.first()))){
      if art!="Research letter"{heading(numbering:none,[Abstract])}
      if has(s("abstract")){s("abstract")}
      for (k,l) in abstract{
        if has(s(k)){
          if art=="Review" or art=="Research letter" or (k=="abstract-background" and not flagship){s(k)}else{field(l,s(k))}
        }
      }
    }
    if has(s("body")) or has(s("tables")) or has(s("figures")){
      set par(spacing:22.55pt)
      show heading:set block(above:28pt,below:14.3pt)
      capture(body-material())
    }
    if not flagship{section([Acknowledgments],"anonymized-acknowledgments")}
    if identified and out!="preview" and out!="manuscript"{section([Acknowledgments],"acknowledgements")}
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt)
    }
    if out=="revision"{
      context if query(<proof-item>).any(q=>q.value.kind==image) or has(s("figure-legends")){
        pagebreak(weak:true);heading(numbering:none)[Figure Legends]
        replay(image,legends:true)
        s("figure-legends")
      }
    }
    context if query(<proof-item>).any(q=>q.value.kind==table){
      pagebreak(weak:true);heading(numbering:none)[Tables]
      replay(table)
    }
    if out=="preview"{
      context if query(<proof-item>).any(q=>q.value.kind==image) or has(s("figure-legends")){
        pagebreak(weak:true);heading(numbering:none)[Figures]
        replay(image);section([Additional figure legends],"figure-legends")
      }
      if has(s("appendix")){pagebreak(weak:true);supplement()}
    }else if has(s("appendix")){block([Supplementary material is provided in a separate file.])}

  }
}
