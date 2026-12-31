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
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:10pt)
    if has(m("short_title")){m("short_title")}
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
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  
  show footnote.entry:e=>context if not query(<mdcp-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<mdcp-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<mdcp-source-note>).any(m=>m.value==e.note.location())){e}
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
    if m("has_video",default:false) or has(s("video-legend")){align(right,[Video is part of ms.])}
    title()
    field([Running title:],m("short_title"))
    field([Article type:],(original:"Clinical Research Article",assessment:"Clinical Assessment Article",brief:"Brief Report",review:"Review Article","case-review":"Case Series with Literature Review",pathology:"Clinico-Pathological Cases","case-series":"Case Series",case:"Case Report",vignette:"Clinical Vignette",video:"Phenomenology Video",trial:"Drug Trial",viewpoint:"Viewpoint",highlight:"Research Highlight",image:"Revealing Images",history:"Historical Perspectives",letter:"Letter to the Editor",editorial:"Editorial Commentary",howto:"How Do I?").at(kind))
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Postal address:],m("correspondence_address"));field([Telephone:],m("telephone"));field([Main text word count:],m("word_count"));field([Abstract word count:],m("abstract_word_count"));field([Academic degrees:],m("author_degrees"));if meta.keywords_list.len()>0{field([Key words:],meta.keywords_list.join(", "))}
      for a in authors{if a not in c{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}}
    }
  }
  let abstract()={
    let normal=(("abstract-background",[Background]),("abstract-objectives",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    let cases=(("abstract-background",[Background]),("abstract-cases",[Cases]),("abstract-conclusions",[Conclusions]))
    let review-cases=(("abstract-background",[Background]),("abstract-cases",[Cases]),("abstract-literature-review",[Literature Review]),("abstract-conclusions",[Conclusions]))
    let parts=if kind=="case-series"{cases}else if kind=="case-review"{review-cases}else{normal}
    let permitted=kind in ("original","assessment","brief","review","case-review","pathology","case-series","trial","howto")
    let all-parts=normal+cases+review-cases
    if has(s("abstract")) or all-parts.any(p=>has(s(p.first()))) or has(safe("trial-registration")){
      if permitted or mode=="complete"{
        heading(numbering:none,[Abstract]);s("abstract");parbreak()
        let structured=kind not in ("review","howto") or (kind=="review" and m("structured_abstract",default:false))
        if parts.any(p=>has(s(p.first()))){for (k,l) in parts{if structured{[#strong([#l:]) #if has(s(k)){s(k)}];parbreak()}else if has(s(k)){s(k);parbreak()}}}
        for k in all-parts.map(p=>p.first()).dedup().filter(k=>k not in parts.map(p=>p.first())){if has(s(k)){s(k);parbreak()}}
        s("abstract-discussion");parbreak();field([Clinical trial registration:],safe("trial-registration"))
      }else{[This article type does not include an abstract. Your abstract remains available in the complete manuscript.];parbreak();field([Clinical trial registration:],safe("trial-registration"))}
    }
  }
  let declarations()={
    if named{part("acknowledgements",[Acknowledgment]);field([AI disclosure:],s("ai-disclosure"));part("author-contributions",[Author Roles]);field([CRediT:],s("credit"))}
    else{field([AI disclosure:],safe("ai-disclosure"))}
    field([Funding:],safe("funding"))
    field([Disclosures:],safe("competing-interests"))
    if has(s("body")) or has(s("abstract")) or has(safe("ethics")) or has(safe("consent")) or has(safe("ethical-compliance")) or (named and (m("consent_not_required",default:false) or m("ethical_affirmed",default:false))){
      heading(numbering:none,[Ethical Compliance Statement])
      s(if named{"ethics"}else{"ethics-blind"});parbreak()
      if has(safe("consent")){safe("consent")}else if named and m("consent_not_required",default:false){[Informed patient consent was not necessary for this work.]};parbreak()
      safe("ethical-compliance");parbreak()
      if named and m("ethical_affirmed",default:false){[We confirm that we have read the Journal’s position on issues involved in ethical publication and affirm that this work is consistent with those guidelines.]}
    }
    field([Data availability statement:],safe("data-availability"))
    field([Permission to reproduce material:],safe("permission-to-reproduce"))
  }
  let clean-body()={
    let unheaded=kind in ("vignette","highlight","image","history","letter","editorial","howto")
    let no-intro=kind in ("original","assessment","brief","case","trial")
    let parts=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("case-series",if kind=="case"{[Case Report]}else{[Case Series]}),("pathological-findings",[Pathological Findings]),("literature-review",[Literature Review]),("discussion",[Discussion]),("conclusions",[Conclusions]),("question",[Question]),("answer",[Answer]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("materials and methods","materials & methods")))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    let compatible(i)=i not in (8,9) or kind in ("video","image") or mode=="complete"
    let emit(i,head:false)=if compatible(i) and has(s(parts.at(i).first())){if head and not unheaded and not (i==0 and no-intro){heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    for x in nodes{
      let i=idx(x)
      if i!=none{
        for j in range(i){if j not in explicit and j not in done{emit(j,head:true);done.push(j)}}
        if i==0 and no-intro{{show heading:h=>none;x}}else if unheaded{{show heading:h=>h.body;x};parbreak()}else{x}
        if i not in done{emit(i);done.push(i)}
      }else if unheaded and x.func()==heading{{show heading:h=>h.body;x};parbreak()}else{x}
    }
    for i in range(parts.len()){if i not in done{emit(i,head:true)}}
    if mode!="complete" and kind not in ("video","image") and (has(s("question")) or has(s("answer"))){parbreak();[The video question and answer are retained in the complete manuscript.];parbreak()}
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
      pdf.artifact([#metadata((app:app,kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<mdcp-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((app:app,kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<mdcp-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<mdcp-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false,where-app:none)=context for (i,p) in query(<mdcp-art>).map(m=>m.value).filter(v=>v.kind==kind and (where-app==none or v.app==where-app)).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("mdcp-note").update(0)
      {
        show footnote:f=>{counter("mdcp-note").step();context{let index=counter("mdcp-note").get().first() - 1;let n=range(calc.floor(index/4)+1).map(_=>("†","‡","§","¶").at(calc.rem(index,4))).join();[#super(n)#metadata((loc:f.location(),table:i,app:p.app,mark:n,body:f.body))<mdcp-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<mdcp-table-note>).filter(m=>m.value.table==i and m.value.app==p.app){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
      field([Author agreement and no ghostwriting:],s("author-agreement"));field([Society contact confirmed:],s("society-contact"))
      field([Reviewer suggestions:],s("reviewer-suggestions"))
    }
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="title"{details()}
  else if mode=="cover"{cover()}
  
  else{
    details()
    if (has(s("body")) or has(s("abstract")) or ("abstract-background","methods","results","discussion").any(k=>has(s(k)))){pagebreak(weak:true)}
    abstract()
    capture(clean-body())
    declarations()
    

    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")){refs()}
    context if query(<mdcp-art>).any(m=>m.value.kind==image and not m.value.app) or has(s("figure-legends")) or has(s("video-legend")) or has(s("supplementary-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure and Supplemental File Legends]);replay(image,graphics:false,where-app:false);s("figure-legends");part("video-legend",[Video legend]);part("supplementary-legends",[Supplemental file legends])
    }
    context if query(<mdcp-art>).any(m=>m.value.kind==table and not m.value.app){pagebreak(weak:true);replay(table,where-app:false)}
    if has(s("appendix")){
      pagebreak(weak:true);appendices()
      context if query(<mdcp-art>).any(m=>m.value.kind==table and m.value.app){pagebreak(weak:true);replay(table,where-app:true)}
      context if query(<mdcp-art>).any(m=>m.value.kind==image and m.value.app){heading(numbering:none,[Appendix figure legends]);replay(image,where-app:true)}
    }
    if mode=="complete"{
      context if query(<mdcp-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
      if has(s("supplementary")){pagebreak(weak:true);supp()}

      if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){pagebreak(weak:true);cover()}
    }else{
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}

      if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
