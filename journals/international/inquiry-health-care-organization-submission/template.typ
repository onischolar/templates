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
  let fs=if m("body_size",default:"12")=="10"{10pt}else{12pt}
  let lead=fs*1.3
  let kind=m("article_type",default:"original")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:30mm,y:25mm),header:context{
    set text(size:10pt)
    
    h(1fr);counter(page).display("1")
  })
  set text(font:latin-serif,size:fs,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:fs)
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
  
  show footnote.entry:e=>context if not query(<inqu-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<inqu-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<inqu-source-note>).any(m=>m.value==e.note.location())){e}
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
  let conflict()=if has(safe("competing-interests")){safe("competing-interests")}else if named and m("no_conflict",default:false){[The author(s) declare(s) that there is no conflict of interest.]}
  let details()={
    title()
    field([Article type:],(original:"Original Research Article",reproducibility:"Reproducibility Study",systematic:"Systematic Review / Meta-analysis",review:"Literature Review",policy-analysis:"Policy Analysis",pilot:"Pilot Study",brief:"Brief Report",case:"Case Study",policy-brief:"Policy Brief",policy-insight:"Policy Insight",perspective:"Perspective",commentary:"Comment / Commentary",editorial:"Editorial (commissioned)").at(kind))
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Postal address:],m("correspondence_address"));field([Telephone:],m("telephone"));
      for a in authors{if a not in c{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}}
    }
  }
  let abstract()={
    let bits=(("abstract-background",[Background]),("abstract-objectives",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or bits.any(p=>has(s(p.first()))) or has(safe("trial-registration")) or has(safe("review-registration")){
      heading[#if kind in ("editorial","policy-insight","perspective","commentary"){[Summary]}else{[Abstract]}]
      s("abstract");parbreak()
      for (k,l) in bits{if kind in ("editorial","policy-insight","perspective","commentary"){s(k);parbreak()}else{field([#l:],s(k))}}
      field([Clinical trial registration:],safe("trial-registration"))
      field([Systematic review registration:],safe("review-registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let declaration(label,k)={
    heading(level:2,numbering:none,label)
    if has(s(k)){s(k)}else if k=="competing-interests" and m("no_conflict",default:false){[The author(s) declare(s) that there is no conflict of interest.]}else{[Not applicable]};parbreak()
  }
  let declarations()=if named{
    part("acknowledgements",[Acknowledgments]);part("author-contributions",[Author Contributions]);field([CRediT:],s("credit"))
    heading[Statements and Declarations]
    for (l,k) in (([Ethical considerations],"ethics"),([Consent to participate],"consent"),([Consent for publication],"consent-publication"),([Declaration of conflicting interest],"competing-interests"),([Funding statement],"funding"),([Data availability],"data-availability")){declaration(l,k)}
    field([AI disclosure:],s("ai-disclosure"))
  }
  let main-declarations()=if not named{
    field([AI disclosure:],safe("ai-disclosure"))
    heading[Declaration of Conflicting Interests];if has(s("competing-interests-blind")){s("competing-interests-blind")}else{[ANONYMIZED]};parbreak()
  }
  let clean-body()={
    let parts=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("materials and methods","materials & methods")))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    let ethics-done=false
    let in-methods=false
    let ethics()={field([Ethical approval:],safe("ethics"));field([Patient consent:],safe("consent"));field([Consent for publication:],safe("consent-publication"));field([Systematic review registration:],safe("review-registration"));field([Survey validation:],safe("validation-statement"))}
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head{heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    for x in nodes{
      let i=idx(x)
      if x.func()==heading and x.depth==1 and in-methods{if not ethics-done{ethics();ethics-done=true};in-methods=false}
      if i!=none{
        for j in range(i){if j not in explicit and j not in done{if j==1 and not ethics-done and (has(safe("ethics")) or has(safe("consent")) or has(safe("review-registration")) or has(safe("validation-statement"))){heading[Methods];emit(j);ethics();ethics-done=true}else{emit(j,head:true)};done.push(j)}}
        x;if i not in done{emit(i);done.push(i)};if i==1{in-methods=true}
      }else{x}
    }
    if in-methods and not ethics-done{ethics();ethics-done=true}
    for i in range(parts.len()){if i not in done{if i==1 and not ethics-done and (has(safe("ethics")) or has(safe("consent")) or has(safe("review-registration")) or has(safe("validation-statement"))){heading[Methods];emit(i);ethics();ethics-done=true}else{emit(i,head:true)}}}
    if not ethics-done{ethics()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true,app:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((app:app,kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<inqu-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if kind=="commentary" and mode=="main"{[is not included in commentaries; the complete proof retains it.]}else if f.kind==image{[is supplied separately.]}else{[appears at the end of the manuscript.]}])}
    }
    show table:t=>pdf.artifact([#metadata((app:app,kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<inqu-art> #if not only and markers{[Unnumbered table appears at the end of the manuscript.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<inqu-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false,where-app:none)=context for (i,p) in query(<inqu-art>).map(m=>m.value).filter(v=>v.kind==kind and (where-app==none or v.app==where-app)).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("inqu-note").update(0)
      {
        show footnote:f=>{counter("inqu-note").step();context{let n=numbering("a",counter("inqu-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,app:p.app,mark:n,body:f.body))<inqu-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<inqu-table-note>).filter(m=>m.value.table==i and m.value.app==p.app){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
    set heading(numbering:(..ns)=>{let n=ns.pos();[Appendix #numbering("A",n.first())#if n.len()>1{[.#n.slice(1).map(str).join(".")]}]},supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    if only{capture(s("appendix"),only:true,app:true)}else if kind=="commentary" and mode=="main"{capture(s("appendix"),app:true)}else{s("appendix")}
  }
  let supp()={
    title()
    part("supplementary",[Supplementary material]);part("reporting-checklist",[Reporting checklist])
    if mode=="supplement"{refs()}
  }
  let cover()={
    title()
    if named{
      part("cover-letter",[Cover letter])
      field([Author agreement:],s("author-agreement"));field([Conflict of interest:],safe("competing-interests"))
    }
  }
  if mode in ("figures","captions"){capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(image,graphics:mode=="figures");if mode=="captions"{s("figure-legends")}}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="title"{details();declarations()}
  else if mode=="cover"{cover()}
  else{
    if named or mode=="complete"{details();if has(s("body")) or has(s("abstract")){declarations()}}else{title()}
    if named and (has(s("body")) or has(s("abstract")) or ("abstract-background","methods","results","discussion").any(k=>has(s(k)))){pagebreak(weak:true)}
    abstract()
    if mode=="inline"{clean-body()}else{capture(clean-body())}
    main-declarations()
    
    if mode=="inline"{s("tables");s("figures")}else{capture({s("tables");s("figures")},markers:kind=="commentary" and mode=="main")}
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if has(s("supplementary")) or has(s("reporting-checklist")){heading(numbering:none,[Supplementary Material]);[Supporting information and reporting checklist are supplied separately.];parbreak()}
    context if (kind!="commentary" or mode=="complete") and (query(<inqu-art>).any(m=>m.value.kind==image and not m.value.app) or has(s("figure-legends"))){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:false,where-app:false);s("figure-legends")}
    if mode!="inline"{
      context if (kind!="commentary" or mode=="complete") and query(<inqu-art>).any(m=>m.value.kind==table and not m.value.app){pagebreak(weak:true);replay(table,where-app:false)}
      if mode=="complete"{context if query(<inqu-art>).any(m=>m.value.kind==image and not m.value.app){pagebreak(weak:true);replay(image,graphics:true,where-app:false)}}
    }
    if has(s("appendix")){pagebreak(weak:true);appendices()}
    if mode=="complete"{
      if has(s("supplementary")) or has(s("reporting-checklist")){pagebreak(weak:true);supp()}
      if named and (has(s("cover-letter"))){pagebreak(weak:true);cover()}
    }else{
      if named and (has(s("cover-letter"))){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
