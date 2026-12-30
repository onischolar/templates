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
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:if named and mode in ("main","revision","complete","cover-letter"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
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
  show footnote.entry:e=>context if not query(<obr-note-source>).any(m=>m.value==e.note.location()) and not query(<obr-art-note>).any(m=>m.value==e.note.location()) {e}
  let note-symbol(n)=numbering("a",n)
  let table-with-notes(body,note,caption)={
    let notes=notes-of(body)
    caption
    {
      counter("obr-note").update(0)
      show footnote:f=>{
        counter("obr-note").step()
        context{[#super(note-symbol(counter("obr-note").get().first()))#metadata(f.location())<obr-note-source>]}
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
    pair([Telephone],g("correspondence_phone"));pair([Fax],g("correspondence_fax"))
  }
  let identity()={
    title()
    if named{
      align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){if has(a.at("present_address",default:"")){super(",")};footnote(a.note)}]).join([, ]));parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors{if has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])};pair([ORCID],a.at("orcid",default:""))}
      correspondence()
    }
  }
  let title-page()={
    identity()
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    pair([Running title],g("short_title"))
    if named{field([Acknowledgments],s("acknowledgements"))}
    field([Potential conflicts of interest],priv("competing-interests"))
  }
  let abs-labs=(((("abstract-introduction","abstract-background"),[Introduction]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusion])))
  let abstract()={
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))){major([Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (keys,l) in abs-labs{pair(l,keys.map(s).filter(has).join([ ]))}}
    field([Practitioner Points],s("practitioner-points"))
    field([List of abbreviations],s("abbreviations"))
  }
  let declarations()={
    let coi=if has(priv("competing-interests")){priv("competing-interests")}else if not named{[Withheld for anonymous review.]}else{none}
    field([Conflicts of Interest Statement],coi,required:true)
    if named{field([Acknowledgments],s("acknowledgements"))}
    field([Funding],priv("funding"))
    field([Data accessibility statement],priv("data-availability"))
    if named{field([Authors' contributions],(s("author-contributions"),s("credit")).filter(has).join([ ]))}
  }
  let methods-statements()={pair([Ethical approval],priv("ethics"));pair([Patient consent],priv("consent"));pair([Declaration of AI use],priv("ai-disclosure"));pair([Permissions],priv("permissions"))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    major([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let art-record(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    pdf.artifact([#metadata((kind:f.kind,n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<obr-art>])
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<obr-art>])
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
    set heading(numbering:"A.1",supplement:[Appendix])
    let parts=doc.at("children",default:(doc,))
    let arm=0
    if not parts.any(e=>e.func()==heading and e.depth==1){heading[Appendix]}
    for el in parts{
      if el.func()==heading and el.depth==1{
        arm+=1
        counter(math.equation).update(0)
        el
      }else{
        let n=calc.max(arm,1)
        show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"S1")
        show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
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
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<obr-art-note>])}
    show figure.where(kind:image).or(figure.where(kind:table)):art-record
    show table:raw-record
    body-content()
  }
  let revision-body()={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-record(f)
      if f.numbering!=none{block(above:6pt,below:6pt,[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())) #if mode=="revision"{[is supplied separately; its legend follows the references.]}else{[appears after the references.]}])}
    }
    show table:t=>pdf.artifact([#raw-record(t)#block(above:6pt)[Unnumbered table #if mode=="revision"{[is supplied separately.]}else{[appears after the references.]}]])
    body-content()
  }
  let replay(kind,legends:false)=context for (i,item) in query(<obr-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){if i>0 and not legends{pagebreak(weak:true)};draw(item,legends:legends)}
  let legends()=context{
    let items=query(<obr-art>).map(m=>m.value)
    if items.len()>0 or has(s("figure-legends")){pagebreak(weak:true);major([Table and Figure Legends])
      for item in items.filter(i=>i.kind==table and i.n!=none){block(width:100%,[*#item.supplement #item.n:* #if item.title!=none{item.title}])}
      for item in items.filter(i=>i.kind==image){draw(item,legends:true)}
      s("figure-legends")
    }
  }
  let figure-sources()=context for (i,item) in query(<obr-art>).map(m=>m.value).filter(x=>x.kind==image).enumerate(){
    if i>0{pagebreak(weak:true)}
    align(center,item.body)
    if item.n!=none{block(width:100%,[#item.supplement #item.n])}
  }
  let supp()={
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table))){c.update(0)}
    show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    appendices();field([Supporting information],s("supplementary"));field([Supplementary references],s("supplementary-references"))
  }
  let graph()={show figure:f=>f.body;show figure.caption:none;s("graphical-abstract")}
  if mode=="supplement"{identity();supp();refs()}
  else if mode=="graphical"{set page(width:50mm,height:60mm,margin:0pt,numbering:none);align(center+horizon,graph())}
  else if mode in ("figures","tables","captions"){
    capture-only()
    if mode=="figures"{figure-sources()}else if mode=="tables"{replay(table)}else{legends()}
  }
  else if mode=="cover-letter"{title();correspondence();if named{field([Cover letter],s("cover-letter"))}}
  else{
    title-page();pagebreak(weak:true);abstract();revision-body();declarations();refs();legends()
    if mode!="revision"{
      context if query(<obr-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
      context if query(<obr-art>).any(m=>m.value.kind==image){pagebreak(weak:true);figure-sources()}
    }
    if complete{supp();if has(s("graphical-abstract")){major([Graphical abstract]);graph()};if named{field([Cover letter],s("cover-letter"))}}
    else{
      if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))){block[Supporting information is supplied separately.]}
      if has(s("graphical-abstract")){block[Graphical abstract is supplied separately.]}
      if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
    }
  }
}
