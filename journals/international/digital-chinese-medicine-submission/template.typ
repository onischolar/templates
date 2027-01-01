#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let part=g("document_part",d:"main")
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:strong[Fig.],numbering:n=>strong(str(n)))
  show figure.where(kind:image):set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:4pt)
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  let sec(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let title-line()=block(width:100%,below:12pt,sticky:true,strong(meta.title))
  let free-author-text()={
    if has(s("author-byline")){s("author-byline")}
    if has(g("author_byline")){block(g("author_byline"))}
  }
  let byline()=if not meta.is_blind{
    if authors.len()>0{
      for a in authors{
        block(a.name)
        for u in a.affiliation_list{block(u.name)}
        if has(a.at("orcid",default:"")){block(a.orcid)}
      }
    }else{free-author-text()}
  }
  let conflict()={
    heading(numbering:none)[Declarations of interest]
    if has(safe("competing-interests")){safe("competing-interests")}
    else if g("conflict_status")=="none"{[None.]}
  }
  let front()={
    title-line()
    byline()
    if not meta.is_blind{
      if authors.len()>0{free-author-text()}
      sec("author-details",[Author details])
      let corr=authors.find(a=>a.at("corresponding",default:false))
      if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
      if corr!=none or has(g("correspondence_address")) or has(g("correspondence_phone")){
        heading(numbering:none)[Correspondence]
        if corr!=none{block(corr.name)}
        if has(g("correspondence_address")){block(g("correspondence_address"))}
        if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
        if corr!=none and has(corr.at("email",default:"")){block(corr.email)}
      }
      if has(g("present_address")){footnote([Present address: #g("present_address")])}
    }
    conflict()
  }
  let abstract()={
    if has(s("abstract")){
      heading(numbering:none)[Abstract]
      s("abstract")
    }
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(s("abbreviations")){footnote([Abbreviations: #s("abbreviations")])}
  }
  let safe-sec(k,t)=if has(safe(k)){
    heading(numbering:none,t)
    safe(k)
  }
  let declarations()={
    safe-sec("author-contributions",[Author contributions])
    safe-sec("ethics-statement",[Ethics statement])
    safe-sec("consent",[Consent])
    safe-sec("data-availability",[Data availability])
    if has(safe("funding")) or g("funding_status")=="none"{
      heading(numbering:none)[Funding]
      if has(safe("funding")){safe("funding")}
      else{[None declared.]}
    }
    safe-sec("ai-disclosure",[AI disclosure])
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
  }
  let body()={
    set heading(numbering:"1.1")
    s("body")
  }
  show footnote.entry:f=>context{if not query(<lww-note>).any(m=>m.value.loc==f.note.location()) and not query(<hidden-lww-note>).any(m=>m.value==f.note.location()){f}}
  let capture(content,hidden:false,images:true,tables:true)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<lww-art>])
      }else{f}
    }
    show table:t=>if tables{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<lww-art>])}else{t}
    if hidden{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-lww-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-notes(c)=context{
    let start=here()
    counter("lww-table-note").update(0)
    {
      show footnote:f=>{
        counter("lww-table-note").step()
        context{
          let mark=numbering("a",counter("lww-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<lww-note>]
        }
      }
      c
    }
    context{
      let notes=query(selector(<lww-note>).after(start).before(here()))
      for m in notes{block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])}
      if notes.len()>0{counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{
        p.captions
        v(6pt,weak:true)
      }
      table-notes(p.body)
      if not p.above{
        v(6pt,weak:true)
        p.captions
      }
      if p.note!=none{block(width:100%,above:3pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let art(kind,legend:false,tail:false)=context{
    for (i,x) in query(<lww-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      let cap=if x.n!=none or x.title!=none{if kind==image{[#x.supplement #x.n #if x.title!=none{x.title}]}else{[#x.supplement #x.n. #if x.title!=none{x.title}]}}
      if not legend and (i>0 or tail){pagebreak(weak:true)}
      if kind==table{
        table-notes({
          if cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
          x.body
          if x.translated!=none{block(x.translated)}
          if x.note!=none{block(x.note)}
        })
      }
      else{
        if not legend{align(center,x.body)}
        if cap!=none{block(width:100%,above:6pt,cap)}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if not legend{x.footnotes}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    let d=s("appendix")
    let ns=d.fields().at("children",default:(d,))
    let starts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).fields().at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    let subsection(content,letter)={
      for kind in (image,table){counter(figure.where(kind:kind)).update(0)}
      counter(math.equation).update(0)
      let number(n)=letter+"."+str(n)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:number)
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+number(n)+")")
      content
    }
    if starts.len()==0{
      heading[Appendix]
      subsection(d,"A")
    }else{
      for (i,st) in starts.enumerate(){
        ns.at(st)
        let stop=starts.at(i+1,default:ns.len())
        subsection(((if i==0{ns.slice(0,st)}else{()})+ns.slice(st+1,stop)).join(),numbering("A",i+1))
      }
    }
  }
  if part=="title-page"{
    front()
    return
  }
  if part=="declaration"{
    title-line()
    byline()
    if has(safe("conflict-declaration")){safe-sec("conflict-declaration",[Declaration of interest])}
    else{conflict()}
    return
  }
  let single-parts=(highlights:[Highlights],"cover-letter":[Cover letter],"graphical-abstract":[Graphical abstract],supplement:[Supplementary material])
  if part in single-parts.keys(){
    if part!="supplement"{title-line()}
    if part!="cover-letter" or not meta.is_blind{sec(part,single-parts.at(part))}
    return
  }
  if part in ("figures","tables"){
    capture({
      s("body")
      s("figures")
      s("tables")
      appendix()
    },hidden:true)
    art(if part=="figures"{image}else{table})
    return
  }
  if part=="complete"{
    front()
    pagebreak(weak:true)
  }
  title-line()
  byline()
  abstract()
  let separate=part=="main" and g("figure_placement",d:"separate")=="separate"
  let tails=part=="main" and g("table_placement",d:"inline")=="tail"
  capture({
    body()
    s("figures")
    s("tables")
    appendix()
  },images:separate,tables:tails)
  declarations()
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:5pt,hanging-indent:1.5em)}
    else{s("bib_manual")}
  }
  if tails{art(table,tail:true)}
  sec("table-legends",[Table legends])
  if separate{
    context if query(<lww-art>).any(x=>x.value.kind==image){
      heading(numbering:none)[Figure captions]
      art(image,legend:true)
    }
  }
  sec("figure-legends",[Figure legends])
  if part=="complete"{
    sec("highlights",[Highlights])
    sec("graphical-abstract",[Graphical abstract])
    sec("supplement",[Supplementary material])
    if has(safe("conflict-declaration")){safe-sec("conflict-declaration",[Declaration of interest])}
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }
}
