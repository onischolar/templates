#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode",d:"initial")
  let complete=mode=="complete"
  let revision=mode=="revision"
  let insight=g("article_type",d:"review")=="insight"
  let named=not meta.is_blind
  let priv(k)=s(if named{k}else{k+"-blind"})
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:if named and mode in ("initial","revision","complete","cover-letter"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:18pt,below:9pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(numbering:"1",gap:6pt)
  set math.equation(numbering:"(1)")
  let notes-of(c)=if c==none {()} else if c.func()==footnote {(c.body,)} else {c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  show footnote.entry:e=>context if not query(<mrr-note-source>).any(m=>m.value==e.note.location()) and not query(<mrr-art-source-note>).any(m=>m.value==e.note.location()){e}
  let table-with-notes(body,note,caption)={
    let notes=notes-of(body)
    caption
    {
      counter("mrr-note").update(0)
      show footnote:f=>{
        counter("mrr-note").step()
        context{[#super(numbering("a",counter("mrr-note").get().first()))#metadata(f.location())<mrr-note-source>]}
      }
      body
    }
    if note!=none{block(above:5pt,note)}
    for (i,n) in notes.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #n])}
  }
  show:oni-figures.with(layout:p=>if p.kind==table{p.words;table-with-notes(p.body,p.note,p.captions);p.footnotes}else{oni-figure-layout(p)})
  let field(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:10pt,text(size:16pt,weight:"bold",meta.title))}
  let title-page()={
    title()
    if named{
      for (i,a) in authors.enumerate(){
        [#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors.filter(x=>x.at("corresponding",default:false)){
        pair([Corresponding author],[#a.name#if has(a.at("email",default:"")){[, #a.email]}#if has(g("correspondence_address")){[, #g("correspondence_address")]}])
        pair([ORCID],a.at("orcid",default:""))
      }
      if has(s("acknowledgements")) or has(s("funding")){heading(numbering:none)[Acknowledgments];s("acknowledgements");parbreak();pair([Funding],s("funding"))}
    }else if has(s("funding-blind")){heading(numbering:none)[Acknowledgments];pair([Funding],s("funding-blind"))}
  }
  let abstract()={
    field([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let prose()={
    let body=s("body")
    let parts=if has(body){body.at("children",default:(body,))}else{()}
    let intro=parts.position(e=>e.func()==heading and e.depth==1 and e.body in ([Introduction],[INTRODUCTION]))
    let outlook=parts.position(e=>e.func()==heading and e.depth==1 and e.body in ([Outlook],[OUTLOOK]))
    if intro==none and has(s("introduction")){heading[Introduction];s("introduction");parbreak()}
    for (i,el) in parts.enumerate(){el;if i==intro{s("introduction");parbreak()};if i==outlook{s("outlook");parbreak()}}
    if outlook==none and has(s("outlook")){heading[Outlook];s("outlook");parbreak()}
  }
  let body-content()={
    if insight{
      show heading:h=>text(weight:"regular",style:"normal",h.body+[. ])
      prose()
    }else{prose()}
    s("tables")
    s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}else{s("bib_manual")}
  }
  let art-data(f)=context {
    let p=oni-parts(f)
    let d=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:d.body,title:d.title,translated:d.translated,note:d.note,footnotes:d.footnotes))<mrr-art>])
  }
  let raw-art(t,marker:false)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<mrr-art>#if marker{block(above:6pt)[Unnumbered table is supplied separately.]}])
  let capture(body,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))} is supplied separately.])}
    }
    show table:t=>raw-art(t,marker:not source-only)
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<mrr-art-source-note>])}
      body
    }else{body}
  }
  let replay(kind,legend:false)=context {
    for (i,item) in query(<mrr-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if i>0 and not legend{pagebreak(weak:true)}
      let caption=if item.n!=none{block(width:100%,above:8pt,below:5pt,sticky:kind==table,[*#item.supplement #item.n.* #item.title])}else{item.title}
      if kind==table{
        table-with-notes(item.body,item.note,caption)
      }else{
        if not legend{align(center,item.body)}
        caption
        if item.note!=none{block(item.note)}
      }
      if item.translated!=none{block(item.translated)}
      item.footnotes
    }
  }
  let appendices()=context{
    let doc=s("appendix")
    if not has(doc){return}
    let saved=(counter(heading),counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)).map(c=>(c,c.get()))
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let parts=doc.at("children",default:(doc,))
    let arm=0
    if not parts.any(e=>e.func()==heading and e.depth==1){heading[Appendix]}
    for el in parts{
      if el.func()==heading and el.depth==1{
        arm+=1
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
        el
      }else{
        let n=calc.max(arm,1)
        set figure(numbering:i=>numbering("A.1",n,i))
        set math.equation(numbering:i=>[(#numbering("A.1",n,i))])
        el
      }
    }
    for (c,n) in saved{c.update(n)}
  }
  let declarations()={
    field([Conflict of interest],priv("competing-interests"))
    field([Ethics approval],priv("ethics"))
    field([Informed consent],priv("consent"))
    field([Data availability],priv("data-availability"))
    field([Declaration of generative AI and AI-assisted technologies],priv("ai-disclosure"))
    if named{field([Author contributions],s("author-contributions"))}
  }
  let supp()={field([Supporting information],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  if mode=="figures-file" or mode=="tables-file"{
    capture(body-content(),source-only:true)
    replay(if mode=="tables-file"{table}else{image})
    if mode=="figures-file"{field([Additional figure legends],s("figure-legends"))}
  }else if mode=="appendix"{title();appendices();refs()}
  else if mode=="supplement"{title();supp();refs()}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"))}}
  else{
    title-page()
    abstract()
    if revision{capture(body-content())}else{
      show figure.where(kind:image):f=>context{art-data(f);f}
      body-content()
    }
    declarations()
    refs()
    context if query(<mrr-art>).any(m=>m.value.kind==image){heading(numbering:none)[Figure legends];replay(image,legend:true)}
    field([Additional figure legends],s("figure-legends"))
    if named{field([Author biosketches],s("author-biographies"))}
    if complete{appendices();supp();if named{field([Cover letter],s("cover-letter"))}}
    else{
      if has(s("appendix")){block(above:8pt)[Appendices are supplied separately.]}
      if has(s("supplementary")) or has(s("supplementary-references")){block(above:8pt)[Supporting information is supplied separately.]}
      if named and has(s("cover-letter")){block(above:8pt)[Cover letter is supplied separately.]}
    }
  }
}
