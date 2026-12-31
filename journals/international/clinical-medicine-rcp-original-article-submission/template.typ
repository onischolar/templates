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
  let kind=m("article_type",default:"research")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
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
  show footnote.entry:e=>context if not query(<clinme-table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<clinme-source-note>).any(m=>m.value==e.note.location())){e}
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
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[#a.name#if details and units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if details and a.at("corresponding",default:false){super("*")}#if details and has(a.at("present_address",default:"")){footnote(numbering:"1",[Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
    }
    if details{for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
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
    if has(safe("conflict-of-interest")){field([Conflict of interest:],safe("conflict-of-interest"))}
    else if named and m("no_conflict",default:false){field([Conflict of interest:],[The authors declare that none of the authors has a potential conflict of interest.])}
  }
  let details()={
    title();field([Article type:],(research:[Original Research],review:[Review]).at(kind))
    signatures();correspondence()
    field([Word count:],m("word_count"))
    if has(s("abbreviations")){footnote([Abbreviations: #s("abbreviations")])}
    if mode=="title"{disclosures()}
  }
  let acknowledgement()={
    if named{part("acknowledgements",[Acknowledgements]);part("author-contributions",[CRediT authorship contribution statement])}
    field([Funding:],safe("funding"));field([Role of funders:],safe("funder-role"));disclosures()
    field([Consent for publication:],safe("consent-publication"))
    if has(safe("ai-disclosure")){heading(numbering:none,[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process]);safe("ai-disclosure");parbreak()}
  }
  let abstract()={
    let pairs=(("abstract-study-objective",[Study Objective:]),("abstract-design",[Design:]),("abstract-setting",[Setting:]),("abstract-participants",[Participants:]),("abstract-interventions",[Interventions:]),("abstract-measures",[Main Outcome Measure(s):]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))) or has(safe("trial-registration")){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in pairs{field(l,s(k))}
      field([Trial registration:],safe("trial-registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    if has(s("key-practice-implications")){block(width:100%,stroke:.6pt,inset:8pt,breakable:true,[*Key practice implications* #parbreak()#s("key-practice-implications")]);parbreak()}
  }
  let method-disclosures()={
    field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"));field([Trial registration:],safe("trial-registration"))
  }
  let clean-body()={
    let doc=s("body");let found=false
    let parts=if has(doc){doc.at("children",default:(doc,))}else{()}
    let real-method=parts.any(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"))
    let extra=has(safe("ethics")) or has(safe("consent")) or has(safe("trial-registration"))
    set heading(numbering:"1.1")
    for e in parts{
      if not real-method and not found and extra and e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("results","discussion"){
        heading(numbering:"1.1",[Materials and Methods]);method-disclosures();found=true
      }
      e
      if not found and e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"){method-disclosures();found=true}
    }
    if not found and extra{heading(numbering:"1.1",[Materials and Methods]);method-disclosures()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) or has(s("supplementary-references")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
    if has(s("supplementary-references")){parbreak();s("supplementary-references")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<clinme-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{if mode=="complete"{[appears after References.]}else{[is supplied separately.]}}else{if mode in ("complete","main"){[appears after References.]}else{[is supplied separately.]}}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<clinme-art> #if not only and markers{[#if mode in ("complete","main"){[Unnumbered table appears after References.]}else{[An unnumbered table is supplied separately.]}]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<clinme-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<clinme-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("clinme-note").update(0)
      {
        show footnote:f=>{counter("clinme-note").step();context{let i-note=counter("clinme-note").get().first();let n=numbering("a",i-note);[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<clinme-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<clinme-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix");let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1);let start=if i==0{0}else{starts.at(i)};let stop=starts.at(i+1,default:pieces.len())
      pagebreak(weak:true);counter(heading).update(0);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead,below:lead,sticky:true,strong([Appendix #letter. #if lower(number-text(h.body))!="appendix"{h.body}]))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])};pieces.slice(start,stop).join()
      }
    }
  }
  let supp()={
    title();signatures(details:false);heading(numbering:none,[Supporting Information])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    s("supplementary");part("supporting-caption",[Supporting Information legends])
  }
  let graphical()={
    heading(numbering:none,[Graphical Abstract])
    show figure.where(kind:image):set figure(numbering:none)
    s("graphical-abstract")
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures");appendix()},only:true);replay(image,graphics:true,art-only:false)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures");appendix()},only:true);replay(table)}
  else if mode=="title"{details()}
  else if mode=="cover"{title();if named{s("cover-letter")}}
  else if mode=="response"{title();if named{s("response")}}
  else if mode=="graphical"{graphical()}
  else if mode=="highlights"{part("highlights",[Highlights])}
  else if mode=="captions"{capture({clean-body();s("tables");s("figures");appendix()},only:true);heading(numbering:none,[Figure captions]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else{
    details()
    if has(s("abstract")) or ("abstract-study-objective","abstract-design","abstract-setting","abstract-participants","abstract-interventions","abstract-measures","abstract-results","abstract-conclusions").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract()
    if mode!="complete" and has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
    if mode!="complete" and has(s("highlights")){[Highlights are supplied separately.];parbreak()}
    capture(clean-body());capture(appendix());acknowledgement()
    if has(safe("data-availability")){part(if named{"data-availability"}else{"data-availability-blind"},[Data availability statement])}
    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")) or has(s("supplementary-references")){pagebreak(weak:true);refs()}
    context if mode in ("complete","main") and query(<clinme-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<clinme-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Figure captions]);replay(image);s("figure-legends")
      if mode=="complete"{pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
    }
    if mode!="complete" and has(s("supporting-caption")){part("supporting-caption",[Supporting Information legends])}
    if mode!="complete" and has(s("supplementary")){parbreak();[Supporting information is supplied separately.];parbreak()}
    if mode=="complete"{
      if has(s("supplementary")) or has(s("supporting-caption")){pagebreak(weak:true);supp()}
      if has(s("highlights")){pagebreak(weak:true);part("highlights",[Highlights])}
      if has(s("graphical-abstract")){pagebreak(weak:true);graphical()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
      if named and has(s("response")){pagebreak(weak:true);part("response",[Response to reviewers])}
    }
  }
}
