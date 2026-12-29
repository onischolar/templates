#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode",d:"main")
  let complete=mode=="complete"
  let named=not meta.is_blind
  let priv(k)=s(if named{k}else{k+"-blind"})
  let authors=if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:if named and mode in ("main","complete","title-page","cover-letter"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:24pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(numbering:"1",gap:6pt)
  set math.equation(numbering:"(1)")
  let notes-of(c)=if c==none {()} else if c.func()==footnote {(c.body,)} else {c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  show footnote.entry:e=>context if not query(<prd-note-source>).any(m=>m.value==e.note.location()) and not query(<prd-art-source-note>).any(m=>m.value==e.note.location()){e}
  let table-with-notes(body,note,caption)={
    let notes=notes-of(body)
    caption
    {
      counter("prd-note").update(0)
      show footnote:f=>{
        counter("prd-note").step()
        context{[#super(numbering("a",counter("prd-note").get().first()))#metadata(f.location())<prd-note-source>]}
      }
      body
    }
    if note!=none{block(above:5pt,note)}
    for (i,n) in notes.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #n])}
  }
  show:oni-figures.with(layout:p=>if p.kind==table{p.words;table-with-notes(p.body,p.note,p.captions);p.footnotes}else{oni-figure-layout(p)})
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:15pt,weight:"bold",hyphenate:false,meta.title))}
  let correspondents=authors.filter(a=>a.at("corresponding",default:false))
  let first-corresp=if correspondents.len()>0 and mode in ("main","complete","title-page","cover-letter"){authors.position(a=>a==correspondents.first())}else{none}
  let star-n=if first-corresp!=none{authors.slice(0,first-corresp).filter(a=>has(a.at("present_address",default:""))).len()+1}else{none}
  set footnote(numbering:n=>str(n - (if star-n!=none and n > star-n{1}else{0})))
  let title-page()={
    title()
    if named{
      for (i,a) in authors.enumerate(){
        [#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if first-corresp==i{
          footnote(numbering:n=>"*",[Corresponding author: #correspondents.map(x=>[#x.name#if has(x.at("email",default:"")){[, #x.email]}]).join([; ])#if has(g("correspondence_address")){[; #g("correspondence_address")]}#if has(g("correspondence_phone")){[; #g("correspondence_phone")]}])
        }else if a in correspondents{super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
    }
  }
  let abs-labs=((("abstract-background","abstract-objective"),[Background]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusions]))
  let abstract()={
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (keys,l) in abs-labs{pair(l,keys.map(s).filter(has).join([ ]))}
    }
    pair([Trial registration],g("trial_registration"))
  }
  let methods-extra()={
    field([Ethical approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
  }
  let body-content()={
    let body=s("body")
    let parts=if has(body){body.at("children",default:(body,))}else{()}
    let defs=(([Introduction],"introduction",([Introduction],[INTRODUCTION])),([Methods],"methods",([Methods],[METHODS],[Materials and Methods],[Materials and methods])),([Results],"results",([Results],[RESULTS])),([Discussion],"discussion",([Discussion],[DISCUSSION])),([Conclusions],"conclusions",([Conclusion],[Conclusions],[CONCLUSION])))
    let indices=defs.map(d=>parts.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
    let content-of(i)={s(defs.at(i).at(1));if i==1{methods-extra()};parbreak()}
    for i in range(2){if indices.at(i)==none and has(s(defs.at(i).at(1))){heading(defs.at(i).first());content-of(i)}}
    for (i,el) in parts.enumerate(){el;if i in indices{content-of(indices.position(v=>v==i))}}
    if indices.at(1)==none and not has(s("methods")){methods-extra()}
    for i in range(2,defs.len()){if indices.at(i)==none and has(s(defs.at(i).at(1))){heading(defs.at(i).first());content-of(i)}}
    s("tables")
    s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let art-data(f)=context {
    let p=oni-parts(f)
    let d=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:d.body,title:d.title,translated:d.translated,note:d.note,footnotes:d.footnotes))<prd-art>])
  }
  let raw-art(t,marker:false)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<prd-art>#if marker{block(above:6pt)[Unnumbered table is supplied separately.]}])
  let capture(body,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))} is supplied separately.])}
    }
    show table:t=>raw-art(t,marker:not source-only)
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<prd-art-source-note>])}
      body
    }else{body}
  }
  let replay(kind,legend:false)=context {
    for (i,item) in query(<prd-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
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
  let declarations()={
    if named{field([CRediT authorship contribution statement],s("credit"));field([Author contributions],s("author-contributions"))}
    field([Conflict of interest],priv("competing-interests"))
    field([Funding],priv("funding"))
    field([Declaration of generative AI and AI-assisted technologies in the writing process],priv("ai-disclosure"))
    field([Data availability],priv("data-availability"))
    if named{field([Acknowledgements],s("acknowledgements"))}
  }
  let has-supp=("supplementary","supplementary-references").any(k=>has(s(k)))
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
  let supp()={field([Supplementary material],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  let graphical()={show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}
  if mode=="title-page"{title-page()}
  else if mode=="highlights"{field([Highlights],s("highlights"))}
  else if mode=="graphical-abstract"{graphical()}
  else if mode=="cover-letter"{title-page();if named{field([Cover letter],s("cover-letter"))}}
  else if mode=="supplement"{title();supp();refs()}
  else if mode in ("tables-file","figures-file","legend-file"){
    capture({body-content();appendices()},source-only:true)
    replay(if mode=="tables-file"{table}else{image},legend:mode=="legend-file")
    if mode=="legend-file"{field([Additional figure legends],s("figure-legends"))}
  }else{
    title-page()
    abstract()
    if complete{body-content()}else{capture(body-content())}
    declarations()
    if complete{appendices()}else{capture(appendices())}
    refs()
    if not complete{context if query(<prd-art>).any(m=>m.value.kind==image){heading(numbering:none)[Figure captions];replay(image,legend:true)}}
    if has(s("figure-legends")){field([Additional figure captions],s("figure-legends"))}
    if has-supp{
      if complete{pagebreak(weak:true);supp()}else{block(above:8pt)[Supplementary material is supplied separately.]}
    }
    if has(s("highlights")){if complete{field([Highlights],s("highlights"))}else{block(above:8pt)[Highlights are supplied separately.]}}
    if has(s("graphical-abstract")){if complete{graphical()}else{block(above:8pt)[Graphical abstract is supplied separately.]}}
    if named and has(s("cover-letter")){
      if complete{field([Cover letter],s("cover-letter"))}else{block(above:8pt)[Cover letter is supplied separately.]}
    }
  }
}
