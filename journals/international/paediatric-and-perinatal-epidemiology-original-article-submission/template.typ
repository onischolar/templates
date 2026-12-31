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
  let mode=m("document_mode",default:"submission")
  let lead=15.6pt
  let kind=m("article_type",default:"research")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Calibri",)+latin-sans,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:27.6pt,first-line-indent:0pt,justify:false)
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
  show footnote.entry:e=>context if not query(<ppe-table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<ppe-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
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
  let co-first=if named{m("co_first_names").split(regex(" *; *")).filter(has).dedup()}else{()}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[#a.name#if details and a.name in co-first{if a.name==co-first.find(x=>authors.any(a=>a.name==x)){footnote(numbering:n=>"*",[#co-first.join("; ") should be considered joint #m("co_author_kind") authors.])}else{super("*")}}#if details and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if details and has(a.at("present_address",default:"")){footnote(numbering:"a",[Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
    }
    if details{for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      for a in authors{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))};if co-first.len()>0 and not co-first.any(x=>authors.any(a=>a.name==x)){field([Co-first authors:],co-first.join("; "));field([Joint authorship:],m("co_author_kind"))}
    }
  }
  let correspondence()=if named{
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    if c.len()>0 or has(m("correspondence_address")){
      heading(numbering:none,[Correspondence to])
      for a in c{field([Name:],a.name);field([Email:],a.at("email",default:""))}
      field([Correspondence affiliation:],m("correspondence_address"))
    }
  }
  let disclosures()={
    if has(safe("conflict-of-interest")){field([Conflict of interest:],safe("conflict-of-interest"))}
    else if named and m("no_conflict",default:false){field([Conflict of interest:],[None declared.])}
  }
  let details()={
    title();field([Article type:],(research:[Original Article],review:[Review Article],brief:[Brief Report]).at(kind))
    signatures();correspondence()
    field([Running head:],m("short_title"))
    if named{field([Social media handle],m("social_handle"))}
    field([Social media figure/table],m("social_artwork"))
    part("social-quote",[Postable quote])
  }
  let abstract()={
    pagebreak(weak:true)
    if ("synopsis-question","synopsis-known","synopsis-adds").any(k=>has(s(k))){
      heading(numbering:none,[Synopsis])
      field([Study question:],s("synopsis-question"))
      field([What’s already known:],s("synopsis-known"))
      field([What this study adds:],s("synopsis-adds"))
      pagebreak(weak:true)
    }
    let common=(("abstract-background",[Background:]),("abstract-objectives",[Objectives:]))
    let middle=if kind=="review"{(("abstract-data-sources",[Data sources:]),("abstract-selection",[Study selection and data extraction:]),("abstract-synthesis",[Synthesis:]))}else{(("abstract-methods",[Methods:]),)}
    let pairs=common+middle+(("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract]);s("abstract");parbreak();for (k,l) in pairs{field(l,s(k))}
    }
    pagebreak(weak:true)
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    field([Word count:],m("word_count"))
    pagebreak(weak:true)
  }
  let method-extras()={
    for (k,l) in (("cohort-selection",[Cohort or case-control selection]),("exposures",[Exposure]),("outcomes",[Outcomes]),("statistical-analysis",[Statistical analysis]),("missing-data",[Missing data]),("sensitivity",[Sensitivity analyses]),("permissions",[Permissions]),("ai-disclosure",[AI disclosure])){
      let content=if k in ("permissions","ai-disclosure"){safe(k)}else{s(k)}
      if has(content){heading(numbering:none,level:2,l);content;parbreak()}
    }
  }
  let clean-body()={
    let doc=s("body");let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let start=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"))
    let stop=if start==none{none}else{nodes.enumerate().filter(((i,e))=>i > start and e.func()==heading and e.depth==1).at(0,default:(nodes.len(),none)).first()}
    let first-content=if start==none{none}else{nodes.enumerate().filter(((i,e))=>i > start and i < stop and e.func()!=parbreak and e.func()!=heading and e.func()!=linebreak and number-text(e).match(regex("\\S"))!=none).at(0,default:(stop,none)).first()}
    let first-break=if start==none{none}else{nodes.enumerate().filter(((i,e))=>i > first-content and i < stop and e.func()==parbreak).at(0,default:(stop,none)).first()}
    for (i,e) in nodes.enumerate(){
      if i==first-break{if has(safe("ethics")){[ #safe("ethics")]};if has(safe("consent")){[ #safe("consent")]}}
      if i==stop{method-extras()}
      e
    }
    if stop==nodes.len(){if first-break==stop{if has(safe("ethics")){[ #safe("ethics")]};if has(safe("consent")){[ #safe("consent")]};parbreak()};method-extras()}
    if start==none and (has(safe("ethics")) or has(safe("consent")) or ("cohort-selection","exposures","outcomes","statistical-analysis","missing-data","sensitivity").any(k=>has(s(k))) or has(safe("permissions")) or has(safe("ai-disclosure"))){heading(numbering:none,[Methods]);safe("ethics");safe("consent");parbreak();method-extras()}
    for (k,l) in (("principal-findings",[Principal findings]),("strengths",[Strengths of the study]),("limitations",[Limitations of the data]),("interpretation",[Interpretation]),("conclusions",[Conclusions])){if has(s(k)){heading(numbering:none,level:2,l);s(k);parbreak()}}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<ppe-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{if mode in ("complete","initial"){[appears after References.]}else{[is supplied separately.]}}else{if mode in ("complete","initial","submission"){[appears after References.]}else{[is supplied separately.]}}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ppe-art> #if not only and markers{[#if mode in ("complete","initial","submission"){[Unnumbered table appears after References.]}else{[An unnumbered table is supplied separately.]}]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ppe-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<ppe-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("ppe-note").update(0)
      {
        show footnote:f=>{counter("ppe-note").step();context{let i-note=counter("ppe-note").get().first();let n=numbering("a",i-note);[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<ppe-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<ppe-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures(details:false)
    heading(numbering:none,[Supporting Information])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    show figure.where(kind:table):set figure(numbering:"1",supplement:[eTable]);show figure.where(kind:image):set figure(numbering:"1",supplement:[eFigure])
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);show heading.where(level:1):e=>context block(sticky:true,strong([Appendix #counter(heading).display("A")#if lower(number-text(e.body))!="appendix"{[. #e.body]}]));let a=s("appendix");if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading(level:1,[Appendix])};a};s("supplementary");part("supporting-caption",[Supporting Information legends]);part("supplementary-references",[Supplementary references])
    if mode=="supplement"{refs()}
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true,art-only:false)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="title"{details()}
  else if mode=="cover"{title();if named{s("cover-letter")}}
  else if mode=="response"{title();if named{s("response")}}
  else if mode=="supplement"{supp()}
  else{
    details();abstract()
    capture(clean-body())
    if named{part("acknowledgements",[Acknowledgments]);field([Funding:],safe("funding"));disclosures()}
    if has(safe("data-availability")) or (named and has(s("author-contributions"))){
      if named{part("author-contributions",[Author contributions])}
      if has(safe("data-availability")){part(if named{"data-availability"}else{"data-availability-blind"},[Data availability statement])}
    }
    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if mode in ("complete","initial","submission") and query(<ppe-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<ppe-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      if mode in ("complete","initial"){replay(image,graphics:true);pagebreak(weak:true)}
      heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")
    }
    if mode!="complete" and (has(s("appendix")) or has(s("supplementary")) or has(s("supporting-caption")) or has(s("supplementary-references"))){parbreak();[Appendices and supporting information are supplied separately.];parbreak()}
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")) or has(s("supporting-caption")) or has(s("supplementary-references")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
      if named and has(s("response")){pagebreak(weak:true);part("response",[Response to reviewers])}
    }
  }
}
