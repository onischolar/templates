#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let s(k)=slot(k)

  let has(k) = slot(k) not in (none, [], [ ])

  let mode = get("document_mode", default: "review-copy")
  let is-title = false
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let priv(k)=s(if named{k}else{k+"-blind"})

  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let degrees = str(get("author_degrees",default:"")).split(";")
  let part(k, title, allow:true) = {
    if allow and has(k) {
      let content = slot(k)
      let cs = content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
    }
  }
  let field(k, title) = {
    let val=get(k,default:"")
    if val not in ("",none,[]) { [#strong(title) #val]; parbreak() }
  }
  let sections = (("equal-contributions", "Equal contributions"),)
  let abs-parts = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"),)
  let has-abstract = has("abstract") or abs-parts.any(x=>has(x.first()))
  let has-body = has("body") or ("introduction","methods","results","discussion","bibliography","tables","figures","appendix").any(has)
  set document(title:if meta.title=="" { "Untitled manuscript" } else { meta.title },author:authors.map(a=>a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif,size:12pt,lang:"en",region: "US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set par.line(numbering:if get("line_numbers",default:true) and mode in ("review-copy","manuscript"){"1"}else{none},numbering-scope:"document",number-align:left)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(style:"italic")
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  show heading.where(level:6): set text(weight:"regular")
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18pt,below:18pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:16pt,below:16pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt)
  set footnote.entry(separator:none) if mode in ("tables-file","figures-file")
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table{[is presented after References.]}else{[is presented after References.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables-file","figures-file") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind,legends:false,body-only:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        counter("local-table-note").update(0)
        context {
          {show footnote:f=>{
            counter("local-table-note").step()
            context {
              let mark=numbering("a",counter("local-table-note").get().first())
              [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
            }
          };p.body}
          if p.note!=none{block(p.note)}
          context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
        }
      }else{
        if not legends{align(center,p.body)}
        if body-only{if p.n!=none{block(width:100%,below:5pt,[#p.supplement #p.n])}}else{
          cap
          if p.translated!=none{block(p.translated)}
          alt-line(meaningful-alt(p.body,p.title))
          if p.note!=none{block(p.note)}
          p.footnotes
        }
      }
    }
  }
  let refs()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(slot("bibliography"),size:12pt,leading:15.6pt,entry-spacing:16pt)}else{slot("bib_manual")}
  }
  let title-page()={
    if meta.title!=""{block(below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title))}
    if authors.len()>0{
      block(width:100%,below:12pt,{
        for (i,a) in authors.enumerate(){
          if i>0{[, ]}
          a.name
          let deg=degrees.at(i,default:"")
          if deg!=""{[, #deg]}
          let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
          if marks.len()>0{super(marks.join(","))}
          if a.at("corresponding",default:false){super("*")}
        }
      })
      for (i,u) in all-units.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none));contacts=if eligible.len()>0{(eligible.first(),)}else{()}}
      for a in contacts{
        [*Corresponding author:* #a.name]
        let email=a.at("email",default:"")
        if email not in ("",none){[, #link("mailto:"+email,email)]}
        parbreak()
      }
      field("correspondence_address",[Correspondence address:])
      slot("correspondence")
      part("equal-contributions","Equal contributions")
    }
    field("short_title",[Short title:])
    field("word_count",[Text word count:])
    field("abstract_word_count",[Abstract word count:])
    if has("main-point"){[*Main point:* #slot("main-point")];parbreak()}
  }
  let abstract-page()={
    if has-abstract{
      heading(numbering:none)[Abstract]
      if has("abstract"){slot("abstract");parbreak()}
      for (key,title) in abs-parts{if has(key){[#strong(title) #slot(key)];parbreak()}}
    }
    part("trial-registration","Trial registration")
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
    part("lay-summary","Lay summary")
  }
  let sections()={
    let body=slot("body")
    let nodes=if has("body"){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion")
    let labels=([Introduction],[Methods],[Results],[Discussion])
    let matches(l,e)=e.func()==heading and e.depth==1 and (e.body==l or (l==[Methods] and e.body in ([Materials and Methods],[Materials and methods])) or (l in ([Results],[Discussion]) and e.body in ([Results and Discussion],[Results and discussion])))
    let idx=labels.map(l=>nodes.position(e=>matches(l,e)))
    let done=()
    let method-extra()={part("ethics","Ethics approval");part("consent","Informed consent")}
    let emit(i)=if has(keys.at(i)) or (i==1 and ("ethics","consent").any(has)){
      heading(numbering:none,labels.at(i))
      if i==1{method-extra()}
      slot(keys.at(i));parbreak()
    }
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let group=range(keys.len()).filter(i=>idx.at(i)==n and i not in done)
        if group.len()>0{
          for j in range(group.first()){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
          e
          for i in group{
            if i==1{method-extra()}
            slot(keys.at(i));parbreak();done.push(i)
          }
        }else{e}
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
  }
  let combined()={sections();slot("tables");slot("figures")}
  let disclosures()={
    if priv("funding") not in (none,[],[ ]){heading(numbering:none)[Funding];priv("funding");parbreak()}
    if has("acknowledgements") or has("author-contributions") or priv("data-availability") not in (none,[],[ ]) or priv("ai-declaration") not in (none,[],[ ]){
      heading(numbering:none)[Acknowledgments]
      if named{slot("acknowledgements");parbreak()}
      if named and has("author-contributions"){[*Author contributions:* #slot("author-contributions")];parbreak()}
      if priv("data-availability") not in (none,[],[ ]){[*Data availability:* #priv("data-availability")];parbreak()}
      if priv("ai-declaration") not in (none,[],[ ]){[*AI disclosure:* #priv("ai-declaration")];parbreak()}
    }
    if priv("competing-interests") not in (none,[],[ ]){heading(numbering:none)[Conflicts of Interest];priv("competing-interests");parbreak()}
  }
  let appendices()={
    if has("appendix") or has("supplementary"){
      heading(numbering:none)[Supplementary material]
      set heading(numbering:"A.1",supplement:[Appendix])
      counter(heading).update(0)
      slot("appendix");slot("supplementary")
    }
  }
  let graphical()={set figure(numbering:none);show figure:f=>f.body;slot("graphical-abstract")}
  if mode=="tables-file" or mode=="figures-file"{
    capture(combined(),source-only:true)
    if mode=="tables-file"{heading(numbering:none)[Tables];replay(table)}
    else{heading(numbering:none)[Figures];replay(image);part("figure-legends","Additional figure legends");if has("graphical-abstract"){heading(numbering:none)[Graphical abstract];graphical()}}
  }else if mode=="supplement"{
    if meta.title!=""{strong(meta.title);parbreak()}
    appendices();refs()
  }else{
    title-page()
    if has-abstract or has-body{pagebreak(weak:true)}
    abstract-page()
    if has-body{pagebreak(weak:true)}
    capture(combined())
    disclosures()
    refs()
    context if query(<art-item>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(numbering:none)[Tables];replay(table)}
    context if query(<art-item>).any(m=>m.value.kind==image) or has("figure-legends"){
      pagebreak(weak:true);heading(numbering:none)[Figure legends];replay(image,legends:true);part("figure-legends","Additional figure legends")
      pagebreak(weak:true);heading(numbering:none)[Figures];replay(image,body-only:true)
    }
    if has("graphical-abstract"){if mode=="review-copy"{heading(numbering:none)[Graphical abstract];graphical()}else{[Graphical abstract is submitted separately.]}}
    if mode=="review-copy"{appendices()}else if has("appendix") or has("supplementary"){[Supplementary material is submitted separately.]}
  }
}
