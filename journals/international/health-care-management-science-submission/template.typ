#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let part=g("document_part",d:"main")
  let article=g("article_type",d:"original")
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set columns(gutter:8mm)
  set page(paper:"a4",columns:2,margin:(inside:66.9pt,outside:74.8pt,top:26mm,bottom:55mm),footer-descent:20pt,footer:context{align(center,text(size:10pt,counter(page).display()))})
  set text(font:latin-serif.slice(4),size:10pt,lang:"en",region:"GB",top-edge:.8em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,justify:true,first-line-indent:(amount:15pt,all:false))
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading.where(level:5):it=>[#emph[#it.body.]#h(.3em)]
  show heading:set block(above:12pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:strong[Fig.],numbering:n=>strong(str(n)))
  show figure.where(kind:image):set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)},inset:(x:4pt,y:2.5pt))
  show table:set text(size:8pt)
  show figure.caption:set text(size:8pt)
  show table.cell:set par(leading:3.1pt,spacing:3.1pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:7pt)
  let sec(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}

  let title-line()=block(width:100%,below:12pt,sticky:true,align(center,text(size:17pt,meta.title)))
  let front()={
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    v(50pt)
    title-line()
    if not meta.is_blind{
      if has(s("author-byline")){s("author-byline")}
      else if has(g("author_byline")){block(g("author_byline"))}
      else{for a in authors{block(a.name);for u in a.affiliation_list{block(u.name)};if has(a.at("orcid",default:"")){block(a.orcid)}}}
      let corr=authors.find(a=>a.at("corresponding",default:false))
      if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
      if corr!=none or has(g("correspondence_address")) or has(g("correspondence_phone")){
        heading(numbering:none)[Correspondence]
        if corr!=none{block(corr.name)}
        if has(g("correspondence_address")){block(g("correspondence_address"))}
        if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
        if corr!=none and has(corr.at("email",default:"")){block(corr.email)}
      }
      sec("acknowledgements",[Acknowledgments])
      sec("disclaimer",[Disclaimers])
    }

  }
  let abstract()={
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let method-exists()={let b=s("body");let ns=if has(b){b.fields().at("children",default:(b,))}else{()};ns.any(e=>e.func()==heading and e.fields().at("depth",default:0)==1 and e.body in ([Methods],[Materials and methods],[Materials and Methods],[Methodology]))}
  let methods-end()={
    if has(safe("ai-disclosure")){heading(numbering:none,level:2)[AI disclosure];safe("ai-disclosure")}
  }
  let body()={
    let b=s("body");let ns=if has(b){b.fields().at("children",default:(b,))}else{()};let inside=false;let done=false
    for e in ns{if e.func()==heading and e.fields().at("depth",default:0)==1{if inside and not done{methods-end();done=true};inside=e.body in ([Methods],[Materials and methods],[Materials and Methods],[Methodology])};e}
    if (inside or not method-exists()) and not done{methods-end()}
  }
  let declarations()={
    if has(s("body")) or ("author-contributions","competing-interests","funding","consent","consent-publication","data-availability","materials-availability","code-availability","ethics-statement").any(k=>has(safe(k))){
      heading(numbering:none)[Statements and Declarations]
      heading(numbering:none,level:2)[Author Contributions]
      safe("author-contributions")
      heading(numbering:none,level:2)[Competing Interests]
      if has(safe("competing-interests")){safe("competing-interests")}
      else if g("conflict_status")=="none"{[None declared.]}
      heading(numbering:none,level:2)[Funding]
      if has(safe("funding")){safe("funding")}
      else if g("funding_status")=="none"{[None declared.]}
      if has(s("body")) or has(safe("ethics-statement")){heading(numbering:none,level:2)[Ethics approval];safe("ethics-statement")}
      if has(safe("consent")){heading(numbering:none,level:2)[Consent to participate];safe("consent")}
      if has(safe("consent-publication")){heading(numbering:none,level:2)[Consent to publish];safe("consent-publication")}
      if has(safe("data-availability")){heading(numbering:none,level:2)[Data availability];safe("data-availability")}
      if has(safe("materials-availability")){heading(numbering:none,level:2)[Materials availability];safe("materials-availability")}
      if has(safe("code-availability")){heading(numbering:none,level:2)[Code availability];safe("code-availability")}
    }
  }
  show footnote.entry:f=>context{if not query(<lww-note>).any(m=>m.value.loc==f.note.location()) and not query(<hidden-lww-note>).any(m=>m.value==f.note.location()){f}}
  let capture(content,hidden:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<lww-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<lww-art>])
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
      if p.above{p.captions;v(6pt,weak:true)}
      table-notes(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:3pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let art(kind,legend:false,tail:false)=context{
    for (i,x) in query(<lww-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      let cap=if x.n!=none or x.title!=none{if kind==image{[#x.supplement #x.n #if x.title!=none{x.title}]}else{[#x.supplement #x.n. #if x.title!=none{x.title}]}}
      if not legend and (i>0 or tail){pagebreak(weak:true)}
      if kind==table{table-notes({if cap!=none{block(width:100%,below:6pt,sticky:true,cap)};x.body;if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)}})}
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
    let d=s("appendix");let ns=d.fields().at("children",default:(d,));let starts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).fields().at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    if starts.len()==0{heading[Appendix];d}else{for (i,st) in starts.enumerate(){ns.at(st);let stop=starts.at(i+1,default:ns.len());((if i==0{ns.slice(0,st)}else{()})+ns.slice(st+1,stop)).join()}}
  }
  let highlights()={
    if has(s("highlights")) or has(s("body")){heading(numbering:none)[Highlights];s("highlights")}
  }
  if part=="highlights"{set page(columns:1);highlights();return}
  if part=="title-page"{set page(columns:1);front();abstract();declarations();return}
  if part=="supplement"{set page(columns:1);sec("supplement",[Supplemental digital content]);return}
  if part in ("figures","tables"){
    set page(columns:1)
    capture({body();s("figures");s("tables");appendix()},hidden:true)
    art(if part=="figures"{image}else{table});return
  }
  {
    set page(columns:1)
    front()
    abstract()
    declarations()
    if has(s("body")) or has(s("highlights")){pagebreak(weak:true);highlights()}
  }

  if part=="main" and g("figure_placement",d:"inline")=="separate"{
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<lww-art>])
    }
    body();s("figures");s("tables");appendix()
  }else{body();s("figures");s("tables");appendix()}
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);heading(numbering:none)[References];if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt,hanging-indent:1.5em)}else{s("bib_manual")}}
  if part=="main" and g("figure_placement",d:"inline")=="separate"{context if query(<lww-art>).any(x=>x.value.kind==image){heading(numbering:none)[Figure legends];art(image,legend:true)}}
  sec("figure-legends",[Figure legends])
  if part=="complete"{sec("supplement",[Supplemental digital content])}
}
