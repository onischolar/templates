#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k,default:"")=meta.at(k,default:default)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_mode",default:"main")
  let article=g("article_type",default:"clinical")
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):it=>if it.supplement==[Appendix]{it}else{show text:upper;it}
  show heading.where(level:2):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<neuro-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<neuro-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label,level:1)=if has(s(k)){let v=s(k);if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.depth==level){heading(level:level,numbering:none,label)};v;parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let decl(k,label,level:1)=if has(safe(k)){heading(level:level,numbering:none,label);safe(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:lead,strong(meta.title))}
  let signatures()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let orgs=authors.map(units).flatten().dedup()
    for a in authors{
      [#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}];parbreak()
      field([ORCID:],a.at("orcid",default:""));field([Present address:],a.at("present_address",default:""))
    }
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))};field([Address:],g("correspondence_address"));field([Telephone:],g("correspondence_phone"))
  }
  let title-page()={title();if named{field([Article type:],(clinical:[Clinical Research],laboratory:[Laboratory Research],trial:[Clinical Trial],quantitative:[Quantitative Review],qualitative:[Qualitative Review]).at(article));signatures();part("acknowledgements",[Acknowledgments]);decl("funding",[Funding]);decl("conflict-of-interest",[Conflicts of interest]);decl("author-contributions",[Author contributions])}}
  let abstract()={
    let parts=((("abstract-background","abstract-objectives"),[Background and Objectives]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusion]))
    if has(s("abstract")) or parts.any(x=>x.first().any(k=>has(s(k)))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (keys,label) in parts{let v=keys.map(s).filter(has).join([ ]);if has(v){if article=="qualitative"{v;parbreak()}else{field([#label:],v)}}}
    }
    field([Running Title:],g("short_title"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.sorted().join("; "))}
    if has(s("abbreviations")){field([Abbreviations:],s("abbreviations"))}
  }
  let core-body()={
    let doc=s("body");let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let m=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let eth()={decl("ethics",[Ethics approval],level:2);decl("consent",[Patient consent],level:2);decl("data-availability",[Data availability],level:2);decl("trial-registration",[Clinical trial registration],level:2)}
    let ai()=decl("ai-disclosure",[Use of artificial intelligence],level:2)
    let discussion=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body))=="discussion")
    if m!=none{
      let nxt=nodes.slice(m+1).position(e=>e.func()==heading and e.depth==1);let stop=if nxt==none{nodes.len()}else{m+1+nxt}
      nodes.slice(0,m+1).join();eth();nodes.slice(m+1,stop).join();ai()
      if discussion!=none and discussion>=stop{let end=nodes.slice(discussion+1).position(e=>e.func()==heading and e.depth==1);let k=if end==none{nodes.len()}else{discussion+1+end};nodes.slice(stop,k).join();part("limitations",[Limitations],level:2);nodes.slice(k).join()}else{nodes.slice(stop).join();part("limitations",[Limitations])}
    }else{nodes.join();parbreak();eth();ai();part("limitations",[Limitations])}
    s("tables");s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none,[References]);if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}}
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<neuro-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<neuro-art> #if not only{[Unnumbered table is supplied separately.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<neuro-source-note>])}
      doc
    }else{doc}
  }
  let note-mark(n)={
    numbering("a",n)
  }
  let replay(kind,graphics:false,art-only:false,legends-only:false)=context for (i,p) in query(<neuro-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table and legends-only{if label!=none{block(width:100%,label)}}else if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("neuro-note").update(0)
      {
        show footnote:f=>{counter("neuro-note").step();context{let n=counter("neuro-note").get().first();[#super(note-mark(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<neuro-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<neuro-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(note-mark(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only and not (kind==table and legends-only){if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }

  let supplement()={title();if named{signatures()};set figure(numbering:"S1");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);part("supplementary",[Supplemental Digital Content]);part("supplementary-references",[Supplementary references]);if mode=="supplement"{refs()}}
  if mode=="title"{title-page()}
  else if mode=="cover"{if named{title();part("cover-letter",[Cover letter]);signatures()}}
  else if mode=="figures"{capture(core-body(),only:true);capture(s("appendix"),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(core-body(),only:true);capture(s("appendix"),only:true);replay(table)}
  else if mode=="captions"{capture(core-body(),only:true);capture(s("appendix"),only:true);heading(numbering:none,[Figure Legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supplement()}
  else{
    title-page();if mode=="complete" and named and has(meta.title){pagebreak(weak:true)}
    abstract();capture(core-body())
    if has(s("appendix")){counter(heading).update(0);set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())});capture(s("appendix"))}
    if not named{decl("funding",[Funding]);decl("conflict-of-interest",[Conflicts of interest]);decl("author-contributions",[Author contributions])}
    refs()
    if mode=="complete"{context if query(<neuro-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}}
    context if query(<neuro-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image,graphics:mode=="complete");s("figure-legends")}
    part("video-legends",[Video Legends]);part("supplementary-legends",[Supplemental Digital Content Legends])
    if mode=="complete"{if has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);supplement()};if named{part("cover-letter",[Cover letter])}}
    else{if has(s("supplementary")) or has(s("supplementary-references")){[Supplemental Digital Content is supplied separately.];parbreak()};if named and has(s("cover-letter")){[Cover letter is supplied separately.]}}
  }
}
