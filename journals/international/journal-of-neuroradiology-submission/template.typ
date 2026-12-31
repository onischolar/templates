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
  let lead=8.7pt
  let kind=m("article_type",default:"research")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,header:context{
    set text(size:10pt)
    
    h(1fr);counter(page).display("1")
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("main","complete"){"1"}else{none},numbering-scope:"document",number-clearance:8pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:5pt,align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  
  show footnote.entry:e=>context if not query(<jnradiol-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jnradiol-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<jnradiol-source-note>).any(m=>m.value==e.note.location())){e}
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
  let conflict()=if has(safe("competing-interests")){safe("competing-interests")}else if named and m("no_conflict",default:false){[The authors declare no conflicts of interest.]}
  let details()={
    title()
    field([Article type:],(research:"Original Research",technical:"Technical Note",review:"Review",editorial:"Editorial",letter:"Letter to the Editor",video:"Neuro-Interventional Video").at(kind))
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for (i,a) in c.enumerate(){field(if i==0{[Corresponding author:]}else{[Additional author contact:]},a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Postal address:],m("correspondence_address"));field([Group authorship:],m("group_name"));part("acknowledgements",[Acknowledgments]);field([Declaration of competing interests:],conflict())
      for a in authors{if a not in c{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}}
    }
  }
  let abstract()={
    let parts=((("abstract-background","abstract-objectives"),[Purpose]),(("abstract-methods",),[Materials and methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusion]))
    let filled=has(s("abstract")) or parts.any(p=>p.first().any(k=>has(s(k)))) or has(safe("trial-registration"))
    if filled{
      if kind=="letter" and mode!="complete"{[Letters to the Editor do not include an abstract. The complete manuscript retains it.];parbreak()}
      else{
        part("abstract",[Abstract])
        if parts.any(p=>p.first().any(k=>has(s(k)))){if not has(s("abstract")){heading(numbering:none,[Abstract])};for (ks,l) in parts{let v=ks.map(s).filter(has).join([ ]);if kind=="research" or mode=="complete"{field([#l:],v)}else{v;parbreak()}}}
        field([Clinical trial registration:],safe("trial-registration"))
      }
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
    if mode!="complete"{
      if has(s("highlights")){[Highlights are supplied as a separate file.];parbreak()}
      if has(s("graphical-abstract")){[The graphical abstract is supplied separately.];parbreak()}
    }
  }
  let declarations()={
    if named{part("author-contributions",[CRediT authorship contribution statement]);s("credit");parbreak()}
    field([Funding:],if has(safe("funding")){safe("funding")}else if named and m("no_funding",default:false){[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]})
    field([Role of funding sources:],safe("funding-role"));if not named{field([Declaration of competing interests:],conflict())}
    field([Data availability:],safe("data-availability"));field([Permissions:],safe("permission-to-reproduce"))
    part(if named{"ai-disclosure"}else{"ai-disclosure-blind"},[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
    field([Contributors:],safe("contributors"));part("video-legends",[Video captions])
  }
  let clean-body()={
    if kind=="letter" and mode!="complete"{show heading:h=>{parbreak();h.body;parbreak()};s("introduction");s("body");s("methods");s("results");s("discussion");s("conclusions");field([Ethical approval:],safe("ethics"));field([Consent:],safe("consent"));return}
    let parts=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("materials and methods","materials & methods")))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    let ethics-done=false
    let in-methods=false
    let ethics()={field([Ethical approval:],safe("ethics"));field([Patient consent:],safe("consent"));field([Consent for publication:],safe("consent-publication"))}
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head{heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    for x in nodes{
      let i=idx(x)
      if x.func()==heading and x.depth==1 and in-methods{if not ethics-done{ethics();ethics-done=true};in-methods=false}
      if i!=none{
        for j in range(i){if j not in explicit and j not in done{if j==1 and not ethics-done and (has(safe("ethics")) or has(safe("consent"))){heading[Methods];emit(j);ethics();ethics-done=true}else{emit(j,head:true)};done.push(j)}}
        x;if i not in done{emit(i);done.push(i)};if i==1{in-methods=true}
      }else{x}
    }
    if in-methods and not ethics-done{ethics();ethics-done=true}
    for i in range(parts.len()){if i not in done{if i==1 and not ethics-done and (has(safe("ethics")) or has(safe("consent"))){heading[Methods];emit(i);ethics();ethics-done=true}else{emit(i,head:true)}}}
    if not ethics-done{ethics()}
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
      pdf.artifact([#metadata((app:app,kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jnradiol-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((app:app,kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jnradiol-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jnradiol-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false,where-app:none)=context for (i,p) in query(<jnradiol-art>).map(m=>m.value).filter(v=>v.kind==kind and (where-app==none or v.app==where-app)).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jnradiol-note").update(0)
      {
        show footnote:f=>{counter("jnradiol-note").step();context{let n=numbering("a",counter("jnradiol-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,app:p.app,mark:n,body:f.body))<jnradiol-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jnradiol-table-note>).filter(m=>m.value.table==i and m.value.app==p.app){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first())).#n)])
    capture(s("appendix"),only:only,app:true)
  }
  let supp()={
    title()
    part("supplementary",[Supplementary material])
    if mode=="supplement"{refs()}
  }
  let cover()={
    title()
    if named{
      part("cover-letter",[Cover letter])
    }
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="highlights"{title();part("highlights",[Highlights])}
  else if mode=="graphical"{title();part("graphical-abstract",[Graphical abstract])}
  else if mode=="captions"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);heading(numbering:none,[Figure captions]);replay(image);s("figure-legends")}
  else if mode=="title"{details()}
  else if mode=="cover"{cover()}
  else{
    if named or mode=="complete"{details()}else{title()}
    if named and (has(s("body")) or has(s("abstract")) or ("abstract-background","methods","results","discussion").any(k=>has(s(k)))){pagebreak(weak:true)}
    abstract()
    capture(clean-body())
    capture({s("tables");s("figures")},markers:false)
    if has(s("appendix")){pagebreak(weak:true);appendices()}
    if named{part("group-members",[Group members])}
    declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    {
      context if query(<jnradiol-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
      context if query(<jnradiol-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure captions]);replay(image);s("figure-legends")}
    }
    if mode=="complete"{
      context if query(<jnradiol-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("highlights")){pagebreak(weak:true);part("highlights",[Highlights])}
      if has(s("graphical-abstract")){pagebreak(weak:true);part("graphical-abstract",[Graphical abstract])}
      if named and (has(s("cover-letter"))){pagebreak(weak:true);cover()}
    }else{
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if named and (has(s("cover-letter"))){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
