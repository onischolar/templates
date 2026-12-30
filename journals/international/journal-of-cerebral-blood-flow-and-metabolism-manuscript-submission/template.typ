#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"complete")
  let lead=15.6pt
  let kind=m("article_type",default:"research")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:context{
    set text(size:10pt)
    h(1fr);counter(page).display("1")
  })
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show heading:set block(above:lead,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<jcbfm-art-note>).any(m=>m.value==e.note.location()) and not query(<jcbfm-table-note>).any(m=>m.value.loc==e.note.location()){e}
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let signatures(details:true)=if named{
    let equals=m("equal_author_names").split(regex(" *; *")).filter(has).dedup()
    if authors.len()>0{authors.map(a=>[#a.name#if details and a.name in equals{super("*")}#if details and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ]);parbreak()}
    if details{
      for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      if equals.len()>0{[#text("*") #equals.join("; "). These authors contributed equally to this work.];parbreak()}
      for a in authors{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}
    }
  }
  let correspondence()=if named{
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    if c.len()>0 or has(m("correspondence_address")){
      heading(numbering:none,[Correspondence to])
      for a in c{field([Name:],a.name);field([Email:],a.at("email",default:""))}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
    }
  }
  let disclosures()={
    if named and has(s("acknowledgements")) or has(safe("writing-assistance")){
      heading(numbering:none,[Acknowledgements]);if named{s("acknowledgements");parbreak()};field([Writing assistance:],safe("writing-assistance"))
    }
    let contributions=has(s("author-contributions")) or has(s("credit"))
    if kind in ("research","rapid","negative"){
      heading(numbering:none,[Author Contributions])
      if named{for k in ("author-contributions","credit"){if has(s(k)){s(k);parbreak()}}}
    }else if named and contributions{
      if mode=="complete"{heading(numbering:none,[Author Contributions (not part of submission)]);for k in ("author-contributions","credit"){if has(s(k)){s(k);parbreak()}}}
      else{[Author contribution statement is not included in this submission type.];parbreak()}
    }
    heading(numbering:none,[Statements and Declarations])
    let funding=if has(safe("funding")){safe("funding")}else if named and m("no_funding",default:false){[The authors received no financial support for the research, authorship, and/or publication of this article.]}else{none}
    let coi=if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if named and m("no_conflict",default:false){[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article]}else{none}
    for (l,v) in (([Ethical considerations],safe("ethics")),([Consent to participate],safe("consent")),([Consent for publication],safe("consent-publication")),([Declaration of conflicting interest],coi),([Funding statement],funding),([Data availability],safe("data-availability"))){
      heading(level:2,numbering:none,l)
      if has(v){v}else if named{[Not applicable]}else{[Withheld for anonymous review.]}
      parbreak()
    }
    if named{for a in authors{field([Present address (#a.name):],a.at("present_address",default:""));field([Author note (#a.name):],a.at("note",default:""))}}
    field([AI-assisted technology:],safe("ai-disclosure"))
  }
  let details()={
    title();field([Article type:],(research:[Original Article],review:[Review Article],mini-review:[Mini Review],opinion:[Opinion Article],brief-opinion:[Brief Opinion],rapid:[Rapid Communication],commentary:[Commentary],negative:[Negative Results Report]).at(kind))
    signatures();correspondence();field([Running headline:],m("running_head"))
  }
  let abstract()={
    let keys=("abstract","abstract-objective","abstract-background","abstract-methods","abstract-results","abstract-conclusions")
    if keys.any(k=>has(s(k))) or has(safe("trial-registration")){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      if kind in ("research","rapid","negative","review","mini-review"){
        let background=(s("abstract-background"),s("abstract-objective")).filter(has).join([ ])
        for (l,v) in (([Background:],background),([Methods:],s("abstract-methods")),([Results:],s("abstract-results")),([Conclusion:],s("abstract-conclusions"))){field(l,v)}
      }else{for k in keys.slice(1){if has(s(k)){s(k);parbreak()}}}
      field([Trial registration:],safe("trial-registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.sorted(key:x=>lower(x)).join("; "))}
  }
  let has-ga=has(s("graphical-abstract")) or has(s("graphical-abstract-points"))
  let ga(art:true)=if has-ga{
    heading(numbering:none,[Graphical abstract])
    {
      show figure.where(kind:image):f=>context{
        let p=oni-parts(f)
        let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
        pdf.artifact([#metadata(f.location())<jcbfm-ga-item>]);if art{align(center,v.body)};if v.title!=none{block(v.title)};if v.translated!=none{block(v.translated)};if v.note!=none{block(v.note)};v.footnotes
      }
      s("graphical-abstract")
    }
    s("graphical-abstract-points")
    if not art{parbreak();[Graphical abstract is supplied separately.]}
  }
  show ref:r=>context{let e=r.element;if e!=none and e.func()==figure and query(<jcbfm-ga-item>).any(m=>m.value==e.location()){link(r.target,[Graphical abstract])}else{r}}
  let method-disclosures()={
    field([Ethics approval:],safe("ethics"));field([Use of AI:],safe("ai-methods"));part("reporting-note",[Reporting guidelines])
  }
  let clean-body()={
    let doc=s("body");let found=false
    for e in if has(doc){doc.at("children",default:(doc,))}else{()}{
      e
      if not found and e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"){method-disclosures();found=true}
    }
    if not found{method-disclosures()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jcbfm-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{if mode=="complete"{[appears after References.]}else{[is supplied separately.]}}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jcbfm-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jcbfm-art-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jcbfm-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jcbfm-note").update(0)
      {
        show footnote:f=>{counter("jcbfm-note").step();context{let n=numbering("a",counter("jcbfm-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jcbfm-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jcbfm-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendix()={
    if has(s("appendix")){
      counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):e=>context block(sticky:true,strong([Appendix #counter(heading).display("A")#if lower(number-text(e.body))!="appendix"{[. #e.body]}]))
      let a=s("appendix");if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading(level:1,[Appendix])};a
    }
  }
  let supp()={
    title();signatures(details:false);heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    appendix();s("supplementary");part("supplementary-references",[Supplementary references])
    if mode=="supplement"{refs()}
  }
  let cover()={title();if named{part("cover-letter",[Cover letter]);field([Writing assistance:],s("writing-assistance"))}}
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true,art-only:false)}
  else if mode=="graphical-abstract"{ga()}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="title"{details()}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{cover()}
  else if mode=="response"{title();if named{part("response-letter",[Author response to referees])}}
  else{
    details();pagebreak(weak:true);abstract()
    if has-ga{pagebreak(weak:true);ga(art:mode=="complete");counter(figure.where(kind:image)).update(0)}
    pagebreak(weak:true);capture(clean-body())
    disclosures()
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")){[Supplementary information is supplied separately.];parbreak()}
    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<jcbfm-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Titles and legends to figures]);replay(image,graphics:mode=="complete");s("figure-legends")
    }
    context if query(<jcbfm-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    if mode!="complete" and named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    if mode!="complete" and named and has(s("response-letter")){[Author response to referees is supplied separately.];parbreak()}
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
      if named and has(s("response-letter")){pagebreak(weak:true);part("response-letter",[Author response to referees])}
    }
  }
}
