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
  let no-abstract=kind in ("letter","editorial","commentary","update")
  let structured=kind in ("original","clinical-trial") or (kind in ("review","minireview") and m("review_structured",default:false))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:5pt,align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  
  show footnote.entry:e=>context if not query(<jdi-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jdi-endnote>).any(m=>m.value.loc==e.note.location()) and not query(<jdi-parenthetical>).any(m=>m.value==e.note.location()) and (mode not in ("figures","tables") or not query(<jdi-source-note>).any(m=>m.value==e.note.location())){e}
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
  let details()={
    field([Manuscript category:],(original:"Original Article","short-report":"Short Report","case-report":"Case Report",letter:"Letter to the Editor",commentary:"Commentary",minireview:"Mini Review",review:"Review",editorial:"Editorial",guideline:"Guideline","special-report":"Special Research Report","clinical-trial":"Clinical Trial",update:"JDI Update").at(kind))
    title()
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors{field([ORCID (#a.name):],a.at("orcid",default:""))}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      field([Postal address:],m("correspondence_address"))
      field([Telephone:],m("telephone"));field([Fax:],m("fax"))
    }
    field([Running title:],m("short_title"))
    field([Word count:],m("word_count"))
  }
  let abstract()={
    let parts=(("abstract-aims",if kind=="clinical-trial"{[Introduction]}else{[Aims/Introduction]}),("abstract-methods",[Materials and Methods]),("abstract-results",[Results]),("abstract-discussion",[Discussion]),("abstract-conclusions",[Conclusions]))
    let have=has(s("abstract")) or parts.any(p=>has(s(p.first())))
    if have{
      if not no-abstract or mode=="complete"{
        heading(numbering:none,if kind=="special-report"{[Preface]}else{[Abstract]});s("abstract");parbreak()
        for (k,l) in parts{
          if has(s(k)){if structured{field([#l:],s(k))}else{s(k);parbreak()}}
        }
      }else{[This article type does not include an abstract. The complete manuscript retains it.];parbreak()}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.sorted().join(", "))}
  }
  let clean-body()={
    let parts=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("case-report",[Case Report]),("discussion",[Discussion]),("conclusions",[Conclusion]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body))=="methods"))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head{heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    for x in nodes{let i=idx(x);if i!=none{for j in range(i){if j not in explicit and j not in done{emit(j,head:true);done.push(j)}};x;if i not in done{emit(i);done.push(i)}}else{x}}
    for i in range(parts.len()){if i not in done{emit(i,head:true)}}
  }
  let statement(label,v)={
    heading(level:2,numbering:none,label)
    if has(v){v}else{[Not applicable]};parbreak()
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<jdi-parenthetical>]);[ (#f.body)]}
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jdi-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jdi-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jdi-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jdi-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jdi-note").update(0)
      {
        show footnote:f=>{counter("jdi-note").step();context{let index=counter("jdi-note").get().first() - 1;let n=range(calc.floor(index/4)+1).map(_=>("†","‡","§","¶").at(calc.rem(index,4))).join();[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jdi-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jdi-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    s("appendix")
  }
  let supp()={
    title()
    if has(s("supplementary")){heading(numbering:none,[Supporting Information]);set figure(numbering:"S1");s("supplementary")}
    if has(s("appendix")){appendices()}
    if mode=="supplement"{refs()}
  }
  let conflict()=if has(safe("competing-interests")){safe("competing-interests")}else if named and m("no_conflict",default:false){[The authors declare no conflict of interest.]}
  let ethical(label,v)={
    field([#label:],if has(v){v}else{[N/A]})
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="title"{details()}
  else if mode=="cover"{
    title()
    if named{
      part("cover-letter",[Covering letter])
      field([Author contributions:],s("author-contributions"))
      field([Submission declaration:],s("submission-declaration"))
      field([Ethics approval:],safe("ethics"))
      field([Informed consent:],safe("consent"))
      field([Financial disclosure:],conflict())
      field([Funding:],s("funding"))
      field([Suggested reviewers:],s("reviewer-suggestions"))
      field([Excluded reviewers:],s("excluded-reviewers"))
    }
  }
  else{
    details()
    if has(s("body")) or has(s("abstract")) or ("abstract-aims","methods","results").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract()
    capture(clean-body())
    if named and (has(s("acknowledgements")) or has(s("funding")) or has(s("author-contributions"))){
      heading(numbering:none,[Acknowledgments]);s("acknowledgements");parbreak();field([Financial support:],s("funding"));field([Author contributions:],s("author-contributions"))
    }else if not named{field([Financial support:],safe("funding"))}
    if has(s("body")) or has(s("abstract")) or ("methods","results","discussion","introduction").any(k=>has(s(k))) or has(conflict()) or has(safe("ethics")){
      heading(numbering:none,[Disclosure])
      if has(conflict()){conflict();parbreak()}
      ethical([Approval of the research protocol],safe("ethics"))
      ethical([Informed Consent],safe("consent"))
      ethical([Approval date of Registry and the Registration No. of the study/trial],safe("trial-registration"))
      ethical([Animal Studies],safe("animal-studies"))
      field([Consent for publication:],safe("consent-for-publication"))
      field([Data availability:],safe("data-availability"))
      field([AI disclosure:],safe("ai-disclosure"))
    }
    capture({s("tables");s("figures")},markers:false)
    refs()
    if has(s("supporting-information-legends")){heading(numbering:none,[Supporting Information]);s("supporting-information-legends")}
    if mode!="complete" and (has(s("appendix")) or has(s("supplementary"))){parbreak();[Supporting information and appendices are supplied separately.];parbreak()}
    context if query(<jdi-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:false);s("figure-legends")
    }
    context if query(<jdi-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    if mode=="complete"{
      context if query(<jdi-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
      if has(s("supplementary")) or has(s("appendix")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Covering letter])}
      if named and has(s("submission-declaration")){field([Submission declaration:],s("submission-declaration"))}
      if named and has(s("reviewer-suggestions")){field([Suggested reviewers:],s("reviewer-suggestions"))}
      if named and has(s("excluded-reviewers")){field([Excluded reviewers:],s("excluded-reviewers"))}
    }else{
      if named and (has(s("cover-letter")) or has(s("submission-declaration")) or has(s("reviewer-suggestions")) or has(s("excluded-reviewers"))){[Covering letter and reviewer information are supplied separately.];parbreak()}
    }
  }
}
