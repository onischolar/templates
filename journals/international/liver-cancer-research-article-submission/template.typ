#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode",d:"main")
  let complete=mode=="complete"
  let narrative=g("article_type",d:"original")=="narrative"
  let named=not meta.is_blind
  let priv(k)=s(if named{k}else{k+"-blind"})
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let face=("Calibri","Carlito",..latin-sans)
  let headface=("Cambria",..latin-serif)
  set document(title:meta.title,author:if named and mode in ("main","complete","cover-letter"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(top:25mm,left:25mm,right:25mm,bottom:20mm),numbering:"1",number-align:bottom+right)
  set text(font:face,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:6pt)
  set heading(numbering:none)
  show heading:set text(font:headface,size:12pt,weight:"bold")
  show heading:set block(above:13pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:4pt,stroke:(_,y)=>if y==0{(top:0.75pt,bottom:0.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set block(width:100%)
  set figure.caption(separator:[. ])
  set math.equation(numbering:"(1)")
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}]))
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  show footnote.entry:e=>context if not query(<lic-note-source>).any(m=>m.value==e.note.location()) and not query(<lic-art-note>).any(m=>m.value==e.note.location()){e}
  let table-with-notes(body,note,caption)={
    let notes=notes-of(body)
    caption
    {
      counter("lic-note").update(0)
      show footnote:f=>{
        counter("lic-note").step()
        context{[#super(numbering("a",counter("lic-note").get().first()))#metadata(f.location())<lic-note-source>]}
      }
      body
    }
    if note!=none{block(above:5pt,note)}
    for (i,n) in notes.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #n])}
  }
  let format-art(p)=if p.kind==table{p.words;table-with-notes(p.body,p.note,p.captions);p.footnotes}else if p.kind==image{
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)}
  show:oni-figures.with(layout:format-art)
  let field(l,v,level:1,required:false)=if has(v) or required{heading(numbering:none,level:level,l);if has(v){v;parbreak()}}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let major(l)=heading(numbering:none,text(size:13pt,l))
  let title()=if has(meta.title){align(center,block(width:100%,sticky:true,below:6pt,text(font:headface,size:14pt,weight:"bold",style:"italic",meta.title)))}
  let title-page()={
    align(center,text(font:headface,size:14pt,weight:"bold",style:"italic",if narrative{[Review Article]}else if g("article_type")=="systematic"{[Systematic Review]}else if g("article_type")=="brief"{[Brief Report]}else{[Research Article]}))
    title()
    if named{
      align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ]));parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors.filter(x=>x.at("corresponding",default:false)){pair([Corresponding author],[#a.name#if has(a.at("email",default:"")){[, #a.email]}#if has(g("correspondence_address")){[, #g("correspondence_address")]}]);pair([ORCID],a.at("orcid",default:""))}
    }
    pair([Short Title],g("short_title"))
  }
  let abs-labs=((("abstract-introduction",),[Introduction]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusion]))
  let abstract()={
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))){
      major([Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (keys,l) in abs-labs{
        let v=keys.map(s).filter(has).join([ ])
        if narrative{if has(v){v;parbreak()}}else{pair(l,v)}
      }
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    field([Lay summary],s("lay-summary"))
  }
  let declarations()={
    major([Statements])
    if named{field([Acknowledgement],s("acknowledgements"),level:2)}
    field([Statement of Ethics],priv("statement-of-ethics"),level:2,required:true)
    field([Conflict of Interest Statement],priv("conflict-of-interest"),level:2,required:true)
    let funding=if has(priv("funding")){priv("funding")}else if named and g("funding_status")=="none"{[None declared.]}else{none}
    field([Funding],funding,level:2,required:true)
    if named{field([Author Contributions],s("author-contributions"),level:2,required:true)}
    field([Data Availability Statement],priv("data-availability"),level:2,required:true)
    field([Declaration of AI use],priv("ai-disclosure"),level:2)
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    major([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:8pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  let art-record(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    pdf.artifact([#metadata((kind:f.kind,n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,alt:meaningful-alt(data.body,data.title)))<lic-art>])
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<lic-art>])
  let draw(item)={
    let cap=if item.n!=none{block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[*#item.supplement #item.n.* #if item.title!=none{item.title}])}else{item.title}
    if item.kind==table{
      table-with-notes(item.body,item.note,cap)
      if item.translated!=none{item.translated}
    }else{
      align(center,item.body)
      cap
      if item.translated!=none{item.translated}
      alt-line(item.alt)
      if item.note!=none{item.note}
    }
    item.footnotes
  }
  let body-content()={s("body");s("figures");s("tables")}
  let capture-only()={
    show:oni-figures
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote):_=>[]
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<lic-art-note>])}
    show figure.where(kind:image).or(figure.where(kind:table)):art-record
    show table:raw-record
    body-content()
  }
  let main-body()={
    show figure.where(kind:table):f=>context{
      art-record(f)
      if f.numbering!=none{block(above:6pt,below:6pt,[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())) appears at the end of the manuscript.])}
    }
    show table:t=>pdf.artifact([#raw-record(t)#block(above:6pt)[Unnumbered table appears at the end of the manuscript.]])
    body-content()
  }
  let replay(kind)=context for (i,item) in query(<lic-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){if i>0{pagebreak(weak:true)};draw(item)}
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
  let supp()={appendices();field([Supplementary material],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  let graphic()={show figure:f=>f.body;show figure.caption:none;s("graphical-abstract")}
  if mode=="supplement"{title();supp();refs()}
  else if mode=="graphical"{set page(width:127mm,height:50.8mm,margin:0pt,numbering:none);align(center+horizon,graphic())}
  else if mode in ("figures","tables"){capture-only();replay(if mode=="figures"{image}else{table});if mode=="figures"{field([Additional figure legends],s("figure-legends"))}}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"))}}
  else{
    title-page()
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))){pagebreak(weak:true)}
    abstract()
    main-body()
    declarations()
    refs()
    field([Additional figure legends],s("figure-legends"))
    context if query(<lic-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    if complete{supp();if has(s("graphical-abstract")){major([Graphical abstract]);graphic()};if named{field([Cover letter],s("cover-letter"))}}
    else{
      if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))){block(above:6pt)[Supplementary material is supplied separately.]}
      if has(s("graphical-abstract")){block(above:6pt)[Graphical abstract is supplied separately.]}
      if named and has(s("cover-letter")){block(above:6pt)[Cover letter is supplied separately.]}
    }
  }
}
