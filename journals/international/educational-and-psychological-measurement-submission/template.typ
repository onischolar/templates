#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let cover-details=g("cover_author_details",d:false)
  let double-captions=g("double_caption_notes",d:false)
  let ai-place=g("ai_disclosure_placement",d:"title")
  let named=not meta.is_blind and mode in ("title","complete","cover", "manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let rt=""
    grid(columns:(1fr,auto),column-gutter:12pt,if has(rt) and counter(page).get().first()>1{text(rt)}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:if double-captions{15.6pt}else{5pt},spacing:if double-captions{15.6pt}else{5pt})
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt)
  show table:set par(first-line-indent:0pt,justify:false)
  show footnote.entry:e=>if double-captions{set text(size:12pt);set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt);e}else{e}
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{
    let kw=if g("alphabetical_keywords",d:false){meta.keywords_list.sorted(key:lower)}else{meta.keywords_list}
    block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #kw.join(", ")])
  }
  let author-block()=if named{
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Address",a.at("address",default:"")),("Present address",a.at("present_address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#label: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
  }
  let declarations()=if named{
    sect("Author note","author-note")
    sect("Acknowledgments","acknowledgements")
    if g("credit_entry_at_submission",d:false) and mode!="complete"{
      heading(numbering:none)[Author contributions]
    }else{sect("Author contributions","author-contributions")}
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")) {
      heading(level:2,numbering:none,label);if available(k){s(k)}else{[Not applicable]};parbreak()
    }
    sect("Permissions","permissions")
    if ai-place=="title" or mode=="title"{
      if available("ai-declaration"){sect("AI use disclosure","ai-declaration")}else{sect("AI use disclosure","anonymous-ai-declaration")}
    }
  }
  let abs()={
    let format=g("abstract_format",d:"purpose-design")
    let base-parts=(("Purpose","abstract-purpose"),("Design/Approach/Method","abstract-methods"),("Findings","abstract-findings"),("Originality/Value","abstract-originality"))
    let summary-parts=(("Summary","abstract-summary"),("Findings","abstract-findings"),("Applications","abstract-applications"))
    let research-parts=(("Purpose","abstract-purpose"),("Method","abstract-methods"),("Results","abstract-results"),("Discussion","abstract-discussion"))
    let clinical-parts=(("Background & aims","abstract-purpose"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"),("Implications","abstract-implications"))
    let theoretical-parts=(("Background & aims","abstract-purpose"),("Methods","abstract-methods"),("Main contribution","abstract-main-contribution"),("Conclusions","abstract-conclusions"),("Implications","abstract-implications"))
    let primary=if format=="summary-findings-applications"{summary-parts}else if format=="purpose-method-results-discussion"{research-parts}else if format=="background-methods-results-conclusions-implications"{clinical-parts}else if format=="background-methods-contribution-conclusions-implications"{theoretical-parts}else{base-parts}
    let more=(base-parts+summary-parts+research-parts+clinical-parts+theoretical-parts).filter(p=>not primary.any(q=>q.at(1)==p.at(1))).dedup(key:p=>p.at(1))
    let structured=primary+more
    if available("abstract") or structured.any(p=>available(p.at(1))) or has(g("trial_registration")){
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract")}
      for (label,k) in structured{
        if available(k){block(width:100%,[ #strong[#label:] #s(k)]);parbreak()}
      }
      if has(g("trial_registration")){block([#strong[Trial registration:] #g("trial_registration")])}
    }
    if available("lay-abstract"){sect("Lay abstract","lay-abstract")}
    keys()
  }
  let titlepage()={
    title()
    author-block()
    if mode=="title" and g("title_page_abstract",d:false){abs()}
    declarations()
    if named and available("author-biography") and (not cover-details or mode=="complete"){sect("Author biography","author-biography")}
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
  let method-ai(x)={
    let disclosure=if named and available("ai-declaration"){s("ai-declaration")}else{s("anonymous-ai-declaration")}
    if not has(disclosure){flow(x);return}
    let pieces=if not has(x){()}else if x.has("children"){x.children}else{(x,)}
    let hi=pieces.position(h=>h.func()==heading and heading-text(h.body).match(regex("(?i)^(method|methods|methodology|materials and methods|method and materials|methods and materials|material and methods|research methods|research methodology)$"))!=none)
    if hi==none{
      flow(x)
      heading(level:1,numbering:none)[AI use in methods]
      disclosure
    }else{
      let depth=pieces.at(hi).at("depth",default:1)
      let next=range(hi+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)<=depth)
      let stop=if next==none{pieces.len()}else{next}
      flow(pieces.slice(0,stop).join()+parbreak()+heading(level:calc.min(depth+1,6),numbering:none,[AI use disclosure])+disclosure+parbreak()+pieces.slice(stop).join())
    }
  }
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let defer(f,marker:false)=context{
    let parts=oni-parts(f)
    if parts==none{return f}
    if marker{block(width:100%,above:12pt,below:12pt,align(center,[[#f.supplement #numbering(f.numbering,fnum(f)) about here#if f.kind==image{[ — export artwork using Separate figures]}]]))}
    [#metadata((kind:f.kind,n:numbering(f.numbering,fnum(f)),body:parts.body,title:parts.title,translated:parts.translated,note:parts.note,footnotes:parts.footnotes,supplement:f.supplement))<deferred-display>]
  }
  let deferred(k,titles:false,artwork:false,index:0,break-first:true)=context{
    let all=query(<deferred-display>).map(x=>x.value).filter(x=>x.kind==k)
    let items=if index>0{all.slice(calc.min(index - 1,all.len()),calc.min(index,all.len()))}else{all}
    for (i,item) in items.enumerate(){
      if (i==0 and break-first) or (i>0 and not titles){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      if item.title!=none and not artwork and (k!=image or titles){
        block(width:100%,above:0pt,below:7pt,sticky:true,align(left,strong([#item.supplement #item.n])))
        block(width:100%,below:7pt,sticky:true,align(left,emph(item.title)))
      }
      if not titles {
        if k==table{set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt);align(center,item.body)}else{align(center,item.body)}
        if k==image and item.title!=none and not artwork{block(width:100%,above:7pt,[#strong[#item.supplement #item.n] #emph(item.title)])}
        if item.note!=none{block(above:5pt,text(size:10pt,item.note))}
        if item.footnotes!=none{item.footnotes}
      }
      if item.translated!=none and not artwork{block(item.translated)}
    }
  }
  let defer-table(t,marker:false)={
    if marker{block(width:100%,above:12pt,below:12pt,align(center,[[Table about here]]))}
    [#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table]))<deferred-display>]
  }
  let remove-text-notes(x)=if has(x){if x.has("children"){x.children.filter(z=>z.func()!=footnote).join()}else if x.func()!=footnote{x}}
  let appendix(export:false)=if available("appendix"){
    let body=s("appendix")
    let pieces=if body.has("children"){body.children}else{(body,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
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
        flow(if export{remove-text-notes(pieces.slice(start,stop).join())}else{pieces.slice(start,stop).join()})
      }
    }
  }
  let record-only()={
    {
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      show text:_=>[]
      show selector(raw).or(quote).or(line).or(rect):none
      show heading:_=>[]
      show math.equation:_=>[]
      show footnote:_=>[]
      show footnote.entry:_=>[]
      show ref:_=>[]
      show figure.where(kind:image):defer
      show figure.where(kind:table):defer
      show table:t=>defer-table(t)
      pdf.artifact({
        remove-text-notes(s("body"))
        remove-text-notes(s("tables"))
        remove-text-notes(s("figures"))
        appendix(export:true)
      })
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{title();if cover-details{author-block();sect("Author biography","author-biography")};sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");if available("supplement"){refs()}}
  else if mode=="figures"{record-only();deferred(image,break-first:false)}
  else{
    if named{titlepage();pagebreak(weak:true)}
    title()
    abs()
    if ai-place=="methods"{method-ai(s("body"))}else{
      flow(s("body"))
      if not named{sect("AI use disclosure","anonymous-ai-declaration")}
    }
    s("tables")
    s("figures")
    if named and cover-details and mode=="manuscript" and available("author-biography"){notice([Author biographies are supplied in the cover letter.])}
    refs()
    if available("appendix"){pagebreak(weak:true);appendix()}
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("supplement"){notice([Supplementary material is supplied separately.])}
    }
  }
}
