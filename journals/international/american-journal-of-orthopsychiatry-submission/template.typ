#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k=="positionality-equity"{"positionality-equity-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","biography", "manuscript")
  let authors=if named{meta.authors}else{()}
  let conflict-value()=if named and available("conflicts"){s("conflicts")}else{s("anonymous-conflicts")}
  let ai-value()=if named and available("ai-declaration"){s("ai-declaration")}else if available("ai-declaration-blind"){s("ai-declaration-blind")}else{s("anonymous-ai-declaration")}
  let wordcount()=if has(g("word_count")){block([Word count: #g("word_count")])}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let rt=g("short_title")
    if not has(rt){
      let short=""
      for w in str(meta.title).split(" "){
        let candidate=if short==""{w}else{short+" "+w}
        if candidate.len()>50{break}
        short=candidate
      }
      rt=short
    }
    grid(columns:(1fr,auto),column-gutter:12pt,if has(rt){upper(rt)}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let author-block()=if named{
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:""))){if has(v){block([#label: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
  }
  let declarations()=if named{
    if available("author-note") or available("prior-dissemination"){heading(numbering:none)[Author Note];s("author-note");if available("prior-dissemination"){parbreak();s("prior-dissemination")}}
    sect("Acknowledgments","acknowledgements")
    sect("Author contributions","author-contributions")
    if ("ethics","consent-participate","consent-publication","conflicts","funding","data-availability").any(available){heading(numbering:none)[Statements and Declarations]}
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),(if g("conflict_heading",d:"declaration")=="conflicts"{"Conflicts of Interest"}else{"Declaration of conflicting interest"},"conflicts"),("Funding statement","funding"),("Data availability","data-availability")) {
      if available(k){heading(level:2,numbering:none,label);s(k);parbreak()}
    }
    sect("Permissions","permissions")
  }
  let titlepage()={
    title()
    wordcount()
    author-block()
    if g("title_page_keywords",d:false){keys()}
    declarations()
  }
  let ab-parts=(([Objective],"abstract-objective"),([Method],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusions"))
  let has-abstract=available("abstract") or ab-parts.any(p=>available(p.at(1))) or has(g("trial_registration")) or available("public-policy-relevance")
  let abs()={
    title()
    if has-abstract{
      heading(numbering:none)[Abstract]
      {
        set par(first-line-indent:0pt)
        let parts=ab-parts.filter(p=>available(p.at(1))).map(p=>[#strong[#p.at(0):] #s(p.at(1))])
        if parts.len()>0{parts.join([ ]);parbreak()}
        if available("abstract"){s("abstract");parbreak()}
        if has(g("trial_registration")){block([#strong[Trial registration:] #g("trial_registration")])}
      }
    }
    keys();if available("public-policy-relevance"){sect("Public Policy Relevance Statement","public-policy-relevance")}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let heading-text(x)={
    if x.func()==text{x.text}
    else if x.has("children"){x.children.map(heading-text).join("")}
    else if x.has("body"){heading-text(x.body)}
    else{""}
  }
  let body-with-implications(x)={
    let val=s("practical-implications")
    let eq=s("positionality-equity")
    let pieces=if not has(x){()}else if x.has("children"){x.children}else{(x,)}
    let hs=pieces.position(h=>h.func()==heading and h.at("depth",default:1)==1 and heading-text(h.body).match(regex("(?i)discussion"))!=none)
    let done=if hs==none{pieces.len()}else{range(hs+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)}
    let stop=if done==none{pieces.len()}else{done}
    let lab=g("implications_heading",d:"Practical Implications")
    let lab=if lower(lab).contains("implications"){lab}else{"Implications: "+lab}
    let info=if has(val){heading(level:if hs==none{1}else{2},numbering:none,lab)+val+parbreak()}else{[]}
    let first=pieces.position(h=>h.func()==heading and h.at("depth",default:1)==1 and heading-text(h.body).match(regex("(?i)^(method|methods|methodology|materials and methods)$"))!=none)
    let pos=if has(eq){heading(level:if first==none{1}else{2},numbering:none,[Positionality and Equity Statement])+eq+parbreak()}else{[]}
    let ins=if first==none{0}else{first+1}
    if ins<=stop{pieces.slice(0,ins).join()+pos+pieces.slice(ins,stop).join()+info+pieces.slice(stop).join()}
    else{pieces.slice(0,stop).join()+info+pieces.slice(stop,ins).join()+pos+pieces.slice(ins).join()}
  }
  let method-preregistration(x)={
    let disclosure=s("preregistration")
    let ai=ai-value()
    if not has(disclosure) and not has(ai){flow(x);return}
    let pieces=if not has(x){()}else if x.has("children"){x.children}else{(x,)}
    let hi=pieces.position(h=>h.func()==heading and heading-text(h.body).match(regex("(?i)^(method|methods|methodology|materials and methods|method and materials|methods and materials|material and methods|research methods|research methodology)$"))!=none)
    if hi==none{
      flow(x)
      if has(disclosure){heading(level:1,numbering:none)[Preregistration];disclosure}
      if has(ai){heading(level:1,numbering:none)[AI use disclosure];ai}
    }else{
      let depth=pieces.at(hi).at("depth",default:1)
      let next=range(hi+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)<=depth)
      let stop=if next==none{pieces.len()}else{next}
      let info=if has(disclosure){heading(level:calc.min(depth+1,6),numbering:none,[Preregistration])+disclosure+parbreak()}else{[]}
      if has(ai){info+=heading(level:calc.min(depth+1,6),numbering:none,[AI use disclosure])+ai+parbreak()}
      flow(pieces.slice(0,stop).join()+parbreak()+info+pieces.slice(stop).join())
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:true, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let descriptions=graphic-alt(if p==none{f.body}else{p.body}).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — table appears after the references.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — figure appears after the references.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — table appears after the references.\]]))}
      ])
      if source-only{
        show selector(text).or(raw,line,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
        show quote:q=>q.body
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  show footnote.entry:e=>context if not query(<local-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}
  let table-body(body)=context{
    let start=here();counter("local-table-note").update(0)
    {show footnote:f=>{counter("local-table-note").step();context{let mark=numbering("a",counter("local-table-note").get().first());[#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<local-table-note>]}};body}
    context for m in query(selector(<local-table-note>).after(start).before(here())){block(width:100%,[#super(m.value.mark) #m.value.body])}
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:8pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:8pt,sticky:true,emph(r.title))}
      }
      if kind==table{table-body(r.body)}else{align(center,r.body)}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let remove-text-notes(x)=if has(x){if x.has("children"){x.children.filter(z=>z.func()!=footnote).join()}else if x.func()!=footnote{x}}
  let appendix(export:false)=if available("appendix"){
    let body=s("appendix")
    let pieces=if body.has("children"){body.children}else{(body,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if not export{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>if not export{
          block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,strong([Appendix#if cuts.len()>1{[ #letter]}#if has(h.body) and h.body!=[Appendix]{linebreak();h.body}])))
        }
        if cuts.len()==0 and not export{heading(level:1,[Appendix])}
        let content=if export{remove-text-notes(pieces.slice(start,stop).join())}else{pieces.slice(start,stop).join()}
        if export{capture(content,source-only:true,tables:false,images:true)}else{flow(content)}
      }
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{title();sect("Cover letter","cover-letter");if available("badge-eligibility"){sect("Open Science Badge Eligibility","badge-eligibility")}}}
  else if mode=="abstract"{abs()}
  else if mode=="code"{set text(font:("Courier New",)+mono-stack,size:8pt);show raw:set text(font:("Courier New",)+mono-stack,size:8pt);set par(first-line-indent:0pt);s("code")}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");if named{sect("Badge disclosure","badge-disclosure")};if available("supplement"){refs()}}
  else if mode=="figures"{
    set footnote.entry(separator:none)
    capture({s("body");s("tables");s("figures")},source-only:true,tables:false,images:true)
    appendix(export:true)
    deferred(image,break-first:false)
  }
  else{
    if named and (authors.len()>0 or available("author-note") or available("prior-dissemination")){titlepage();if available("body") or has-abstract or meta.keywords_list.len()>0{pagebreak(weak:true)}}
    if (has-abstract or meta.keywords_list.len()>0){if not named{wordcount()};abs();if available("body"){pagebreak(weak:true)}}
    if available("body") or available("practical-implications") or available("positionality-equity") or (not named and not has-abstract and meta.keywords_list.len()==0){title();if not named and not has-abstract{wordcount()}}
    capture({method-preregistration(body-with-implications(s("body")));s("tables");s("figures")})
    if available("anonymous-conflicts") and (not named or not available("conflicts")){sect("Declaration of conflicting interest","anonymous-conflicts")}
    refs()
    deferred(table);deferred(image)
    if available("appendix"){pagebreak(weak:true);appendix()}
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")};if available("code"){pagebreak(weak:true);heading(numbering:none)[Code];{set text(font:("Courier New",)+mono-stack,size:8pt);show raw:set text(font:("Courier New",)+mono-stack,size:8pt);s("code")}};if named{sect("Badge disclosure","badge-disclosure");sect("Open Science Badge Eligibility","badge-eligibility")}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("supplement"){notice([Supplementary material is supplied separately.])};if available("code"){notice([Source code is supplied separately.])}
    }
  }
}
