#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k,b)=if named{k}else{b}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set table(align:left+top,stroke:(left:none,right:none,top:.5pt,bottom:.5pt),inset:(x:4pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set text(size:12pt)
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(text(size:16pt,meta.title))))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let article-type="Original article"
  let ident()=if named{
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Contact details","contact-details");sect("Present address details","present-address");sect("Author note","author-note")
  }
  let titlepage()={
    title();block(article-type);ident()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if named{sect("Acknowledgements","acknowledgements");sect("Funding","funding");sect("Conflicts of interest","conflicts");sect("Permissions","permissions")}
  }
  let abstract()={
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
    if has(g("subject_categories")){block(width:100%,[*Subject categories:* #g("subject_categories")])}
  }
  let teaser()=if available("teaser-text") or available("lay-summary"){
    heading(numbering:none)[Teaser text];s("teaser-text");s("lay-summary");parbreak()
  }
  show footnote:f=>[ (#f.body)]
  show footnote.entry:none
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  let refs()=if available("bibliography") or available("bib_manual") or not named and available("self-references-blind"){
    heading(numbering:none)[References]
    if not named and available("self-references-blind"){s("self-references-blind");parbreak()}
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.35in)}else{s("bib_manual")}
  }
  let method-keys=(safe("ethics","ethics-blind"),safe("consent-participate","consent-blind"))
  let methods-extra()=for (i,k) in method-keys.enumerate(){if available(k){block([#strong(("Ethics approval","Consent").at(i)): #s(k)])}}
  let flow()={
    let sequence=(("introduction","Introduction"),("methods","Methods"),("results","Results"),("discussion","Discussion"),("conclusions","Conclusions"))
    let keys=sequence.map(p=>p.first())
    let b=s("body")
    let bits=if available("body"){b.at("children",default:(b,))}else{()}
    let groups=()
    let group=(head:none,items:())
    for item in bits{
      if item.func()==heading and item.depth==1{if group.head!=none or group.items.len()>0{groups.push(group)};group=(head:item,items:())}else{group.items.push(item)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let matches(h)=if h==none{()}else{
      let k=lower(number-text(h.body))
      if k in ("results and discussion","results & discussion"){("results","discussion")}
      else{let k=(background:"introduction",method:"methods","materials and methods":"methods",methodology:"methods","implications for research, practice and policy":"implications","implications for research practice and policy":"implications").at(k,default:k);if k in keys{(k,)}else{()}}
    }
    let represented=groups.map(x=>matches(x.head)).flatten()
    let emitted=()
    for group in groups{
      let match=matches(group.head)
      if match.len()>0{
        let at=keys.position(k=>k==match.first())
        for (key,h) in sequence.slice(0,at){if key not in represented and key not in emitted{
          if available(key){sect(h,key)}
          if key=="methods" and method-keys.any(available){if not available(key){heading(numbering:none)[Methods]};methods-extra()}
          emitted.push(key)
        }}
      }
      if group.head!=none{group.head}
      for key in match{if key not in emitted and available(key){s(key);parbreak()}}
      oni-run-in-headings(group.items.join(),levels:(3,))
      if "methods" in match and "methods" not in emitted{methods-extra()}
      emitted+=match
      parbreak()
    }
    for (key,h) in sequence{if key not in emitted{
      if available(key){sect(h,key)}
      if key=="methods" and method-keys.any(available){if not available(key){heading(numbering:none)[Methods]};methods-extra()}
    }}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let alt-lines(values,title)={
    let valid=values.filter(x=>has(x) and number-text(x)!=number-text(title) and x!="Figure").dedup()
    if valid.len()>0{block(width:100%,above:3pt,below:3pt,[*Alt text:* #valid.join("; ")])}
  }
  let layout(p)=if p.kind==image{
    align(center,p.body);p.words;p.captions;alt-lines(graphic-alt(p.body),p.title)
    if p.note!=none{block(p.note)};p.footnotes
  }else{oni-figure-layout(p)}
  show:oni-figures.with(layout:layout)
  let capture(body,source-only:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(x=>has(x) and (cap==none or number-text(x)!=number-text(cap)))
        let n=numbering("1",counter(figure.where(kind:image)).at(f.location()).first())
        pdf.artifact([#metadata((n:n,body:original,title:cap,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if descriptions.len()>0{descriptions.join("; ")}else{none}))<bjsw-figure>])
        if not source-only{f}
      }else if not source-only{f}
    }
    if source-only{
      show text:none
      show raw:none
      show list:none
      show enum:none
      show line:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:none
      show table:none
      show parbreak:none
      show pagebreak:none
      set heading(outlined:false)
      pdf.artifact(body)
    }else{body}
  }
  let figures(legends-only:false)=context{
    let rows=query(<bjsw-figure>).map(m=>m.value)
    if legends-only and (rows.len()>0 or available("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure titles, legends and alt text]}
    for (i,r) in rows.enumerate(){
      if not legends-only{if i>0{pagebreak(weak:true)};align(center,r.body)}
      block(width:100%,sticky:true,[#strong([Figure #r.n:]) #r.title])
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
      if r.alt!=none{block([*Alt text:* #r.alt])}
    }
    if legends-only{s("figure-legends")}
  }
  let supplement(include-appendix:false)={sect("Supplementary material","supplement");sect("Supplementary files","supplementary-caption");if include-appendix{sect("Appendix material","appendix")}}
  let cover()=if named{title();block(article-type);ident();sect("Cover letter","cover-letter")}
  let declarations()={
    sect("Data availability",safe("data-availability","data-availability-blind"))
    sect("Supplementary files","supplementary-caption")
    let ai=safe("ai-declaration","ai-declaration-blind")
    sect("Declaration of AI use",ai)
    let ck=safe("conflicts","conflicts-blind")
    if available(ck) and not named{sect("Conflicts of interest",ck)}else if g("conflict_status")=="none"{heading(numbering:none)[Conflicts of interest];[None declared.]}
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{cover()}
  else if mode=="abstract"{abstract()}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode=="figures"{
    set footnote.entry(separator:none)
    show footnote.entry:none
    capture({flow();s("tables");s("figures")},source-only:true)
    figures()
  }else{
    if named{titlepage();if available("body") or available("abstract"){pagebreak(weak:true)}}
    title()
    abstract();teaser()
    flow()
    declarations();refs()
    s("tables");s("figures");sect("Figure legends","figure-legends")
    if mode=="complete"{
      supplement(include-appendix:true)
      if named{sect("Cover letter","cover-letter")}
    }else{
      if available("supplement"){block([Supplementary material is supplied separately.])}
      if available("appendix"){block([Appendices are not admitted to the article. Appendix material is retained in the complete checking copy.])}
      if named and available("cover-letter"){block([A cover letter accompanies the submission.])}
    }
  }
}
