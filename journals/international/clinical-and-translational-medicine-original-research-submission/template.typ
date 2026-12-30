#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode",d:"main")
  let complete=mode=="complete"
  let article=g("article_type",d:"original")
  let named=not meta.is_blind
  let priv(k)=s(if named{k}else{k+"-blind"})
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:if named and mode in ("main","complete","cover-letter"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:13pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:4pt,stroke:(_,y)=>if y==0{(top:0.75pt,bottom:0.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set block(width:100%)
  set figure.caption(separator:[. ])
  set math.equation(numbering:"(1)")
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  show footnote.entry:e=>context if not query(<ctm-note-source>).any(m=>m.value==e.note.location()) and not query(<ctm-art-note>).any(m=>m.value==e.note.location()) and not query(<ctm-end-note>).any(m=>m.value.loc==e.note.location()){e}
  let note-symbol(n)=(("†","‡","§","¶").at(calc.rem(n - 1,4)))*(calc.floor((n - 1)/4)+1)
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    [#super(str(n))#pdf.artifact([#metadata((loc:f.location(),n:n,body:f.body))<ctm-end-note>])]
  }
  let endnotes()=context{
    let notes=query(<ctm-end-note>)
    if notes.len()>0{
      heading(numbering:none,[Footnotes])
      for mark in notes{block(width:100%,above:6pt,[#super(str(mark.value.n)) #mark.value.body])}
    }
  }
  let table-with-notes(body,note,caption)={
    let notes=notes-of(body)
    caption
    {
      counter("ctm-note").update(0)
      show footnote:f=>{
        counter("ctm-note").step()
        context{[#super(note-symbol(counter("ctm-note").get().first()))#metadata(f.location())<ctm-note-source>]}
      }
      body
    }
    if note!=none{block(above:5pt,note)}
    for (i,n) in notes.enumerate(){block(width:100%,[#super(note-symbol(i+1)) #n])}
  }
  show:oni-figures.with(layout:p=>if p.kind==table{p.words;table-with-notes(p.body,p.note,p.captions);p.footnotes}else{oni-figure-layout(p)})
  let field(l,v,level:1,required:false)=if has(v) or required{heading(numbering:none,level:level,l);if has(v){v;parbreak()}}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let major(l)=heading(numbering:none,text(size:13pt,l))
  let title()=if has(meta.title){align(center,block(width:100%,sticky:true,below:6pt,text(size:16pt,weight:"bold",meta.title)))}
  let title-page()={
    title()
    if named{
      align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){if has(a.at("present_address",default:"")){super(",")};footnote(a.note)}]).join([, ]));parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors{if has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])};pair([ORCID],a.at("orcid",default:""))}
      for a in authors.filter(x=>x.at("corresponding",default:false)){pair([Correspondence],[#a.name#if has(a.at("email",default:"")){[, #a.email]}#if has(g("correspondence_address")){[, #g("correspondence_address")]}])}
    }
    pair([Running title],g("short_title"))
    if named{field([Acknowledgments],if has(s("acknowledgements")){s("acknowledgements")}else{[Not applicable.]})}

  }
  let abs-labs=if article=="review"{((("abstract-background",),[Background]),(("abstract-main-body","abstract-methods","abstract-results"),[Main body]),(("abstract-conclusion","abstract-conclusions"),[Conclusion]))}
    else{((("abstract-background",),[Background]),(("abstract-methods","abstract-main-body"),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusions]))}
  let abstract()={
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))){
      if article in ("letter","short") and not complete{block[Abstract is not included in this article type.]}else{
        major([Abstract]);if has(s("abstract")){s("abstract");parbreak()}
        for (keys,l) in abs-labs{pair(l,keys.map(s).filter(has).join([ ]))}
      }
    }
    pair([Trial registration],g("registration_id"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let statement(k,flag:none)=if has(priv(k)){priv(k)}else if not named{[Withheld for anonymous review.]}else if flag!=none and g(flag)=="not-applicable"{[Not applicable.]}else{none}
  let declarations()={
    field([List of abbreviations],s("abbreviations"))
    major([Declarations])
    let eth=(priv("ethics"),priv("consent")).filter(has).join([ ])
    field([Ethics approval and consent to participate],if has(eth){eth}else{statement("ethics",flag:"ethics_applicability")},level:2,required:true)
    field([Consent for publication],statement("consent-for-publication",flag:"publication_consent_applicability"),level:2,required:true)
    field([Data availability statement],statement("data-availability"),level:2,required:true)
    field([Conflict of interest],statement("competing-interests"),level:2,required:true)
    let funding=if has(priv("funding")){priv("funding")}else if named and g("funding_status")=="none"{[No specific funding was received.]}else{statement("funding")}
    field([Funding],funding,level:2,required:true)
    if named{field([Authors' contributions],(s("author-contributions"),s("credit")).filter(has).join([ ]),level:2);field([Authors' information],s("authors-information"),level:2)}
    field([Declaration of AI use],priv("ai-disclosure"),level:2)
  }
  let methods-statements()=if named{pair([Permission for tools and methods],s("tool-permission"))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    major([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}else{s("bib_manual")}
  }
  let art-record(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    pdf.artifact([#metadata((kind:f.kind,n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<ctm-art>])
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<ctm-art>])
  let draw(item,legends:false)={
    let cap=if item.n!=none{block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[*#item.supplement #item.n.* #if item.title!=none{item.title}])}else{item.title}
    if item.kind==table{
      table-with-notes(item.body,item.note,cap)
      if item.translated!=none{item.translated}
    }else{
      if legends{
        cap
        if item.translated!=none{block(width:100%,item.translated)}
        if item.note!=none{block(width:100%,item.note)}
      }else{align(center,item.body);if item.n!=none{block(width:100%,[ #item.supplement #item.n ])}}
    }
    if item.kind==table or legends{item.footnotes}
  }
  let appendices()=context{
    let doc=s("appendix")
    if not has(doc){return}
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
  }

  let body-content()={
    let doc=s("body");let found=false
    if has(doc){for el in doc.at("children",default:(doc,)){el;if not found and el.func()==heading and el.depth==1 and lower(number-text(el.body)).contains("method"){methods-statements();found=true}}}
    if not found{methods-statements()}
    s("figures");s("tables");if complete{appendices()}
  }
  let capture-only()={
    show:oni-figures
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote):_=>[]
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<ctm-art-note>])}
    show figure.where(kind:image).or(figure.where(kind:table)):art-record
    show table:raw-record
    body-content()
  }
  let main-body()={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-record(f)
      if f.numbering!=none{block(above:6pt,below:6pt,[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())) #if f.kind==image and not complete{[is supplied separately; its legend follows the tables.]}else{[appears at the end of the manuscript.]}])}
    }
    show table:t=>pdf.artifact([#raw-record(t)#block(above:6pt)[Unnumbered table appears at the end of the manuscript.]])
    body-content()
  }
  let replay(kind,legends:false)=context for (i,item) in query(<ctm-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){if i>0 and not legends{pagebreak(weak:true)};draw(item,legends:legends)}
  let supp()={appendices();field([Supplementary material],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  if mode=="supplement"{title();supp();refs();endnotes()}
  else if mode in ("figures","tables","captions"){capture-only();replay(if mode=="tables"{table}else{image},legends:mode=="captions");if mode=="captions"{field([Additional figure legends],s("figure-legends"))}}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"))}}
  else{
    title-page()
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))){pagebreak(weak:true)}
    abstract()
    main-body()
    declarations()
    refs()
    context if query(<ctm-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<ctm-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);major([Figure legends]);replay(image,legends:true);s("figure-legends")}
    if complete{context if query(<ctm-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image)}}else{context if query(<ctm-art>).any(m=>m.value.kind==image){block[Source figures are supplied separately.]}}
    endnotes()
    if complete{field([Supplementary material],s("supplementary"));field([Supplementary references],s("supplementary-references"));if named{field([Cover letter],s("cover-letter"))}}
    else{
      if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))){block(above:6pt)[Supplementary material is supplied separately.]}
      if named and has(s("cover-letter")){block(above:6pt)[Cover letter is supplied separately.]}
    }
  }
}
