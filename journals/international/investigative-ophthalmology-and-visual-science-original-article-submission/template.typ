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
  let mode=m("document_mode",default:"main")
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:30mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if m("line_numbers",default:true) and mode in ("main","complete")
  show selector(raw).or(figure).or(footnote.entry):set par.line(numbering:none) if m("line_numbers",default:true) and mode in ("main","complete")
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:18pt,below:8pt,sticky:true)
  set table(inset:(x:5pt,y:4pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show quote.where(block:true):q=>block(inset:(left:35.45pt,right:21.25pt),above:12pt,below:18pt,q.body)
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<iovs-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<iovs-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[#a.name#if details and units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if details and has(a.at("present_address",default:"")){footnote(numbering:"1",[Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
    }
    if details{for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""));field([Social media (#a.name):],a.at("social_media",default:""))}
      for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author:],a.name)}
      field([Correspondence address:],m("correspondence_address"))
    }
  }
  let conflict()=if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if named and m("no_conflict",default:false){[The authors report there are no competing interests to declare.]}else if not named{[Withheld for anonymous review.]}else{[Not provided.]}
  let details()={
    title();signatures();field([Word count:],m("word_count"));field([Grant support:],safe("funding"));if named{field([Meeting presentation:],s("meeting-presentation"))}
  }
  let abstract()={
    let p=(("abstract-aim",[Purpose:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    if has(s("abstract")) or p.any(x=>has(s(x.first()))) or has(safe("trial-registration")){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in p{field(l,s(k))}
      field([Trial registration:],safe("trial-registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let method-disclosures()={
    parbreak()
    field([Ethical approval:],safe("ethics"));field([Informed consent:],safe("consent"));field([Animal research:],safe("animal-ethics"));field([Consent for publication:],safe("consent-publication"));field([Trial details:],safe("trial-details"));field([Use of AI:],safe("ai-disclosure"))
  }
  let body()={
    let doc=s("body")
    let entries=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let key(h)=if h.func()==heading and h.depth==1{let x=lower(number-text(h.body));if x=="introduction"{"introduction"}else if x.contains("method"){"methods"}else if x in ("results","results and discussion","results & discussion"){"results"}else if x=="discussion"{"discussion"}else if x in ("conclusion","conclusions"){"conclusions"}else{none}}else{none}
    let seen=()
    for e in nodes{
      let k=key(e)
      if k!=none{for (j,l) in entries{if j==k{break};if j not in seen and not nodes.any(x=>key(x)==j) and (has(s(j)) or j=="methods" and ("ethics","consent","animal-ethics","consent-publication","trial-details","ai-disclosure").any(x=>has(safe(x)))){heading(numbering:none,l);s(j);if j=="methods"{method-disclosures()};seen.push(j)}}}
      e
      if k!=none and k not in seen{s(k);if k=="methods"{method-disclosures()};seen.push(k);if k=="results" and lower(number-text(e.body)) in ("results and discussion","results & discussion"){s("discussion");seen.push("discussion")}}
    }
    for (j,l) in entries{if j not in seen and (has(s(j)) or j=="methods" and ("ethics","consent","animal-ethics","consent-publication","trial-details","ai-disclosure").any(x=>has(safe(x)))){heading(numbering:none,l);s(j);if j=="methods"{method-disclosures()}}}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<iovs-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{if mode=="main" and m("figures_separate",default:false){[is supplied separately.]}else{[appears in the figures section.]}}else{[appears in the tables section.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<iovs-art> #if not only and markers{[Unnumbered table appears in the tables section.]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<iovs-source-note>])}
      doc
    }else{doc}
  }
  let note-mark(n)=range(1+calc.floor((n - 1)/6)).map(_=>("*","†","‡","§","||","#").at(calc.rem(n - 1,6))).join()
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<iovs-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("iovs-note").update(0)
      {
        show footnote:f=>{counter("iovs-note").step();context{let n=note-mark(counter("iovs-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<iovs-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<iovs-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading[Appendix]}
    a
  }
  let supp()={
    title();if named{signatures(details:false)}
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    s("supplementary");part("foreign-language-abstract",[Foreign language abstract]);if mode=="supplement"{refs()}
  }
  let cover()={
    title();if named{signatures(details:false);part("cover-letter",[Cover letter])}
  }
  if mode=="title"{details()}
  else if mode=="figures"{capture({body();s("appendix");s("tables");s("figures")},only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture({body();s("appendix");s("tables");s("figures")},only:true);replay(table)}
  else if mode=="figure-legends"{capture({body();s("appendix");s("tables");s("figures")},only:true);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{cover()}
  else{
    details();pagebreak(weak:true)
    abstract()
    capture(body())
    parbreak()
    if named{part("acknowledgements",[Acknowledgments]);part("author-contributions",[Author contributions])}
    if has(safe("funding")){field([Grant support:],safe("funding"))}
    heading(numbering:none,[Disclosure]);if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if named and m("no_conflict",default:false){authors.map(a=>[#a.name, None]).join([; ])}else if not named{[Withheld for anonymous review.]}else{[Not provided.]};parbreak()
    field([Data availability:],safe("data-availability"))
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if has(s("appendix")){pagebreak(weak:true);capture(appendix())}
    capture({s("tables");s("figures")},markers:false)
    context if query(<iovs-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends");parbreak()
    }
    context if query(<iovs-art>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<iovs-art>).any(m=>m.value.kind==image) and (mode=="complete" or not m("figures_separate",default:false)){
      pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true,art-only:true)
    }
    if has(s("supplementary")) or has(s("foreign-language-abstract")){if mode=="complete" or not m("supplement_separate",default:true){pagebreak(weak:true);supp()}else{[Supplementary material is supplied separately.];parbreak()}}
    if mode=="complete" and named and has(s("cover-letter")){pagebreak(weak:true);cover()}
  }
}
