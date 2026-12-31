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
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:context{
    set text(size:12pt)
    if has(m("short_title")){m("short_title")}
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
  show footnote.entry:e=>context if not query(<rmb-body-note>).any(m=>m.value==e.note.location()) and not query(<rmb-table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<rmb-source-note>).any(m=>m.value==e.note.location())){e}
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
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong([#meta.title#if m("with_video",default:false) and not meta.title.ends-with("(with video)"){[ (with video)]}]))}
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
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"))
    }
  }
  let disclosures()={
    if has(safe("conflict-of-interest")){field([Conflict of interest:],safe("conflict-of-interest"))}
    else if named and m("no_conflict",default:false){field([Conflict of interest:],[None declared.])}
  }
  let details()={
    title()
    signatures();correspondence()
    field([Running head:],m("short_title"));if named{part("title-author-contributions",[Author contributions — peer review]);part("preprint",[Preprint])}
  }
  let abstract()={
    let pairs=(("abstract-background",[Objectives:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in pairs{field(l,s(k))}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.sorted(key:x=>lower(x)).join("; "))}
  }
  let method-disclosures()={
    field([Use of AI:],safe("ai-disclosure"))
  }
  let clean-body()={
    let doc=s("body");let found=false
    let parts=if has(doc){doc.at("children",default:(doc,))}else{()}
    let real-method=parts.any(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"))
    let extra=has(safe("ai-disclosure"))
    for e in parts{
      if not real-method and not found and extra and e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("results","discussion","conclusion","conclusions"){
        heading(numbering:none,[Materials and Methods]);method-disclosures();found=true
      }
      e
      if not found and e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"){method-disclosures();found=true}
    }
    if not found and extra{heading(numbering:none,[Materials and Methods]);method-disclosures()}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<rmb-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{if mode in ("complete","initial","submission"){[appears after References.]}else{[is supplied separately.]}}else{if mode in ("complete","initial","submission"){[appears after References.]}else{[is supplied separately.]}}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<rmb-art> #if not only and markers{[#if mode in ("complete","initial","submission"){[Unnumbered table appears after References.]}else{[An unnumbered table is supplied separately.]}]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<rmb-source-note>])}
      doc
    }else{
      show footnote:f=>context{[#metadata(f.location())<rmb-body-note> (#f.body)]}
      doc
    }
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<rmb-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("rmb-note").update(0)
      {
        show footnote:f=>{counter("rmb-note").step();context{let i-note=counter("rmb-note").get().first();let marks=("†","‡","§","¶");let n=marks.at(calc.rem(i-note - 1,marks.len()))*calc.ceil(i-note/marks.len());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<rmb-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<rmb-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);show heading.where(level:1):e=>context block(sticky:true,strong([Appendix #counter(heading).display("A")#if lower(number-text(e.body))!="appendix"{[. #e.body]}]));let a=s("appendix");if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading(level:1,[Appendix])};a};s("supplementary");if mode=="supplement"{part("supporting-caption",[Supporting Information legends])};part("supplementary-references",[Supplementary references])
    if mode=="supplement"{refs()}
  }
  let graphic()=if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){
    heading(numbering:none,[Graphical Abstract Image])
    {show figure:set figure(numbering:none);show figure.caption:none;s("graphical-abstract")};s("graphical-abstract-text")
  }
  if mode=="graphical"{graphic()}
  else if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true,art-only:false)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="title"{details()}
  else if mode=="cover"{title();if named{s("cover-letter");parbreak();part("cover-justification",[Authorship and correspondence justification]);part("title-author-contributions",[Author contributions]);part("cover-preprint",[Preprint]);field([Data accessibility:],safe("data-availability"))}}
  else if mode=="supplement"{supp()}
  else{
    details();pagebreak(weak:true);abstract()
    capture(clean-body())
    if named{
      part("author-contributions",[Author Contributions])
      if has(s("acknowledgements")) or has(s("collaborators")){heading(numbering:none,[Acknowledgments]);s("acknowledgements");parbreak();field([Collaborators:],s("collaborators"))}
    }
    heading(numbering:none,[Funding Information])
    if has(safe("funding")){safe("funding")}else if named and m("no_funding",default:false){[None]};parbreak()
    heading(numbering:none,[Conflicts of Interest])
    if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if named and m("no_conflict",default:false){[Authors declare no conflict of interests for this article.]};parbreak()
    heading(numbering:none,[Ethics Statement])
    for (label,value) in (([Approval of the research protocol by an Institutional Review Board],safe("ethics")),([Informed Consent],{safe("human-rights");if has(safe("human-rights")) and has(safe("consent")){parbreak()};safe("consent")}),([Registry and the Registration No. of the study/trial],safe("trial-registration")),([Animal Studies],safe("animal-studies"))){heading(level:2,numbering:none,label);value;parbreak()}
    field([Registration explanation:],safe("trial-explanation"));field([Consent for publication:],safe("consent-publication"))
    if has(safe("data-availability")){part(if named{"data-availability"}else{"data-availability-blind"},[Data Availability Statement])}
    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<rmb-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
    if has(s("supporting-caption")){heading(numbering:none,[Supporting Information legends]);s("supporting-caption")}
    context if mode in ("complete","initial","submission") and query(<rmb-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if mode in ("complete","initial","submission") and query(<rmb-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}

    if mode!="complete" and (has(s("appendix")) or has(s("supplementary")) or has(s("supporting-caption")) or has(s("supplementary-references"))){parbreak();[Appendices and supporting information are supplied separately.];parbreak()}
    if mode=="complete"{
      if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){pagebreak(weak:true);graphic()}
      if has(s("appendix")) or has(s("supplementary")) or has(s("supporting-caption")) or has(s("supplementary-references")){pagebreak(weak:true);supp()}
      if named and (has(s("cover-letter")) or has(s("cover-justification"))){pagebreak(weak:true);part("cover-letter",[Cover letter]);part("cover-justification",[Authorship and correspondence justification]);part("title-author-contributions",[Author contributions]);part("cover-preprint",[Preprint]);field([Data accessibility:],safe("data-availability"))}
    }
  }
}
