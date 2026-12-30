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
  let original=article in ("original","short")
  let named=not meta.is_blind
  let priv(k)=s(if named{k}else{k+"-blind"})
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:if named and mode in ("main","revision","complete","cover-letter"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:13pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:4pt,stroke:(_,y)=>if y==0{(top:0.75pt,bottom:0.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set block(width:100%)
  set figure.caption(separator:[. ])
  set math.equation(numbering:"(1)")
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  show footnote.entry:e=>context if not query(<jraas-note-source>).any(m=>m.value==e.note.location()) and not query(<jraas-art-note>).any(m=>m.value==e.note.location()) {e}
  let note-symbol(n)=numbering("a",n)
  let table-with-notes(body,note,caption)={
    let notes=notes-of(body)
    caption
    {
      counter("jraas-note").update(0)
      show footnote:f=>{
        counter("jraas-note").step()
        context{[#super(note-symbol(counter("jraas-note").get().first()))#metadata(f.location())<jraas-note-source>]}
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
  let correspondence()=if named{
    for a in authors.filter(x=>x.at("corresponding",default:false)){pair([Correspondence],[#a.name#if has(a.at("email",default:"")){[, #a.email]}#if has(g("correspondence_address")){[, #g("correspondence_address")]}])}

  }
  let identity()={
    title()
    if named{
      align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")} #if has(a.at("note",default:"")){footnote(a.note)}]).join([, ]));parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors{if has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])};pair([ORCID],a.at("orcid",default:""))}
      correspondence()
    }
  }
  let coi=if has(priv("competing-interests")){priv("competing-interests")}else if named and g("coi_status")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}else{none}
  let funding=if has(priv("funding")){priv("funding")}else if named and g("funding_status")=="none"{[The authors received no financial support for the research, authorship, and/or publication of this article.]}else{none}
  let declaration-rows=(([Ethical considerations],priv("ethics")),([Consent to participate],priv("consent")),([Consent for publication],priv("consent-for-publication")),([Declaration of conflicting interest],coi),([Funding statement],funding),([Data availability],priv("data-availability")))
  let value(v)=if has(v){v}else if named{[Not applicable]}else{[Withheld for anonymous review.]}
  let title-page()={
    identity()
    if named{
      pair([Telephone],g("correspondence_phone"))
      for a in authors{if has(a.at("present_address",default:"")){pair([Present address noted at manuscript end],a.name)}}
      field([Acknowledgements],s("acknowledgements"))
    }
    for (l,v) in declaration-rows{field(l,value(v))}
  }
  let registration()=if has(priv("trial-registration")){pair([Trial registration],priv("trial-registration"))}
  let abs-labs=(((("abstract-introduction","abstract-background","abstract-objective"),[Hypothesis/Introduction]),(("abstract-methods",),[Materials and Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusions])))
  let abstract()={
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))){
      major([Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (keys,l) in abs-labs{let v=keys.map(s).filter(has).join([ ]);if original{pair(l,v)}else if has(v){v;parbreak()}}
    }
    registration()
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    field([List of abbreviations],s("abbreviations"))
  }
  let statements()={
    if named{field([Acknowledgements],s("acknowledgements"));field([Writing assistance],priv("writing-assistance"));field([Author Contributions],(s("author-contributions"),s("credit")).filter(has).join([ ]))}
    major([Statements and Declarations])
    for (l,v) in declaration-rows{field(l,value(v),level:2)}
    if named{for a in authors{if has(a.at("present_address",default:"")){pair([Present address],[#a.name: #a.present_address])}}}
    field([AI-assisted technology],priv("ai-declaration"))
  }
  let methods-statements()={pair([Ethical approval],priv("ethics"));pair([Informed consent],priv("consent"));field([Reporting guidelines],s("reporting-note"),level:2)}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    major([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}else{s("bib_manual")}
  }
  let art-record(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    pdf.artifact([#metadata((kind:f.kind,n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<jraas-art>])
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<jraas-art>])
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
      }else{align(center,item.body);cap;if item.translated!=none{block(width:100%,item.translated)};if item.note!=none{block(width:100%,item.note)}}
    }
    item.footnotes
  }
  let appendices()=context{
    let doc=s("appendix")
    if not has(doc){return}
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let a=ns.pos();if a.len()==1{[Appendix #numbering("A",..a)]}else{numbering("A.1",..a)}},supplement:[])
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
        show figure.where(kind:image):set figure(supplement:[Fig.],numbering:i=>numbering("A.1",n,i))
        show figure.where(kind:table):set figure(supplement:[Table],numbering:i=>numbering("A.1",n,i))
        set math.equation(numbering:i=>[(#numbering("A.1",n,i))])
        el
      }
    }
  }

  let body-content()={
    let doc=s("body");let found=false
    if has(doc){for el in doc.at("children",default:(doc,)){el;if not found and el.func()==heading and el.depth==1 and lower(number-text(el.body)).contains("method"){methods-statements();found=true}}}
    if not found{methods-statements()}
    s("figures");s("tables")
  }
  let capture-only()={
    show:oni-figures
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote):_=>[]
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<jraas-art-note>])}
    show figure.where(kind:image).or(figure.where(kind:table)):art-record
    show table:raw-record
    body-content()
  }
  let revision-body()={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-record(f)
      if f.numbering!=none{block(above:6pt,below:6pt,[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())) #if f.kind==image and not complete{[is supplied separately; its legend follows the references.]}else{[appears after the references.]}])}
    }
    show table:t=>pdf.artifact([#raw-record(t)#block(above:6pt)[Unnumbered table appears after the references.]])
    body-content()
  }
  let replay(kind,legends:false)=context for (i,item) in query(<jraas-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){if i>0 and not legends{pagebreak(weak:true)};draw(item,legends:legends)}
  let supp()={
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table))){c.update(0)}
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    appendices();field([Supporting information],s("supplementary"));field([Supplementary references],s("supplementary-references"))
  }
  if mode=="title-page"{title-page()}
  else if mode=="supplement"{title();supp();refs()}
  else if mode=="figures"{capture-only();replay(image)}
  else if mode=="captions"{capture-only();replay(image,legends:true);field([Additional figure legends],s("figure-legends"))}
  else if mode=="tables"{capture-only();replay(table)}
  else if mode=="conflict"{title();field([Declaration of conflicting interest],value(coi))}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"));field([Writing assistance],priv("writing-assistance"))}}
  else{
    title-page();pagebreak(weak:true);abstract();revision-body();statements();refs()
    context if query(<jraas-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<jraas-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);major(if complete{[Figures and legends]}else{[Figure legends]});replay(image,legends:not complete);s("figure-legends")}
    if complete{supp();if named{field([Cover letter],s("cover-letter"))}}
    else{
      if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))){block[Supporting information is supplied separately.]}
      if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
    }
  }
}
