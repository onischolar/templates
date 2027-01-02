#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let key(k)=if named{k}else{k+"-blind"}
  let mode=m("document_part",d:"main")
  let venue="Commun. Fac. Sci. Univ. Ank. Ser. A1 Math. Stat."
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let corr(a)=a in marked or (marked.len()==0 and fallback==a)
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:2cm,bottom:2.5cm,x:1.5cm),numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:1.25cm,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:10pt,sticky:true)
  show heading.where(level:4).or(heading.where(level:5)):set heading(numbering:none)
  show figure.where(kind:"algorithm"):set par(spacing:6pt)
  show figure.where(kind:"algorithm"):set block(above:6pt,below:6pt)
  show raw.where(block:true):set block(above:6pt,below:6pt)
  let number-statements(doc)=doc
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.75pt,spacing:3pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.where(kind:image):set figure(supplement:[FIGURE])
  show figure.where(kind:table):set figure(supplement:[TABLE])
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right)
  let table-notes(body)=context{
    let start=here()
    counter("ankara-table-note").update(0)
    {
      show footnote:f=>{
        counter("ankara-table-note").step()
        context{let mark=numbering("a",counter("ankara-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ankara-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<ankara-table-note>).after(start).before(here()))
      for x in ns{block(width:100%,above:4pt,[#super(x.value.mark) #x.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<ankara-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(center,text(size:10pt,[#p.number: #p.title])));if p.translated!=none{block(text(size:10pt,p.translated))}}else{p.captions}}
    if p.above{captions;v(4pt,weak:true)}
    if p.kind==table{table-notes(p.body)}else{p.body}
    if not p.above{v(4pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let part(label,k)=if present(k){heading(numbering:none,label);number-statements(s(k));parbreak()}
  let title()={block(width:100%,below:10pt,[*Title:* #meta.title]);if has(m("subtitle")){block(m("subtitle"))}}
  let authors-top()=if named{
    set par(first-line-indent:0pt,spacing:5pt)
    [*Authors (Short):* #m("short_authors",d:"")];parbreak()
    [*Authors:* #people.map(a=>[#a.name#if units(a).len()>0 or corr(a){super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",") + if corr(a){"*"}else{""})}]).join(", ")];parbreak()
    set text(size:9pt);set par(leading:6pt,spacing:3pt,first-line-indent:0pt)
    [*Addresses:*];parbreak()
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
  }
  let contact()=if named and people.len()>0{
    set text(size:9pt);set par(leading:6pt,spacing:3pt,first-line-indent:0pt)
    if people.any(corr){[*Corresponding Author:* #people.filter(corr).map(a=>a.name).join(", ")];parbreak()}
    [*E-mails and ORCID IDs:*];parbreak()
    for a in people{
      let fields=("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
      if fields.len()>0{[*#a.name:* #fields.join("; ")];parbreak()}
    }
    if has(m("ror_links")){[*ROR links:* #m("ror_links")];parbreak()}
  }
  let front()={
    set par(first-line-indent:0pt,justify:false,spacing:4pt)
    block(emph(venue));title()
    [*Short Title:* #m("short_title")];parbreak()
    authors-top();contact()
    block(width:100%,align(right,[This paper was prepared on #if has(m("prepared_date")){m("prepared_date")}else{datetime.today().display("[day] [month repr:long] [year]")}.]))
    line(length:100%,stroke:.5pt);v(10pt)
    heading(numbering:none)[ABSTRACT]
    for k in ("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions"){if present(k){s(k);parbreak()}}
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
    [*2020 Mathematics Subject Classification:* #m("msc")];parbreak()
    line(length:100%,stroke:.5pt);v(12pt)
    if present(key("source-note")){footnote(numbering:n=>"")[#s(key("source-note"))]}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:11pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let declarations()={
    for (label,k) in (("Author Contribution Statements","author-contributions"),("Declaration of Competing Interests","competing-interests"),("Data Availability Statement","data-availability"),("Funding Source Declaration","funding"),("Ethical standard","ethics"),("Declaration of Generative Artificial Intelligence Use","ai-declaration")){
      {show heading:set text(size:12pt);heading(numbering:none,label)};s(key(k));parbreak()
    }
    if named and present("acknowledgements"){part("Acknowledgements","acknowledgements")}
    for (label,k) in (("Consent","consent"),("Materials availability","materials-availability"),("Code availability","code-availability")){if present(key(k)){part(label,key(k))}}
  }
  let appendix()=if present("appendix"){{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }}
  let supplement()={
    title();block(venue);authors-top();contact();heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    number-statements(s("supplement"));part("Supplementary captions","supplementary-caption")
  }
  if mode=="cover"{title();authors-top();contact();if named{part("Cover letter","cover-letter");part("Reviewer suggestions","reviewer-suggestions")};return}
  if mode=="supplement"{supplement();refs();return}
  front();counter(footnote).update(0)
  part("List of symbols","symbols");s("body");number-statements(s("figures"));number-statements(s("tables"));part("Additional notes","notes")
  appendix();declarations();refs();part("Figure legends","figure-legends");part("Table legends","table-legends")
  if mode=="complete" and present("supplement"){pagebreak(weak:true);supplement()}
  else if present("supplement"){block([Supplementary material is supplied separately.])}
  if mode!="complete" or not present("supplement"){part("Supplementary captions","supplementary-caption")}
  if named and mode=="complete"{part("Cover letter","cover-letter");part("Reviewer suggestions","reviewer-suggestions")}
  else if named and (present("cover-letter") or present("reviewer-suggestions")){block([The cover letter and reviewer suggestions accompany the submission separately.])}
}
