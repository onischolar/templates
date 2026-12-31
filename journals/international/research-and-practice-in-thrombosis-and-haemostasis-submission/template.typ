#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=8.7pt
  let kind=m("article_type",default:"research")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:if kind=="illustrated"{7in}else{8.5in},height:if kind=="illustrated"{9.75in}else{11in},margin:if kind=="illustrated"{0.6in}else{1in},header:context{
    set text(size:10pt)
    h(1fr);counter(page).display("1")
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:5pt,align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<rpth-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<rpth-endnote>).any(m=>m.value.loc==e.note.location()) and not query(<rpth-inline-table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<rpth-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  let table-layout(p)=if p.kind!=table{oni-figure-layout(p)}else{context{
    let origin=here()
    let c=counter("rpth-inline-table-note")
    c.update(0)
    p.words
    p.captions
    {
      show footnote:f=>{c.step();context{
        let i=c.get().first()-1;let n=range(calc.floor(i/4)+1).map(_=>("†","‡","§","¶").at(calc.rem(i,4))).join()
        [#super(n)#metadata((loc:f.location(),origin:origin,mark:n,body:f.body))<rpth-inline-table-note>]
      }}
      p.body
    }
    if p.note!=none{block(above:3pt,p.note)}
    for item in query(<rpth-inline-table-note>).filter(x=>x.value.origin==origin){block(width:100%,above:3pt,[#super(item.value.mark) #item.value.body])}
    p.footnotes
  }}
  show:oni-figures.with(layout:table-layout)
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
    field([Article type:],(research:"Original Article",brief:"Brief Report",review:"Review Article","state-of-art":"State of the Art Review",illustrated:"Illustrated Review",tutorial:"Tutorial",methods:"Methodological Article",case:"Case Report",protocol:"Study Protocol",replication:"Replication Study",guidelines:"Recommendations and Guidelines",forum:"Forum","research-letter":"Research Letter",commentary:"Commentary",letter:"Letter to the Editor").at(kind))
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Postal address:],m("correspondence_address"));field([Word count:],m("word_count"));field([Telephone:],m("telephone"));field([Fax:],m("fax"));field([Institution where the study was conducted:],m("study_institution"));field([Social handles:],m("social_handles"))
      for a in authors{if a not in c{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}}
    }
    if mode=="title"{field([Conflict of interest statement:],conflict())}
  }
  let abstract()={
    let standard=(("abstract-background",[Background]),("abstract-objectives",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    let case-parts=(("abstract-background",[Background]),("key-clinical-question",[Key Clinical Question]),("clinical-approach",[Clinical Approach]),("abstract-conclusions",[Conclusions]))
    let parts=if kind=="case"{case-parts}else{standard}
    let extra=if kind=="case"{("abstract-objectives","abstract-methods","abstract-results","abstract-discussion")}else{("abstract-discussion",)}
    let filled=has(s("abstract")) or parts.any(p=>has(s(p.first()))) or extra.any(k=>has(s(k))) or has(safe("trial-registration"))
    if filled{
      if kind not in ("research-letter","commentary","letter") or mode=="complete"{
        heading(numbering:none,[Abstract]);s("abstract");parbreak()
        if parts.any(p=>has(s(p.first()))){
          let structured=kind in ("research","brief","methods","case","protocol","replication") or m("structured_abstract",default:false)
          for (k,l) in parts{if structured{[#strong([#l:]) #if has(s(k)){s(k)}];parbreak()}else if has(s(k)){s(k);parbreak()}}
        }
        for k in extra{if has(s(k)){s(k);parbreak()}}
        field([Trial registration:],safe("trial-registration"))
      }else{[This article type has no abstract. The complete manuscript retains it.];parbreak();field([Trial registration:],safe("trial-registration"))}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.sorted(key:lower).join(", "))}
    if has(s("essentials")){part("essentials",[Essentials])}
  }
  let declarations()={
    if named{part("acknowledgements",[Acknowledgements])}
    field([Funding:],safe("funding"));field([Relationship Disclosures:],conflict())
    if named{part("author-contributions",[Author Contributions]);field([CRediT:],s("credit"))}
    part(if named{"open-practices"}else{"open-practices-blind"},[Open Practices Statement])
    field([Data availability statement:],safe("data-availability"))
    if has(safe("ai-disclosure")){heading(numbering:none,[Declaration of Generative AI and AI-assisted technologies in the writing process]);safe("ai-disclosure");parbreak()}
    field([Permission to reproduce material:],safe("permission-to-reproduce"))
  }
  let clean-body()={
    let parts=(("introduction",[Introduction]),("methods",[Methods]),("results",if kind=="brief"{[Results and Discussion]}else{[Results]}),("discussion",[Discussion]),("conclusions",[Conclusions]),("congress-report",[ISTH Congress Report]),("future-directions",[Future Directions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("methods","materials & methods","materials and methods","experimental design") or (p.first()=="results" and kind=="brief" and lower(number-text(x.body))=="results")))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    if kind=="case" and has(s("key-clinical-question")) and 0 not in explicit{heading[Introduction];field([Key Clinical Question:],s("key-clinical-question"))}
    let done=()
    let in-methods=false
    let ai-done=false
    let ai()={field([Ethics approval:],safe("ethics"));field([Patient consent:],safe("consent"))}
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head and not (kind=="brief" and i==3){heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    for x in nodes{
      let i=idx(x)
      if x.func()==heading and x.depth==1 and in-methods{
        if not ai-done{ai();ai-done=true};in-methods=false
      }
      if i!=none{
        for j in range(i){if j not in explicit and j not in done{
          if j==1 and ("ethics","consent").any(k=>has(safe(k))) and not ai-done{heading(parts.at(1).last());emit(j);ai();ai-done=true}else{emit(j,head:true)}
          done.push(j)
        }}
        x
        if kind=="case" and i==0{field([Key Clinical Question:],s("key-clinical-question"))}
        if i not in done{emit(i);done.push(i)}
        if i==1{in-methods=true}
      }else{x}
    }
    if in-methods and not ai-done{ai();ai-done=true}
    for i in range(parts.len()){if i not in done{
      if i==1 and ("ethics","consent").any(k=>has(safe(k))) and not ai-done{heading(parts.at(1).last());emit(i);ai();ai-done=true}else{emit(i,head:true)}
    }}
    if not ai-done{ai()}
    if kind=="protocol" or mode=="complete"{field([Planned study start:],m("study_start"));field([Planned completion:],m("study_end"));part("data-sharing-plan",[Data sharing plan])}
    if kind=="replication" or mode=="complete"{part("replication-statement",[Replication statement])}
    if kind!="case" and mode=="complete"{field([Key Clinical Question:],s("key-clinical-question"));field([Clinical Approach:],s("clinical-approach"))}
    if mode!="complete" and ((kind!="case" and (has(s("key-clinical-question")) or has(s("clinical-approach")))) or (kind!="protocol" and (has(m("study_start")) or has(m("study_end")) or has(s("data-sharing-plan")))) or (kind!="replication" and has(s("replication-statement")))){[Fields belonging to other article types are retained in the complete manuscript.];parbreak()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<rpth-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<rpth-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<rpth-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false)=context for (i,p) in query(<rpth-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("rpth-note").update(0)
      {
        show footnote:f=>{counter("rpth-note").step();context{let idx=counter("rpth-note").get().first()-1;let n=range(calc.floor(idx/4)+1).map(_=>("†","‡","§","¶").at(calc.rem(idx,4))).join();[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<rpth-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<rpth-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if label!=none{block(width:100%,label)}
    }
    if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes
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
    part("supplementary",[Supporting Information])
    if mode=="supplement"{refs()}
  }
  let graphical()=if has(s("graphical-summary")) or has(s("graphical-abstract")){
    title()
    if named{authors.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join([, ]);parbreak()}
    s("graphical-summary");parbreak()
    s("graphical-abstract")
  }
  let inline-body(doc)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let title=if p!=none{p.title}else if f.caption!=none{f.caption.body}else{none}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,title:title,translated:if p!=none{p.translated}else{none},note:if p!=none{p.note}else{none}))<rpth-inline-legend>])
      f
    }
    doc
  }
  if mode=="graphical"{graphical()}
  else if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="appendix"{title();appendices();refs()}
  else if mode=="supplement"{supp()}
  else if mode=="title"{details()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter]);part("cover-confirmations",[Submission confirmations])}}
  else if mode=="response"{title();part("response-to-reviewers",[Response to reviewers])}
  else if mode=="social"{part("social-media-post",[Social media post])}
  else{
    details()
    if has(s("body")) or has(s("abstract")) or ("methods","results","discussion","introduction").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract()
    if mode=="revision"{
      capture({clean-body();s("tables");s("figures")})
      declarations();refs()
      context if query(<rpth-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:false);s("figure-legends")}
      context if query(<rpth-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    }else{
      inline-body({clean-body();s("tables");s("figures")})
      declarations();refs()
      context if query(<rpth-inline-legend>).len()>0 or has(s("figure-legends")){
        pagebreak(weak:true);heading(numbering:none,[Figure legends])
        for el in query(<rpth-inline-legend>){
          let v=el.value
          if v.title!=none{block(width:100%,[*Figure #v.n.* #v.title]);if v.translated!=none{v.translated};if v.note!=none{v.note}}
        }
        s("figure-legends")
      }
    }
    if has(s("appendix")){pagebreak(weak:true);appendices()}
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-summary")) or has(s("graphical-abstract")){pagebreak(weak:true);graphical()}
      if named and (has(s("cover-letter")) or has(s("cover-confirmations"))){pagebreak(weak:true);part("cover-letter",[Cover letter]);part("cover-confirmations",[Submission confirmations])}
      if has(s("response-to-reviewers")){pagebreak(weak:true);part("response-to-reviewers",[Response to reviewers])}
      if has(s("social-media-post")){pagebreak(weak:true);part("social-media-post",[Social media post])}
    }else{
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if has(s("graphical-summary")) or has(s("graphical-abstract")){[The graphical abstract is supplied separately.];parbreak()}
      if named and (has(s("cover-letter")) or has(s("cover-confirmations"))){[The cover letter is supplied separately.];parbreak()}
      if has(s("response-to-reviewers")){[The response to reviewers is supplied separately.];parbreak()}
      if has(s("social-media-post")){[The social media post is supplied separately.];parbreak()}
    }
  }
}
