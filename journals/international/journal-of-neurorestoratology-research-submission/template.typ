#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_part",d:"main")
  let safe(k)=s(if named{k}else{k+"-blind"})
  let lead=24pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center,
    header:align(right,if mode=="title-page"{[Title Page]}else if mode in ("main","complete"){[Main Document]}else{[]}))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:36pt,justify:false)
  set par.line(numbering:if m("line_numbers",d:true) and mode in ("main","complete","title-page"){"1"}else{none},numbering-scope:"page",number-clearance:12pt)
  set heading(numbering:"1.1")
  show heading:set block(above:12pt,below:3pt,sticky:true)
  show heading.where(level:1):set text(font:("Arial",)+latin-sans,size:16pt,weight:"bold")
  show heading.where(level:2):set text(font:("Arial",)+latin-sans,size:14pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show table.cell:set par(leading:8pt,spacing:2pt,first-line-indent:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:8pt)
  set figure.caption(separator:[. ])
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let fixed(label)=block(width:100%,above:12pt,below:3pt,sticky:true,strong(label))
  let part(k,label)=if has(s(k)){fixed(label);s(k);parbreak()}
  let affs(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=authors.map(affs).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let signatures()=if named and authors.len()>0{
    block(width:100%,below:12pt,align(center,authors.map(a=>[
      #a.name#if affs(a).len()>0{super(affs(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
    ]).join([, ])))
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let with-email=authors.filter(a=>has(a.at("email",default:"")));c=with-email.slice(0,calc.min(1,with-email.len()))}
    for a in c{field([Corresponding author:],a.name);field([E-mail:],if has(m("correspondence_email")){m("correspondence_email")}else{a.at("email",default:"")})}
    for a in authors{if has(a.at("orcid",default:"")){field([ORCID:], [#a.name: #a.orcid])};if has(a.at("present_address",default:"")){field([Present address:], [#a.name: #a.present_address])}}
    part("author-note",[Author notes])
  }
  let conflict()=if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if named and m("conflict_status")=="none"{[The Author(s) declare(s) that there is no conflict of interest.]}
  let fund()=if named and has(s("funding")){s("funding")}else if named and m("funding_status")=="none"{[This research received no specific grant from any funding agency in the public, commercial, or not-for-profit sectors.]}
  let declarations()={
    if named or has(safe("ai-writing")){
      if has(s("acknowledgements")) or has(s("writing-assistance")) or has(safe("ai-writing")){
        fixed([Acknowledgements]);if named{s("acknowledgements");parbreak();s("writing-assistance");parbreak()};safe("ai-writing");parbreak()
      }
    }
    if named{fixed([Funding]);fund();parbreak();part("author-contributions",[Authors’ contribution])}
    if named or has(conflict()){fixed([Declaration of Conflicting Interests]);conflict();parbreak()}
    if named or has(safe("data-availability")){fixed([Data accessibility]);safe("data-availability");parbreak()}
  }
  let abstract()={
    if ("abstract","abstract-purpose","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){
      fixed([Abstract]);s("abstract");parbreak()
      for (label,k) in (([Purpose:],"abstract-purpose"),([Methods:],"abstract-methods"),([Results:],"abstract-results"),([Conclusion:],"abstract-conclusions")){field(label,s(k))}
    }
    field([Clinical trial registration:],safe("trial-registration"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let method-extra()={
    if has(safe("ethics")) or has(safe("consent")){heading(level:2,numbering:none,[Ethical approval and consent]);field([Ethical approval:],safe("ethics"));field([Consent:],safe("consent"))}
    if has(safe("ai-disclosure")){heading(level:2,numbering:none,[Use of artificial intelligence in research]);safe("ai-disclosure");parbreak()}
  }
  let body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(h=>h.func()==heading and h.depth==1 and lower(number-text(h.body)) in ("methods","materials and methods","methodology","material and methods"))
    if methods!=none{
      let n=nodes.slice(methods+1).position(h=>h.func()==heading and h.depth==1)
      let end=if n==none{nodes.len()}else{methods+n+1}
      nodes.slice(0,end).join();method-extra();nodes.slice(end).join()
    }else{nodes.join();if ("ethics","consent","ai-disclosure").any(k=>has(safe(k))){heading[Methods];method-extra()}}
    s("tables");s("figures")
  }
  let appendix()=if has(s("appendix")){
    fixed([Appendix]);set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0);s("appendix")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    fixed([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let supplement()={fixed([Supplementary Material]);set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplementary")}
  let cover()=if named{fixed([Cover letter]);title();signatures();s("cover-letter");if has(s("writing-assistance")){fixed([Third-party writing assistance]);s("writing-assistance")}}
  if mode=="title-page"{
    fixed([Title Page]);title();signatures()
    if named{
      part("ethics",[Ethical approval]);part("consent",[Consent])
      fixed([Declaration of competing interest]);conflict();parbreak()
      fixed([Funding]);fund();parbreak();part("acknowledgements",[Acknowledgements]);part("author-contributions",[Authors’ contribution])
    }
  }else if mode=="supplementary"{title();signatures();supplement();refs()}
  else if mode=="conflict-declaration"{title();signatures();if named or has(conflict()){fixed([Declaration of competing interest]);conflict()}}
  else if mode=="cover-letter"{cover()}
  else{
    fixed([Main Document]);title();signatures();abstract();body();declarations();appendix();refs()
    if has(s("supplementary")){if mode=="complete"{pagebreak(weak:true);supplement()}else{block([Supplementary material is supplied separately.])}}
    if named and has(s("cover-letter")){if mode=="complete"{pagebreak(weak:true);cover()}else{block([The cover letter is supplied separately.])}}
  }
}
