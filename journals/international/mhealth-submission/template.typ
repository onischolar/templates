#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=15.6pt
  let kind=m("article_type",default:"original")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,header:context{
    set text(size:10pt)
    
    h(1fr);counter(page).display("1")
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:2):set text(weight:"regular",style:"normal")
  show heading.where(level:3):set text(style:"italic")
  set table(inset:5pt,align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  
  show footnote.entry:e=>context if not query(<mhealth-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<mhealth-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<mhealth-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){parbreak();[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let separate-art=m("artwork_mode",default:"end")=="separate" and mode!="complete"
  let conflict()=safe("competing-interests")
  let ethical()={if m("ethics_confirmation",default:false){[The authors are accountable for all aspects of the work in ensuring that questions related to the accuracy or integrity of any part of the work are appropriately investigated and resolved.];parbreak()};safe("ethics")}
  let details()={
    title()
    field([Article type:],(original:"Original Article",review:"Review Article",systematic:"Systematic Review",scoping:"Scoping Review",narrative:"Narrative Review",clinical-review:"Clinical Practice Review",mini:"Mini-Review",guideline:"Clinical Practice Guideline",consensus:"Expert Consensus",case-series:"Case Series",case:"Case Report",imdt:"Case Report: iMDT Corner",surgical:"Surgical Technique",brief:"Brief Report",image:"Images in Clinical Medicine",protocol:"Study Protocol",editorial:"Editorial",commentary:"Commentary",letter:"Letter to the Editor").at(kind))
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Degree:],m("correspondence_degree"));field([Postal address:],m("correspondence_address"));field([Telephone:],m("telephone"))
      field([Running title:],m("short_title"));field([Disclaimers:],m("disclaimers"));field([Word count:],m("word_count"));field([Number of figures and tables:],m("figure_table_count"))
      part("author-contributions",[Author contributions]);field([CRediT:],s("credit"))
      for a in authors{if a not in c{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))};field([Present address (#a.name):],a.at("present_address",default:""))}
    }
  }
  let abstract()={
    let parts=if kind in ("case","case-series","imdt"){((("abstract-background","abstract-objectives"),[Background]),(("abstract-case-description","abstract-methods","abstract-results"),[Case Description]),(("abstract-conclusions",),[Conclusions]))}
      else if kind=="narrative"{((("abstract-background-objective","abstract-background","abstract-objectives"),[Background and Objective]),(("abstract-methods",),[Methods]),(("abstract-key-content","abstract-results"),[Key Content and Findings]),(("abstract-conclusions",),[Conclusions]))}
      else if kind=="protocol"{((("abstract-background","abstract-objectives"),[Background]),(("abstract-methods","abstract-results"),[Methods]),(("abstract-discussion","abstract-conclusions"),[Discussion]),(("abstract-registration",),[Registration]))}
      else{((("abstract-background","abstract-objectives"),[Background]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusions]))}
    let excluded=kind in ("image","editorial","commentary","letter")
    let structured=kind in ("original","systematic","scoping","narrative","guideline","consensus","case-series","case","imdt","protocol")
    let all-keys=("abstract-background","abstract-objectives","abstract-methods","abstract-results","abstract-conclusions","abstract-case-description","abstract-background-objective","abstract-key-content","abstract-discussion","abstract-registration")
    let used=parts.map(x=>x.first()).flatten()
    let filled=has(s("abstract")) or all-keys.any(k=>has(s(k))) or has(safe("trial-registration"))
    if filled{
      if not excluded or mode=="complete"{
        heading(numbering:none,[Abstract]);s("abstract");parbreak()
        for (ks,l) in parts{
          let v=ks.map(s).filter(has).join([ ])
          if structured or mode=="complete"{field([#l:],v)}else if has(v){v;parbreak()}
        }
        for k in all-keys.filter(k=>k not in used){if has(s(k)){s(k);parbreak()}}
        field([Trial registration:],safe("trial-registration"))
      }else{[This article type does not include an abstract. The complete manuscript retains it.];parbreak();field([Trial registration:],safe("trial-registration"))}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let highlights()={
    if ("highlights","highlight-key-findings","highlight-known-and-new","highlight-implication").any(k=>has(s(k))){
      heading(numbering:none,[Highlight box])
      s("highlights");parbreak()
      field([Key findings:],s("highlight-key-findings"));field([What is known and what is new?],s("highlight-known-and-new"));field([What is the implication, and what should change now?],s("highlight-implication"))
    }
  }
  let declarations()={
    if named{part("acknowledgements",[Acknowledgments])}
    let items=(("reporting-guidelines",[Reporting Checklist:]),("data-availability",[Data Sharing Statement:]),("peer-review-file",[Peer Review File:]),("funding",[Funding:]),("competing-interests",[Conflicts of Interest:]),("ai-disclosure",[AI Disclosure:]))
    if items.any(v=>has(safe(v.first()))) or has(ethical()) or has(safe("consent")) or has(safe("consent-publication")) or has(s("body")){
      heading(numbering:none,[Footnote])
      for (k,l) in items{field(l,safe(k))}
      // Every article requires the ethical statement; actual text supplied/confirmed by author.
      [*Ethical Statement:* #ethical()];parbreak()
      field([Consent:],safe("consent"));field([Consent for publication:],safe("consent-publication"))
    }
  }
  let clean-body()={
    let parts=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("materials and methods","materials & methods","case presentation")))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=();let current=none
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head{heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    let close(i)={
      if i==0{field([Reporting checklist:],safe("reporting-guidelines"));field([Reporting guideline compliance:],s("reporting-compliance"))}
      if i==1{field([Ethics approval:],safe("ethics"));field([Consent:],safe("consent"));field([Consent for publication:],safe("consent-publication"))}
    }
    let required(i)=if i==0{has(safe("reporting-guidelines")) or has(s("reporting-compliance"))}else if i==1{("ethics","consent","consent-publication").any(k=>has(safe(k)))}else{false}
    for x in nodes{
      let i=idx(x)
      if x.func()==heading and x.depth==1 and current!=none{close(current);current=none}
      if i!=none{
        for j in range(i){if j not in explicit and j not in done{if required(j){heading(parts.at(j).last());emit(j);close(j)}else{emit(j,head:true)};done.push(j)}}
        x;if i not in done{emit(i);done.push(i)};current=i
      }else{x}
    }
    if current!=none{close(current)}
    for i in range(parts.len()){if i not in done{if required(i){heading(parts.at(i).last());emit(i);close(i)}else{emit(i,head:true)}}}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true,app:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((app:app,kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<mhealth-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if separate-art{[is supplied separately.]}else{[appears at the end of the manuscript.]}])}
    }
    show table:t=>pdf.artifact([#metadata((app:app,kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<mhealth-art> #if not only and markers{[#if separate-art{[Unnumbered table is supplied separately.]}else{[Unnumbered table appears at the end of the manuscript.]}]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<mhealth-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false,where-app:none)=context for (i,p) in query(<mhealth-art>).map(m=>m.value).filter(v=>v.kind==kind and (where-app==none or v.app==where-app)).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("mhealth-note").update(0)
      {
        show footnote:f=>{counter("mhealth-note").step();context{let n=("†","‡","§","¶").at(counter("mhealth-note").get().first()-1,default:str(counter("mhealth-note").get().first()));[#super(n)#metadata((loc:f.location(),table:i,app:p.app,mark:n,body:f.body))<mhealth-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<mhealth-table-note>).filter(m=>m.value.table==i and m.value.app==p.app){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendices(only:false)=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    if mode in ("complete","appendix","supplement"){s("appendix")}else{capture(s("appendix"),only:only,app:true)}
  }
  let supp()={
    title()
    part("supplementary",[Supplementary material]);appendices()
    if mode=="supplement"{refs()}
  }
  let cover()={
    title()
    if named{
      part("cover-letter",[Cover letter])
      field([Conflict of interest:],safe("competing-interests"))
    }
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="appendix"{title();appendices();context if query(<mhealth-art>).any(m=>m.value.kind==table and m.value.app){pagebreak(weak:true);replay(table,where-app:true)};context if query(<mhealth-art>).any(m=>m.value.kind==image and m.value.app){pagebreak(weak:true);replay(image,graphics:true,where-app:true)};refs()}
  else if mode=="title"{details()}
  else if mode=="cover"{cover()}
  else{
    if named or mode=="complete"{details()}else{title()}
    if named and (has(s("body")) or has(s("abstract")) or ("abstract-background","methods","results","discussion").any(k=>has(s(k)))){pagebreak(weak:true)}
    abstract();highlights()
    capture(clean-body())
    declarations()
    
    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if not separate-art{
      context if query(<mhealth-art>).any(m=>m.value.kind==table and not m.value.app){pagebreak(weak:true);replay(table,where-app:false)}
      context if query(<mhealth-art>).any(m=>m.value.kind==image and not m.value.app){pagebreak(weak:true);replay(image,graphics:true,art-only:true,where-app:false)}
    }else if has(s("tables")) or has(s("figures")){[Figures and tables are supplied separately.];parbreak()}
    part("videos",[Videos])
    context if query(<mhealth-art>).any(m=>m.value.kind==image and not m.value.app) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image,graphics:false,where-app:false);s("figure-legends")}
    if mode!="complete" and (has(s("appendix")) or has(s("supplementary"))){heading(numbering:none,[Supplementary Material]);[Supporting information is supplied separately.];parbreak()}
    if mode=="complete"{
      if has(s("supplementary")) or has(s("appendix")){pagebreak(weak:true);supp()}
      if named and (has(s("cover-letter"))){pagebreak(weak:true);cover()}
    }else{
      if named and (has(s("cover-letter"))){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
