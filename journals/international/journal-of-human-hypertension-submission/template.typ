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
  set page(paper:"a4",margin:3cm,header:context{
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
  
  show footnote.entry:e=>context if not query(<jhh-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jhh-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<jhh-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let visible-alt(body,title)={
    let vals=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
    block(width:100%,align(left,[*Alt text:* #if vals.len()>0{vals.join(" / ")}else{[Not supplied — add a description for accessibility.]}]))
  }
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
    field([Article type:],(original:"Article",review:"Review Article",letter:"Letter",comment:"Comment",perspective:"Perspective",correspondence:"Correspondence",case:"Case Report (Correspondence)",images:"Clinical Image / Scan (Letter)").at(kind))
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Postal address:],m("correspondence_address"))
      field([Academic qualifications:],m("author_qualifications"))

      for a in authors{if a not in c{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}}
    }
  }
  let abstract()={
    if has(s("abstract")){
      if kind=="letter" or kind=="images"{strong(s("abstract"));parbreak()}
      else if kind in ("original","review") or mode=="complete"{part("abstract",[Abstract])}
      else{[This article type does not require an abstract. The complete manuscript retains it.];parbreak()}
    }
    field([Clinical trial registration:],safe("trial-registration"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
  }
  let declarations()={
    if named{
      if kind=="letter" and mode!="complete"{if has(s("acknowledgements")){[Acknowledgments are not included in a Letter. The complete manuscript retains them.];parbreak()}}else{part("acknowledgements",[Acknowledgments])}
      part("author-contributions",[Author Contributions]);field([CRediT:],s("credit"))
    }
    field([Funding:],safe("funding"));field([Sources of support:],safe("funding-support"))
    field([Ethical Approval:],safe("ethics"));field([Competing Interests:],conflict());field([Permissions:],safe("permission-to-reproduce"))
  }
  let summary()={
    heading(numbering:none,[Summary Table])
    table(columns:(1fr,),stroke:1pt,inset:8pt,
      table.header([*What is known about topic*]),
      if has(s("summary-known")){s("summary-known")}else{[]},
      [*What this study adds*],
      if has(s("summary-adds")){s("summary-adds")}else{[]})
  }
  let has-summary()=has(s("summary-known")) or has(s("summary-adds"))
  let ga()={part("graphical-abstract",[Graphical abstract]);s("graphical-summary")}
  let clean-body()={
    if kind=="letter" and mode!="complete"{
      show heading:h=>{parbreak();h.body;parbreak()}
      s("introduction");parbreak();s("body");s("methods");parbreak();s("results");parbreak();s("discussion");parbreak();s("conclusions");parbreak()
      field([Ethical approval:],safe("ethics"));field([Patient consent:],safe("consent"));field([Consent for publication:],safe("consent-publication"));field([AI use in manuscript preparation:],safe("ai-disclosure"))
      return
    }
    let parts=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("methods","materials & methods")))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    let ethics-done=false
    let in-methods=false
    let ethics()={field([Ethical approval:],safe("ethics"));field([Patient consent:],safe("consent"));field([Consent for publication:],safe("consent-publication"));field([AI use in manuscript preparation:],safe("ai-disclosure"))}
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
      pdf.artifact([#metadata((app:app,kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jhh-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #[is supplied separately.]])}
    }
    show table:t=>pdf.artifact([#metadata((app:app,kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jhh-art> #if not only and markers{[Unnumbered table is supplied separately.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jhh-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false,where-app:none)=context for (i,p) in query(<jhh-art>).map(m=>m.value).filter(v=>v.kind==kind and (where-app==none or v.app==where-app)).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jhh-note").update(0)
      {
        show footnote:f=>{counter("jhh-note").step();context{let n=numbering("a",counter("jhh-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,app:p.app,mark:n,body:f.body))<jhh-table-note>]}}
        set table(stroke:none)
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jhh-table-note>).filter(m=>m.value.table==i and m.value.app==p.app){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
      field([Conflict of interest:],safe("competing-interests"));field([Author approval:],s("author-approval"));field([AI disclosure:],s("ai-disclosure"));field([Reviewer suggestions:],s("reviewer-suggestions"));field([Excluded reviewers:],s("reviewer-exclusions"))
    }
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="appendix"{title();appendices();context if query(<jhh-art>).any(m=>m.value.kind==table and m.value.app){replay(table,where-app:true)};context if query(<jhh-art>).any(m=>m.value.kind==image and m.value.app){replay(image,graphics:true,where-app:true)};refs()}
  else if mode=="title"{details()}
  else if mode=="cover"{cover()}
  else if mode=="summary"{summary()}
  else if mode=="graphical"{ga()}
  else{
    if named or mode=="complete"{details()}else{title()}
    if named and (has(s("body")) or has(s("abstract")) or ("abstract-background","methods","results","discussion").any(k=>has(s(k)))){pagebreak(weak:true)}
    abstract()
    capture(clean-body())
    part("clinical-implications",[Clinical implications])
    field([Data Availability Statement:],safe("data-availability"))
    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    declarations()
    if kind in ("original","letter") or has-summary(){if mode=="complete"{pagebreak(weak:true);summary()}else{[Summary Table is supplied separately.];parbreak()}}
    if mode=="complete"{context if query(<jhh-art>).any(m=>m.value.kind==table and not m.value.app){pagebreak(weak:true);replay(table,where-app:false)}}
    context if query(<jhh-art>).any(m=>m.value.kind==image and not m.value.app) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:false,where-app:false);s("figure-legends")}
    if has(s("appendix")) and mode!="complete"{[Appendix material is retained in the separate appendix file.];parbreak()}
    if has(s("appendix")) and mode=="complete"{
      pagebreak(weak:true);appendices()
      context if query(<jhh-art>).any(m=>m.value.kind==table and m.value.app){pagebreak(weak:true);replay(table,where-app:true)}
      context if query(<jhh-art>).any(m=>m.value.kind==image and m.value.app){heading(numbering:none,[Appendix figure legends]);replay(image,where-app:true)}
    }
    if mode=="complete"{
      context if query(<jhh-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
      if has(s("graphical-abstract")) or has(s("graphical-summary")){pagebreak(weak:true);ga()}
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and (has(s("cover-letter")) or has(s("reviewer-suggestions")) or has(s("reviewer-exclusions")) or has(s("author-approval"))){pagebreak(weak:true);cover()}
    }else{
      if has(s("graphical-abstract")) or has(s("graphical-summary")){[Graphical abstract is supplied separately.];parbreak()}
      if has(s("supplementary")){[Supplementary data is supplied separately.];parbreak()}
      if named and (has(s("cover-letter")) or has(s("reviewer-suggestions")) or has(s("reviewer-exclusions")) or has(s("author-approval"))){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
