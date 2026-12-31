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
  let short=kind in ("short","rapid-short")
  let research=kind in ("research","rapid-research","resource")
  let brief=kind in ("notes","correspondence","technical")
  let support-methods=kind=="notes" or (kind in ("technical","correspondence") and m("methods_in_support",default:kind=="technical"))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:context{
    set text(size:10pt)
    if has(m("short_title")){m("short_title")}
    h(1fr);counter(page).display("1")
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:5pt,align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  
  show footnote.entry:e=>context if not query(<eji-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<eji-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<eji-source-note>).any(m=>m.value==e.note.location())){e}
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
  let name-form(a,i)={
    let names=m("author_surnames").split(";")
    let words=a.name.split(" ")
    let default-surname=words.last()
    let surname=names.at(i,default:default-surname)
    if surname==""{surname=default-surname}
    if surname!="" and a.name.ends-with(surname){[#a.name.slice(0,a.name.len()-surname.len())#underline(surname)]}else{a.name}
  }
  let details()={
    title()
    if named{
      authors.enumerate().map(((i,a))=>[#name-form(a,i)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Postal address:],m("correspondence_address"));field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      for a in authors{if a not in c{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
    if has(s("abbreviations")){field([Abbreviations:],s("abbreviations"))}
  }
  let abstract()=if has(s("abstract")){
    if not brief or mode=="complete"{part("abstract",[Abstract])}
    else{[This article type has no abstract. The complete manuscript retains it.];parbreak()}
  }
  let definitions=(("introduction",[Introduction]),("results",[Results]),("discussion",[Discussion]),("results-discussion",[Results and Discussion]),("data-limitations",[Data Limitations and Perspectives]),("methods",[Materials and Methods]),("conclusions",if short{[Concluding Remarks]}else{[Conclusions/Future Perspectives]}))
  let bucket-id(x)=if x.func()==heading and x.depth==1{
    let v=lower(number-text(x.body))
    let p=definitions.position(a=>lower(number-text(a.last()))==v or (a.first()=="methods" and v in ("methods","method","materials & methods")) or (a.first()=="conclusions" and v in ("conclusion","conclusions","concluding remarks","future perspectives")) or (a.first()=="data-limitations" and v=="data limitations"))
    if p==none{none}else{definitions.at(p).first()}
  }else{none}
  let buckets()={
    let table=(:)
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let k="preamble"
    for node in nodes{
      let n=bucket-id(node)
      if n!=none{k=n}
      let a=table.at(k,default:());a.push(node);table.insert(k,a)
    }
    table
  }
  let b=buckets()
  let bucket-has(k)=b.at(k,default:()).len()>0 or has(s(k))
  let emit(k,head:true,require:false)={
    let nodes=b.at(k,default:())
    if nodes.len()>0 or has(s(k)) or require{
      if nodes.len()==0 and head and not brief{let label=definitions.find(x=>x.first()==k);if label!=none{heading(label.last())}}
      if brief{for node in nodes{if node.func()==heading{[#node.body.];parbreak()}else{node}}}else{for node in nodes{node}}
      s(k);parbreak()
    }
  }
  let methods-body()={
    emit("methods",head:not brief)
    field([Cell line authentication:],s("cell-line-authentication"))
    field([Statistical analysis:],s("statistical-analysis"))
    field([AI disclosure:],safe("ai-disclosure"))
  }
  let clean-body()={
    emit("preamble",head:false)
    emit("introduction")
    if short{
      if bucket-has("results-discussion") or bucket-has("results") or bucket-has("discussion") or bucket-has("methods"){
        if not bucket-has("results-discussion"){heading[Results and Discussion]}
        emit("results-discussion")
        {show heading.where(level:1):set heading(offset:1);emit("results");emit("discussion");methods-body()}
      }
    }else{
      emit("results")
      emit("discussion")
      emit("results-discussion")
    }
    emit("data-limitations",require:(research or short) and (has(s("body")) or bucket-has("results") or bucket-has("discussion")))
    if not support-methods and not short{methods-body()}
    else if support-methods and (bucket-has("methods") or has(s("cell-line-authentication")) or has(s("statistical-analysis"))){[Detailed methodology is supplied in Supporting Information.];parbreak()}
    emit("conclusions")
  }
  let conflict()=if has(safe("competing-interests")){safe("competing-interests")}else if named and m("no_conflict",default:false){[The authors declare no conflicts of interest.]}
  let extended-declarations()={
    field([Ethics approval:],safe("ethics"))
    field([Patient consent:],safe("consent"))
    field([Permission to reproduce material:],safe("permission-to-reproduce"))
    field([Clinical trial registration:],safe("trial-registration"))
    if named{field([Author contributions:],s("author-contributions"))}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<eji-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<eji-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<eji-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<eji-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("eji-note").update(0)
      {
        show footnote:f=>{counter("eji-note").step();context{let n=numbering("a",counter("eji-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<eji-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<eji-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
    if support-methods{methods-body();extended-declarations()}
    if has(s("supplementary")){heading[Supporting Information];set figure(numbering:"S1");s("supplementary")}
    appendices()
    if mode=="supplement"{refs()}
  }
  let cover()={
    title()
    if named{
      part("cover-letter",[Cover letter])
      field([Rapid review justification:],s("rapid-justification"))
      field([Submission declarations:],s("submission-declaration"))
      field([Funding:],s("funding"))
      field([Permission statements:],safe("permission-to-reproduce"))
      field([Ethics approval:],safe("ethics"))
      field([Patient consent:],safe("consent"))
      field([Conflicts of interest:],conflict())
    }
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="title"{details()}
  else if mode=="cover"{cover()}
  else{
    details()
    if has(s("body")) or has(s("abstract")) or definitions.any(x=>has(s(x.first()))){pagebreak(weak:true)}
    abstract()
    capture(clean-body())
    field([Data availability statement:],safe("data-availability"))
    if not support-methods{extended-declarations()}
    else if ("ethics","consent","permission-to-reproduce","trial-registration").any(k=>has(safe(k))) or (named and has(s("author-contributions"))){[Detailed declarations for this article type are supplied in Supporting Information.];parbreak()}
    if named and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none,[Acknowledgements]);s("acknowledgements");parbreak()
      field([Funding:],s("funding"))
    }else if not named{field([Funding:],safe("funding"))}
    field([Conflict of interest disclosure:],conflict())
    capture({s("tables");s("figures")},markers:false)
    refs()
    let tables()=context if query(<eji-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    let legends()=context if query(<eji-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:false);s("figure-legends")}
    if research{tables();legends()}else{legends();tables()}
    if mode=="complete"{
      context if query(<eji-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
      if support-methods or has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and (has(s("cover-letter")) or has(s("submission-declaration")) or has(s("rapid-justification"))){pagebreak(weak:true);cover()}
    }else{
      if has(s("appendix")) or has(s("supplementary")){[Supporting information and appendices are supplied separately.];parbreak()}
      if named and (has(s("cover-letter")) or has(s("submission-declaration")) or has(s("rapid-justification"))){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
