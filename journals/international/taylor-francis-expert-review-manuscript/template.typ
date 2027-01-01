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
  set page(paper:"a4",margin:25mm,header:context{
    set text(size:10pt)
    h(1fr);counter(page).display("1")
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:(..ns)=>{let a=ns.pos();if a.len()==1{str(a.first())+".0"}else{a.map(str).join(".")}})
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
  
  show footnote.entry:e=>context if not query(<expert-review-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<expert-review-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<expert-review-source-note>).any(m=>m.value==e.note.location())){e}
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
    field([Article type:],("original":"Original Research","review":"Review","guideline-comparison":"Guideline Comparison — Gastroenterology & Hepatology only").at(kind))
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Postal address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"));if kind=="original" and has(s("prior-presentation")){[Prior presentation#footnote(s("prior-presentation"))];parbreak()}else{field([Prior presentation:],s("prior-presentation"))}
      field([Academic qualifications:],m("author_qualifications"))

      for a in authors{if a not in c{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}}
    }
  }
  let abstract()={
    let parts=if kind=="original"{((("abstract-background","abstract-introduction"),[Background]),(("abstract-methods","abstract-areas-covered"),[Research design and methods]),(("abstract-results",),[Results]),(("abstract-conclusions","abstract-expert-opinion"),[Conclusions]))}else{((("abstract-introduction","abstract-background"),[Introduction]),(("abstract-areas-covered","abstract-methods","abstract-results"),[Areas covered]),(("abstract-expert-opinion","abstract-conclusions"),[Expert opinion]))}
    if has(s("abstract")) or parts.any(p=>p.first().any(k=>has(s(k)))) or has(safe("trial-registration")){
      heading(numbering:none,[Abstract]);s("abstract");parbreak()
      for (ks,l) in parts{field([#l:],ks.map(s).filter(has).join([ ]))}
      field([Trial Registration:],safe("trial-registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.sorted(key:lower).join("; "))}
    part("plain-language-summary",[Plain language summary])
    if kind!="original" and has(s("body")) and not has(s("highlights")){heading(numbering:none,[Article highlights])}else{part("highlights",[Article highlights])}
  }
  let declarations()={
    if named{part("author-contributions",[Author contributions]);field([CRediT:],s("credit"));part("acknowledgements",[Acknowledgements])}
    field([Funding:],safe("funding"));field([Sources of support:],safe("funding-support"));field([Declaration of interest:],conflict())
    if has(safe("trial-registration")){field([Trial registration:],safe("trial-registration"))}
    field([Data availability:],safe("data-availability"));field([Permissions:],safe("permission-to-reproduce"));field([AI declaration:],safe("ai-disclosure"))
  }
  let clean-body()={
    let parts=(("introduction",[Introduction]),("methods",[Patients and methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("methods","materials and methods","materials & methods","patients and methods","research design and methods")))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let body-heads=nodes.filter(e=>e.func()==heading).map(e=>lower(number-text(e.body)))
    let point-done=false
    let point()=if kind=="guideline-comparison" or has(s("point-of-care-algorithms")){if "point-of-care algorithms" not in body-heads{heading[Point-of-care algorithms]};s("point-of-care-algorithms");parbreak()}
    let done=()
    let ethics-done=false
    let in-methods=false
    let ethics()={field([Ethical approval:],safe("ethics"));field([Patient consent:],safe("consent"));field([Consent for publication:],safe("consent-publication"));if kind=="original"{field([Trial registration:],safe("trial-registration"))}}
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head{heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    for x in nodes{
      let i=idx(x)
      if x.func()==heading and x.depth==1 and in-methods{if not ethics-done{ethics();ethics-done=true};in-methods=false}
      if i!=none{
        for j in range(i){if j not in explicit and j not in done{if j==1 and not ethics-done and (has(safe("ethics")) or has(safe("consent")) or (kind=="original" and has(safe("trial-registration")))){heading[Methods];emit(j);ethics();ethics-done=true}else{emit(j,head:true)};done.push(j)}}
        if i==4 and not point-done{point();point-done=true}
        x;if i not in done{emit(i);done.push(i)};if i==1{in-methods=true}
      }else{x}
    }
    if in-methods and not ethics-done{ethics();ethics-done=true}
    for i in range(parts.len()){if i==4 and not point-done{point();point-done=true};if i not in done{if i==1 and not ethics-done and (has(safe("ethics")) or has(safe("consent")) or (kind=="original" and has(safe("trial-registration")))){heading[Methods];emit(i);ethics();ethics-done=true}else{emit(i,head:true)}}}
    if not ethics-done{ethics()}
    if kind!="original" and "conclusion" not in body-heads and "conclusions" not in body-heads and not has(s("conclusions")) and has(doc){heading[Conclusion]}
    if kind!="original" or has(s("expert-opinion")){
      if "expert opinion" not in body-heads{heading[Expert Opinion]}
      s("expert-opinion")
    }
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering: none, [References])
    let raw=m("reference_annotations")
    if not has(raw) {
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
      else {s("bib_manual")}
    } else {
      if has(s("bib_manual")) {s("bib_manual");parbreak()}
      let notes=raw.split("\n").filter(has).map(x=>{
        let hit=x.match(regex("^\\s*([^|\\s]+)\\s*\\|\\s*(\\*{1,2})\\s*\\|\\s*(.*)$"))
        if hit==none {(raw:x,key:none,star:none,reason:none)}
        else {(raw:x,key:hit.captures.at(0),star:hit.captures.at(1),reason:hit.captures.at(2))}
      })
      let entries=slots.at("bib_entries",default:())
      let matches(n,e)=n.key in (e.key,str(e.index)) and n.star in ("*","**")
      let decorated=entries.map(e=>{
        let chosen=notes.filter(n=>matches(n,e))
        let body=e.body
        if chosen.len()>0 {
          body += linebreak()
          body += chosen.map(n=>[#n.star #n.reason]).join(linebreak())
        }
        (..e,body:body)
      })
      if decorated.len()>0 {oni-bib-default(mode:"hanging",entries:decorated,leading:lead,entry-spacing:lead,hanging-indent:24pt)}
      let remaining=notes.filter(n=>not entries.any(e=>matches(n,e)))
      if remaining.len()>0 {
        heading(numbering:none,[Reference annotations])
        for n in remaining {text(n.raw);parbreak()}
      }
    }
  }
  let capture(doc,only:false,markers:true,app:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((app:app,kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<expert-review-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((app:app,kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<expert-review-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<expert-review-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false,where-app:none)=context for (i,p) in query(<expert-review-art>).map(m=>m.value).filter(v=>v.kind==kind and (where-app==none or v.app==where-app)).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("expert-review-note").update(0)
      {
        show footnote:f=>{counter("expert-review-note").step();context{let n=numbering("a",counter("expert-review-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,app:p.app,mark:n,body:f.body))<expert-review-table-note>]}}
        set table(stroke:none)
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<expert-review-table-note>).filter(m=>m.value.table==i and m.value.app==p.app){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
      field([Originality and exclusive submission:],s("cover-originality"))
      if kind=="original"{
        field([Ethical approval:],safe("ethics"));field([Funding:],safe("funding"));field([Sources of support:],safe("funding-support"));field([Prior presentations:],s("prior-presentation"))
        let c=authors.filter(a=>a.at("corresponding",default:false))
        if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
        for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
        field([Postal address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"))
      }
    }
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="appendix"{title();appendices();context if query(<expert-review-art>).any(m=>m.value.kind==table and m.value.app){replay(table,where-app:true)};context if query(<expert-review-art>).any(m=>m.value.kind==image and m.value.app){replay(image,graphics:true,where-app:true)};refs()}
  else if mode=="title"{details()}
  else if mode=="cover"{cover()}
  else if mode=="disclosure"{title();if named{part("disclosure-form",[Disclosure form]);field([Declaration of interest:],conflict())}}
  else{
    if named or mode=="complete"{details()}else{title()}
    if named and (has(s("body")) or has(s("abstract")) or ("abstract-background","methods","results","discussion").any(k=>has(s(k)))){pagebreak(weak:true)}
    abstract()
    capture(clean-body())
    declarations()
    
    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<expert-review-art>).any(m=>m.value.kind==table and not m.value.app){pagebreak(weak:true);replay(table,where-app:false)}
    context if query(<expert-review-art>).any(m=>m.value.kind==image and not m.value.app) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:false,where-app:false);s("figure-legends")}
    if has(s("appendix")) and mode!="complete"{[Appendix material is retained in the separate appendix file.];parbreak()}
    if has(s("appendix")) and mode=="complete"{
      pagebreak(weak:true);appendices()
      context if query(<expert-review-art>).any(m=>m.value.kind==table and m.value.app){pagebreak(weak:true);replay(table,where-app:true)}
      context if query(<expert-review-art>).any(m=>m.value.kind==image and m.value.app){heading(numbering:none,[Appendix figure legends]);replay(image,where-app:true)}
    }
    if mode=="complete"{
      context if query(<expert-review-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
      if named and has(s("disclosure-form")){pagebreak(weak:true);part("disclosure-form",[Disclosure form])}
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and (has(s("cover-letter")) or has(s("cover-originality")) or has(s("reviewer-suggestions")) or has(s("reviewer-exclusions")) or has(s("author-approval"))){pagebreak(weak:true);cover()}
    }else{
      if named and has(s("disclosure-form")){[The disclosure form is supplied separately.];parbreak()}
      if has(s("supplementary")){[Supplementary data is supplied separately.];parbreak()}
      if named and (has(s("cover-letter")) or has(s("cover-originality")) or has(s("reviewer-suggestions")) or has(s("reviewer-exclusions")) or has(s("author-approval"))){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
