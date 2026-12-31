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
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:10pt)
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
  show footnote.entry:e=>context if not query(<jors-table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables","captions") or not query(<jors-source-note>).any(m=>m.value==e.note.location())){e}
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
      authors.map(a=>[#a.name#if details and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if details and a.at("corresponding",default:false){super("*")}#if details and has(a.at("present_address",default:"")){footnote(numbering:"a",[Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
    }
    if details{for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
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
    title();field([Article type:],(research:[Research Article],review:[Approved Review],short:[Short Communication]).at(kind))
    signatures();correspondence()
    field([Running title:],m("short_title"));field([Word count:],m("word_count"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    if named{part("author-contributions",[CRediT author contributions])}
    if mode=="title"{disclosures()}
  }
  let acknowledgement()={
    if named and has(s("acknowledgements")) or has(safe("funding")){
      heading(numbering:none,[Acknowledgments]);if named{s("acknowledgements");parbreak()};field([Funding:],safe("funding"))
    }
    heading(numbering:none,[Conflict of interest])
    if has(safe("conflict-of-interest")){safe("conflict-of-interest")}
    else if named and m("no_conflict",default:false){[The authors declare no conflict of interest.]}
    else if not named{[Withheld for anonymous review.]};parbreak()
    if has(safe("ai-disclosure")){heading(numbering:none,[AI disclosure]);safe("ai-disclosure");parbreak()}
  }
  let abstract()={
    let pairs=(("abstract-background",[Background:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))) or has(safe("trial-registration")) or has(s("statement-of-clinical-significance")) or has(s("retrospective-registration-explanation")){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in pairs{field(l,s(k))}
      field([Statement of Clinical Significance:],s("statement-of-clinical-significance"));field([Trial registration:],safe("trial-registration"));field([Explanation of retrospective registration:],s("retrospective-registration-explanation"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let method-disclosures()={
    field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"));field([AI in research:],safe("ai-research"))
  }
  let clean-body()={
    let doc=s("body");let found=false
    let parts=if has(doc){doc.at("children",default:(doc,))}else{()}
    let real-method=parts.any(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"))
    let extra=has(safe("ethics")) or has(safe("consent")) or has(safe("ai-research"))
    for e in parts{
      if not real-method and not found and extra and e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("results","discussion"){
        heading(numbering:none,[Materials and Methods]);method-disclosures();found=true
      }
      e
      if not found and e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"){method-disclosures();found=true}
    }
    if not found and extra{heading(numbering:none,[Materials and Methods]);method-disclosures()}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jors-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{if mode=="complete"{[appears after References.]}else{[is supplied separately.]}}else{if mode in ("complete","main"){[appears after References.]}else{[is supplied separately.]}}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jors-art> #if not only and markers{[#if mode in ("complete","main"){[Unnumbered table appears after References.]}else{[An unnumbered table is supplied separately.]}]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jors-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jors-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jors-note").update(0)
      {
        show footnote:f=>{counter("jors-note").step();context{let i-note=counter("jors-note").get().first();let n=numbering("a",i-note);[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jors-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jors-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
    if has(s("appendix")){counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);show heading.where(level:1):e=>context block(sticky:true,strong([Appendix #counter(heading).display("A")#if lower(number-text(e.body))!="appendix"{[. #e.body]}]));let a=s("appendix");if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading(level:1,[Appendix])};a};s("supplementary");part("supporting-caption",[Supporting Information legends])
  }
  let graphical()={
    heading(numbering:none,[Graphical Table of Contents])
    show figure.where(kind:image):set figure(numbering:none)
    s("graphical-abstract");parbreak();s("graphical-abstract-text")
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true,art-only:false)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="title"{details()}
  else if mode=="cover"{title();if named{part("cover-questions",[Research questions]);part("cover-preprints",[Preprint information]);part("cover-transfer-response",[Response to previous reviews]);s("cover-letter");signatures();correspondence()}}
  else if mode=="captions"{capture({clean-body();s("tables");s("figures")},only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="response"{title();if named{s("response")}}
  else if mode=="graphical"{graphical()}
  else if mode=="supplement"{supp()}
  else{
    details()
    if has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions","statement-of-clinical-significance").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract()
    if mode!="complete" and (has(s("graphical-abstract")) or has(s("graphical-abstract-text"))){[Graphical table of contents is supplied separately.];parbreak()}
    capture(clean-body());acknowledgement()
    if has(safe("data-availability")){part(if named{"data-availability"}else{"data-availability-blind"},[Data availability statement])}
    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")) or has(s("supplementary-references")){pagebreak(weak:true);refs()}
    context if mode in ("complete","main") and query(<jors-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<jors-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")
      if mode=="complete"{pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
    }
    if mode!="complete" and has(s("supporting-caption")){part("supporting-caption",[Supporting Information legends])}
    if mode!="complete" and (has(s("appendix")) or has(s("supplementary"))){parbreak();[Appendices and supporting information are supplied separately.];parbreak()}
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")) or has(s("supporting-caption")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){pagebreak(weak:true);graphical()}
      if named and ("cover-letter","cover-questions","cover-preprints","cover-transfer-response").any(k=>has(s(k))){pagebreak(weak:true);part("cover-letter",[Cover letter]);part("cover-questions",[Research questions]);part("cover-preprints",[Preprint information]);part("cover-transfer-response",[Response to previous reviews])}
      if named and has(s("response")){pagebreak(weak:true);part("response",[Response to reviewers])}
    }
  }
}
