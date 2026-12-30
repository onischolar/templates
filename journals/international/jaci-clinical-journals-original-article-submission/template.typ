#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode",d:"complete")
  let complete=mode=="complete"
  let named=not meta.is_blind
  let global=g("journal_profile",d:"in-practice")=="global"
  let lines=g("line_numbers",d:"journal")=="on" or (not global and g("line_numbers",d:"journal")=="journal")
  let priv(k)=s(if named{k}else{k+"-blind"})
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:if named and mode in ("main","complete","cover-letter","title-page"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if lines and mode in ("main","complete")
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
  show footnote.entry:e=>context if not query(<jaci-note-source>).any(m=>m.value==e.note.location()) and not query(<jaci-art-note>).any(m=>m.value==e.note.location()) {e}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let note-symbol(n)=numbering("a",n)
  let table-with-notes(body,note,caption)={
    let notes=notes-of(body)
    if not (global and complete){caption}
    {
      counter("jaci-note").update(0)
      show footnote:f=>{
        counter("jaci-note").step()
        context{[#super(note-symbol(counter("jaci-note").get().first()))#metadata(f.location())<jaci-note-source>]}
      }
      body
    }
    if global and complete{caption}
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
  let degrees=g("author_degrees").split(";").map(str.trim)
  let identity()={
    title()
    if named{
      for (i,a) in authors.enumerate(){
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree){[, #degree]}#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}]
        if has(a.at("present_address",default:"")){footnote(numbering:"1",[Present address: #a.present_address])}
        if has(a.at("note",default:"")){[, #a.note]}
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors{if has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])};pair([ORCID],a.at("orcid",default:""))}
      correspondence()
    }
  }
  let title-page()={
    identity()
    pair([Running title],g("short_title"))
    if named{pair([Telephone],g("correspondence_phone"));pair([Fax],g("correspondence_fax"))}
    pair([Abstract word count],g("abstract_word_count"));pair([Text word count],g("word_count"))
    let funding=priv("funding")
    field([Funding],if has(funding){funding}else if named and g("no_funding",d:false){[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}else{none},required:named)
    let disclosure=priv("competing-interests")
    field([Disclosure statement],if has(disclosure){disclosure}else if g("no_conflict",d:false){[The authors declare no conflict of interest.]}else if not named{[Withheld for anonymous review.]}else{none},required:true)
    field([Data availability statement],priv("data-availability"))
    field([Permissions],s("permission"))
  }
  let reg()=if ("trial_registry","trial_id","trial_url").any(k=>has(g(k))){pair([Trial registration],[#g("trial_registry") #g("trial_id") #g("trial_url")])}
  let abstract()={
    let parts=(([Background],s("abstract-background")),([Objective],s("abstract-objective")),([Methods],s("abstract-methods")),([Results],s("abstract-results")),([Conclusion],s("abstract-conclusions")))
    if has(s("abstract")) or parts.any(x=>has(x.last())){
      major([Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (l,v) in parts{pair(l,v)}
    }
    reg()
    let highlights=(("highlight-known",[What is already known about this topic?]),("highlight-adds",[What does this article add to our knowledge?]),("highlight-management",[How does this study impact current management guidelines?]))
    if not global or highlights.any(x=>has(s(x.first()))){
      major([Highlights box])
      for (k,l) in highlights{if has(s(k)) or not global{field(l,s(k),level:2,required:true)}}
    }
    field([Clinical Implications],s("clinical-implications"))
    field([Key Messages],s("key-messages"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    field([Abbreviations],s("abbreviations"))
  }
  let statements()={
    if named{field([Acknowledgments],s("acknowledgements"));field([Author contributions],(s("author-contributions"),s("credit")).filter(has).join([ ]))}
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],priv("ai-declaration"))
  }
  let methods-statements()={pair([Ethics approval],priv("ethics"));pair([Informed consent],priv("consent"))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    major([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let art-data(f)={
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    (kind:f.kind,n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,alt:meaningful-alt(data.body,data.title))
  }
  let art-record(f)=context pdf.artifact([#metadata(art-data(f))<jaci-art>])
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<jaci-art>])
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
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      set figure(numbering:"E1")
      set math.equation(numbering:"(E1)")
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
  let filled(k)=has(s(k)) or (k=="methods" and (("ethics","consent").any(x=>has(priv(x)))))
  let slot(k)={if has(s(k)){s(k);parbreak()};if k=="methods"{methods-statements()}}
  let body-content(section-pages:true)={
    show figure.where(kind:table):set figure(numbering:"I")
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
        for (k,l) in ordered.slice(0,at){if k not in represented and k not in emitted and filled(k){if section-pages{pagebreak(weak:true)};heading(numbering:none,l);slot(k);emitted.push(k)}}
      }
      if g.head!=none{if section-pages and matched.len()>0{pagebreak(weak:true)};g.head}
      for k in matched{if k not in emitted{slot(k);emitted.push(k)}}
      g.items.join();parbreak()
    }
    for (k,l) in ordered{if k not in emitted and filled(k){if section-pages{pagebreak(weak:true)};heading(numbering:none,l);slot(k)}}
    s("figures");s("tables")
  }
  let capture-only()={
    show:oni-figures
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote):_=>[]
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<jaci-art-note>])}
    show figure.where(kind:image).or(figure.where(kind:table)):art-record
    show table:raw-record
    body-content(section-pages:false)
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
  let replay(kind,legends:false)=context for (i,item) in query(<jaci-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){if i>0 and not legends{pagebreak(weak:true)};draw(item,legends:legends)}
  let supp()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"E1")
    appendices();field([Online Repository],s("supplementary"));field([Repository references],s("supplementary-references"))
  }
  let source-figures()=context for (i,item) in query(<jaci-art>).map(m=>m.value).filter(x=>x.kind==image).enumerate(){if i>0{pagebreak(weak:true)};align(center,item.body)}
  let graphical()={
    title()
    heading(numbering:none)[Visual summary]
    set figure(numbering:none)
    show figure.where(kind:image):f=>{f.body;if f.caption!=none{f.caption.body}}
    block(width:100%,breakable:false,{s("graphical-abstract")})
    s("graphical-abstract-text")
  }
  if mode=="title-page"{title-page()}
  else if mode=="graphical-abstract"{graphical()}
  else if mode=="supplement"{title();heading(numbering:none)[Supplementary material];capture-only();supp();refs()}
  else if mode=="figures"{capture-only();source-figures()}
  else if mode=="captions"{capture-only();replay(image,legends:true);field([Additional figure legends],s("figure-legends"))}
  else if mode=="tables"{capture-only();replay(table)}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"))}}
  else{
    title-page()
    pagebreak(weak:true)
    abstract()
    if complete{inline-body()}else{main-body()}
    statements()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if not complete{
      context if query(<jaci-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);major([Figure legends]);replay(image,legends:true);s("figure-legends");parbreak()}
      context if query(<jaci-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
      if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))){major([Online Repository]);[Repository material is supplied separately.];parbreak()}
      if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){block(above:8pt)[Visual summary is supplied separately.]}
      if named and has(s("cover-letter")){block(above:8pt)[Cover letter is supplied separately.]}
    }else{field([Additional figure legends],s("figure-legends"));if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){pagebreak(weak:true);graphical()};supp();if named{field([Cover letter],s("cover-letter"))}}
  }
}
