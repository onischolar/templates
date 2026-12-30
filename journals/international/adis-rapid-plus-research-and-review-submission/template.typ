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
  let research=article in ("original","brief")
  let systematic=article=="systematic"
  let named=not meta.is_blind
  let priv(k)=s(if named{k}else{k+"-blind"})
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:if named and mode in ("main","complete","cover-letter","supplement"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and mode in ("main","complete")
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:4pt,stroke:(_,y)=>if y==0{(top:0.75pt,bottom:0.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set block(width:100%)
  set figure.caption(separator:[. ])
  set math.equation(numbering:"(1)")
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  show footnote.entry:e=>context if not query(<rapid-note-source>).any(m=>m.value==e.note.location()) and not query(<rapid-inline-note>).any(m=>m.value==e.note.location()) and not query(<rapid-art-note>).any(m=>m.value==e.note.location()) {e}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let note-symbol(n)=numbering("a",n)
  let table-with-notes(body,note,caption)={
    let notes=notes-of(body)
    caption
    {
      counter("rapid-note").update(0)
      show footnote:f=>{
        counter("rapid-note").step()
        context{[#super(note-symbol(counter("rapid-note").get().first()))#metadata(f.location())<rapid-note-source>]}
      }
      body
    }
    if notes.len()>0{counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    if note!=none{block(above:5pt,align(left,note))}
    for (i,n) in notes.enumerate(){block(width:100%,[#super(note-symbol(i+1)) #n])}
  }
  show:oni-figures.with(layout:p=>if p.kind==table{p.words;table-with-notes(p.body,p.note,p.captions);p.footnotes}else{oni-figure-layout(p)})
  let field(l,v,level:1,required:false)=if has(v) or required{heading(numbering:none,level:level,l);if has(v){v;parbreak()}}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let major(l)=heading(numbering:none,text(size:13pt,l))
  let title()=if has(meta.title){block(width:100%,sticky:true,below:6pt,text(size:14pt,weight:"bold",meta.title))}
  let correspondence()=if named{
    for a in authors.filter(x=>x.at("corresponding",default:false)){pair([Correspondence],[#a.name#if has(a.at("email",default:"")){[, #a.email]}#if has(g("correspondence_address")){[, #g("correspondence_address")]}])}

  }
  let identity()={
    title()
    if named{
      for (i,a) in authors.enumerate(){
        [#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]
        if has(a.at("present_address",default:"")){footnote(numbering:"a",[Present address: #a.present_address])}
        if has(a.at("note",default:"")){[, #a.note]}
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors{if has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])};pair([ORCID],a.at("orcid",default:""))}
      correspondence()
    }
  }
  let title-page()={
    identity()
    if named{pair([On behalf of],g("study_group"));pair([Prior Presentation],g("prior_presentation"))}
  }
  let reg()=if ("trial_registry","trial_id","trial_url").any(k=>has(g(k))){pair([Trial registration],[#g("trial_registry") #g("trial_id") #g("trial_url")])}
  let abstract()={
    let parts=(([Introduction],(s("abstract-objective"),s("abstract-background")).filter(has).join([ ])),([Methods],s("abstract-methods")),([Results],s("abstract-results")))
    let parts=parts+(if systematic{(([Discussion],s("abstract-discussion")),)}else{()})+(([Conclusion],(s("abstract-conclusions"),if not systematic{s("abstract-discussion")}).filter(has).join([ ])),)
    if has(s("abstract")) or parts.any(x=>has(x.last())){
      major([Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (l,v) in parts{if research or systematic{pair(l,v)}else if has(v){v;parbreak()}}
    }
    reg()
    field([Plain Language Summary],s("plain-language-summary"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.sorted(key:x=>lower(x)).join("; "))}
    heading(numbering:none)[Key Summary Points]
    if research{
      field([Why carry out this study?],s("key-summary-why"),level:2)
      field([What was learned from the study?],s("key-summary-learned"),level:2)
    }else{for k in ("key-summary-why","key-summary-learned"){if has(s(k)){s(k);parbreak()}}}
    s("key-points");parbreak()
  }
  let ethical()=(priv("ethics"),priv("consent")).filter(has).join([ ])
  let statements()={
    major([Acknowledgements])
    if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
    field([Funding],priv("funding"),level:2)
    field([Medical Writing, Editorial, and Other Assistance],priv("medical-writing"),level:2)
    if named{field([Author Contributions],(s("author-contributions"),s("credit")).filter(has).join([ ]),level:2)}
    field([Conflict of Interest],priv("competing-interests"),level:2,required:true)
    field([Ethical Approval],ethical(),level:2,required:true)
    field([Data Availability],priv("data-availability"),level:2,required:true)
    if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))) and not complete{[Supplementary material is supplied separately.];parbreak()}
  }
  let methods-statements()={field([Ethics],ethical(),level:2);field([AI assistance],priv("ai-declaration"),level:2)}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    major([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let art-data(f)={
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    (kind:f.kind,n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,alt:meaningful-alt(data.body,data.title))
  }
  let art-record(f)=context pdf.artifact([#metadata(art-data(f))<rapid-art>])
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<rapid-art>])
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
  let appendices()={
    let doc=s("appendix")
    if has(doc){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      doc
    }
  }
  let ordered=(( "introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusion]))
  let keys=ordered.map(x=>x.first())
  let match-head(h)={
    if h==none{return ()}
    let l=lower(number-text(h.body))
    if l in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
    let alias=(introduction:"introduction",background:"introduction",results:"results",discussion:"discussion",conclusion:"conclusions",conclusions:"conclusions",methods:"methods","materials and methods":"methods","experimental procedures":"methods","materials & methods":"methods")
    let k=alias.at(l,default:none);if k==none{()}else{(k,)}
  }
  let filled(k)=has(s(k)) or (k=="discussion" and has(s("limitations"))) or (k=="methods" and (("ethics","consent").any(x=>has(priv(x))) or has(priv("ai-declaration"))))
  let slot(k)={if has(s(k)){s(k);parbreak()};if k=="methods"{methods-statements()};if k=="discussion"{field([Limitations],s("limitations"),level:2)}}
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
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<rapid-art-note>])}
    show figure.where(kind:image).or(figure.where(kind:table)):art-record
    show table:raw-record
    body-content()
  }
  let inline-body()={
    show figure.where(kind:image):f=>context{let item=art-data(f);block(width:100%,draw(item))}
    body-content()
  }
  let main-body()={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-record(f)
      if f.numbering!=none{block(above:6pt,below:6pt,[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())) #if f.kind==table{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#raw-record(t)#block(above:6pt)[Unnumbered table appears after References.]])
    body-content()
  }
  let replay(kind,legends:false)=context for (i,item) in query(<rapid-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){if i>0 and not legends{pagebreak(weak:true)};draw(item,legends:legends)}
  let supp()={for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)};set figure(numbering:"S1");set math.equation(numbering:"(S1)");appendices();field([Supporting information],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  let source-figures()=context for (i,item) in query(<rapid-art>).map(m=>m.value).filter(x=>x.kind==image).enumerate(){if i>0{pagebreak(weak:true)};align(center,item.body)}
  let graphical()={
    title()
    heading(numbering:none)[Graphical abstract]
    set figure(numbering:none)
    show figure.where(kind:image):f=>{f.body;if f.caption!=none{f.caption.body}}
    s("graphical-abstract")
    s("graphical-abstract-text")
  }
  if mode=="graphical-abstract"{graphical()}
  else if mode=="supplement"{identity();heading(numbering:none)[Supplementary material];pagebreak(weak:true);supp();refs()}
  else if mode=="figures"{capture-only();source-figures()}
  else if mode=="captions"{capture-only();replay(image,legends:true);field([Additional figure legends],s("figure-legends"))}
  else if mode=="tables"{capture-only();replay(table)}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"))}}
  else{
    title-page()
    abstract()
    if complete{inline-body()}else{main-body()}
    statements();refs()
    if not complete{
      context if query(<rapid-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
      context if query(<rapid-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);major([Figure legends]);replay(image,legends:true);s("figure-legends");parbreak()}
    }else{field([Additional figure legends],s("figure-legends"))}
    if complete{if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){pagebreak(weak:true);graphical()};supp();if named{field([Cover letter],s("cover-letter"))}}
    else{if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){block(above:8pt)[Graphical abstract is supplied separately.]};if named and has(s("cover-letter")){block(above:8pt)[Cover letter is supplied separately.]}}
  }
}
