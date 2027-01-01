#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let part=g("document_part",d:"main")
  show footnote.entry:f=>context{if not query(<hidden-art-note>).any(m=>m.value==f.note.location()){f}}
  show: if part=="figures"{it=>it}else{oni-figures}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(font:latin-serif,size:12pt,weight:"bold")
  show heading:set block(above:13pt,below:7pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(stroke:(x:none,y:.5pt),inset:5pt)
  let title()=block(width:100%,above:6pt,below:12pt,sticky:true,align(center,text(size:14pt,weight:"bold",meta.title)))
  let sec(t,k)=if has(s(k)){heading(level:1,numbering:none,t);s(k)}
  let sub(t,c)=if has(c){heading(level:2,numbering:none,t);c}
  let author-info()=if not meta.is_blind{
    for a in authors{
      block(width:100%,below:5pt,sticky:true,[#strong(a.name) #if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}])
      for u in a.at("affiliation_list",default:()){if has(u.name){block(u.name)}}
      if has(a.at("email",default:"")){block(a.email)}
    }
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    if corr!=none or has(g("correspondence_address")) or has(g("correspondence_phone")){
      heading(level:1,numbering:none)[Corresponding author]
      if corr!=none{block(corr.name);if has(corr.at("email",default:"")){block(corr.email)}}
      if has(g("correspondence_address")){block(g("correspondence_address"))}
      if has(g("correspondence_phone")){block([Phone: #g("correspondence_phone")])}
    }
    if has(g("word_count")){block([Word count: #g("word_count")])}
    sec([Present address],"present-address")
    if has(g("author_qualifications")){g("author_qualifications");parbreak()}
      sec([Author biographies],"author-biographies")
  }
  let fields=(
    ([Ethical considerations],"ethics-statement","ethics", [Not applicable.]),
    ([Consent to participate],"consent-participate","participate",[Not applicable.]),
    ([Consent for publication],"consent-publication","publication",[Not applicable.]),
    ([Declaration of conflicting interest],"competing-interests","conflict",[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]),
    ([Funding statement],"funding","funding",[The author(s) received no financial support for the research, authorship, and/or publication of this article.]),
    ([Data availability],"data-availability","data",[Not applicable.]),
  )
  let declarations(force:false)={
    let vals=fields.map(x=>{
      let raw=if meta.is_blind{s(x.at(1)+"-blind")}else{s(x.at(1))}
      let c=if has(raw){raw}else if not meta.is_blind and g(x.at(2)+"_status")=="not-applicable"{x.at(3)}else{none}
      (x.first(),c)
    })
    if force and not meta.is_blind{sec([Acknowledgements],"acknowledgements");sec([Author contributions],"author-contributions")}
    if (force and not meta.is_blind) or vals.any(x=>has(x.last())){
      heading(level:1,numbering:none)[Statements and Declarations]
      for (h,c) in vals{if (force and not meta.is_blind) or has(c){heading(level:2,numbering:none,h);if has(c){c}}}
    }
    sec([AI disclosure],if meta.is_blind{"ai-disclosure-blind"}else{"ai-disclosure"})
  }
  let abstract-part()={
    if has(s("abstract")) or has(g("trial_registration")){
      heading(level:1,numbering:none)[Abstract]
      if has(s("abstract")){s("abstract")}
      if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    }
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let ns=doc.at("children",default:(doc,))
    let cuts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).at("depth",default:1)==1)
    let section(c,l)={
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      let num(n)=l+str(n)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")")
      c
    }
    counter(heading).update(0)
    set heading(supplement:[],numbering:(..n)=>if n.pos().len()==1{"Appendix "+numbering("A",n.pos().first())}else{numbering("A.1",..n.pos())})
    if cuts.len()==0{heading[Appendix];section(doc,"A")}
    else{for (i,start) in cuts.enumerate(){let stop=cuts.at(i+1,default:ns.len());ns.at(start);section(((if i==0{ns.slice(0,start)}else{()})+ns.slice(start+1,stop)).join(),numbering("A",i+1))}}
  }
  let bib()=if has(s("bibliography")){heading(level:1,numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1.5em)}
  let art-source(c)=if has(c){
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
      pdf.artifact([#metadata((n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<art-export>])
    }
    show figure.where(kind:table):none
    show table:none
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    set heading(bookmarked:false,outlined:false)
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-art-note>])}
    c
  }
  if part=="title-page"{title();author-info();declarations(force:true);return}
  if part=="cover-letter"{title();if not meta.is_blind{sec([Cover letter],"cover-letter")};return}
  if part=="figures"{
    pdf.artifact([#art-source(s("body"))#art-source(s("figures"))#art-source(appendix())])
    context{for (i,a) in query(<art-export>).map(x=>x.value).enumerate(){if i>0{pagebreak(weak:true)};align(center,a.body);if a.title!=none{block([#a.supplement #a.n. #a.title])};if a.translated!=none{block(a.translated)};if a.note!=none{block(a.note)};a.footnotes}}
    return
  }
  if part=="supplement"{sec([Supplementary material],"supplement");sec([Reporting checklist],"reporting-checklist");return}
  title()
  if part=="complete" and not meta.is_blind{author-info();declarations(force:true);pagebreak(weak:true);title()}
  else if not meta.is_blind{author-info()}
  abstract-part()
  if has(s("body")){s("body")}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if part!="complete" or meta.is_blind{declarations(force:not meta.is_blind)}
  bib()
  appendix()
  if part=="complete"{sec([Supplementary material],"supplement");sec([Reporting checklist],"reporting-checklist");if not meta.is_blind{sec([Cover letter],"cover-letter")}}
  else{
    if has(s("supplement")){block([Supplementary material is supplied in a separate file.])}
    if has(s("reporting-checklist")){block([The reporting checklist is supplied separately.])}
  }
}
