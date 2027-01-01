#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:2em))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let output=g("document_part",d:"preview")
  let part=if output=="preview"{"complete"}else{output}
  let authors=if meta.is_blind{()}else{meta.authors}
  let name(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let unit(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let named=not meta.is_blind
  set document(title:meta.title,author:authors.map(name))
  set page(paper:"a4",margin:1.91cm,numbering:none)
  set text(font:latin-sans,size:10pt,lang:"en",top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.5pt,spacing:11.5pt,justify:true)
  set heading(numbering:none)
  show heading:set align(left)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:11.5pt,below:5.75pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:11pt,style:"normal",weight:"bold")
  show heading.where(level:4):set text(size:10pt,style:"normal",weight:"bold")
  set figure(gap:0pt,numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:" - ")
  show figure.caption:set text(size:11pt,weight:"bold",fill:white,top-edge:11pt,bottom-edge:0pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:0.5cm-11pt,spacing:0pt)
  show figure.caption:c=>block(width:100%,fill:black,inset:(x:5pt,y:(0.7cm-11pt)/2),above:0pt,below:0pt,breakable:false,align(left,c))
  set table(stroke:.5pt,inset:4pt)
  show table.cell:set text(size:10pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:4pt,justify:true,first-line-indent:0pt)
  show:oni-figures.with(layout: parts=>{
    block(width:100%,stroke:.5pt,inset:0pt,above:11.5pt,below:11.5pt,{
      if parts.above{parts.words;parts.captions}
      align(center,parts.body)
      if not parts.above{parts.captions}
      if parts.note!=none{block(width:100%,inset:4pt,align(left,text(size:9pt,parts.note)))}
      parts.footnotes
    })
  })
  let title()=block(width:100%,sticky:true,below:23pt,{set par(leading:2pt,spacing:0pt,justify:false);align(center,text(size:16pt,weight:"bold",top-edge:16pt,bottom-edge:0pt,meta.title))})
  let sec(h,k)=if has(s(k)){heading(level:1,numbering:none,h);s(k)}
  let titlepage()={
    set page(paper:"a4",margin:(x:1.25in,y:1in),numbering:none)
    set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
    set par(leading:1.8pt,spacing:8pt,justify:false,first-line-indent:0pt)
    block(width:100%,align(center, strong([Title Page])))
    block([*Manuscript Title:*])
    block(meta.title)
    if named{
      block([*Author's Information*])
      let corr=authors.find(a=>a.at("corresponding",default:false))
      if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
      for a in authors{
        block(width:100%,sticky:true,[*Name:* #name(a)#if corr!=none and a==corr{super("*")}])
        for u in a.at("affiliation_list",default:()){if has(unit(u)){block([*Affiliations:* #unit(u)])}}
        if has(a.at("email",default:"")){block([*Email:* #link("mailto:"+a.email,a.email)])}
      }
      if has(g("correspondence_postal_address")){block([*Correspondence address:* #g("correspondence_postal_address")])}
      if has(g("word_count")){block([Word count: #g("word_count")])}
      block([*Acknowledgment*])
      if has(s("acknowledgements")){s("acknowledgements")}
      if has(s("funding")) or has(g("funding_statement")){block([*Funding:*]);if has(g("funding_statement")){g("funding_statement");parbreak()};if has(s("funding")){s("funding")}}
      block([*Declaration of Interest*])
      if has(g("conflict_statement")){g("conflict_statement");parbreak()}
      if has(s("competing-interests")){s("competing-interests")}
      else if not has(g("conflict_statement")) and g("conflict_none",d:false){[The authors declare no competing interests.]}
      if has(g("publication_history")){heading(level:1,numbering:none)[Publication History];g("publication_history")}
      sec([Related publications and submission history],"previous-publications")
      sec([AI disclosure],"ai-disclosure")
      sec([Present address],"present-address")
      sec([Author contributions],"author-contributions")
    }
  }
  let abs()={
    block(width:100%,above:11.5pt,below:5.75pt,align(center,text(size:14pt,weight:"bold",style:"italic")[Abstract]))
    {
      set text(size:10pt,style:"italic")
      for (h,k,oldkey) in (([Background],"abstract-background","abstract_background"),([Methods],"abstract-methods","abstract_methods"),([Results],"abstract-results","abstract_results"),([Conclusions],"abstract-conclusion","abstract_conclusions")){
        let v=g(oldkey)
        block(width:100%,sticky:true,[#strong(h)#if has(v) or has(s(k)){[: #if has(v){v}#if has(v) and has(s(k)){parbreak()}#if has(s(k)){s(k)}]}])
      }
      if has(s("abstract")){s("abstract")}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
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
  let references()=if has(s("bibliography")){heading(level:1,numbering:none)[References];render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:11.5pt,hanging-indent:1.5em)}
  if part=="title-page"{titlepage();return}
  if part=="supplement"{sec([Supplementary material],"supplement");sec([Reporting checklist],"reporting-checklist");return}
  if part=="cover-letter"{title();if named{sec([Cover letter],"cover-letter")};return}
  if part=="response"{
    title()
    heading(level:1,numbering:none)[Response to Reviewers]
    if named{
      table(columns:(1fr,1fr),table.header([*Reviewer comments*],[*Author response*]),if has(s("response-reviewer-comments")){s("response-reviewer-comments")}else{[]},if has(s("response-author-reply")){s("response-author-reply")}else{[]})
    }
    return
  }
  if part in ("complete","main") and named{titlepage();pagebreak(weak:true)}
  title()
  if named and part=="final"{
    block(align(center,strong(authors.map(name).join(", "))))
    for a in authors{for u in a.at("affiliation_list",default:()){if has(unit(u)){block(align(center,[#unit(u)#if has(a.at("email",default:"")){[; #link("mailto:"+a.email,a.email)]}]))}}}
  }
  abs()
  if has(s("body")){s("body")}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if part=="final" and named{
    sec([Acknowledgments],"acknowledgements")
    sec([Funding],"funding")
    if has(s("competing-interests")){sec([Declaration of Interest],"competing-interests")}
    else if g("conflict_none",d:false){heading(level:1,numbering:none)[Declaration of Interest];[The authors declare no competing interests.]}
    sec([AI disclosure],"ai-disclosure")
  }else if not named{
    sec([Declaration of Interest],"competing-interests-blind")
    sec([AI disclosure],"ai-disclosure-blind")
  }
  sec([Ethical considerations],if named{"ethics-statement"}else{"ethics-statement-blind"})
  sec([Consent to participate],if named{"consent-participate"}else{"consent-participate-blind"})
  sec([Consent for publication],if named{"consent-publication"}else{"consent-publication-blind"})
  sec([Data availability],if named{"data-availability"}else{"data-availability-blind"})
  if not named{sec([Funding], "funding-blind")}
  if named and part=="final"{sec([Author contributions],"author-contributions");sec([Present address],"present-address")}
  references()
  appendix()
  if part=="final" or part=="complete"{if named{sec([About the Authors],"author-biographies")}}
  if part=="complete"{sec([Supplementary material],"supplement");sec([Reporting checklist],"reporting-checklist")}else{if has(s("supplement")){block([Supplementary material is supplied separately.])};if has(s("reporting-checklist")){block([Reporting checklist is supplied separately.])}}
  if part=="complete" and named{sec([Cover letter],"cover-letter");sec([Reviewer comments],"response-reviewer-comments");sec([Author response],"response-author-reply")}
}
