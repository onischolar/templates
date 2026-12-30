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
  let kind=m("article_type",default:"original")
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:18pt,below:8pt,sticky:true)
  set table(inset:(x:5pt,y:4pt),align:left+top,stroke:0.5pt)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<phj-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<phj-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,strong(meta.title))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[#a.name#if details and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]);parbreak()
    }
    if details{for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""));field([Present address (#a.name):],a.at("present_address",default:""))}
      for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author:],a.name)}
      field([Correspondence address:],m("correspondence_address"));field([Telephone:],m("phone"));field([Corresponding author degrees:],m("author_degrees"))
    }
  }
  let firstpage()={
    title();field([Short title:],m("short_title"));signatures()
    if named{part("equal-contribution",[Equal contribution]);field([Trial registry URL:],m("trial_registry_url"))}
    field([Article type:],if kind=="review"{[Review article]}else{[Original research]})
    field([Text word count:],m("word_count"));field([Conflict of interest:],safe("conflict-of-interest"))
  }
  let abstract()={
    let p=(("abstract-background",[Background:]),("abstract-aims",[Aims:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    if has(s("abstract")) or p.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in p{if kind=="review"{if has(s(k)){s(k);parbreak()}}else{field(l,s(k))}}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.sorted(key:lower).join("; "))}
  }
  let method-disclosures()={
    parbreak()
    field([Ethical approval:],safe("ethics"));field([Informed consent:],safe("consent"));field([Trial registration:],safe("trial-registration"));
  }
  let body()={
    let doc=s("body")
    let entries=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let key(h)=if h.func()==heading and h.depth==1{let x=lower(number-text(h.body));if x=="introduction"{"introduction"}else if x.contains("method"){"methods"}else if x=="results"{"results"}else if x=="discussion"{"discussion"}else if x in ("conclusion","conclusions"){"conclusions"}else{none}}else{none}
    let seen=()
    let in-methods=false
    let stats-done=false
    let stats()=if has(s("statistical-analysis")){heading(level:2,numbering:none,[Statistical analysis]);s("statistical-analysis");parbreak()}
    for e in nodes{
      let k=key(e)
      if e.func()==heading and e.depth==1 and in-methods and k!="methods"{if not stats-done{stats()};stats-done=true;in-methods=false}
      if k=="methods"{in-methods=true}
      if k!=none{for (j,l) in entries{if j==k{break};if j not in seen and not nodes.any(x=>key(x)==j) and (has(s(j)) or j=="methods" and (("ethics","consent","trial-registration").any(x=>has(safe(x))) or has(s("statistical-analysis")))){heading(numbering:none,l);s(j);if j=="methods"{method-disclosures();if not stats-done{stats();stats-done=true}};seen.push(j)}}}
      e
      if in-methods and e.func()==heading and e.depth==2 and lower(number-text(e.body))=="statistical analysis" and not stats-done{s("statistical-analysis");parbreak();stats-done=true}
      if k!=none and k not in seen{s(k);if k=="methods"{method-disclosures()};seen.push(k)}
    }
    if in-methods and not stats-done{stats();stats-done=true}
    for (j,l) in entries{if j not in seen and (has(s(j)) or j=="methods" and (("ethics","consent","trial-registration").any(x=>has(safe(x))) or has(s("statistical-analysis")))){heading(numbering:none,l);s(j);if j=="methods"{method-disclosures();if not stats-done{stats();stats-done=true}}}}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<phj-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{if mode=="main"{[is supplied separately.]}else{[appears in the figures section.]}}else{[appears in the tables section.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<phj-art> #if not only and markers{[Unnumbered table appears in the tables section.]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<phj-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<phj-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("phj-note").update(0)
      {
        show footnote:f=>{counter("phj-note").step();context{let n=numbering("a",counter("phj-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<phj-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<phj-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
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
    title();signatures(details:false)
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure])
    show figure.where(kind:table):set figure(supplement:[Supplementary Table])
    appendix();s("supplementary");if mode=="supplement"{refs()}
  }
  let graphical()=if has(s("graphical-abstract")) or has(s("graphical-abstract-legend")){
    set figure(numbering:n=>"Graphical abstract",supplement:[],kind:"graphical-abstract")
    show figure.where(kind:image):set figure(numbering:n=>"Graphical abstract",supplement:[],kind:"graphical-abstract")
    heading(numbering:none,[Graphical abstract])
    s("graphical-abstract");parbreak();s("graphical-abstract-legend");parbreak()
  }
  let hidden-support()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set heading(bookmarked:false,outlined:false)
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure])
    show figure.where(kind:table):set figure(supplement:[Supplementary Table])
    show figure:f=>context{pdf.artifact([#metadata(f.location())])}
    show table:t=>none
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<phj-source-note>])}
    s("appendix");s("supplementary")
  }
  if mode=="first-page"{firstpage();if named{part("cover-letter",[Cover letter]);field([Declaration of artificial intelligence use:],safe("ai-disclosure"));part("reviewer-response",[Response to reviewers])}}
  else if mode=="figures"{capture({body();s("tables");s("figures")},only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture({body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="figure-legends"{capture({body();s("tables");s("figures")},only:true);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="graphical-abstract"{graphical()}
  else{
    firstpage();pagebreak(weak:true);abstract();graphical();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    capture(body());parbreak()
    if (named and has(s("acknowledgements"))) or has(safe("funding")){heading(numbering:none,[Acknowledgments]);if named{s("acknowledgements");parbreak()};field([Funding:],safe("funding"))}
    if named{part("author-contributions",[Author contributions])};field([Declaration of artificial intelligence use:],safe("ai-disclosure"));field([Data sharing:],safe("data-availability"))
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    capture({s("tables");s("figures")},markers:false)
    context if query(<phj-art>).any(m=>m.value.kind==table){
      pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)
    }
    context if query(<phj-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends");parbreak();if mode=="complete"{pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true,art-only:true)}
    }
    if has(s("supplementary")) or has(s("appendix")){if mode=="complete"{pagebreak(weak:true);supp()}else{hidden-support();[Supplementary material is supplied separately.];parbreak()}}
    if named and mode=="complete"{part("cover-letter",[Cover letter]);part("reviewer-response",[Response to reviewers])}
    else if named and (has(s("cover-letter")) or has(s("reviewer-response"))){[Cover letter or reviewer response is supplied separately.];parbreak()}
  }
}
