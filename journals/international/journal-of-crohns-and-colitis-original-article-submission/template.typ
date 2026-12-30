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
  let short-report=article=="short-report"
  let named=not meta.is_blind
  let priv(k)=s(if named{k}else{k+"-blind"})
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:if named and mode in ("main","title-page","complete","cover-letter"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:13pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:4pt,y:7.8pt),stroke:(_,y)=>if y==0{(top:0.75pt,bottom:0.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set block(width:100%)
  set figure.caption(separator:[. ])
  set math.equation(numbering:"(1)")
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  show footnote.entry:e=>context if not query(<apt-note-source>).any(m=>m.value==e.note.location()) and not query(<apt-art-note>).any(m=>m.value==e.note.location()) {e}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}]))
  let note-symbol(n)=("†","‡","§","¶").at(calc.rem(n - 1,4))*(calc.floor((n - 1)/4)+1)
  let table-with-notes(body,note,caption)={
    let notes=notes-of(body)
    caption
    {
      counter("apt-note").update(0)
      show footnote:f=>{
        counter("apt-note").step()
        context{[#super(note-symbol(counter("apt-note").get().first()))#metadata(f.location())<apt-note-source>]}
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
      align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")} #if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){if has(a.at("present_address",default:"")){super(",")};footnote(a.note)}]).join([, ]));parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors{if has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])};pair([ORCID],a.at("orcid",default:""))}
      correspondence()
    }
  }
  let trial=g(if named{"trial_registration"}else{"trial_registration_blind"})
  let reg()=if has(trial){pair([Clinical trial registration],trial)}
  let title-page()={
    identity()
    pair([Short running title],g("running_title"))
    pair([Total word count],g("word_count"))
    field([Data availability statement],priv("data-availability"))
    field([Conflict of interest],priv("competing-interests"))
    let ethics=priv("title-ethics")
    let consent=priv("title-consent")
    if has(ethics){field([Ethics approval],ethics)}
    else if has(priv("ethics")){if mode=="title-page"{field([Ethics approval],priv("ethics"))}else{pair([Ethics approval],[See Materials and Methods.])}}
    if has(consent){field([Patient consent],consent)}
    else if has(priv("consent")){if mode=="title-page"{field([Patient consent],priv("consent"))}else{pair([Patient consent],[See Materials and Methods.])}}
    field([Permission to reproduce material],priv("permissions"))
    reg()
    field([Study preregistration],priv("study-preregistration"))
    field([Analysis plan preregistration],priv("analysis-preregistration"))
    field([Reporting guidelines],s("reporting-note"))
    if has(priv("funding")) or (mode=="title-page" and named and has(s("acknowledgements"))){
      major([Acknowledgements])
      pair([Funding],priv("funding"))
      if mode=="title-page" and named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
    }
  }
  let abstract()={
    let abs=(("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    let background=(s("abstract-background"),s("abstract-objective")).filter(has).join([ ])
    if has(s("abstract")) or has(background) or abs.any(x=>has(s(x.first()))){
      major([Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      pair([Background and Aims],background)
      for (k,l) in abs{pair(l,s(k))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let statements()={
    if named{
      field([Author contributions],(s("author-contributions"),s("credit"),s("author-approval")).filter(has).join([ ]))
      field([Acknowledgements],s("acknowledgements"))
    }
  }
  let methods-statements()={
    pair([Ethics approval],priv("ethics"))
    pair([Patient consent],priv("consent"))
    if not has(priv("ethics")) and has(priv("title-ethics")){pair([Ethics approval],[See title page.])}
    if not has(priv("consent")) and has(priv("title-consent")){pair([Patient consent],[See title page.])}
    field([AI-assisted writing],priv("ai-writing"),level:2)
    field([AI-assisted methods],priv("ai-methods"),level:2)
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    major([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let art-record(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    pdf.artifact([#metadata((kind:f.kind,n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,alt:meaningful-alt(data.body,data.title)))<apt-art>])
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<apt-art>])
  let draw(item,legends:false)={
    let cap=if item.n!=none{block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[*#item.supplement #item.n.* #if item.title!=none{item.title}])}else{item.title}
    if item.kind==table{
      if legends{cap;if item.translated!=none{item.translated}}else{table-with-notes(item.body,item.note,cap);if item.translated!=none{item.translated}}
    }else{
      if legends{
        cap
        if item.translated!=none{block(width:100%,item.translated)}
        if item.alt.len()>0{alt-line(item.alt)}
        if item.note!=none{block(width:100%,item.note)}
      }else{align(center,item.body);cap;if item.translated!=none{block(width:100%,item.translated)};if item.alt.len()>0{alt-line(item.alt)};if item.note!=none{block(width:100%,item.note)}}
    }
    if not legends{item.footnotes}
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

  let ordered=if short-report{
    (("introduction",[Introduction]),("case-report",[Case Report]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
  }else{
    (("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("case-report",[Case Report]),("discussion",[Discussion]),("conclusions",[Conclusions]))
  }
  let keys=ordered.map(x=>x.first())
  let match-head(h)={
    if h==none{return ()}
    let l=lower(number-text(h.body))
    if l in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
    let alias=(introduction:"introduction",background:"introduction",results:"results",discussion:"discussion",conclusion:"conclusions",conclusions:"conclusions",methods:"methods","materials and methods":"methods","experimental procedures":"methods","materials & methods":"methods","case report":"case-report")
    let k=alias.at(l,default:none);if k==none{()}else{(k,)}
  }
  let filled(k)=has(s(k)) or (k=="methods" and ("ethics","consent","ai-methods","ai-writing","title-ethics","title-consent").any(x=>has(priv(x))))
  let slot(k)={if has(s(k)){s(k);parbreak()};if k=="methods"{methods-statements()}}
  let body-content()={
    let doc=s("body");let groups=();let group=(head:none,items:())
    for n in if has(doc){doc.at("children",default:(doc,))}else{()}{
      if n.func()==heading and n.depth==1{if group.head!=none or group.items.len()>0{groups.push(group)};group=(head:n,items:())}
      else{group.items.push(n)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    for g in groups{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){if k not in represented and k not in emitted and filled(k){heading(numbering:none,l);slot(k);emitted.push(k)}}
      }
      if g.head!=none{g.head}
      for k in matched{if k not in emitted{slot(k);emitted.push(k)}}
      g.items.join();parbreak()
    }
    for (k,l) in ordered{if k not in emitted and filled(k){heading(numbering:none,l);slot(k)}}
    s("figures");s("tables")
  }
  let capture-only()={
    show:oni-figures
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote):_=>[]
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<apt-art-note>])}
    show figure.where(kind:image).or(figure.where(kind:table)):art-record
    show table:raw-record
    body-content()
  }
  let revision-body()={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-record(f)
      if f.numbering!=none{block(above:6pt,below:6pt,[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())) #[appears after the references.]])}
    }
    show table:t=>pdf.artifact([#raw-record(t)#block(above:6pt)[Unnumbered table appears after the references.]])
    body-content()
  }
  let replay(kind,legends:false)=context for (i,item) in query(<apt-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){if i>0 and not legends{pagebreak(weak:true)};draw(item,legends:legends)}
  let supp()={
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table))){c.update(0)}
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    field([Supporting information],s("supplementary"));field([Supplementary references],s("supplementary-references"))
  }
  let source-figures()=context for (i,item) in query(<apt-art>).map(m=>m.value).filter(x=>x.kind==image).enumerate(){if i>0{pagebreak(weak:true)};align(center,item.body);if item.n!=none{block(width:100%,[#item.supplement #item.n])}}
  if mode=="title-page"{title-page()}
  else if mode=="supplement"{title();supp();refs()}
  else if mode=="figures"{capture-only();source-figures()}
  else if mode=="captions"{capture-only();major([Figure legends]);replay(image,legends:true);field([Additional figure legends],s("figure-legends"))}
  else if mode=="tables"{capture-only();replay(table)}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"))}}
  else{
    title-page();abstract();revision-body();statements();refs()
    context if query(<apt-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);major([Figure legends]);replay(image,legends:true);s("figure-legends")}
    context if query(<apt-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<apt-art>).any(m=>m.value.kind==image){pagebreak(weak:true);source-figures()}
    if has(s("appendix")){pagebreak(weak:true);appendices()}
    if complete{supp();if named{field([Cover letter],s("cover-letter"))}}
    else{
      if ("supplementary","supplementary-references").any(k=>has(s(k))){block[Supporting information is supplied separately.]}
      if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
    }
  }
}
