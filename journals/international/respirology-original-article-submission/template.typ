#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode",d:"main")
  let complete=mode=="complete"
  let original=g("article_type",d:"original")=="original"
  let clinical=g("study_type",d:"unspecified")=="clinical-trial"
  let systematic=g("article_type",d:"original")=="systematic"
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
  show footnote.entry:e=>context if not query(<resp-note-source>).any(m=>m.value==e.note.location()) and not query(<resp-art-note>).any(m=>m.value==e.note.location()) {e}
  let note-symbol(n)=(("*","‡","§").at(calc.rem(n - 1,3)))*(calc.floor((n - 1)/3)+1)
  let table-with-notes(body,note,caption)={
    let notes=notes-of(body)
    caption
    {
      counter("resp-note").update(0)
      show footnote:f=>{
        counter("resp-note").step()
        context{[#super(note-symbol(counter("resp-note").get().first()))#metadata(f.location())<resp-note-source>]}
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
      align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){if has(a.at("present_address",default:"")){super(",")};footnote(a.note)}]).join([, ]));parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors{if has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])};pair([ORCID],a.at("orcid",default:""))}
      correspondence()
    }
  }
  let title-page()={
    identity()
    pair([Abstract word count],g("abstract_word_count"))
    pair([Text word count],g("text_word_count"))
    if named{field([Previous publication or presentation],s("preprint-presentation"))}
  }
  let abs-labs=(((("abstract-introduction","abstract-background","abstract-objective"),[Background and objective]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusion])))
  let registration()=if ("registration_site","registration_id","registration_date").any(k=>has(g(k))){pair([Clinical trial registration],[#g("registration_site") #g("registration_id") #g("registration_date")])}
  let abstract()={
    if has(s("summary")){if original or complete{field([Summary],s("summary"))}else{block[The Summary is only included in Original Articles.]}}
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))){
      major([Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (keys,l) in abs-labs{
        let v=keys.map(s).filter(has).join([ ])
        if original{pair(l,v)}else if has(v){v;parbreak()}
      }
    }
    if meta.keywords_list.len()>0{pair([Key words],meta.keywords_list.join("; "))}
    field([List of abbreviations],s("abbreviations"))
  }
  let statements()={
    let coi=if has(priv("competing-interests")){priv("competing-interests")}else if not named{[Withheld for anonymous review.]}else if g("coi_status")=="none"{[None declared.]}else{none}
    let data=if has(priv("data-availability")){priv("data-availability")}else if clinical and not named{[Withheld for anonymous review.]}else{none}
    field([Data availability statement],data,required:clinical)
    field([AI disclosure statement],priv("ai-disclosure"))
    field([Conflict of Interest Statement],coi,required:true)
    if named{field([Author contributions],(s("author-contributions"),s("credit")).filter(has).join([ ]))}
    let ack=if named{(s("acknowledgements"),priv("funding"),s("collaborators")).filter(has).join([

])}else{priv("funding")}
    field([Acknowledgements],ack)
  }
  let methods-statements()={
    pair([Research ethics approval],priv("ethics"));pair([Patient consent],priv("consent"))
    registration()
    if systematic{pair([PROSPERO registration],g("prospero_id"))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    major([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}else{s("bib_manual")}
  }
  let art-record(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    pdf.artifact([#metadata((kind:f.kind,n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<resp-art>])
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<resp-art>])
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
    set heading(numbering:(..ns)=>{let a=ns.pos();if a.len()==1{[Appendix #numbering("S1",..a)]}else{numbering("S1.1",..a)}},supplement:[])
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
        set math.equation(numbering:i=>[(#numbering("S1.1",n,i))])
        el
      }
    }
  }

  let body-content()={
    let doc=s("body");let found=false
    let required=has(priv("ethics")) or has(priv("consent")) or ("registration_site","registration_id","registration_date","prospero_id").any(k=>has(g(k)))
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let has-methods=nodes.any(el=>el.func()==heading and el.depth==1 and lower(number-text(el.body)).contains("method"))
    for el in nodes{
      if required and not found and not has-methods and el.func()==heading and el.depth==1 and lower(number-text(el.body)) in ("results","discussion","conclusions","conclusion"){
        major([Methods]);methods-statements();found=true
      }
      el
      if not found and el.func()==heading and el.depth==1 and lower(number-text(el.body)).contains("method"){methods-statements();found=true}
    }
    if not found and required{major([Methods]);methods-statements()}
    s("figures");s("tables")
  }
  let capture-only()={
    show:oni-figures
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote):_=>[]
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<resp-art-note>])}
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
  let replay(kind,legends:false)=context for (i,item) in query(<resp-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){if i>0 and not legends{pagebreak(weak:true)};draw(item,legends:legends)}
  let supp()={
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table))){c.update(0)}
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    appendices();field([Supporting information],s("supplementary"));field([Supplementary references],s("supplementary-references"))
  }
  let graph()={show figure:f=>f.body;show figure.caption:none;s("graphical-abstract")}
  if mode=="supplement"{identity();supp();refs()}
  else if mode=="graphical"{set page(numbering:none);align(center+horizon,graph())}
  else if mode=="figures"{capture-only();replay(image)}
  else if mode=="tables"{capture-only();replay(table)}
  else if mode=="cover-letter"{identity();if named{field([Cover letter],s("cover-letter"))}}
  else{
    title-page();pagebreak(weak:true);abstract();revision-body();statements();refs()
    context if query(<resp-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<resp-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image)}
    field([Additional figure legends],s("figure-legends"))
    field([Rich media legends],s("rich-media-legends"))
    if complete{supp();if has(s("graphical-abstract")){major([Graphical abstract]);graph()};if named{field([Cover letter],s("cover-letter"))}}
    else{
      if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))){if original{block[Supporting information is supplied separately.]}else{block[Supporting information is accepted only for Original Articles.]}}
      if has(s("graphical-abstract")){block[Graphical abstract is supplied separately.]}
      if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
    }
  }
}
